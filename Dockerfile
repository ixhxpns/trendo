FROM python:3.12-slim

WORKDIR /app

COPY server_app/requirements.txt ./server_app/

RUN wget -qO - https://dl.google.com/linux/linux_signing_key.pub \
      | apt-key add - \
 && echo "deb [arch=amd64] http://dl.google.com/linux/chrome/deb/ stable main" \
      > /etc/apt/sources.list.d/google-chrome.list \
 && apt-get update \
 && apt-get install -y --no-install-recommends google-chrome-stable \
 && rm -rf /var/lib/apt/lists/*
# 3. Install matching ChromeDriver
#    Pin version to whatever Chrome you just installed (e.g. 114)
ARG CHROMEDRIVER_VERSION=114.0.5735.90
RUN wget -O /tmp/chromedriver.zip \
      https://chromedriver.storage.googleapis.com/${CHROMEDRIVER_VERSION}/chromedriver_linux64.zip \
 && unzip /tmp/chromedriver.zip -d /usr/local/bin \
 && rm /tmp/chromedriver.zip \
 && chmod +x /usr/local/bin/chromedriver

RUN pip install --no-cache-dir -r server_app/requirements.txt

COPY server_app ./server_app
COPY server_app/.env server_app/.env

WORKDIR /app/server_app

EXPOSE 8000

CMD ["sh", "-c", "uvicorn main:app --host 0.0.0.0 --port 8000 --reload"]
