# # Use an official Python runtime as a parent image
# FROM python:3.10-slim

# # Set working directory
# WORKDIR /app

# # Install system dependencies for building PyAudio
# RUN apt-get update && apt-get install -y \
#     gcc \
#     portaudio19-dev \
#     libffi-dev \
#     python3-dev \
#     build-essential \
#     && apt-get clean \
#     && rm -rf /var/lib/apt/lists/*

# # Copy the current directory contents into the container at /app
# COPY . .

# # Install Python dependencies
# RUN pip install --no-cache-dir -r requirements.txt

# # Expose port for Gradio or any other app
# EXPOSE 7860

# # Command to run your application
# CMD ["python", "gradio_app.py"]


# Use an official Python runtime as a parent image
FROM python:3.10-slim

# Set working directory
WORKDIR /app

# Set environment variable to indicate Docker environment
ENV DOCKER_ENV=true

# Install system dependencies for building PyAudio and other requirements
RUN apt-get update && apt-get install -y \
    gcc \
    portaudio19-dev \
    libffi-dev \
    python3-dev \
    build-essential \
    curl \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements first for better caching
COPY requirements.txt .

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Copy the current directory contents into the container at /app
COPY . .

# Create a directory for temporary audio files
RUN mkdir -p /tmp/audio_files

# Expose port for Gradio
EXPOSE 7860

# Add healthcheck
HEALTHCHECK --interval=30s --timeout=30s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:7860/ || exit 1

# Command to run your application
CMD ["python", "gradio_app.py"]