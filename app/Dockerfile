FROM python:3.12-slim

WORKDIR /app

RUN useradd --create-home appuser && \
    mkdir -p /out && \
    chown appuser:appuser /out

COPY --chown=appuser:appuser logsum.py .

USER appuser

ENTRYPOINT ["python", "logsum.py"]
