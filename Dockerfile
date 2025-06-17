FROM python:3.12-slim

WORKDIR /app

# 1. Pre-copy requirements for layer caching
COPY server_app/requirements.txt ./server_app/

# 2. Exact versions
ARG CHROME_VERSION=114.0.5735.198-1
ARG CHROMEDRIVER_VERSION=114.0.5735.198

# 3. Install dependencies, Chrome & Chromedriver
RUN set -eux; \
    \
    # Prevent services from trying to start (avoids post-install failures)
    printf '%s\n' '#!/bin/sh' 'exit 101' > /usr/sbin/policy-rc.d; \
    chmod +x /usr/sbin/policy-rc.d; \
    \
    # Install base GUI libs & tools
    apt-get update; \
    apt-get install -y --no-install-recommends \
        wget unzip ca-certificates fonts-liberation \
        libnss3 libxss1 libasound2 libatk-bridge2.0-0 \
        libgtk-3-0 libx11-xcb1 xdg-utils; \
    rm -rf /var/lib/apt/lists/*; \
    \
    # Download & install Chrome .deb
    wget -q "https://dl.google.com/linux/chrome/deb/pool/main/g/google-chrome-stable/google-chrome-stable_${CHROME_VERSION}_amd64.deb"; \
    apt-get update; \
    apt-get install -y ./google-chrome-stable_${CHROME_VERSION}_amd64.deb; \
    rm google-chrome-stable_${CHROME_VERSION}_amd64.deb; \
    \
    # Download & install matching Chromedriver
    wget -q "https://chromedriver.storage.googleapis.com/${CHROMEDRIVER_VERSION}/chromedriver_linux64.zip" -O chromedriver.zip; \
    unzip chromedriver.zip -d /usr/local/bin; \
    chmod +x /usr/local/bin/chromedriver; \
    rm chromedriver.zip; \
    \
    # Cleanup
    apt-get purge -y --auto-remove; \
    rm -f /usr/sbin/policy-rc.d; \
    rm -rf /var/lib/apt/lists/*

# 4. Python deps
RUN pip install --no-cache-dir -r server_app/requirements.txt

# 5. Copy app & runtime settings
COPY server_app ./server_app
COPY server_app/.env ./server_app/.env

WORKDIR /app/server_app
EXPOSE 8000

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000", "--reload"]
