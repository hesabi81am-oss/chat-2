FROM python:3.12.11-slim-bookworm AS builder

ENV PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_NO_CACHE_DIR=1

WORKDIR /build

COPY requirements.lock.txt ./

RUN python -m venv /opt/venv \
    && /opt/venv/bin/python -m pip install --upgrade pip \
    && /opt/venv/bin/pip install --require-hashes -r requirements.lock.txt


# Copy the small gosu binary from its maintained image.
# This avoids apt-get entirely during Railway builds.
FROM tianon/gosu:1.17 AS gosu


FROM python:3.12.11-slim-bookworm AS runtime

ENV PATH="/opt/venv/bin:$PATH" \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PORT=8080 \
    UPLOAD_DIR=/data/uploads \
    BACKUP_DIR=/data/backups

RUN groupadd --system --gid 10001 barsan \
    && useradd --system --uid 10001 --gid barsan --create-home barsan \
    && mkdir -p /app /data/uploads /data/backups

WORKDIR /app

COPY --from=builder /opt/venv /opt/venv
COPY --from=gosu /gosu /usr/local/bin/gosu

COPY app ./app
COPY migrations ./migrations
COPY alembic.ini ./
COPY scripts ./scripts
COPY scripts/entrypoint.sh /usr/local/bin/barsan-entrypoint

RUN chmod 0755 /usr/local/bin/gosu /usr/local/bin/barsan-entrypoint \
    && find scripts -type f -name "*.sh" -exec chmod 0755 {} \; \
    && chown -R barsan:barsan /app /data

EXPOSE 8080

ENTRYPOINT ["/usr/local/bin/barsan-entrypoint"]
CMD ["sh", "-c", "exec uvicorn app.main:app --host 0.0.0.0 --port ${PORT:-8080}"]
