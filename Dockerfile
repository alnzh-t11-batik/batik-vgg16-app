FROM python:3.11-slim

# Supaya log Python langsung tampil di terminal, tidak ditahan oleh buffer
ENV PYTHONUNBUFFERED=1

WORKDIR /app

# Install dependensi sistem, GIT, dan GIT-LFS
RUN apt-get update && apt-get install -y --no-install-recommends \
    libglib2.0-0 \
    libgl1 \
    git \
    git-lfs \
    && git lfs install \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements dulu agar layer cache Docker lebih optimal
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy seluruh source code aplikasi (termasuk pointer LFS)
COPY . .

# PENTING: Paksa git-lfs untuk mengunduh file asli 186 MB dari GitHub
# Perintah ini akan menimpa file pointer dengan file batik_vgg16_model.h5 yang asli
RUN git lfs pull

# Port yang dipakai gunicorn saat container berjalan
EXPOSE 5000

# Jalankan aplikasi dengan gunicorn (production WSGI server)
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "2", "--timeout", "120", "app:app"]
