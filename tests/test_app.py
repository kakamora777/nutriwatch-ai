import base64
import cv2
import numpy as np
from fastapi.testclient import TestClient
from app import app

client = TestClient(app)

def image(color):
    frame = np.full((120, 160, 3), color, dtype=np.uint8)
    ok, encoded = cv2.imencode(".jpg", frame)
    assert ok
    return "data:image/jpeg;base64," + base64.b64encode(encoded).decode("ascii")

def test_health():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json()["hardware"] is False

def test_scan_and_review():
    response = client.post("/scan", json={"tray":"DEMO-01","before":image(30),"after":image(220)})
    assert response.status_code == 200
    observation = response.json()
    assert observation["change"] >= 90
    assert client.post(f"/review/{observation['id']}", json={"outcome":"Checked"}).status_code == 200

def test_reject_non_demo_identifier():
    response = client.post("/scan", json={"tray":"STUDENT-001","before":image(0),"after":image(0)})
    assert response.status_code == 400

def test_reject_invalid_image():
    response = client.post("/scan", json={"tray":"DEMO-01","before":"not-image","after":"not-image"})
    assert response.status_code == 400
