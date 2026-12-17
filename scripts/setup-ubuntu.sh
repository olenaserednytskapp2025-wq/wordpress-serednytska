#!/usr/bin/env bash
# Full setup on Ubuntu: Docker + Compose, local domain, certificate, .env, start containers.
# Usage: cd ~/wordpress-serednytska && sudo bash scripts/setup-ubuntu.sh
set -euo pipefail

DOMAIN="olena-serednytska.local"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

echo "== 1. Docker and Docker Compose"
if ! command -v docker >/dev/null 2>&1 || ! docker compose version >/dev/null 2>&1; then
  apt-get update
  apt-get install -y docker.io docker-compose-v2 openssl git
fi
systemctl enable --now docker
docker --version
docker compose version

echo "== 2. Local domain in /etc/hosts"
grep -q " $DOMAIN" /etc/hosts || echo "127.0.0.1 $DOMAIN www.$DOMAIN" >> /etc/hosts
grep "$DOMAIN" /etc/hosts

echo "== 3. SSL certificate"
[ -f nginx-conf/olena-serednytska.crt ] || bash scripts/gen-cert.sh

echo "== 4. .env with random passwords"
if [ ! -f .env ]; then
  cp .env.example .env
  sed -i "s/CHANGE_ROOT_PASSWORD/$(openssl rand -hex 12)/; s/CHANGE_USER_PASSWORD/$(openssl rand -hex 12)/" .env
  chmod 600 .env
fi
# files created under sudo must belong to the user, otherwise `docker compose` without sudo cannot read .env
[ -n "${SUDO_USER:-}" ] && chown -R "$SUDO_USER:" "$ROOT"
[ -n "${SUDO_USER:-}" ] && usermod -aG docker "$SUDO_USER"

echo "== 5. Firewall (if ufw is active)"
if command -v ufw >/dev/null 2>&1 && ufw status | grep -q "Status: active"; then
  ufw allow 80/tcp
  ufw allow 443/tcp
fi

echo "== 6. Start containers"
docker compose up -d
docker compose ps

echo "== 7. Daily certificate renewal check (cron, 03:00)"
LINE="0 3 * * * $ROOT/scripts/renew-cert.sh >> /var/log/renew-cert.log 2>&1"
( crontab -l 2>/dev/null | grep -v renew-cert.sh || true; echo "$LINE" ) | crontab -
crontab -l

echo "Done. Open https://$DOMAIN"
