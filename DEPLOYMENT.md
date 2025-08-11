# Deployment Guide

This guide covers production-grade deployment of WordFury: environment configuration, process management, networking, security and maintenance.

## Overview
- Services:
  - Node.js (Express) API
  - Python Flask microservice (embeddings & doc QA)
  - MongoDB database
- External integrations (optional): Stripe, Apple Sign In, SendGrid, Baidu AIP

## Prerequisites
- Node.js >= 18
- Python >= 3.9
- MongoDB (managed or self-hosted)
- Public domain and TLS termination (recommended via Nginx/Caddy)
- Secrets provided through environment variables or a secret manager

## Environment Variables
- Copy `.env.example` to `.env.local` and fill in values
- Recommended: inject env via your platform’s secret manager (Docker/Kubernetes/Platform-as-a-Service)

Key variables:
- General: `SESSION_SECRET`, `PY_SERVER_SECRET`
- DB: `MONGODB_URL`
- OpenAI: `OPENAI_API_KEY`, `OPENAI_ORG_ID`
- Stripe/Apple/SendGrid: see `.env.example`

## Process Management
### PM2 (Node API)
```bash
pm2 start bin/www --name wordfury
pm2 save
pm2 startup
```

### Python Service (gevent/WSGI)
Run Flask app on port 9997 via `gevent` (see `main.py`). You can wrap it with a systemd unit or `supervisor`.

Example systemd service:
```
[Unit]
Description=WordFury Python Service
After=network.target

[Service]
WorkingDirectory=/opt/wordfury
Environment=PYTHONUNBUFFERED=1
ExecStart=/usr/bin/python3 main.py
Restart=always
User=www-data
Group=www-data

[Install]
WantedBy=multi-user.target
```

## Reverse Proxy (Nginx)
Terminate TLS at Nginx and proxy to Node and Python services.

Example Nginx config:
```
server {
  listen 80;
  server_name your-domain.com;
  return 301 https://$host$request_uri;
}

server {
  listen 443 ssl http2;
  server_name your-domain.com;

  ssl_certificate     /etc/letsencrypt/live/your-domain.com/fullchain.pem;
  ssl_certificate_key /etc/letsencrypt/live/your-domain.com/privkey.pem;

  # Node API
  location / {
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
    proxy_pass http://127.0.0.1:3000; # adjust to your Node port
  }

  # Python microservice
  location /py/ {
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
    rewrite ^/py/(.*)$ /$1 break;
    proxy_pass http://127.0.0.1:9997;
  }
}
```

## Webhooks & Callbacks
- Stripe: configure webhook endpoint to `https://your-domain.com/stripe/webhook`
- Apple Sign In: set redirect URL(s) to your public endpoints (see `routes/users.js`)
- Alipay: set return/notify URLs to your public endpoints

Ensure the raw body is available for Stripe signature verification (already prepared in app). Do NOT add body parsers that break raw body for the webhook route.

## Docker
Example Dockerfile for Node API:
```Dockerfile
FROM node:18-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production
COPY . .
EXPOSE 3000
CMD ["node", "bin/www"]
```

Python service in Docker (basic):
```Dockerfile
FROM python:3.11-slim
WORKDIR /app
COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt
COPY . .
EXPOSE 9997
CMD ["python", "main.py"]
```

Compose example:
```yaml
version: "3.9"
services:
  api:
    build: .
    env_file: .env.local
    ports: ["3000:3000"]
    depends_on: [mongo]
  py:
    build:
      context: .
      dockerfile: Dockerfile.py
    env_file: .env.local
    ports: ["9997:9997"]
    depends_on: [mongo]
  mongo:
    image: mongo:6
    restart: always
    volumes:
      - mongo_data:/data/db
volumes:
  mongo_data: {}
```

## Observability & Maintenance
- Logging: capture stdout/stderr via your process manager or platform
- Metrics: add your platform’s APM/metrics solution
- Backups: snapshot MongoDB regularly; test restores
- Health checks: configure liveness/readiness endpoints (e.g., `/users/abc`) in your orchestrator
- Rolling updates: use blue/green or rolling deployment strategies

## Security Hardening
- Enforce HTTPS and strict CORS policy
- Use strong random secrets for `SESSION_SECRET` and `PY_SERVER_SECRET`
- Rotate keys regularly and scope API keys to minimum required permissions
- Restrict outbound network access if possible
- Ensure only necessary ports are exposed

## Scaling
- Horizontal scale Node and Python services behind a load balancer
- Use a managed MongoDB cluster for redundancy
- Add caching layers if needed (e.g., Redis) for hot data

## Troubleshooting
- 4xx errors: check auth headers, env configuration
- 5xx errors: check service logs, upstream timeouts, and resource limits
- Stripe signature failures: confirm webhook secret and raw body handling
- DB connectivity: verify `MONGODB_URL`, network/firewall, authentication

## Checklist for Production Readiness
- [ ] Secrets loaded from env/secret manager (no secrets in repo)
- [ ] HTTPS enabled with valid certificates
- [ ] Webhooks configured and reachable
- [ ] Backups configured and tested
- [ ] Monitoring, logging, and alerting in place
- [ ] Strong `SESSION_SECRET`/`PY_SERVER_SECRET`
- [ ] Adequate resource limits and autoscaling policies
