#!/usr/bin/env bash
# Static address 192.168.56.10 for the second (Host-only) adapter of the Ubuntu VM (NetworkManager).
# Run: sudo bash vm-network/ubuntu-hostonly.sh
set -euo pipefail
IFACE=${1:-enp0s8}

nmcli connection delete hostonly 2>/dev/null || true
nmcli connection add type ethernet ifname "$IFACE" con-name hostonly \
    ipv4.method manual ipv4.addresses 192.168.56.10/24 ipv6.method disabled
nmcli connection up hostonly
ip -4 addr show "$IFACE"

# Name of the Windows site, so it can be opened from Ubuntu
grep -q 'win.olena-serednytska.local' /etc/hosts || \
    echo '192.168.56.1 win.olena-serednytska.local' >> /etc/hosts
ping -c 3 192.168.56.1
