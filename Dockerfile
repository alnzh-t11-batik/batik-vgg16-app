FROM python:3.11-slim

# Supaya log Python langsung tampil di terminal
ENV PYTHONUNBUFFERED=1

WORKDIR /app

# Install dependensi sistem dan curl
RUN apt-get update && apt-get install -y --no-install-recommends \
    libglib2.0-0 \
    libgl1 \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Copy dan install requirements terlebih dahulu
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy seluruh source code aplikasi
COPY . .

# PENTING: Unduh file model asli 184 MB menggunakan CDN JSDelivr (Sangat stabil untuk repo publik)
# Kita tambahkan parameter acak (?v=1) untuk memaksa Docker dan CDN mem-bypass cache lama
RUN mkdir -p model && \
    curl -L -o model/batik_vgg16_model.h5 "https://cdn.jsdelivr.net/gh/alnzh-t11-batik/batik-vgg16-app@main/model/batik_vgg16_model.h5?v=1"

EXPOSE 5000

# Jalankan aplikasi dengan port 8080 sesuai kebutuhan binding server Railway
CMD ["gunicorn", "--bind", "0.0.0.0:8080", "--workers", "2", "--timeout", "120", "app:app"]
