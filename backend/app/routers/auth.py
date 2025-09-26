from datetime import datetime, timedelta, timezone

from fastapi import APIRouter, HTTPException, Depends
from jose import jwt
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession
from passlib.context import CryptContext

from app import settings
from app.database import get_db
from app.models import User
from app.schemas import (
    RegisterRequest, LoginRequest, AuthResponse, EmailVerificationRequest,
    ResendVerificationRequest, TwoFactorSetupRequest, TwoFactorSetupResponse,
    TwoFactorVerifyRequest, TwoFactorDisableRequest, PasswordResetRequest,
    PasswordResetConfirmRequest
)
from app.services.email_service import email_service
from app.services.two_factor_service import two_factor_service
from app.utils.auth import get_current_user_token
import logging

logger = logging.getLogger(__name__)


router = APIRouter()


pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")


def _create_jwt(sub: str) -> str:
    exp = datetime.now(tz=timezone.utc) + timedelta(hours=settings.jwt_expire_hours)
    payload = {"sub": sub, "exp": int(exp.timestamp())}
    return jwt.encode(payload, settings.jwt_secret, algorithm=settings.jwt_algorithm)


@router.post("/register", response_model=AuthResponse)
async def register(req: RegisterRequest, db: AsyncSession = Depends(get_db)):
    # Check if user already exists
    existing_user = await db.scalar(select(User).where(User.email == req.email))
    if existing_user:
        raise HTTPException(status_code=400, detail="Email already registered")
    
    # Generate email verification token
    verification_token = email_service.generate_verification_token()
    verification_expires = email_service.get_verification_expiry()
    
    # Create user
    user = User(
        email=req.email,
        password_hash=pwd_context.hash(req.password),
        email_verification_token=verification_token,
        email_verification_expires=verification_expires
    )
    db.add(user)
    await db.commit()
    await db.refresh(user)
    
    # Send verification email
    email_sent = email_service.send_verification_email(req.email, verification_token)
    if not email_sent:
        logger.warning(f"Failed to send verification email to {req.email}")
    
    return AuthResponse(
        requires_email_verification=True,
        message="Registration successful. Please check your email to verify your account."
    )


@router.post("/login", response_model=AuthResponse)
async def login(req: LoginRequest, db: AsyncSession = Depends(get_db)):
    user = await db.scalar(select(User).where(User.email == req.email))
    if not user or not pwd_context.verify(req.password, user.password_hash):
        raise HTTPException(status_code=401, detail="Invalid credentials")
    
    # Check email verification
    if not user.is_email_verified:
        return AuthResponse(
            requires_email_verification=True,
            message="Please verify your email address before logging in."
        )
    
    # Check 2FA
    if user.two_factor_enabled:
        if not req.two_factor_code:
            return AuthResponse(
                requires_two_factor=True,
                message="Two-factor authentication code required."
            )
        
        # Verify 2FA code
        if two_factor_service.is_backup_code(req.two_factor_code):
            # Verify backup code
            is_valid, updated_codes = two_factor_service.verify_backup_code(
                user.backup_codes or [], req.two_factor_code
            )
            if not is_valid:
                raise HTTPException(status_code=401, detail="Invalid backup code")
            
            # Update backup codes
            user.backup_codes = updated_codes
            await db.commit()
        else:
            # Verify TOTP code
            if not two_factor_service.verify_totp_code(user.two_factor_secret, req.two_factor_code):
                raise HTTPException(status_code=401, detail="Invalid two-factor code")
    
    # Generate token
    token = _create_jwt(req.email)
    return AuthResponse(access_token=token)


@router.post("/verify-email", response_model=AuthResponse)
async def verify_email(req: EmailVerificationRequest, db: AsyncSession = Depends(get_db)):
    """Verify email address with token"""
    user = await db.scalar(
        select(User).where(
            User.email_verification_token == req.token,
            User.email_verification_expires > datetime.now(timezone.utc)
        )
    )
    
    if not user:
        raise HTTPException(status_code=400, detail="Invalid or expired verification token")
    
    # Mark email as verified
    user.is_email_verified = True
    user.email_verification_token = None
    user.email_verification_expires = None
    await db.commit()
    
    return AuthResponse(
        message="Email verified successfully. You can now log in."
    )


@router.post("/resend-verification", response_model=AuthResponse)
async def resend_verification(req: ResendVerificationRequest, db: AsyncSession = Depends(get_db)):
    """Resend email verification"""
    user = await db.scalar(select(User).where(User.email == req.email))
    if not user:
        raise HTTPException(status_code=404, detail="User not found")
    
    if user.is_email_verified:
        raise HTTPException(status_code=400, detail="Email already verified")
    
    # Generate new verification token
    verification_token = email_service.generate_verification_token()
    verification_expires = email_service.get_verification_expiry()
    
    # Update user
    user.email_verification_token = verification_token
    user.email_verification_expires = verification_expires
    await db.commit()
    
    # Send verification email
    email_sent = email_service.send_verification_email(req.email, verification_token)
    if not email_sent:
        raise HTTPException(status_code=500, detail="Failed to send verification email")
    
    return AuthResponse(
        message="Verification email sent successfully."
    )


