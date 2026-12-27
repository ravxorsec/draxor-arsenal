#!/usr/bin/env bash
# verify.sh — check the repository and the live DRAXOR Arsenal state.
set -uo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
pass=0
fail=0

ok()  { printf '  PASS  %s\n' "$1"; pass=$((pass + 1)); }
bad() { printf '  FAIL  %s\n' "$1"; fail=$((fail + 1)); }
check() {
  local name="$1"
  shift
  if "$@" >/dev/null 2>&1; then ok "$name"; else bad "$name"; fi
}
pycheck() {
  python3 -c 'import sys; compile(open(sys.argv[1]).read(), sys.argv[1], "exec")' "$1"
}

echo "== repository =="
for f in "$REPO"/bin/* "$REPO"/scripts/*.sh "$REPO"/root/* "$REPO"/install.sh "$REPO"/verify.sh; do
  name="$(basename "$f")"
  case "$(head -1 "$f")" in
    *python*) check "python compile: $name" pycheck "$f" ;;
    *)        check "bash syntax: $name" bash -n "$f" ;;
  esac
done
check "systemd user units parse" systemd-analyze verify \
  "$REPO"/systemd/*.service "$REPO"/systemd/*.timer
check "desktop entry valid" desktop-file-validate \
  "$REPO"/systemd/draxor-command.desktop
check "autostart entry valid" desktop-file-validate \
  "$REPO"/systemd/draxor-command-center.desktop
check "icon is a PNG" bash -c "file '$REPO/icon/pranto-arsenal.png' | grep -q 'PNG image data'"
check "tools catalog has 80+ entries" test "$(grep -cvE '^[[:space:]]*(#|$)' "$REPO/config/tools.tsv")" -ge 80
missing=$(awk -F'\t' '!/^#/ && NF>=6 {print $3}' "$REPO/config/tools.tsv" | sort -u | while read -r b; do command -v "$b" >/dev/null 2>&1 || echo x; done | wc -l)
check "all catalogued binaries installed" test "$missing" -eq 0
check "no api.env secret committed" test ! -e "$REPO/config/api.env"
check "audit rules file present" test -s "$REPO/config/audit/60-pranto-attack.rules"
check "payload generator stays lab-gated" grep -q -- '--lab' "$REPO/bin/draxor-payload"

echo "== live state =="
check "draxor dispatcher present" test -x "$HOME/.local/bin/draxor"
check "draxor status JSON valid" bash -c 'draxor status --json | jq -e .mode'
check "action ledger verifies" draxor ledger verify
check "ATT&CK lookup works" bash -c 'pranto-arsenal attack-show T1059 | grep -q "Command and Scripting"'
check "scope allows loopback" pranto-arsenal scope check 127.0.0.1
check "scope blocks 8.8.8.8" bash -c '! pranto-arsenal scope check 8.8.8.8'
check "detection harness executable" test -x "$HOME/.local/bin/pranto-attack-validate"
check "attack validation coverage 100%" \
  bash -c 'jq -e ".coverage == 100" "$HOME/.local/share/pranto-arsenal/validation-last.json"'
check "arsenal timers enabled" systemctl --user is-enabled \
  pranto-arsenal-expose.timer pranto-arsenal-integrity.timer \
  pranto-arsenal-intel.timer pranto-arsenal-posture.timer \
  pranto-arsenal-sweep.timer pranto-arsenal-update.timer
check "hexstrike stays on demand (not enabled)" \
  bash -c '[[ "$(systemctl --user is-enabled pranto-hexstrike.service 2>/dev/null)" != "enabled" ]]'
check "GUI compiles" pycheck "$REPO/bin/pranto-arsenal-gui"
check "desktop entry installed" desktop-file-validate "$HOME/.local/share/applications/draxor-command.desktop"
check "autostart entry installed" desktop-file-validate "$HOME/.config/autostart/draxor-command-center.desktop"

echo
printf 'draxor-arsenal: %d passed, %d failed\n' "$pass" "$fail"
(( fail == 0 ))
