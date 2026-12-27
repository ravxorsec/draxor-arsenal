#!/usr/bin/env bash
# PRANTO://SEC — system hardening bootstrap.
# Idempotent. Needs root: run once with `sudo bash pranto-sec-harden.sh`.
set -euo pipefail

echo "[1/5] kernel hardening"
install -Dm0644 /dev/stdin /etc/sysctl.d/99-pranto-sec.conf <<'SYSCTL'
# PRANTO://SEC kernel hardening
kernel.kptr_restrict = 2
kernel.dmesg_restrict = 1
kernel.yama.ptrace_scope = 1
kernel.unprivileged_bpf_disabled = 1
kernel.kexec_load_disabled = 1
kernel.perf_event_paranoid = 3
kernel.randomize_va_space = 2
fs.protected_hardlinks = 1
fs.protected_symlinks = 1
fs.protected_fifos = 2
fs.protected_regular = 2

net.ipv4.conf.all.rp_filter = 1
net.ipv4.conf.default.rp_filter = 1
net.ipv4.tcp_syncookies = 1
net.ipv4.icmp_echo_ignore_broadcasts = 1
net.ipv4.conf.all.accept_redirects = 0
net.ipv4.conf.default.accept_redirects = 0
net.ipv4.conf.all.send_redirects = 0
net.ipv4.conf.all.accept_source_route = 0
net.ipv4.conf.all.log_martians = 1
net.ipv4.tcp_rfc1337 = 1
net.ipv4.conf.all.secure_redirects = 0
net.ipv4.conf.default.secure_redirects = 0
net.ipv4.conf.all.accept_source_route = 0
net.ipv4.conf.default.accept_source_route = 0
net.ipv6.conf.all.accept_redirects = 0
net.ipv6.conf.default.accept_redirects = 0
net.ipv6.conf.all.accept_source_route = 0
net.ipv6.conf.default.accept_source_route = 0
kernel.sysrq = 0
SYSCTL
sysctl --system >/dev/null

echo "[2/5] firewall"
ufw --force default deny incoming >/dev/null
ufw --force default allow outgoing >/dev/null
ufw --force enable >/dev/null
systemctl enable ufw >/dev/null 2>&1 || true

echo "[3/5] fail2ban"
systemctl enable --now fail2ban >/dev/null 2>&1 || true

echo "[4/5] audit rules"
# audit watches require the path to exist; create the empty persistence
# surfaces so tampering attempts are recorded even before a cron package is
# installed. An empty /etc/ld.so.preload is a no-op for the loader.
[ -e /etc/crontab ] || install -m0644 /dev/null /etc/crontab
mkdir -p /etc/cron.d /var/spool/cron
chmod 0755 /etc/cron.d; chmod 0700 /var/spool/cron
[ -e /etc/ld.so.preload ] || install -m0644 /dev/null /etc/ld.so.preload
install -Dm0640 /dev/stdin /etc/audit/rules.d/99-pranto-sec.rules <<'AUDIT'
## PRANTO://SEC — identity and privilege tampering
-w /etc/passwd -p wa -k identity
-w /etc/shadow -p wa -k identity
-w /etc/group -p wa -k identity
-w /etc/sudoers -p wa -k sudoers
-w /etc/sudoers.d/ -p wa -k sudoers
-w /etc/ssh/sshd_config -p wa -k sshd
## privilege escalation binaries
-a always,exit -F arch=b64 -S execve -F path=/usr/bin/sudo -k priv-exec
## persistence surfaces
-w /etc/crontab -p wa -k cron
-w /etc/cron.d/ -p wa -k cron
-w /var/spool/cron/ -p wa -k cron
-w /etc/systemd/system/ -p wa -k service
## dynamic-loader and kernel-module tampering
-w /etc/ld.so.preload -p wa -k preload
-w /etc/ld.so.conf -p wa -k preload
-a always,exit -F arch=b64 -S init_module -S finit_module -S delete_module -k module-load
## audit tampering attempts
-w /etc/audit/ -p wa -k audit-tamper
-w /var/log/audit/ -p wa -k audit-tamper
AUDIT
# augenrules appends to whatever is already loaded, so a re-apply trips
# "Rule exists". Flush once and reload the complete set from rules.d.
# Make the packaged one-shot unit idempotent: it appends to whatever is
# already loaded, which fails with "Rule exists" on every live reload.
install -Dm0644 /dev/stdin /etc/systemd/system/audit-rules.service.d/10-pranto-idempotent.conf <<'UNIT'
[Service]
ExecStart=
ExecStart=/bin/sh -c 'auditctl -D >/dev/null 2>&1 || true; exec augenrules --load'
UNIT
systemctl daemon-reload
systemctl enable --now auditd >/dev/null 2>&1 || true
systemctl reset-failed audit-rules >/dev/null 2>&1 || true
systemctl restart audit-rules >/dev/null 2>&1 || true

echo "[5/5] operator tooling"
pacman -S --needed --noconfirm --quiet cmatrix cava nmap figlet lolcat

echo "PRANTO://SEC hardening applied."
