FROM python:3.11-slim-trixie

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /app

RUN apt-get update \
    && apt-get install -y --no-install-recommends postgresql-client-17 \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --gid 10001 pet \
    && useradd --uid 10001 --gid pet --create-home --no-log-init pet

COPY requirements.txt .
RUN python -m pip install -r requirements.txt

COPY *.py litellm.yaml ddl.sql ./
COPY api/ ./api/
COPY agents/ ./agents/
COPY storage/ ./storage/
COPY schema_refresh/ ./schema_refresh/

USER pet
EXPOSE 8000

CMD ["python", "-m", "uvicorn", "main:create_app", "--factory", "--host", "0.0.0.0"]
