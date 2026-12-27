# DRAXOR COMMAND CENTER — by Pranto

Security operations console for this machine: 82 catalogued tools, an
ATT&CK-mapped launcher, CVE exposure, a hardening scorecard, IOC/persistence
sweep, agent fleet orchestration and a GTK4 control surface.

Two postures:

| Mode | Internal | What happens |
| --- | --- | --- |
| **WARROOM** | `warroom` | MCP control plane up, scope locked, operational brief, optional scoped hunt |
| **AEGIS** | `aegis` | Core repair, posture/exposure/sweep/integrity, brief, notifications |
| **STANDBY** | `standby` | Offensive MCP services stopped, defensive timers stay live |

## Start here

```sh
draxor                    # command deck (fuzzy launcher)
draxor warroom            # engagement mode
draxor warroom --execute  # engagement + auto scoped hunt (opt-in)
draxor aegis              # defensive mode
draxor status             # mode / threat / posture / exposure / IOC / MCP
draxor brief              # latest operational brief
draxor automation         # always-on loop: status|enable|run
draxor gui                # 13-tab graphical console
draxor security           # security control deck
draxor agents             # CLI agents + MCP wiring
draxor model             # model selection: status|local|online|auto|health|use
draxor audit             # package/service/storage audit
draxor optimize          # safe cleanup suggestions
draxor space             # cache sizes + safe cleanup commands
draxor workflows         # workflow summary + ~/arsenal/workflows.md
```

Menu: `SUPER+SHIFT+SPACE` → **DRAXOR**. Desktop entry: **DRAXOR Command Center**.

## Theme & wallpaper

- Active theme **Draxor** — black background, `#ff3b5c` red accent, dark/red
  terminal, neovim, btop and shell palettes (`~/.config/omarchy/themes/draxor`).
- Active wallpaper **Pranto-Raven-Fujitsu 8K** (`Pranto-Raven-Fujitsu-8K.png`,
  7680×4320, lightly sharpened) with the HUD set — `1-hud-grid`, `2-matrix-rain`,
  `3-target`, `4-draxor-ops`, `Pranto-Raven-8K` — switchable with
  `omarchy theme bg next` or `omarchy theme bg switcher`.

## Surfaces

- **Command deck** — `draxor` (fzf), scope-guarded tool launcher.
- **GUI** — 13 tabs: Command, Arsenal, Security, ATT&CK, Detections, Exposure,
  Posture, Sweep, Recon, Intel, Scope, Logs, Ledger. HUD strip carries live mode,
  threat, posture, exposure, IOC and MCP state with one-click WARROOM/AEGIS.
- **Security Watch widget** — bar panel plus `omarchy-security controls`,
  `omarchy-security warroom`, `omarchy-security aegis`.
- **Security control deck** — `draxor security`: firewall, fail2ban, auditd,
  USBGuard arm/confirm/disarm, integrity check/rebaseline, repair, boot plan.

## Agent fleet

| Agent | MCP |
| --- | --- |
| OpenCode (default) | 7 registrations (HexStrike on demand) |

Hermes and Freebuff are kept as separate runtimes outside the MCP fleet.

Servers: `hexstrike`, `filesystem`, `memory`, `sequential-thinking`, `fetch`,
`time`, `playwright` (web testing) — 42 registrations total. HexStrike listens on `127.0.0.1:8888` only,
runs as `pranto-hexstrike.service`, and is on-demand: start it with
`draxor mcp up`; it is disabled at login.

## Model selection

- `draxor model status` — current model plus local/online availability.
- `draxor model local` — select the best local model (`ollama/qwen2.5-coder:3b`).
- `draxor model online` — select the strongest free online model (`opencode/subq-savant-1.4-free`).
- `draxor model auto` — pick online when available, otherwise local.
- `draxor model health` — check the Ollama service and online model.
- `draxor model use <id>` — manual override.

Online models can send prompts to a third-party service; do not use them with private project data.

## Operations audit

- `draxor audit` — disk, package count, orphans, user services, model health,
  default agent and current model.
- `draxor optimize` — safe cleanup suggestions only; removals require explicit confirmation.
- `draxor space` — cache sizes and the exact safe cleanup commands.

## Security workflows

See `~/arsenal/workflows.md`.

## Heretic

Source is cloned at `~/arsenal/heretic`. Full training is not possible on this
hardware (no GPU, 15 GiB RAM, ~6 GiB free disk). `draxor heretic` reports the
readiness limits.

## Lab payloads

`draxor payload --list` shows the templates. Generation is deliberately gated:

```sh
draxor payload --lab --lhost 127.0.0.1 --lport 4444 --type linux-shell
```

