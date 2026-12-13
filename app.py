from flask import Flask, jsonify
from prometheus_flask_exporter import PrometheusMetrics

app = Flask(__name__)
PrometheusMetrics(app)  # exposes /metrics


@app.get("/")
def home():
    return jsonify(message="Hello from Kubernetes")


@app.get("/health")
def health():
    return jsonify(status="ok")
