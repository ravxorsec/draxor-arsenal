# DRAXOR Arsenal

DRAXOR COMMAND CENTER — the security operations console for this Omarchy
workstation. WARROOM, AEGIS and STANDBY modes; an ATT&CK-mapped tool launcher;
CVE exposure, posture, IOC sweep and integrity checks; a local threat-intel
engine; a hash-chained action ledger; an on-demand HexStrike MCP server; a
GTK4 GUI; and the scope-guarded recon/payload tooling.

## Layout

```
bin/       draxor dispatcher + draxor-* engines, pranto-* tools,
           pranto-arsenal-gui, pranto-security-menu
config/    scope.txt, tools.tsv, mcp.json, api.env.example,
           rules/pranto-suspicious.yar, audit/60-pranto-attack.rules
scripts/   pranto-arsenal-install-root.sh, pranto-arsenal-update-tools.sh,
           pranto-sec-audit.sh, pranto-sec-boot.sh, pranto-sec-harden.sh
root/      pranto-security-ctl (root-owned helper; install with sudo)
systemd/   user units + timers, desktop entries, autostart entry
icon/      pranto-arsenal.png (red raven, 256x256)
docs/      README.md and workflows.md mirror of ~/arsenal
install.sh installs the files into the user session and enables timers
verify.sh  syntax, unit, desktop and live-state checks
```

## Install

```sh
./install.sh
```

It copies `bin/*` to `~/.local/bin`, `scripts/*.sh` to
`~/.config/omarchy/scripts`, config files to `~/.config/pranto-arsenal` (it
keeps existing config unless `FORCE=1`), and installs the icon, desktop entries
and user units. It enables the six `pranto-arsenal-*.timer` timers.
`pranto-hexstrike.service` is NOT enabled; start it on demand with
`draxor mcp up`.

Root-owned files are not installed by this script:

```sh
sudo install -m 755 root/pranto-security-ctl /usr/local/sbin/pranto-security-ctl
sudo install -m 644 config/audit/60-pranto-attack.rules /etc/audit/rules.d/60-pranto-attack.rules
sudo augenrules --load
```

`/etc/audit/rules.d/99-pranto-sec.rules` is root-only and is not in this repo.

## What is not in the repo

- `~/.config/pranto-arsenal/api.env` — real API keys. Only
  `config/api.env.example` is tracked. Never commit the real file.
- `~/arsenal/` — runtime data: wordlists, logs, recon output, `payloads/`,
  the HexStrike and Heretic source checkouts, and the action ledger
  (`~/arsenal/ledger/ledger.jsonl`). Only `docs/README.md` and
  `docs/workflows.md` are mirrored from it.
- HexStrike and Heretic have their own `.git` directories and virtualenvs.
- `config/mcp.json` and the desktop entries contain `/home/eap` paths. Edit
  them for another user or home directory.

## Start

```sh
draxor                    # command deck
draxor warroom            # engagement mode
draxor aegis              # defensive mode
draxor standby            # stop offensive MCP services
draxor status             # mode / threat / posture / exposure / IOC / MCP
draxor brief              # latest operational brief
draxor gui                # GTK4 console (autostarts at login)
draxor security           # security control deck
draxor audit              # package/service/storage audit
draxor model status       # local/online model state
draxor ledger verify      # verify the hash chain
```

## Verify

```sh
./verify.sh
```

It checks bash syntax and Python compile for every script, validates systemd
units and desktop entries, confirms the icon and no committed secrets, and
checks the live state: dispatcher status, ledger intact, ATT&CK lookup, scope
guard, attack validation coverage 100%, timers enabled, HexStrike disabled,
GUI compiles.

For the full system audit (theme, widgets, tools, server, timers):

```sh
~/.config/omarchy/scripts/pranto-sec-audit.sh
```

## Safety limits

- Payload generation is lab-only: needs `--lab` and an in-scope LHOST. No
  evasion, packing, or anti-forensics switches.
- The ledger is evidence, not trace wiping.
- Heretic full training is not possible on this hardware (no GPU, 15 GiB RAM,
  limited free disk); `draxor heretic` reports the limits and exits non-zero.
