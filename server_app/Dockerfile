FROM python:3.12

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
COPY requirements.txt .

RUN pip install --no-cache-dir -r requirements.txt

COPY . .

EXPOSE 8000

CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]