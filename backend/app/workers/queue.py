from rq import Queue
from redis import Redis
from app import settings


def get_redis() -> Redis:
    return Redis.from_url(settings.redis_url)


def get_queue(name: str = "ai") -> Queue:
    return Queue(name, connection=get_redis())



