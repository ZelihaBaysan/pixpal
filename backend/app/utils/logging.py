"""
Centralized logging configuration for the PixPal backend
"""
import logging
import sys
from typing import Any, Dict, Optional
from datetime import datetime
import json

from app.config import settings


class JSONFormatter(logging.Formatter):
    """Custom JSON formatter for structured logging"""
    
    def format(self, record: logging.LogRecord) -> str:
        log_entry = {
            "timestamp": datetime.utcnow().isoformat() + "Z",
            "level": record.levelname,
            "logger": record.name,
            "message": record.getMessage(),
            "module": record.module,
            "function": record.funcName,
            "line": record.lineno,
        }
        
        # Add exception info if present
        if record.exc_info:
            log_entry["exception"] = self.formatException(record.exc_info)
        
        # Add extra fields
        if hasattr(record, 'extra_fields'):
            log_entry.update(record.extra_fields)
        
        return json.dumps(log_entry, ensure_ascii=False)


class PixPalLogger:
    """Centralized logger for PixPal application"""
    
    def __init__(self, name: str = "pixpal"):
        self.logger = logging.getLogger(name)
        self._setup_logger()
    
    def _setup_logger(self) -> None:
        """Setup logger with appropriate handlers and formatters"""
        if self.logger.handlers:
            return  # Already configured
        
        self.logger.setLevel(logging.INFO if settings.is_production else logging.DEBUG)
        
        # Console handler
        console_handler = logging.StreamHandler(sys.stdout)
        if settings.is_production:
            console_handler.setFormatter(JSONFormatter())
        else:
            console_handler.setFormatter(
                logging.Formatter(
                    '%(asctime)s - %(name)s - %(levelname)s - %(message)s'
                )
            )
        
        self.logger.addHandler(console_handler)
        self.logger.propagate = False
    
    def info(self, message: str, **kwargs: Any) -> None:
        """Log info message with optional extra fields"""
        self._log(logging.INFO, message, **kwargs)
    
    def error(self, message: str, **kwargs: Any) -> None:
        """Log error message with optional extra fields"""
        self._log(logging.ERROR, message, **kwargs)
    
    def warning(self, message: str, **kwargs: Any) -> None:
        """Log warning message with optional extra fields"""
        self._log(logging.WARNING, message, **kwargs)
    
    def debug(self, message: str, **kwargs: Any) -> None:
        """Log debug message with optional extra fields"""
        self._log(logging.DEBUG, message, **kwargs)
    
    def _log(self, level: int, message: str, **kwargs: Any) -> None:
        """Internal logging method"""
        extra_fields = kwargs if kwargs else None
        self.logger.log(level, message, extra={"extra_fields": extra_fields} if extra_fields else None)


# Global logger instance
logger = PixPalLogger()


def get_logger(name: str) -> PixPalLogger:
    """Get a logger instance for a specific module"""
    return PixPalLogger(f"pixpal.{name}")


# Performance monitoring decorator
def log_performance(func_name: Optional[str] = None):
    """Decorator to log function performance"""
    def decorator(func):
        async def async_wrapper(*args, **kwargs):
            start_time = datetime.utcnow()
            func_name_to_log = func_name or func.__name__
            
            try:
                result = await func(*args, **kwargs)
                duration = (datetime.utcnow() - start_time).total_seconds()
                
                logger.info(
                    f"Function {func_name_to_log} completed successfully",
                    function=func_name_to_log,
                    duration_seconds=duration,
                    status="success"
                )
                return result
            except Exception as e:
                duration = (datetime.utcnow() - start_time).total_seconds()
                
                logger.error(
                    f"Function {func_name_to_log} failed",
                    function=func_name_to_log,
                    duration_seconds=duration,
                    status="error",
                    error=str(e),
                    error_type=type(e).__name__
                )
                raise
        
        def sync_wrapper(*args, **kwargs):
            start_time = datetime.utcnow()
            func_name_to_log = func_name or func.__name__
            
            try:
                result = func(*args, **kwargs)
                duration = (datetime.utcnow() - start_time).total_seconds()
                
                logger.info(
                    f"Function {func_name_to_log} completed successfully",
                    function=func_name_to_log,
                    duration_seconds=duration,
                    status="success"
                )
                return result
            except Exception as e:
                duration = (datetime.utcnow() - start_time).total_seconds()
                
                logger.error(
                    f"Function {func_name_to_log} failed",
                    function=func_name_to_log,
                    duration_seconds=duration,
                    status="error",
                    error=str(e),
                    error_type=type(e).__name__
                )
                raise
        
        if asyncio.iscoroutinefunction(func):
            return async_wrapper
        else:
            return sync_wrapper
    
    return decorator


# Import asyncio for the decorator
import asyncio
