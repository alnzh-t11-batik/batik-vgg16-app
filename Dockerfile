FROM python:3.11-slim

# Supaya log Python langsung tampil di terminal, tidak ditahan oleh buffer
ENV PYTHONUNBUFFERED=1

WORKDIR /app

# Install dependensi sistem dan curl (git & git-lfs dihapus karena sudah tidak diperlukan)
RUN apt-get update && apt-get install -y --no-install-recommends \
    libglib2.0-0 \
    libgl1 \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements dulu agar layer cache Docker lebih optimal
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy seluruh source code aplikasi (termasuk file pointer LFS)
COPY . .

# PENTING: Unduh file model 186 MB asli langsung dari server media GitHub dan timpa file pointernya
RUN curl -L -o model/batik_vgg16_model.h5 https://media.githubusercontent.com/media/alnzh-t11-batik/batik-vgg16-app/main/model/batik_vgg16_model.h5

# Port yang dipakai gunicorn saat container berjalan
EXPOSE 5000

# Jalankan aplikasi dengan gunicorn (production WSGI server)
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "2", "--timeout", "120", "app:app"]
