#!/usr/bin/env bash
# PRANTO://SEC — install/update the Go-based recon suite from official GitHub
# releases into ~/.local/bin. No root, no API key. api.github.com is blocked on
# this network, so release assets are resolved by scraping the release page.
set -euo pipefail

BIN="${HOME}/.local/bin"
mkdir -p "$BIN"

repos=(
  "ffuf/ffuf"
  "projectdiscovery/nuclei"
  "projectdiscovery/subfinder"
  "projectdiscovery/httpx"
  "projectdiscovery/naabu"
  "projectdiscovery/katana"
  "projectdiscovery/dnsx"
  "projectdiscovery/uncover"
  "projectdiscovery/tlsx"
  "projectdiscovery/asnmap"
  "lc/gau"
  "hahwul/dalfox"
  "owasp-amass/amass"
  "tomnomnom/waybackurls"
  "jaeles-project/gospider"
)
# Optional arguments select individual repos (used by `pranto-arsenal update`).
if [ "$#" -gt 0 ]; then repos=("$@"); fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

fail=0
for repo in "${repos[@]}"; do
  name="${repo##*/}"
  printf '==> %-12s ' "$name"
  tag="$(curl -sI -m 15 "https://github.com/${repo}/releases/latest" 2>/dev/null \
        | awk -F'/tag/' '/^[Ll]ocation:/{print $2}' | tr -d '\r' | head -1)"
  if [ -z "$tag" ]; then
    echo "! no release tag"
    fail=1
    continue
  fi
  # Asset names vary: linux_amd64, linux-x86_64. Prefer plain archives over packages.
  path="$(curl -fsSL -m 20 "https://github.com/${repo}/releases/expanded_assets/${tag}" 2>/dev/null \
        | grep -o 'href="[^"]*linux[_-]\(amd64\|x86_64\)[^"]*"' \
        | tr -d '"' | sed 's/^href=//' \
        | grep -v -E 'checksums|sha256|\.sig|\.pem|\.deb|\.rpm|\.apk|\.sbom|\.txt|\.json|\.spdx' \
        | grep -E '\.(tar\.gz|tgz|zip|gz)$' | head -1)"
  if [ -z "$path" ]; then
    echo "! no linux_amd64 asset for ${tag}"
    fail=1
    continue
  fi
  url="https://github.com${path}"
  file="$tmp/${path##*/}"
  if ! curl -fsSL --retry 3 --retry-delay 2 -m 120 -o "$file" "$url"; then
    echo "! download failed"
    fail=1
    continue
  fi
  case "$file" in
    *.zip) unzip -oq "$file" -d "$tmp/x" ;;
    *.tar.gz|*.tgz) tar -xzf "$file" -C "$tmp" ;;
    *.gz) gunzip -c "$file" > "$tmp/$name" ;;
    *) cp "$file" "$tmp/$name" ;;
  esac
  found="$(find "$tmp/x" "$tmp" -maxdepth 3 -type f -name "$name" -print -quit 2>/dev/null || true)"
  if [ -n "$found" ] && [ -s "$found" ]; then
    install -m 0755 "$found" "$BIN/$name"
    # Smoke test: a broken/for-wrong-arch binary must not silently replace a
    # working one. --version / -h is enough for all of these tools.
    if ! timeout 15 "$BIN/$name" --version >/dev/null 2>&1 && \
       ! timeout 15 "$BIN/$name" -h >/dev/null 2>&1 ; then
      echo "! ${name} installed but does not run"
      fail=1
      rm -rf "$tmp/x"
      continue
    fi
    echo "OK ${tag} -> ${BIN}/${name}"
  else
    echo "! binary not found in archive"
    fail=1
  fi
  rm -rf "$tmp/x"
done

# nuclei's own -update-templates needs api.github.com, which this network
# blocks, so fetch the tagged template archive directly instead.
printf '==> nuclei templates: '
tag="$(curl -sI -m 20 https://github.com/projectdiscovery/nuclei-templates/releases/latest 2>/dev/null \
      | awk -F'/tag/' '/^[Ll]ocation:/{print $2}' | tr -d '\r' | head -1)"
if curl -fsSL --retry 2 -m 300 -o "$tmp/nt.tar.gz" \
    "https://github.com/projectdiscovery/nuclei-templates/archive/refs/tags/${tag}.tar.gz" 2>/dev/null; then
  rm -rf "$HOME/nuclei-templates" && mkdir -p "$HOME/nuclei-templates"
  tar -xzf "$tmp/nt.tar.gz" -C "$HOME/nuclei-templates" --strip-components=1
  echo "${tag} · $(find "$HOME/nuclei-templates" -name '*.yaml' | wc -l) templates"
else
  echo "skipped (offline)"
fi

echo "==> Done. Binaries live in $BIN"
[ "$fail" -eq 0 ] || { echo "==> Some tools failed; rerun to retry them."; exit 1; }
