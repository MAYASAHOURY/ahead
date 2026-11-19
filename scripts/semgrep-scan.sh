#!/usr/bin/env bash
# Runs ahead's Semgrep checks inside WSL. Called by scripts/security-scan.ps1.
# Semgrep CE is pinned at 1.185.0 in ~/.venvs/semgrep (WSL user venv). Metrics are always off.
set -euo pipefail
SEMGREP="$HOME/.venvs/semgrep/bin/semgrep"
export SEMGREP_SEND_METRICS=off
if [ ! -x "$SEMGREP" ]; then echo "Semgrep not found at $SEMGREP (see ahead-security skill)"; exit 2; fi
echo "Semgrep $("$SEMGREP" --version)"
echo "--- rule tests"
"$SEMGREP" --test --metrics=off --config .semgrep/rules/ .semgrep/tests/
echo "--- scan"
"$SEMGREP" scan --metrics=off --disable-version-check --config .semgrep/rules/ --error --quiet .
