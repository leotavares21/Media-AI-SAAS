# Inicia o worker do Celery em segundo plano
celery -A app.tasks.media_tasks worker --loglevel=info -P solo
# Inicia a API FastAPI em primeiro plano
uvicorn app.main:app --host 0.0.0.0 --port $PORT