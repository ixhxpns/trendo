# Dockerfile

FROM python:3.10-slim

WORKDIR /app

# Copy requirements
COPY server_app/requirements.txt ./server_app/
COPY streamlit/requirements.txt ./streamlit/

# Install dependencies
RUN pip install --no-cache-dir -r server_app/requirements.txt
RUN pip install --no-cache-dir -r streamlit/requirements.txt

# Copy source code
COPY server_app ./server_app
COPY streamlit ./streamlit

# Expose ports (FastAPI + Streamlit)
EXPOSE 8000 8501

# Start both services (FastAPI & Streamlit)
CMD ["sh", "-c", \
  "cd server_app && uvicorn main:app --host 0.0.0.0 --port 8000 & \
   cd ../streamlit && streamlit run main.py --server.port 8501 --server.address 0.0.0.0"
]
