import datetime
import os

LOG_FILE = "/app/logs/worker.log"

os.makedirs(os.path.dirname(LOG_FILE), exist_ok=True)

with open(LOG_FILE, "a") as f:
    f.write(f"{datetime.datetime.now().isoformat()} worker ran\n")
