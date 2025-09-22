from __future__ import annotations

from datetime import timedelta
from typing import Optional

from minio import Minio

from app import settings


class MinioService:
    def __init__(self, endpoint: Optional[str] = None, access_key: Optional[str] = None, secret_key: Optional[str] = None) -> None:
        self._client = Minio(
            (endpoint or settings.minio_endpoint).replace("http://", "").replace("https://", ""),
            access_key=access_key or settings.minio_access_key,
            secret_key=secret_key or settings.minio_secret_key,
            secure=(settings.minio_endpoint.startswith("https://")),
        )

    def ensure_bucket(self, bucket: str) -> None:
        if not self._client.bucket_exists(bucket):
            self._client.make_bucket(bucket)

    def presign_put(self, bucket: str, object_name: str, expires: int = 3600) -> str:
        self.ensure_bucket(bucket)
        return self._client.presigned_put_object(bucket, object_name, expires=timedelta(seconds=expires))

    def presign_get(self, bucket: str, object_name: str, expires: int = 3600) -> str:
        self.ensure_bucket(bucket)
        return self._client.presigned_get_object(bucket, object_name, expires=timedelta(seconds=expires))


