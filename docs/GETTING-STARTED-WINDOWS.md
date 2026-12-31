# Windows quick start

1. Clone or download this repository.
2. Open its folder in File Explorer.
3. Double-click **START-NUTRIWATCH.cmd**.
4. If a compatible Python is absent, the launcher will offer to install Python 3.12 with winget. If installed, close the launcher and open it again.
5. The launcher creates `.venv`, installs libraries and opens http://127.0.0.1:8000.

The project needs internet for first-time Python/dependency installation. It does **not** upload webcam images to a cloud server. The browser sends selected tray-only sample images to the local server for in-memory comparison. Only numeric observations are persisted in SQLite.

Troubleshooting:
- Windows SmartScreen: inspect the plain-text `.cmd` and `.ps1` files yourself before running them.
- If installation fails: use Python 3.12 from https://www.python.org/downloads/windows/ and retry.
- If port 8000 is busy, stop the previous NutriWatch server window.
- Browser camera permission must be granted. Uploading photos works as an alternative.

**No Raspberry Pi, ESP32, RFID reader or weighing hardware required.**
