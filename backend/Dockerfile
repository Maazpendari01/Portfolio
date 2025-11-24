# Use Python 3.13 slim image (latest 2025 recommendation)
FROM python:3.13-slim

# Set working directory
WORKDIR /code

# Copy requirements first (for Docker layer caching optimization)
COPY ./requirements.txt /code/requirements.txt

# Install dependencies without cache
RUN pip install --no-cache-dir --upgrade -r /code/requirements.txt

# Copy application code
COPY ./app /code/app

# Expose port
EXPOSE 8000

# Health check (2025 best practice)
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD python -c "import requests; requests.get('http://localhost:8000/health')" || exit 1

# Use FastAPI CLI with uvicorn (official 2025 recommendation)
CMD ["fastapi", "run", "app/main.py", "--host", "0.0.0.0", "--port", "8000"]

# For production with workers (uncomment if needed)
# CMD ["fastapi", "run", "app/main.py", "--host", "0.0.0.0", "--port", "8000", "--workers", "4"]
