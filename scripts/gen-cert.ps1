# Generates the private key and a self-signed certificate (365 days) into nginx-conf\
# Uses openssl from PATH, from Git for Windows or from Win64 OpenSSL.
$ErrorActionPreference = 'Stop'

$Domain = 'olena-serednytska.local'
$Name   = 'olena-serednytska'
$Dir    = Join-Path (Split-Path -Parent $PSScriptRoot) 'nginx-conf'

$openssl = (Get-Command openssl -ErrorAction SilentlyContinue).Source
foreach ($p in 'C:\Program Files\Git\usr\bin\openssl.exe', 'C:\Program Files\OpenSSL-Win64\bin\openssl.exe') {
    if (-not $openssl -and (Test-Path $p)) { $openssl = $p }
}
if (-not $openssl) { throw 'OpenSSL not found. Install Git for Windows or Win64 OpenSSL first.' }
$env:MSYS_NO_PATHCONV = '1'   # Git's openssl must not turn "/C=UA/..." into a Windows path

& $openssl genrsa -out "$Dir\$Name.key" 2048
& $openssl req -new -x509 -key "$Dir\$Name.key" -out "$Dir\$Name.crt" -days 365 `
    -subj "/C=UA/ST=Lviv/L=Lviv/O=LPNU/OU=CAD/CN=$Domain" `
    -addext "subjectAltName=DNS:$Domain,DNS:www.$Domain,DNS:*.$Domain"

& $openssl x509 -in "$Dir\$Name.crt" -noout -subject -enddate
