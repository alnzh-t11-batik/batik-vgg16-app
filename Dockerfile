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

# Langkah 1: Buat folder model secara eksplisit
RUN mkdir -p model

# Langkah 2: Unduh file model asli 184 MB langsung dari server media GitHub
# Kita letakkan perintah ini DI ATAS perintah COPY agar Docker wajib mengunduhnya secara mandiri
RUN curl -L -o model/batik_vgg16_model.h5 https://media.githubusercontent.com/media/alnzh-t11-batik/batik-vgg16-app/main/model/batik_vgg16_model.h5

# Langkah 3: Install library Python
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Langkah 4: Salin seluruh kode aplikasi 
COPY . .

# PENTING: Timpa kembali file pointer LFS bawaan Git dengan file asli yang sudah diunduh tadi
# Langkah ini memastikan file 3-baris pointer LFS yang terbawa dari COPY . . digantikan total oleh model asli
RUN curl -L -o model/batik_vgg16_model.h5 https://media.githubusercontent.com/media/alnzh-t11-batik/batik-vgg16-app/main/model/batik_vgg16_model.h5

EXPOSE 5000

# Jalankan gunicorn dengan port 8080 (sesuai port yang diminta oleh log master Gunicorn kamu di Railway)
CMD ["gunicorn", "--bind", "0.0.0.0:8080", "--workers", "2", "--timeout", "120", "app:app"]
