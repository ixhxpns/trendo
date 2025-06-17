FROM python:3.12-slim

WORKDIR /app

# Copy requirements first to leverage Docker cache
COPY server_app/requirements.txt ./server_app/

# Install dependencies and Chrome 114
ARG CHROME_VERSION=114.0.5735.90-1
ARG CHROMEDRIVER_VERSION=114.0.5735.90

RUN apt-get update && apt-get install -y --no-install-recommends \
    wget \
    gnupg \
    ca-certificates \
    apt-transport-https \
    unzip \
    curl \
    fonts-liberation \
    && rm -rf /var/lib/apt/lists/* \
 \
    # Add Google's signing key and Chrome repo
    && wget -qO - https://dl.google.com/linux/linux_signing_key.pub | apt-key add - \
    && echo "deb [arch=amd64] http://dl.google.com/linux/chrome/deb/ stable main" > /etc/apt/sources.list.d/google-chrome.list \
 \
    # Install pinned Chrome version
    && apt-get update \
    && apt-get install -y --no-install-recommends google-chrome-stable=${CHROME_VERSION} \
    && rm -rf /var/lib/apt/lists/* \
 \
    # Download and install matching ChromeDriver version
    && wget -O /tmp/chromedriver.zip "https://chromedriver.storage.googleapis.com/${CHROMEDRIVER_VERSION}/chromedriver_linux64.zip" \
    && unzip /tmp/chromedriver.zip -d /usr/local/bin \
    && rm /tmp/chromedriver.zip \
    && chmod +x /usr/local/bin/chromedriver

# Install Python dependencies
RUN pip install --no-cache-dir -r server_app/requirements.txt

# Copy the rest of your app
COPY server_app ./server_app
COPY server_app/.env server_app/.env

WORKDIR /app/server_app

EXPOSE 8000

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000", "--reload"]
