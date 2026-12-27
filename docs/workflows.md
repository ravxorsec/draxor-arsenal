# DRAXOR SECURITY WORKFLOWS

This document describes the repeatable security workflows exposed by the DRAXOR command center.

## Model selection

Use `draxor model status|local|online|auto|health|use <id>`. Local models come from Ollama; online models are the free OpenCode models.

## Operations

Use `draxor audit` for disk, package, service and model health; `draxor optimize` for safe cleanup suggestions only; `draxor space` for cache sizes and the exact cleanup commands.

## 1. Reconnaissance
1. Lock scope in `~/.config/pranto-arsenal/scope.txt`.
2. Surface the target with `pranto-arsenal hunt <target>`.
3. Validate with `pranto-arsenal recon <target>`.
4. Map findings with the ATT&CK tab in the GUI.

## 2. Engagement
1. Start the MCP control plane with `draxor warroom`.
2. Use the WARROOM mode for engagement preparation.
3. Run scoped hunts only with explicit authorization.
4. Generate a brief with `draxor brief` or from the GUI.

## 3. Detection
1. Run posture checks with the AEGIS mode.
2. Run the sweep and exposure tabs.
3. Verify integrity with `pronto-integrity`.
4. Review KEV/IOC results.

## 4. Forensics
1. Collect logs from `~/arsenal/logs`.
2. Review the tamper-evident ledger with `draxor ledger`.
3. Preserve payloads only in the lab directory.

## 5. Incident response
1. Stop offensive services with `draxor standby`.
2. Use `draxor mcp down` to stop HexStrike when not needed.
3. Restart with `draxor mcp up` only when required.

## 6. Reporting
1. Generate the brief with `draxor brief`.
2. Use the GUI for full dashboards.
3. Keep all reports under `~/arsenal/ops` and `~/arsenal/logs`.
