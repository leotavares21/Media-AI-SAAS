#!/usr/bin/env bash

# 1. Roda o Celery em segundo plano (&) para não travar o script
celery -A app.tasks.media_tasks worker --loglevel=info -P solo &

# 2. Roda o FastAPI no processo principal (exec) escutando a porta do Render
exec uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-8000}