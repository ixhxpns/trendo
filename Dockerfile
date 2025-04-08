FROM python:3.10-slim

WORKDIR /app

COPY server_app/requirements.txt ./server_app/

RUN pip install --no-cache-dir -r server_app/requirements.txt

COPY server_app ./server_app
COPY server_app/.env server_app/.env

WORKDIR /app/server_app

EXPOSE 8000

CMD ["sh", "-c", "uvicorn main:app --host 0.0.0.0 --port 8000 --reload"]
