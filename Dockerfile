FROM python:3.11-slim-trixie

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1 \
    PET_DDL_PATH=/var/lib/pet/catalog/ddl.sql

WORKDIR /app

RUN apt-get update \
    && apt-get install -y --no-install-recommends postgresql-client-17 \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --gid 10001 pet \
    && useradd --uid 10001 --gid pet --create-home --no-log-init pet \
    && install -d -o pet -g pet /var/lib/pet/catalog

COPY requirements.txt .
RUN python -m pip install -r requirements.txt

COPY *.py litellm.yaml ./
COPY api/ ./api/
COPY agents/ ./agents/
COPY storage/ ./storage/
COPY schema_refresh/ ./schema_refresh/
COPY --chown=pet:pet ddl.sql /var/lib/pet/catalog/ddl.sql

USER pet
EXPOSE 8000

CMD ["python", "-m", "uvicorn", "main:create_app", "--factory", "--host", "0.0.0.0", "--port", "8000"]
