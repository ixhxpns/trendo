FROM python:3.12-slim

WORKDIR /app

RUN set -eux; \
    apt-get update && \
    apt-get install -y --no-install-recommends wget gnupg ca-certificates unzip curl && \
    wget -q -O - https://dl.google.com/linux/linux_signing_key.pub | apt-key add - && \
    echo "deb [arch=amd64] http://dl.google.com/linux/chrome/deb/ stable main" \
      > /etc/apt/sources.list.d/google-chrome.list && \
    apt-get update && \
    apt-get install -y --no-install-recommends google-chrome-stable && \
    echo ">>> Chrome: $(google-chrome --version)"

RUN set -eux; \
    CR_VER="137.0.7151.70"; \
    echo ">>> Downloading ChromeDriver $CR_VER"; \
    wget -q "https://storage.googleapis.com/chrome-for-testing-public/${CR_VER}/linux64/chromedriver-linux64.zip" \
      -O /tmp/chromedriver.zip; \
    unzip -j /tmp/chromedriver.zip "chromedriver-linux64/chromedriver" -d /usr/local/bin; \
    chmod +x /usr/local/bin/chromedriver; \
    rm /tmp/chromedriver.zip; \
    echo ">>> ChromeDriver: $(chromedriver --version)"

COPY server_app/requirements.txt ./server_app/
RUN pip install --no-cache-dir -r server_app/requirements.txt

COPY server_app ./server_app
COPY server_app/.env ./server_app/.env

WORKDIR /app/server_app
EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000", "--reload"]
