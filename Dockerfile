FROM python:3.12-slim AS builder

# Configuraciones de entorno
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /src

# Instalando herramientas útiles como curl y ping
RUN apt update && apt-get -y install \
    curl \
    rustc \ 
    cargo \
    iputils-ping \
    libpq-dev \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Copiar solo requirements.txt para aprovechar la caché de Docker si no cambian las dependencias
COPY requirements/dev.txt requirements.txt

# Instalando dependencias antes de copiar el código para mejorar la caché
RUN pip install --user -r requirements.txt

FROM python:3.12-slim

WORKDIR /src

# Copiar el resto del código fuente
COPY src/ ./src/
COPY seed.py ./seed.py
# COPY freemail.txt ./freemail.txt
COPY migrations/ ./migrations/
COPY alembic.ini .
COPY requirements/ ./requirements/

RUN useradd -ms /bin/bash apiuser

# Cambiar al usuario no privilegiado
USER apiuser

COPY --from=builder /root/.local /home/apiuser/.local
ENV PATH=/home/apiuser/.local/bin:$PATH

EXPOSE 5005

# Ejecutar FastAPI
CMD ["uvicorn", "src.main:app", "--port", "5005", "--host", "0.0.0.0", "--forwarded-allow-ips", "*", "--log-level", "debug"]
