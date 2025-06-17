FROM python:3.12-slim

WORKDIR /app

# 1) Gather your args up front
ARG CHROME_VERSION=114.0.5735.198-1

# 2) Add Google’s signing key & repo
RUN set -eux; \
    apt-get update && apt-get install -y --no-install-recommends \
      wget gnupg ca-certificates; \
    wget -q -O - https://dl.google.com/linux/linux_signing_key.pub \
      | apt-key add -; \
    echo "deb [arch=amd64] http://dl.google.com/linux/chrome/deb/ stable main" \
      > /etc/apt/sources.list.d/google-chrome.list

# 3) Install *that* exact build of chrome
RUN apt-get update && apt-get install -y --no-install-recommends \
      google-chrome-stable=${CHROME_VERSION} \
    && rm -rf /var/lib/apt/lists/* \
    && rm /etc/apt/sources.list.d/google-chrome.list

# 4) Grab the matching chromedriver
ARG CHROMEDRIVER_VERSION=114.0.5735.198
RUN set -eux; \
    wget -q "https://chromedriver.storage.googleapis.com/${CHROMEDRIVER_VERSION}/chromedriver_linux64.zip" -O /tmp/chromedriver.zip; \
    unzip /tmp/chromedriver.zip -d /usr/local/bin; \
    chmod +x /usr/local/bin/chromedriver; \
    rm /tmp/chromedriver.zip

# 5) Python deps, copy, etc...
COPY server_app/requirements.txt ./server_app/
RUN pip install --no-cache-dir -r server_app/requirements.txt

COPY server_app ./server_app
COPY server_app/.env ./server_app/.env

WORKDIR /app/server_app
EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000", "--reload"]
