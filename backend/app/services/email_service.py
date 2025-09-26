import smtplib
import ssl
from email.mime.text import MIMEText
from email.mime.multipart import MIMEMultipart
from typing import Optional
import logging
from datetime import datetime, timedelta, timezone
import secrets
import string

from app import settings

logger = logging.getLogger(__name__)


class EmailService:
    def __init__(self):
        self.smtp_host = settings.smtp_host
        self.smtp_port = settings.smtp_port
        self.smtp_username = settings.smtp_username
        self.smtp_password = settings.smtp_password
        self.smtp_use_tls = settings.smtp_use_tls
        self.from_email = settings.from_email
        self.from_name = settings.from_name

    def _create_smtp_connection(self) -> smtplib.SMTP:
        """Create SMTP connection"""
        try:
            server = smtplib.SMTP(self.smtp_host, self.smtp_port)
            if self.smtp_use_tls:
                context = ssl.create_default_context()
                server.starttls(context=context)
            
            if self.smtp_username and self.smtp_password:
                server.login(self.smtp_username, self.smtp_password)
            
            return server
        except Exception as e:
            logger.error(f"Failed to create SMTP connection: {e}")
            raise

    def _send_email(self, to_email: str, subject: str, html_content: str, text_content: str = None) -> bool:
        """Send email to recipient"""
        try:
            msg = MIMEMultipart('alternative')
            msg['Subject'] = subject
            msg['From'] = f"{self.from_name} <{self.from_email}>"
            msg['To'] = to_email

            # Add text content
            if text_content:
                text_part = MIMEText(text_content, 'plain', 'utf-8')
                msg.attach(text_part)

            # Add HTML content
            html_part = MIMEText(html_content, 'html', 'utf-8')
            msg.attach(html_part)

            # Send email
            with self._create_smtp_connection() as server:
                server.send_message(msg)
            
            logger.info(f"Email sent successfully to {to_email}")
            return True

        except Exception as e:
            logger.error(f"Failed to send email to {to_email}: {e}")
            return False

    def send_verification_email(self, to_email: str, verification_token: str) -> bool:
        """Send email verification email"""
        verification_url = f"https://pixpal.com/verify-email?token={verification_token}"
        
        subject = "PixPal - Email Doğrulama"
        
        html_content = f"""
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="utf-8">
            <title>Email Doğrulama</title>
            <style>
                body {{ font-family: Arial, sans-serif; line-height: 1.6; color: #333; }}
                .container {{ max-width: 600px; margin: 0 auto; padding: 20px; }}
                .header {{ background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 30px; text-align: center; border-radius: 10px 10px 0 0; }}
                .content {{ background: #f9f9f9; padding: 30px; border-radius: 0 0 10px 10px; }}
                .button {{ display: inline-block; background: #667eea; color: white; padding: 15px 30px; text-decoration: none; border-radius: 5px; margin: 20px 0; }}
                .footer {{ text-align: center; margin-top: 20px; color: #666; font-size: 12px; }}
            </style>
        </head>
        <body>
            <div class="container">
                <div class="header">
                    <h1>🎮 PixPal</h1>
                    <p>Email Adresinizi Doğrulayın</p>
                </div>
                <div class="content">
                    <h2>Hoş Geldiniz!</h2>
                    <p>PixPal hesabınızı oluşturduğunuz için teşekkürler. Email adresinizi doğrulamak için aşağıdaki butona tıklayın:</p>
                    
                    <div style="text-align: center;">
                        <a href="{verification_url}" class="button">Email Adresimi Doğrula</a>
                    </div>
                    
                    <p>Eğer buton çalışmıyorsa, aşağıdaki linki kopyalayıp tarayıcınıza yapıştırabilirsiniz:</p>
                    <p style="word-break: break-all; background: #eee; padding: 10px; border-radius: 5px;">{verification_url}</p>
                    
                    <p><strong>Önemli:</strong> Bu link 24 saat geçerlidir.</p>
                    
                    <p>Bu işlemi siz yapmadıysanız, bu emaili görmezden gelebilirsiniz.</p>
                </div>
                <div class="footer">
                    <p>© 2024 PixPal. Tüm hakları saklıdır.</p>
                </div>
            </div>
        </body>
        </html>
        """
        
        text_content = f"""
        PixPal - Email Doğrulama
        
        Hoş geldiniz!
        
        PixPal hesabınızı oluşturduğunuz için teşekkürler. Email adresinizi doğrulamak için aşağıdaki linke tıklayın:
        
        {verification_url}
        
        Bu link 24 saat geçerlidir.
        
        Bu işlemi siz yapmadıysanız, bu emaili görmezden gelebilirsiniz.
        
        © 2024 PixPal. Tüm hakları saklıdır.
        """
        
        return self._send_email(to_email, subject, html_content, text_content)

    def send_password_reset_email(self, to_email: str, reset_token: str) -> bool:
        """Send password reset email"""
        reset_url = f"https://pixpal.com/reset-password?token={reset_token}"
        
        subject = "PixPal - Şifre Sıfırlama"
        
        html_content = f"""
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="utf-8">
            <title>Şifre Sıfırlama</title>
            <style>
                body {{ font-family: Arial, sans-serif; line-height: 1.6; color: #333; }}
                .container {{ max-width: 600px; margin: 0 auto; padding: 20px; }}
                .header {{ background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 30px; text-align: center; border-radius: 10px 10px 0 0; }}
                .content {{ background: #f9f9f9; padding: 30px; border-radius: 0 0 10px 10px; }}
                .button {{ display: inline-block; background: #e74c3c; color: white; padding: 15px 30px; text-decoration: none; border-radius: 5px; margin: 20px 0; }}
                .footer {{ text-align: center; margin-top: 20px; color: #666; font-size: 12px; }}
                .warning {{ background: #fff3cd; border: 1px solid #ffeaa7; padding: 15px; border-radius: 5px; margin: 20px 0; }}
            </style>
        </head>
        <body>
            <div class="container">
                <div class="header">
                    <h1>🔒 PixPal</h1>
                    <p>Şifre Sıfırlama</p>
                </div>
                <div class="content">
                    <h2>Şifre Sıfırlama Talebi</h2>
                    <p>Hesabınız için şifre sıfırlama talebinde bulundunuz. Yeni şifre oluşturmak için aşağıdaki butona tıklayın:</p>
                    
                    <div style="text-align: center;">
                        <a href="{reset_url}" class="button">Şifremi Sıfırla</a>
                    </div>
                    
                    <p>Eğer buton çalışmıyorsa, aşağıdaki linki kopyalayıp tarayıcınıza yapıştırabilirsiniz:</p>
                    <p style="word-break: break-all; background: #eee; padding: 10px; border-radius: 5px;">{reset_url}</p>
                    
                    <div class="warning">
                        <strong>⚠️ Güvenlik Uyarısı:</strong>
                        <ul>
                            <li>Bu link sadece 1 saat geçerlidir</li>
                            <li>Bu işlemi siz yapmadıysanız, bu emaili görmezden gelebilirsiniz</li>
                            <li>Şifreniz değiştirilmeyecektir</li>
                        </ul>
                    </div>
                </div>
                <div class="footer">
                    <p>© 2024 PixPal. Tüm hakları saklıdır.</p>
                </div>
            </div>
        </body>
        </html>
        """
        
        text_content = f"""
        PixPal - Şifre Sıfırlama
        
        Şifre Sıfırlama Talebi
        
        Hesabınız için şifre sıfırlama talebinde bulundunuz. Yeni şifre oluşturmak için aşağıdaki linke tıklayın:
        
        {reset_url}
        
        GÜVENLİK UYARISI:
        - Bu link sadece 1 saat geçerlidir
        - Bu işlemi siz yapmadıysanız, bu emaili görmezden gelebilirsiniz
        - Şifreniz değiştirilmeyecektir
        
        © 2024 PixPal. Tüm hakları saklıdır.
        """
        
        return self._send_email(to_email, subject, html_content, text_content)

    @staticmethod
    def generate_verification_token() -> str:
        """Generate secure verification token"""
        return secrets.token_urlsafe(32)

    @staticmethod
    def generate_reset_token() -> str:
        """Generate secure password reset token"""
        return secrets.token_urlsafe(32)

    @staticmethod
    def get_verification_expiry() -> datetime:
        """Get email verification expiry time"""
        return datetime.now(timezone.utc) + timedelta(hours=settings.email_verification_expire_hours)

    @staticmethod
    def get_reset_expiry() -> datetime:
        """Get password reset expiry time"""
        return datetime.now(timezone.utc) + timedelta(hours=settings.password_reset_expire_hours)


# Singleton instance
email_service = EmailService()
