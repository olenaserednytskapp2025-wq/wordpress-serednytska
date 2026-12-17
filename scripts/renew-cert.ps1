# Renews the certificate if it expires within 30 days and reloads nginx.
# Registered in Task Scheduler by setup-windows.ps1 (task "WordPress-RenewCert").
$ErrorActionPreference = 'Stop'

$Root = Split-Path -Parent $PSScriptRoot
$Crt  = "$Root\nginx-conf\olena-serednytska.crt"

if (Test-Path $Crt) {
    $cert = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2 $Crt
    if ($cert.NotAfter -gt (Get-Date).AddDays(30)) {
        Write-Host "$(Get-Date -Format s) certificate valid until $($cert.NotAfter), nothing to do"
        exit 0
    }
}

Write-Host "$(Get-Date -Format s) renewing certificate"
& "$PSScriptRoot\gen-cert.ps1"
Set-Location $Root
docker compose exec -T webserver-serednytska nginx -s reload
Write-Host "$(Get-Date -Format s) nginx reloaded"
