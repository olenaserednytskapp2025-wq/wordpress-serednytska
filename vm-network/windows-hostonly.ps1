# Windows 11 side of the VirtualBox Host-only network. Run as Administrator.
# Windows is the VirtualBox host here: its adapter "VirtualBox Host-Only Ethernet Adapter"
# already has 192.168.56.1/24, so only the name of the Ubuntu site and firewall rules are needed.
Get-NetIPAddress -AddressFamily IPv4 | Where-Object IPAddress -like '192.168.56.*' |
    Select-Object InterfaceAlias, IPAddress, PrefixLength

$hosts = "$env:SystemRoot\System32\drivers\etc\hosts"
if (-not (Select-String -Path $hosts -Pattern 'ubuntu.olena-serednytska.local' -Quiet)) {
    Add-Content -Path $hosts -Value "`r`n192.168.56.10 ubuntu.olena-serednytska.local" -Encoding ASCII
}
# Let the Ubuntu VM reach the Windows site and ping it
if (-not (Get-NetFirewallRule -DisplayName 'WordPress HTTP/HTTPS' -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -DisplayName 'WordPress HTTP/HTTPS' -Direction Inbound -Protocol TCP -LocalPort 80,443 -Action Allow | Out-Null
}
if (-not (Get-NetFirewallRule -DisplayName 'ICMPv4 Echo (ping)' -ErrorAction SilentlyContinue)) {
    New-NetFirewallRule -DisplayName 'ICMPv4 Echo (ping)' -Direction Inbound -Protocol ICMPv4 -IcmpType 8 -Action Allow | Out-Null
}
ping 192.168.56.10
