# NutriWatch AI — Software Lab

A local, **synthetic-data-only** proof of concept for checking visible changes between two images of a lunch tray and routing uncertain observations to a human reviewer.

## Current scope
- Local webcam capture or manual upload of two tray-only images.
- OpenCV pixel-difference heuristic (not trained food-recognition AI).
- Synthetic tray identifiers `DEMO-01`, `DEMO-02`, `DEMO-03`.
- SQLite observation log and manual review workflow.
- No images saved to the database. No facial recognition, student data, sensors, real notifications, or autonomous judgments of whether a child ate.

## Run (Windows / Python 3.11+)

```powershell
py -m venv .venv
.venv\Scripts\python.exe -m pip install -r requirements.txt
.venv\Scripts\python.exe -m uvicorn app:app --host 127.0.0.1 --port 8000
```

Open **http://127.0.0.1:8000** in a desktop browser. Capture or upload two photographs of a **sample lunch tray**, using fixed placement and lighting. Select a demo tray ID and compare. Review results in the dashboard.

## Important limits
Pixel difference is not a measurement of food consumption, lunch skipping, or nutrition. Camera motion, lighting, and rearranging food can change results. This is a local experiment only: **do not expose it to the internet or deploy it in a school**. Live operation with children would require parental consent, school authorization, strict access controls, privacy assessment and validated human-in-the-loop procedures.

## Hardware later
**No purchases needed now.** Use your laptop webcam; simulated tray IDs replace RFID and no weighing sensor is required. Candidate hardware for a future authorized prototype: Raspberry Pi, camera module, ESP32, HX711 + load cell and RFID reader. Integrate only after testing the software with sample objects.
