FROM python:3.10-slim

WORKDIR /app

# Copy requirements
COPY server_app/requirements.txt ./server_app/

# Install dependencies
RUN pip install --no-cache-dir -r server_app/requirements.txt

# Copy source code
COPY server_app ./server_app
COPY server_app/.env server_app/.env

WORKDIR /app/server_app

# Expose ports for FastAPI & Streamlit
EXPOSE 8000 8501

# Start service
CMD ["sh", "-c", "export $(cat server_app/.env | xargs) && uvicorn server_app.main:app --host 0.0.0.0 --port 8000 --reload"]
