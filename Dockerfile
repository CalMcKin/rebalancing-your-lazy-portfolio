FROM python:3.12-slim

WORKDIR /app
COPY --chown=10001:10001 index.html styles.css app.js ./

USER 10001:10001
EXPOSE 8000

CMD ["python3", "-m", "http.server", "8000", "--bind", "0.0.0.0", "--directory", "/app"]
