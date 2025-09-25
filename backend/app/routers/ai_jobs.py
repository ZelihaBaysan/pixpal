from fastapi import APIRouter, HTTPException, Depends
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select

from app.database import get_db
from app.models import AIJob
from app.schemas import CreateJobRequest, JobStatusResponse
from app.workers.queue import get_queue
from app.workers.tasks import process_avatar_job, process_sprite_job
from app.utils.auth import get_current_user_token


router = APIRouter()


@router.post("/", response_model=JobStatusResponse, status_code=202)
async def create_job(
    req: CreateJobRequest,
    db: AsyncSession = Depends(get_db),
    _: str = Depends(get_current_user_token),
):
    job = AIJob(type=req.type, status="pending", payload=req.payload, result=None)
    db.add(job)
    await db.commit()
    await db.refresh(job)

    q = get_queue()
    if req.type == "avatar":
        q.enqueue(process_avatar_job, req.payload, job_id=str(job.id))
    else:
        q.enqueue(process_sprite_job, req.payload, job_id=str(job.id))

    return JobStatusResponse(
        id=job.id, 
        type=job.type, 
        status=job.status, 
        result=job.result,
        created_at=job.created_at,
        updated_at=job.updated_at
    )


@router.get("/{job_id}", response_model=JobStatusResponse)
async def get_job(
    job_id: int,
    db: AsyncSession = Depends(get_db),
    _: str = Depends(get_current_user_token),
):
    job = await db.scalar(select(AIJob).where(AIJob.id == job_id))
    if not job:
        raise HTTPException(status_code=404, detail="Job not found")
    # Poll RQ result and update if finished
    from rq.job import Job as RQJob
    from app.workers.queue import get_redis

    try:
        rq_job = RQJob.fetch(str(job_id), connection=get_redis())
        if rq_job.is_finished and not job.result:
            job.status = "done"
            job.result = rq_job.result
            await db.commit()
            await db.refresh(job)
        elif rq_job.is_failed and job.status != "failed":
            job.status = "failed"
            await db.commit()
            await db.refresh(job)
        elif rq_job.get_status() == 'started' and job.status != 'processing':
            job.status = 'processing'
            await db.commit()
            await db.refresh(job)
    except Exception:
        pass

    return JobStatusResponse(
        id=job.id, 
        type=job.type, 
        status=job.status, 
        result=job.result,
        created_at=job.created_at,
        updated_at=job.updated_at
    )


