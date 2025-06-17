FROM python:3.12-slim

WORKDIR /app

# Copy requirements first to leverage Docker cache
COPY server_app/requirements.txt ./server_app/

# Install dependencies, Chrome, and matching ChromeDriver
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
    # Add Google's signing key and repo
    && wget -qO - https://dl.google.com/linux/linux_signing_key.pub | apt-key add - \
    && echo "deb [arch=amd64] http://dl.google.com/linux/chrome/deb/ stable main" > /etc/apt/sources.list.d/google-chrome.list \
 \
    # Install Google Chrome
    && apt-get update && apt-get install -y --no-install-recommends google-chrome-stable \
    && rm -rf /var/lib/apt/lists/* \
 \
# Get matching ChromeDriver version
&& CHROME_VERSION=$(google-chrome --version | grep -oP '\d+\.\d+\.\d+\.\d+' | cut -d. -f1-3) \
&& CHROMEDRIVER_VERSION=$(curl -s "https://chromedriver.storage.googleapis.com/LATEST_RELEASE_$CHROME_VERSION") \
&& echo "Using ChromeDriver version $CHROMEDRIVER_VERSION for Chrome $CHROME_VERSION" \
 \
    # Download and install ChromeDriver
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
