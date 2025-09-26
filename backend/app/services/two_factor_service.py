import pyotp
import qrcode
import io
import base64
import secrets
import string
from typing import List, Tuple
import logging

from app import settings

logger = logging.getLogger(__name__)


class TwoFactorService:
    def __init__(self):
        self.issuer = settings.two_factor_issuer

    def generate_secret(self) -> str:
        """Generate a new TOTP secret"""
        return pyotp.random_base32()

    def generate_qr_code(self, email: str, secret: str) -> str:
        """Generate QR code for TOTP setup"""
        try:
            totp_uri = pyotp.totp.TOTP(secret).provisioning_uri(
                name=email,
                issuer_name=self.issuer
            )
            
            # Generate QR code
            qr = qrcode.QRCode(
                version=1,
                error_correction=qrcode.constants.ERROR_CORRECT_L,
                box_size=10,
                border=4,
            )
            qr.add_data(totp_uri)
            qr.make(fit=True)
            
            # Create image
            img = qr.make_image(fill_color="black", back_color="white")
            
            # Convert to base64
            buffer = io.BytesIO()
            img.save(buffer, format='PNG')
            buffer.seek(0)
            
            img_base64 = base64.b64encode(buffer.getvalue()).decode()
            return f"data:image/png;base64,{img_base64}"
            
        except Exception as e:
            logger.error(f"Failed to generate QR code: {e}")
            raise

    def verify_totp_code(self, secret: str, code: str) -> bool:
        """Verify TOTP code"""
        try:
            totp = pyotp.TOTP(secret)
            return totp.verify(code, valid_window=1)  # Allow 1 time step tolerance
        except Exception as e:
            logger.error(f"Failed to verify TOTP code: {e}")
            return False

    def generate_backup_codes(self, count: int = 10) -> List[str]:
        """Generate backup codes for 2FA"""
        codes = []
        for _ in range(count):
            # Generate 8-character alphanumeric code
            code = ''.join(secrets.choice(string.ascii_uppercase + string.digits) for _ in range(8))
            codes.append(code)
        return codes

    def verify_backup_code(self, user_backup_codes: List[str], provided_code: str) -> Tuple[bool, List[str]]:
        """Verify backup code and return updated list"""
        if not user_backup_codes or provided_code not in user_backup_codes:
            return False, user_backup_codes
        
        # Remove used backup code
        updated_codes = [code for code in user_backup_codes if code != provided_code]
        return True, updated_codes

    def get_current_totp_code(self, secret: str) -> str:
        """Get current TOTP code (for testing purposes)"""
        try:
            totp = pyotp.TOTP(secret)
            return totp.now()
        except Exception as e:
            logger.error(f"Failed to get current TOTP code: {e}")
            return ""

    def is_backup_code(self, code: str) -> bool:
        """Check if code looks like a backup code (8 alphanumeric characters)"""
        return len(code) == 8 and code.isalnum() and code.isupper()


# Singleton instance
two_factor_service = TwoFactorService()
