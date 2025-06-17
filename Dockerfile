FROM python:3.12-slim

WORKDIR /app

# Copy requirements early for caching
COPY server_app/requirements.txt ./server_app/

ARG CHROME_VERSION=114.0.5735.90
ARG CHROMEDRIVER_VERSION=114.0.5735.90

# Install system dependencies, Chrome 114 via .deb, and matching ChromeDriver
RUN apt-get update && apt-get install -y --no-install-recommends \
    wget \
    unzip \
    curl \
    gnupg \
    ca-certificates \
    fonts-liberation \
    libnss3 \
    libxss1 \
    libasound2 \
    libatk-bridge2.0-0 \
    libgtk-3-0 \
    libx11-xcb1 \
    xdg-utils \
    && rm -rf /var/lib/apt/lists/* \
\
    # Download and install Chrome 114 .deb
    && wget https://dl.google.com/linux/chrome/deb/pool/main/g/google-chrome-stable/google-chrome-stable_${CHROME_VERSION}-1_amd64.deb -O /tmp/chrome.deb \
    && apt-get update && apt-get install -y ./tmp/chrome.deb \
    && rm /tmp/chrome.deb \
\
    # Install matching ChromeDriver
    && wget -O /tmp/chromedriver.zip "https://dl.google.com/linux/chrome/deb/pool/main/g/google-chrome-stable/google-chrome-stable_${CHROME_VERSION}-1_amd64.deb" \
    && unzip /tmp/chromedriver.zip -d /usr/local/bin \
    && rm /tmp/chromedriver.zip \
    && chmod +x /usr/local/bin/chromedriver

# Install Python dependencies
RUN pip install --no-cache-dir -r server_app/requirements.txt

# Copy the rest of the application
COPY server_app ./server_app
COPY server_app/.env server_app/.env

WORKDIR /app/server_app

EXPOSE 8000

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000", "--reload"]
