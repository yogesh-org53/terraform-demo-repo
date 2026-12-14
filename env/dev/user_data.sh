#!/bin/bash
set -euxo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get update -y && apt-get install -y nginx python3 python3-venv
useradd --system --create-home --shell /usr/sbin/nologin appuser || true
mkdir -p /opt/app
cd /opt/app
cat > /opt/app/app.py <<'EOF'
from flask import Flask
import socket

app = Flask(__name__)

@app.route("/")
def home():
    return f"<h1>Hello from {socket.gethostname()}</h1>"

@app.route("/health")
def health():
    return "ok", 200
EOF
python3 -m venv /opt/app/venv
/opt/app/venv/bin/pip install flask gunicorn
chown -R appuser:appuser /opt/app
cat > /etc/systemd/system/app.service <<'EOF'
[Unit]
Description=Python Flask App
After=network.target
[Service]
User=appuser
WorkingDirectory=/opt/app
ExecStart=/opt/app/venv/bin/gunicorn --workers 2 --bind 127.0.0.1:8000 app:app
Restart=always
RestartSec=5
[Install]
WantedBy=multi-user.target
EOF
cat > /etc/nginx/sites-available/app <<'EOF'
server {
    listen 80 default_server;
    server_name _;
    location / {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header HOST $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    
    }
}
EOF
ln -sf /etc/nginx/sites-available/app /etc/nginx/sites-enabled/app
rm -f /etc/nginx/sites-enabled/default
systemctl daemon-reload
systemctl enable --now app
nginx -t
systemctl enable nginx
systemctl restart nginx


