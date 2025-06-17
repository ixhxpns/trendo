FROM selenium/standalone-chromium:137.0-chromedriver-137.0

# Переключаємося на рут (тут вже є Chrome і chromedriver)
USER root

# Встановлюємо Python та pip
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
      python3 python3-pip python3-venv && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Копіюємо залежності
COPY server_app/requirements.txt ./server_app/
RUN pip3 install --no-cache-dir -r server_app/requirements.txt

# Копіюємо код
COPY server_app ./server_app
COPY server_app/.env ./server_app/.env

WORKDIR /app/server_app

# Перезаписуємо ENTRYPOINT/ CMD, щоб запускати UVicorn
ENTRYPOINT ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000", "--reload"]
