#!/usr/bin/env bash
# PRANTO://SEC — login boot sequence: arm the perimeter and report posture.
set -uo pipefail

SEC="$HOME/.local/bin/omarchy-security"
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/omarchy-security/state.json"

# The watcher is a user service, enabled at login; start it if a crash left it down.
systemctl --user start omarchy-security-watch >/dev/null 2>&1 || true

# Replay this boot's journal through the detection rules.
"$SEC" scan >/dev/null 2>&1 || true

# Threat-intel refresh in the background; it downloads feeds and must not block login.
( "$SEC" intel >/dev/null 2>&1 & ) || true

defcon=4
if [[ -r $STATE ]]; then
  level=$(sed -n 's/.*"level"[[:space:]]*:[[:space:]]*"\([a-z]*\)".*/\1/p' "$STATE" | head -1)
  case $level in
    alert) defcon=2 ;;
    warn) defcon=3 ;;
  esac
fi

firewall=$(systemctl is-active ufw 2>/dev/null || echo inactive)
watcher=$(systemctl --user is-active omarchy-security-watch 2>/dev/null || echo inactive)

# Arsenal readiness: how many catalogued tools resolve on PATH right now.
CATALOG="$HOME/.config/pranto-arsenal/tools.tsv"
tools_total=0; tools_ok=0
if [[ -r $CATALOG ]]; then
  tools_total=$(awk -F'\t' '!/^#/ && NF>=6 {print $3}' "$CATALOG" | sort -u | wc -l)
  tools_ok=$(awk -F'\t' '!/^#/ && NF>=6 {print $3}' "$CATALOG" | sort -u |
    while read -r b; do command -v "$b" >/dev/null 2>&1 && echo ok; done | wc -l)
fi

# Defensive summaries from the last local reports (no network on the login path).
STATE_DIR="$HOME/.local/share/pranto-arsenal"
extra=""
if [[ -s $STATE_DIR/exposure/last.json ]] && command -v jq >/dev/null 2>&1; then
  extra+=" · CVE $(jq -r '.total' "$STATE_DIR/exposure/last.json") (KEV $(jq -r '.kev_hits' "$STATE_DIR/exposure/last.json"))"
fi
if [[ -s $STATE_DIR/posture-last.json ]] && command -v jq >/dev/null 2>&1; then
  extra+=" · posture $(jq -r '.score' "$STATE_DIR/posture-last.json")/100"
fi
if [[ -s $STATE_DIR/sweep-last.json ]] && command -v jq >/dev/null 2>&1; then
  extra+=" · IOC $(jq -r '.counts.high' "$STATE_DIR/sweep-last.json") high"
fi

if command -v omarchy-notification-send >/dev/null 2>&1; then
  omarchy-notification-send -u normal -a "PRANTO://SEC" \
    "Perimeter online — DEFCON $defcon" \
    "Firewall: $firewall · Watcher: $watcher · Arsenal: $tools_ok/$tools_total · LUKS unlocked${extra}" >/dev/null 2>&1 || true
fi