@router.post("/setup-2fa", response_model=TwoFactorSetupResponse)
async def setup_2fa(
    req: TwoFactorSetupRequest,
    db: AsyncSession = Depends(get_db),
    current_user_email: str = Depends(get_current_user_token)
):
    """Setup two-factor authentication"""
    user = await db.scalar(select(User).where(User.email == current_user_email))
    if not user or not pwd_context.verify(req.password, user.password_hash):
        raise HTTPException(status_code=401, detail="Invalid password")
    
    if user.two_factor_enabled:
        raise HTTPException(status_code=400, detail="Two-factor authentication already enabled")
    
    # Generate secret and backup codes
    secret = two_factor_service.generate_secret()
    backup_codes = two_factor_service.generate_backup_codes()
    qr_code_url = two_factor_service.generate_qr_code(user.email, secret)
    
    # Save secret and backup codes (but don't enable yet)
    user.two_factor_secret = secret
    user.backup_codes = backup_codes
    await db.commit()
    
    return TwoFactorSetupResponse(
        qr_code_url=qr_code_url,
        secret=secret,
        backup_codes=backup_codes
    )


@router.post("/verify-2fa", response_model=AuthResponse)
async def verify_2fa(
    req: TwoFactorVerifyRequest,
    db: AsyncSession = Depends(get_db),
    current_user_email: str = Depends(get_current_user_token)
):
    """Verify and enable two-factor authentication"""
    user = await db.scalar(select(User).where(User.email == current_user_email))
    if not user or not user.two_factor_secret:
        raise HTTPException(status_code=400, detail="Two-factor setup not initiated")
    
    if user.two_factor_enabled:
        raise HTTPException(status_code=400, detail="Two-factor authentication already enabled")
    
    # Verify code
    if not two_factor_service.verify_totp_code(user.two_factor_secret, req.code):
        raise HTTPException(status_code=400, detail="Invalid verification code")
    
    # Enable 2FA
    user.two_factor_enabled = True
    await db.commit()
    
    return AuthResponse(
        message="Two-factor authentication enabled successfully."
    )


@router.post("/disable-2fa", response_model=AuthResponse)
async def disable_2fa(
    req: TwoFactorDisableRequest,
    db: AsyncSession = Depends(get_db),
    current_user_email: str = Depends(get_current_user_token)
):
    """Disable two-factor authentication"""
    user = await db.scalar(select(User).where(User.email == current_user_email))
    if not user or not pwd_context.verify(req.password, user.password_hash):
        raise HTTPException(status_code=401, detail="Invalid password")
    
    if not user.two_factor_enabled:
        raise HTTPException(status_code=400, detail="Two-factor authentication not enabled")
    
    # Verify code
    if two_factor_service.is_backup_code(req.code):
        # Verify backup code
        is_valid, updated_codes = two_factor_service.verify_backup_code(
            user.backup_codes or [], req.code
        )
        if not is_valid:
            raise HTTPException(status_code=400, detail="Invalid backup code")
        user.backup_codes = updated_codes
    else:
        # Verify TOTP code
        if not two_factor_service.verify_totp_code(user.two_factor_secret, req.code):
            raise HTTPException(status_code=400, detail="Invalid verification code")
    
    # Disable 2FA
    user.two_factor_enabled = False
    user.two_factor_secret = None
    user.backup_codes = None
    await db.commit()
    
    return AuthResponse(
        message="Two-factor authentication disabled successfully."
    )


@router.post("/request-password-reset", response_model=AuthResponse)
async def request_password_reset(req: PasswordResetRequest, db: AsyncSession = Depends(get_db)):
    """Request password reset"""
    user = await db.scalar(select(User).where(User.email == req.email))
    if not user:
        # Don't reveal if email exists
        return AuthResponse(
            message="If the email exists, a password reset link has been sent."
        )
    
    # Generate reset token
    reset_token = email_service.generate_reset_token()
    reset_expires = email_service.get_reset_expiry()
    
    # Update user (we'll add these fields to User model)
    # For now, we'll use email_verification fields temporarily
    user.email_verification_token = reset_token
    user.email_verification_expires = reset_expires
    await db.commit()
    
    # Send reset email
    email_sent = email_service.send_password_reset_email(req.email, reset_token)
    if not email_sent:
        raise HTTPException(status_code=500, detail="Failed to send password reset email")
    
    return AuthResponse(
        message="If the email exists, a password reset link has been sent."
    )


@router.post("/reset-password", response_model=AuthResponse)
async def reset_password(req: PasswordResetConfirmRequest, db: AsyncSession = Depends(get_db)):
    """Reset password with token"""
    user = await db.scalar(
        select(User).where(
            User.email_verification_token == req.token,
            User.email_verification_expires > datetime.now(timezone.utc)
        )
    )
    
    if not user:
        raise HTTPException(status_code=400, detail="Invalid or expired reset token")
    
    # Update password
    user.password_hash = pwd_context.hash(req.new_password)
    user.email_verification_token = None
    user.email_verification_expires = None
    await db.commit()
    
    return AuthResponse(
        message="Password reset successfully. You can now log in with your new password."
    )


