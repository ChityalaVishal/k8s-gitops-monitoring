FROM python:3.12-slim
LABEL org.opencontainers.image.source="https://github.com/ChityalaVishal/k8s-gitops-monitoring"
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py .
RUN useradd --uid 10001 --no-create-home appuser
USER 10001
EXPOSE 5000
CMD ["gunicorn", "--worker-class", "gthread", "--threads", "4", "--bind", "0.0.0.0:5000", "app:app"]
