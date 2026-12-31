# Hardware plan — nothing to buy yet

## Phase 1: software lab (current)
- Windows laptop; browser webcam or uploaded tray photos
- OpenCV image comparison, local SQLite observations
- Synthetic tray IDs; **no real student IDs**
- No weight readings or sensor feeds: these are NOT currently implemented

## Later: prototype hardware
| Part | Purpose | Need now? |
| --- | --- | --- |
| Raspberry Pi 5 (4 GB) + power + storage | Edge processing | No |
| Pi camera / USB webcam | Tray-only pictures | No |
| ESP32 | Sensor bridge | No |
| Load cell + HX711 | Before/after weight | No |
| RC522 RFID + tagged dummy trays | Physical tray identifier | No |
| Enclosure and stand | Stable camera position | No |

**Purchase gate:** only order components after the model and sensor simulator have been validated on sample objects. Confirm interface voltage, load cell capacity and camera compatibility first.

## Data safety
Do not image faces or record audio. Use simulated records and dummy objects, then run a formal consent and privacy review before any real-world use. Observations are never definitive proof that a child ate food. An authorized teacher should assess any concern.
