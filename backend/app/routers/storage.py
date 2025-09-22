from fastapi import APIRouter, Depends

from app.schemas import PresignRequest, PresignResponse
from app.services.storage.minio_service import MinioService
from app.utils.auth import get_current_user_token


router = APIRouter()


@router.post('/presign/put', response_model=PresignResponse)
async def presign_put(req: PresignRequest, sub: str = Depends(get_current_user_token)):
  svc = MinioService()
  url = svc.presign_put(req.bucket, req.object_name, req.expires)
  return PresignResponse(url=url)


@router.post('/presign/get', response_model=PresignResponse)
async def presign_get(req: PresignRequest, sub: str = Depends(get_current_user_token)):
  svc = MinioService()
  url = svc.presign_get(req.bucket, req.object_name, req.expires)
  return PresignResponse(url=url)


