#!/usr/bin/env bash
# Generates the private key and a self-signed certificate (365 days)
# into nginx-conf/, which is mounted into the nginx container as /etc/nginx/conf.d
set -euo pipefail

DOMAIN="olena-serednytska.local"
NAME="olena-serednytska"
DIR="$(cd "$(dirname "$0")/.." && pwd)/nginx-conf"

openssl genrsa -out "$DIR/$NAME.key" 2048
openssl req -new -x509 -key "$DIR/$NAME.key" -out "$DIR/$NAME.crt" -days 365 \
  -subj "/C=UA/ST=Lviv/L=Lviv/O=LPNU/OU=CAD/CN=$DOMAIN" \
  -addext "subjectAltName=DNS:$DOMAIN,DNS:www.$DOMAIN,DNS:*.$DOMAIN"

openssl x509 -in "$DIR/$NAME.crt" -noout -subject -enddate
