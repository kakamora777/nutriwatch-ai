from fastapi import FastAPI, HTTPException
from fastapi.responses import FileResponse
from pydantic import BaseModel
from pathlib import Path
import base64
import binascii
import sqlite3

import cv2
import numpy as np

ROOT = Path(__file__).resolve().parent
app = FastAPI(title="NutriWatch AI — Synthetic Lab")


def db():
    connection = sqlite3.connect(ROOT / "demo.db", timeout=10)
    connection.row_factory = sqlite3.Row
    connection.execute(
        """CREATE TABLE IF NOT EXISTS observations (
            id INTEGER PRIMARY KEY,
            tray TEXT NOT NULL,
            change REAL NOT NULL,
            status TEXT NOT NULL,
            review TEXT NOT NULL DEFAULT 'Pending',
            created TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
        )"""
    )
    return connection


class Scan(BaseModel):
    tray: str
    before: str
    after: str


class Review(BaseModel):
    outcome: str


@app.get("/")
def home():
    return FileResponse(ROOT / "index.html")


@app.get("/health")
def health():
    return {"ok": True, "mode": "local-synthetic-demo", "hardware": False}


def decode_image(value: str):
    try:
        encoded = value.split(",", 1)[-1]
        if len(encoded) > 7_000_000:
            raise ValueError("Image exceeds size limit")
        raw = base64.b64decode(encoded, validate=True)
        if len(raw) > 5_000_000:
            raise ValueError("Image exceeds size limit")
        img = cv2.imdecode(np.frombuffer(raw, np.uint8), cv2.IMREAD_COLOR)
        if img is None:
            raise ValueError("Image cannot be decoded")
        return cv2.resize(img, (320, 240))
    except (ValueError, binascii.Error, cv2.error):
        raise HTTPException(status_code=400, detail="Invalid or oversized image")


@app.post("/scan")
def scan(payload: Scan):
    if payload.tray not in {"DEMO-01", "DEMO-02", "DEMO-03"}:
        raise HTTPException(status_code=400, detail="Use a synthetic demo tray ID")
    before = decode_image(payload.before)
    after = decode_image(payload.after)
    diff = cv2.absdiff(
        cv2.GaussianBlur(before, (5, 5), 0),
        cv2.GaussianBlur(after, (5, 5), 0),
    )
    changed = round(float(np.mean(np.max(diff, axis=2) > 30) * 100), 1)
    status = (
        "Little visible change — manual check suggested"
        if changed < 8
        else "Visible change — meaning uncertain"
    )
    with db() as connection:
        row = connection.execute(
            "INSERT INTO observations(tray, change, status) VALUES (?, ?, ?)",
            (payload.tray, changed, status),
        )
        observation_id = row.lastrowid
    return {"id": observation_id, "change": changed, "status": status}


@app.get("/observations")
def observations():
    with db() as connection:
        return [
            dict(row)
            for row in connection.execute(
                "SELECT * FROM observations ORDER BY id DESC LIMIT 100"
            )
        ]


@app.post("/review/{observation_id}")
def review(observation_id: int, payload: Review):
    if payload.outcome not in {"Checked", "Setup issue", "Support requested"}:
        raise HTTPException(status_code=400, detail="Invalid review outcome")
    with db() as connection:
        updated = connection.execute(
            "UPDATE observations SET review = ? WHERE id = ?",
            (payload.outcome, observation_id),
        )
        if updated.rowcount == 0:
            raise HTTPException(status_code=404, detail="Observation not found")
    return {"ok": True}
