# docker-cron

Run a Python worker on a cron schedule inside a Docker container, with automatic startup on WSL boot via a systemd user service.

**Pattern:** cron runs inside the container as PID 1's child; output is forwarded to `/proc/1/fd/1` so `docker compose logs` works normally.

---

## Project structure

```
.
├── Dockerfile        # python:3.12-slim + cron
├── compose.yaml      # single worker service, restart: always
├── worker.cron       # crontab file installed inside the image
├── worker.py         # your Python script (replace with real logic)
├── requirements.txt  # Python dependencies
└── logs/             # mounted volume — worker.log written here
```

---

## Build & run manually

```bash
docker compose up --build -d
```

---

## Logs

Each cron execution appends a timestamped line to `./logs/worker.log` on the host:

```bash
tail -f logs/worker.log
```

The `logs/` directory is created automatically by Docker on first run.

---

## WSL autostart — setup

Run this **once** from the project directory to register a systemd user service that starts the container automatically when WSL boots:

```bash
mkdir -p ~/.config/systemd/user && cat > ~/.config/systemd/user/docker-cron.service << EOF
[Unit]
Description=docker-cron worker
Requires=docker.service
After=docker.service

[Service]
Type=simple
WorkingDirectory=/home/pet/_projects/docker-cron
ExecStart=docker compose up
ExecStop=docker compose down
Restart=on-failure

[Install]
WantedBy=default.target
EOF
systemctl --user daemon-reload && \
systemctl --user enable --now docker-cron && \
loginctl enable-linger "$USER"
```

### Verify

```bash
systemctl --user status docker-cron
tail -f logs/worker.log
```

---

## WSL autostart — remove

```bash
systemctl --user disable --now docker-cron && \
rm ~/.config/systemd/user/docker-cron.service && \
systemctl --user daemon-reload && \
loginctl disable-linger "$USER"
```