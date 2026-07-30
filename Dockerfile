# 1. Base Image: Use a slim, official Python 3.11 runtime on Linux
FROM python:3.11-slim

# 2. Set environment variables to optimize Python performance inside Docker
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

# 3. Set the working directory inside the container
WORKDIR /app

# 4. Install system dependencies (needed for compiling C-extensions or math libraries)
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    curl \
    && rm -rf /var/lib/apt/lists/*

# 5. Copy requirements.txt FIRST to leverage Docker layer caching
COPY requirements.txt /app/

# 6. Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

# 7. Copy the rest of the project source code into the container
COPY . /app/

# 8. Expose port 8501 (the default port for Streamlit web apps)
EXPOSE 8501

# 9. Healthcheck to ensure the container is running and healthy
HEALTHCHECK CMD curl --fail http://localhost:8501/_stcore/health || exit 1

# 10. Command to launch the Streamlit dashboard when the container starts
CMD ["streamlit", "run", "app.py", "--server.port=8501", "--server.address=0.0.0.0"]