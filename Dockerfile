FROM python:3.12-slim

WORKDIR /app

# Copy requirements early for layer caching
COPY server_app/requirements.txt ./server_app/

# Specify the exact Chrome and ChromeDriver versions
# Note: CHROME_VERSION must include the trailing -1
ARG CHROME_VERSION=114.0.5735.198-1
# ChromeDriver versions omit the -1
ARG CHROMEDRIVER_VERSION=114.0.5735.198

# Install system dependencies, Chrome, and ChromeDriver
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       wget unzip curl ca-certificates fonts-liberation \
       libnss3 libxss1 libasound2 libatk-bridge2.0-0 \
       libgtk-3-0 libx11-xcb1 xdg-utils \
    && rm -rf /var/lib/apt/lists/* \
    \
    # Download & install specific Chrome .deb
    && wget -q https://dl.google.com/linux/chrome/deb/pool/main/g/google-chrome-stable/google-chrome-stable_${CHROME_VERSION}_amd64.deb \
    && apt-get update \
    && apt-get install -y ./google-chrome-stable_${CHROME_VERSION}_amd64.deb \
    && rm google-chrome-stable_${CHROME_VERSION}_amd64.deb \
    \
    # Download & install matching ChromeDriver
    && wget -q "https://chromedriver.storage.googleapis.com/${CHROMEDRIVER_VERSION}/chromedriver_linux64.zip" -O chromedriver.zip \
    && unzip chromedriver.zip -d /usr/local/bin \
    && chmod +x /usr/local/bin/chromedriver \
    && rm chromedriver.zip

# Install Python dependencies
RUN pip install --no-cache-dir -r server_app/requirements.txt

# Copy the rest of the application
COPY server_app ./server_app
COPY server_app/.env server_app/.env

WORKDIR /app/server_app

EXPOSE 8000

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000", "--reload"]
