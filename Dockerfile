FROM selenium/standalone-chromium:137.0-chromedriver-137.0 AS chrome-base

FROM python:3.12-slim

WORKDIR /app

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      libnss3 libatk1.0-0 libatk-bridge2.0-0 libcups2 \
      libxcomposite1 libxdamage1 libxrandr2 libgbm1 \
      libasound2 libxss1 libxtst6 libxshmfence1 && \
    rm -rf /var/lib/apt/lists/*

COPY --from=chrome-base /usr/bin/google-chrome /usr/bin/
COPY --from=chrome-base /usr/bin/chromedriver /usr/local/bin/

COPY server_app/requirements.txt ./server_app/
RUN pip install --no-cache-dir -r server_app/requirements.txt

COPY server_app ./server_app
COPY server_app/.env ./server_app/.env

WORKDIR /app/server_app

ENTRYPOINT ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000", "--reload"]
