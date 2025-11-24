from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
import time
import psutil
from datetime import datetime

app = FastAPI(
    title="Portfolio Health API",
    description="Real-time health monitoring API for portfolio website",
    version="1.0.0"
)

# Enable CORS for frontend
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
async def root():
    """Root endpoint with API info"""
    return {
        "message": "Portfolio Health API",
        "version": "1.0.0",
        "endpoints": [
            "/health",
            "/metrics",
            "/status"
        ]
    }

@app.get("/health")
async def health_check():
    """
    Health check endpoint
    Returns API status and response time
    """
    start_time = time.time()

    return {
        "status": "healthy",
        "timestamp": datetime.now().isoformat(),
        "response_time": round((time.time() - start_time) * 1000, 2)
    }

@app.get("/metrics")
async def get_metrics():
    """
    System metrics endpoint
    Returns CPU, memory, and disk usage
    """
    cpu_percent = psutil.cpu_percent(interval=1)
    memory = psutil.virtual_memory()
    disk = psutil.disk_usage('/')

    return {
        "timestamp": datetime.now().isoformat(),
        "cpu": {
            "usage_percent": cpu_percent,
            "cores": psutil.cpu_count()
        },
        "memory": {
            "total_gb": round(memory.total / (1024**3), 2),
            "used_gb": round(memory.used / (1024**3), 2),
            "percent": memory.percent
        },
        "disk": {
            "total_gb": round(disk.total / (1024**3), 2),
            "used_gb": round(disk.used / (1024**3), 2),
            "percent": disk.percent
        }
    }

@app.get("/status")
async def get_status():
    """
    Detailed status endpoint
    Returns comprehensive API health information
    """
    uptime = time.time()

    return {
        "status": "online",
        "timestamp": datetime.now().isoformat(),
        "uptime_seconds": round(uptime, 2),
        "api_version": "1.0.0"
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
