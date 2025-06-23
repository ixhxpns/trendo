FROM python:3.12-slim

RUN apt-get update && apt-get install -y \
      wget \
      unzip \
      chromium \
      chromium-driver \
    \
    # Find where chromedriver actually landed, link it into /usr/local/bin
    && CHROMEDRIVER_PATH="$(which chromedriver)" \
    && ln -sf "${CHROMEDRIVER_PATH}" /usr/local/bin/chromedriver \
    && chmod +x /usr/local/bin/chromedriver \
    \
    # Clean up
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY server_app/requirements.txt ./server_app/

RUN pip install --no-cache-dir -r server_app/requirements.txt
COPY server_app ./server_app
COPY server_app/.env server_app/.env
WORKDIR /app/server_app
EXPOSE 8000
CMD ["sh", "-c", "uvicorn main:app --host 0.0.0.0 --port 8000 --reload"]