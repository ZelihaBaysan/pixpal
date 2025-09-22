from rq import Worker
from app.workers.queue import get_redis


if __name__ == "__main__":
    connection = get_redis()
    worker = Worker(["ai"], connection=connection)
    worker.work(with_scheduler=True)



