#!/usr/bin/env bash
# Renews the certificate if it expires within 30 days and reloads nginx.
# Run daily from cron, e.g.:
#   0 3 * * * /home/olena/wordpress-serednytska/scripts/renew-cert.sh >> /var/log/renew-cert.log 2>&1
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CRT="$ROOT/nginx-conf/olena-serednytska.crt"

if [ -f "$CRT" ] && openssl x509 -checkend $((30*24*3600)) -noout -in "$CRT"; then
  echo "$(date '+%F %T') certificate is valid for more than 30 days, nothing to do"
  exit 0
fi

echo "$(date '+%F %T') renewing certificate"
"$ROOT/scripts/gen-cert.sh"
cd "$ROOT"
docker compose exec -T webserver-serednytska nginx -s reload
echo "$(date '+%F %T') nginx reloaded"