- requires `--lab` and an `LHOST` inside `~/.config/pranto-arsenal/scope.txt`;
- reverse-shell / meterpreter only — no encoders, packing or evasion switches;
- writes artifact, Metasploit handler, engagement README and SHA-256 to
  `~/arsenal/payloads/<stamp>-<type>/`;
- artifacts expire after `--ttl` hours (default 24) and are purged before each
  run; `draxor payload cleanup [--older-than H]` removes them on demand, and
  the Hermes cron job `payload-expiry-cleanup` runs it nightly;
- records the action in the ledger.

## RF

`draxor rf spectrum` turns the Wi-Fi card's scan into a frequency table and an
SVG heatmap (`~/arsenal/rf/spectrum-*.svg`). `draxor rf setup` fetches the
real through-wall camera project (`emaadparacha/WifiCamera`) and prints its
hardware bill of materials — it needs an nRF24L01 + Arduino, not a laptop card.

## Traceability

Every command through `draxor` is appended to a hash-chained ledger
(`~/arsenal/ledger/ledger.jsonl`, mode 600):

```sh
draxor ledger show -n 40
draxor ledger verify      # detects edits, deletions or reordering
```

The chain proves what ran and when. It is evidence, not anti-forensics.

## Automatic defense

- Root helper `/usr/local/sbin/pranto-security-ctl` behind a narrow sudo rule.
- USBGuard arms with a 120-second rollback until confirmed.
- User baseline `pranto-integrity` (52 files) plus root manifest.
- Timers: intel refresh twice daily (06:30 and 18:30), exposure, sweep,
  posture, integrity (daily 08:10, plus 5 minutes after boot).
- Security Watch user service and desktop notifications on high findings.

## Threat intel

`draxor intel` is the single threat-intelligence engine.

| Command | What it does |
| --- | --- |
| `draxor intel` | status: last refresh, feed counts, key status |
| `draxor intel refresh` | pull every free feed (timer runs it 06:30 and 18:30) |
| `draxor intel check <ip\|domain\|url\|hash\|cve>` | aggregate verdict across every source (add `--json`) |
| `draxor intel feeds` | cached feed inventory |
| `draxor intel keys` | which optional keys are configured |
| `draxor intel test` | live provider reachability |
| `draxor intel setup` | write commented key placeholders to `~/.config/pranto-arsenal/api.env` |

Keyless and always on: Shodan InternetDB, GreyNoise Community, AlienVault OTX,
Feodo Tracker, FireHOL level1, Spamhaus DROP, CINS, Tor exits, CISA KEV, FIRST EPSS.
Optional free keys — VirusTotal, AbuseIPDB, abuse.ch (URLhaus/ThreatFox),
URLScan.io, Hybrid Analysis, GreyNoise, Shodan — are read from
`~/.config/pranto-arsenal/api.env` (mode 600) and shared with
`omarchy-security-watch`. Verdicts are logged to `~/arsenal/intel/lookups.jsonl`
and the action ledger; nothing is auto-blocked.

## Layout

| Path | Contents |
| --- | --- |
| `~/.local/bin/draxor*` | dispatcher, agents, RF, payload, ledger |
| `~/.local/bin/pranto-*` | arsenal, apex, GUI, posture, expose, sweep, integrity |
| `~/.config/pranto-arsenal/` | scope, MCP registry, YARA rules, state |
| `~/arsenal/ops/` | operational briefs |
| `~/arsenal/intel/` | IOC verdict log; feeds cached in `~/.local/share/pranto-arsenal/intel/` |
| `~/arsenal/payloads/` | authorised-lab artifacts |
| `~/arsenal/ledger/` | hash-chained action log |
| `~/arsenal/rf/` | spectrum SVGs and WifiCamera reference |
| `~/arsenal/hexstrike/` | loopback-patched MCP server |

## Known limits

- Secure Boot key enrolment needs firmware setup mode (currently disabled).
- AppArmor is not built into this kernel; policy work is planned, not active.
- Kernel lockdown is stageable but can block unsigned modules — plan only.
- Real through-wall RF imaging needs the nRF24L01 hardware above.
- Heretic full training is not possible on this hardware (no GPU, 15 GiB RAM, ~6 GiB free disk); `draxor heretic` reports the limits.
- Evasion, trace wiping and unauthorised access are intentionally absent.

## Verify

```sh
~/.config/omarchy/scripts/pranto-sec-audit.sh
```

Expected: **147 passed, 0 failed** (theme *Draxor*, 13-tab GUI, QML scoped to
DRAXOR plugins).
