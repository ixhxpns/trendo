FROM python:3.12-slim

WORKDIR /app

# 1) Add Google’s signing key & repo
RUN set -eux; \
    apt-get update && \
    apt-get install -y --no-install-recommends \
      wget curl gnupg ca-certificates unzip; \
    wget -q -O - https://dl.google.com/linux/linux_signing_key.pub \
      | apt-key add -; \
    echo "deb [arch=amd64] http://dl.google.com/linux/chrome/deb/ stable main" \
      > /etc/apt/sources.list.d/google-chrome.list

# 2) Install the latest stable Chrome
# RUN apt-get update && \
#     apt-get install -y --no-install-recommends google-chrome-stable && \
#     rm -rf /var/lib/apt/lists/*
ENV CHROME_VERSION=114.0.5735.198-1
RUN wget -q https://dl.google.com/linux/chrome/deb/pool/main/g/google-chrome-stable/google-chrome-stable_${CHROME_VERSION}_amd64.deb
RUN apt-get -y update
RUN apt-get install -y ./google-chrome-stable_${CHROME_VERSION}_amd64.deb

# 3) Download the matching Chromedriver (with fallback)
RUN set -eux; \
    CHROME_MAJOR=$(google-chrome --version | grep -oP '\d+' | head -1); \
    # спочатку пробуємо конкретний мажорний реліз, і якщо не знайшли — беремо останній
    if curl --fail --silent https://chromedriver.storage.googleapis.com/LATEST_RELEASE_${CHROME_MAJOR} \
        >/dev/null; then \
      CHROMEDRIVER_VERSION=$(curl -sS https://chromedriver.storage.googleapis.com/LATEST_RELEASE_${CHROME_MAJOR}); \
    else \
      CHROMEDRIVER_VERSION=$(curl -sS https://chromedriver.storage.googleapis.com/LATEST_RELEASE); \
    fi; \
    wget -q \
      "https://chromedriver.storage.googleapis.com/${CHROMEDRIVER_VERSION}/chromedriver_linux64.zip" \
      -O /tmp/chromedriver.zip; \
    unzip /tmp/chromedriver.zip -d /usr/local/bin; \
    chmod +x /usr/local/bin/chromedriver; \
    rm /tmp/chromedriver.zip

# 4) Install Python deps
COPY server_app/requirements.txt ./server_app/
RUN pip install --no-cache-dir -r server_app/requirements.txt

# 5) Copy your app & runtime files
COPY server_app ./server_app
COPY server_app/.env ./server_app/.env

WORKDIR /app/server_app

EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000", "--reload"]
