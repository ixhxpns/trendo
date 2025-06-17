FROM selenium/standalone-chromium:137.0-chromedriver-137.0
USER root

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      python3 python3-venv curl \
      libnss3 libgconf-2-4 libxss1 libxtst6 \
      libatk1.0-0 libatk-bridge2.0-0 libcups2 \
      libxcomposite1 libxdamage1 libxrandr2 \
      libgbm1 libasound2 libxshmfence1 && \
    rm -rf /var/lib/apt/lists/*

RUN curl -sS https://bootstrap.pypa.io/get-pip.py -o /tmp/get-pip.py && \
    python3 /tmp/get-pip.py && \
    rm /tmp/get-pip.py

WORKDIR /app

COPY server_app/requirements.txt ./server_app/
RUN pip3 install --no-cache-dir -r server_app/requirements.txt

COPY server_app ./server_app
COPY server_app/.env ./server_app/.env

WORKDIR /app/server_app

ENTRYPOINT ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000", "--reload"]
