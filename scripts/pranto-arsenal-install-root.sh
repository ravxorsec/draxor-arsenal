#!/usr/bin/env bash
# PRANTO://SEC — arsenal bootstrap (root side).
# Installs the official Arch repository half of the toolkit. Everything here is
# dual-use, professionally maintained software for testing systems the operator
# owns or is explicitly authorised to assess.
set -euo pipefail

packages=(
  # Recon / enumeration
  masscan gobuster bind net-snmp whois
  # Web / exploitation
  sqlmap nikto metasploit exploitdb
  # Credentials / cracking
  hydra medusa john hashcat
  # Wireless
  aircrack-ng
  # Network analysis / pivoting
  tcpdump wireshark-cli bettercap proxychains-ng tor openbsd-netcat socat
  # Reverse engineering / firmware / forensics
  radare2 binwalk python-pwntools sleuthkit gdb
)

echo "==> PRANTO://SEC arsenal: installing ${#packages[@]} packages"
pacman -S --needed --noconfirm --color auto "${packages[@]}"

echo "==> Refreshing exploitdb searchsploit database"
if command -v searchsploit >/dev/null 2>&1; then
  searchsploit -u >/dev/null 2>&1 || true
fi

echo "==> Done."
