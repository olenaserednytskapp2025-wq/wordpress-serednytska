# Full setup on Windows (Docker Desktop must be running). Step 2 edits hosts and needs
# Administrator rights only when the domain is not in hosts yet.
#   Set-ExecutionPolicy -Scope Process Bypass
#   cd $HOME\wordpress-serednytska
#   .\scripts\setup-windows.ps1
$ErrorActionPreference = 'Stop'

$Domain = 'olena-serednytska.local'
$Root   = Split-Path -Parent $PSScriptRoot
Set-Location $Root

Write-Host '== 1. Docker Desktop and Docker Compose'
docker --version
docker compose version

Write-Host '== 2. Local domain in hosts'
$hosts = "$env:SystemRoot\System32\drivers\etc\hosts"
if (-not (Select-String -Path $hosts -Pattern " $Domain" -Quiet)) {
    Add-Content -Path $hosts -Value "`r`n127.0.0.1 $Domain www.$Domain" -Encoding ASCII
}
Select-String -Path $hosts -Pattern $Domain

Write-Host '== 3. SSL certificate'
if (-not (Test-Path "$Root\nginx-conf\olena-serednytska.crt")) {
    & "$PSScriptRoot\gen-cert.ps1"
}

Write-Host '== 4. .env with random passwords'
if (-not (Test-Path "$Root\.env")) {
    $rootPwd = [guid]::NewGuid().ToString('N').Substring(0, 24)
    $userPwd = [guid]::NewGuid().ToString('N').Substring(0, 24)
    $text = (Get-Content "$Root\.env.example" -Raw).Replace('CHANGE_ROOT_PASSWORD', $rootPwd).Replace('CHANGE_USER_PASSWORD', $userPwd)
    # Port 80 is often taken on Windows (IIS, http.sys); publish plain HTTP on the first free port then
    $used = (Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue).LocalPort
    $port = 80, 8080, 8081, 8088 | Where-Object { $_ -notin $used } | Select-Object -First 1
    $text = $text.Replace('HTTP_PORT=80', "HTTP_PORT=$port")
    [IO.File]::WriteAllText("$Root\.env", $text)   # UTF-8 without BOM, exact name ".env"
}
Select-String -Path "$Root\.env" -Pattern 'HTTP_PORT'

Write-Host '== 5. Windows Firewall: HTTP/HTTPS and ping from the other VM'
if (-not (Get-NetFirewallRule -DisplayName 'WordPress HTTP/HTTPS' -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -DisplayName 'WordPress HTTP/HTTPS' -Direction Inbound -Protocol TCP -LocalPort 80,443 -Action Allow | Out-Null
}
if (-not (Get-NetFirewallRule -DisplayName 'ICMPv4 Echo (ping)' -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -DisplayName 'ICMPv4 Echo (ping)' -Direction Inbound -Protocol ICMPv4 -IcmpType 8 -Action Allow | Out-Null
}

Write-Host '== 6. Start containers'
docker compose up -d
docker compose ps

Write-Host '== 7. Daily certificate renewal check (Task Scheduler, 03:00)'
$action  = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$PSScriptRoot\renew-cert.ps1`""
$trigger = New-ScheduledTaskTrigger -Daily -At 3am
Register-ScheduledTask -TaskName 'WordPress-RenewCert' -Action $action -Trigger $trigger -Force | Out-Null   # runs as the current user
Get-ScheduledTask -TaskName 'WordPress-RenewCert'

Write-Host "Done. Open https://$Domain"
