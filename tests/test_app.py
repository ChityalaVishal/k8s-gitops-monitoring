from app import app


def test_health():
    assert app.test_client().get("/health").get_json() == {"status": "ok"}


def test_metrics():
    assert app.test_client().get("/metrics").status_code == 200
