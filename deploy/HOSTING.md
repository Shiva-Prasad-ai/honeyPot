# HoneyTrack VPS / Cloud Hosting Guide

## 1. Provision an Isolated Linux VPS
Run HoneyTrack on a dedicated VPS/VM (never on your personal workstation).

## 2. Copy Code and `.env`
Copy your configured `.env` to the server (`.env` is gitignored) and update:
```ini
DASHBOARD_HOST=127.0.0.1
DASHBOARD_URL=https://honeytrack.example.com
ALLOWED_ORIGINS=https://honeytrack.example.com
TRUST_PROXY_HOPS=1
```

## 3. Configure Host Firewall (UFW example)
First move your real management SSH off port 22 if forwarding port 22 to the honeypot, then allow only decoy ports + HTTPS:
```bash
sudo ufw allow 22/tcp     # Or your management SSH port
sudo ufw allow 80/tcp     # Caddy/Nginx ACME & HTTPS redirect
sudo ufw allow 443/tcp    # HTTPS operator dashboard
sudo ufw allow 2222/tcp   # SSH honeypot
sudo ufw allow 8080/tcp   # HTTP honeypot
sudo ufw allow 2121/tcp   # FTP honeypot
sudo ufw enable
```
Do **not** open port `5000` (Dashboard) or `5432` (PostgreSQL) publicly.

## 4. Enable HTTPS Reverse Proxy
- **Caddy** (automatic Let's Encrypt TLS): copy `deploy/Caddyfile` to `/etc/caddy/Caddyfile`, replace `honeytrack.example.com`, and reload Caddy.
- **Nginx**: copy `deploy/nginx.conf` to `/etc/nginx/sites-available/honeytrack`, run `certbot --nginx -d honeytrack.example.com`, and reload Nginx.

## 5. Start in Production Mode
- **Docker + TimescaleDB (recommended for high volume)**:
  ```bash
  docker compose -f docker-compose.yml -f docker-compose.prod.yml --profile timescale up -d
  ```
- **Native Python (Waitress WSGI)**:
  ```bash
  python main.py --reset-live   # First run only if clearing local test events
  python main.py
  ```
