#!/usr/bin/env bash
# install.sh — install DRAXOR Arsenal (scripts, config, units, launcher) into the user session.
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="$HOME/.local/bin"
ARTS_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/pranto-arsenal"
UNIT_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user"
OMARCHY_SCRIPTS="${XDG_CONFIG_HOME:-$HOME/.config}/omarchy/scripts"
ICON_DIR="$HOME/.local/share/icons/pranto-arsenal"
APPS_DIR="$HOME/.local/share/applications"
AUTOSTART_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/autostart"

mkdir -p "$BIN_DIR" "$ARTS_DIR/rules" "$UNIT_DIR" "$OMARCHY_SCRIPTS" \
  "$ICON_DIR" "$APPS_DIR" "$AUTOSTART_DIR"

for f in "$REPO"/bin/*; do
  install -m 755 "$f" "$BIN_DIR/$(basename "$f")"
done
for f in "$REPO"/scripts/*.sh; do
  install -m 755 "$f" "$OMARCHY_SCRIPTS/$(basename "$f")"
done

for c in scope.txt tools.tsv; do
  if [[ -e "$ARTS_DIR/$c" && ${FORCE:-0} != 1 ]]; then
    echo "keep existing $ARTS_DIR/$c (FORCE=1 to replace)"
  else
    install -m 644 "$REPO/config/$c" "$ARTS_DIR/$c"
  fi
done
if [[ -e "$ARTS_DIR/mcp.json" && ${FORCE:-0} != 1 ]]; then
  echo "keep existing $ARTS_DIR/mcp.json (FORCE=1 to replace)"
else
  install -m 644 "$REPO/config/mcp.json" "$ARTS_DIR/mcp.json"
fi
install -m 644 "$REPO/config/rules/pranto-suspicious.yar" "$ARTS_DIR/rules/pranto-suspicious.yar"
install -m 600 "$REPO/config/api.env.example" "$ARTS_DIR/api.env.example"

install -m 644 "$REPO/icon/pranto-arsenal.png" "$ICON_DIR/pranto-arsenal.png"
install -m 644 "$REPO/systemd/draxor-command.desktop" "$APPS_DIR/draxor-command.desktop"
install -m 644 "$REPO/systemd/draxor-command-center.desktop" "$AUTOSTART_DIR/draxor-command-center.desktop"

for u in "$REPO"/systemd/*.service "$REPO"/systemd/*.timer; do
  install -m 644 "$u" "$UNIT_DIR/$(basename "$u")"
done

systemctl --user daemon-reload
# HexStrike stays on demand (draxor mcp up); do not enable it at login.
systemctl --user enable --now \
  pranto-arsenal-expose.timer \
  pranto-arsenal-integrity.timer \
  pranto-arsenal-intel.timer \
  pranto-arsenal-posture.timer \
  pranto-arsenal-sweep.timer \
  pranto-arsenal-update.timer

cat <<'EOF'
DRAXOR Arsenal installed for the user.

Root-owned files are not installed by this script. If you want them:
  sudo install -m 755 root/pranto-security-ctl /usr/local/sbin/pranto-security-ctl
  sudo install -m 644 config/audit/60-pranto-attack.rules /etc/audit/rules.d/60-pranto-attack.rules
  sudo augenrules --load

Runtime data (~/arsenal: wordlists, logs, recon, hexstrike, heretic) is not in this repo.
Add optional API keys in ~/.config/pranto-arsenal/api.env (mode 600, never committed).
EOF
