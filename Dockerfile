FROM selenium/standalone-chromium:137.0-chromedriver-137.0
USER root

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      python3 python3-venv python3-distutils && \
    rm -rf /var/lib/apt/lists/*

RUN python3 -m ensurepip && \
    python3 -m pip install --upgrade pip setuptools wheel

WORKDIR /app

COPY server_app/requirements.txt ./server_app/
RUN python3 -m pip install --no-cache-dir -r server_app/requirements.txt

COPY server_app ./server_app
COPY server_app/.env ./server_app/.env
WORKDIR /app/server_app
ENTRYPOINT ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000", "--reload"]
