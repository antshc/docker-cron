FROM python:3.12-slim

RUN apt-get update && apt-get install -y cron && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY requirements.txt .
RUN pip install -r requirements.txt

COPY . .

COPY worker.cron /etc/cron.d/worker
RUN chmod 0644 /etc/cron.d/worker && crontab /etc/cron.d/worker

CMD ["cron", "-f"]
