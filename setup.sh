#!/usr/bin/env bash
set -euo pipefail

echo "=== Quantum Purity Amplification Lab: Codespaces Setup ==="
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$REPO_ROOT"

PYTHON_BIN="${PYTHON_BIN:-python3}"
if ! command -v "$PYTHON_BIN" >/dev/null 2>&1; then
  echo "Error: python3 not found." >&2
  exit 1
fi

VENV_DIR=".venv"
if [ ! -d "$VENV_DIR" ]; then
  echo "[1/4] Creating virtual environment in $VENV_DIR..."
  "$PYTHON_BIN" -m venv "$VENV_DIR"
fi

# shellcheck disable=SC1091
source "$VENV_DIR/bin/activate"

echo "[2/4] Upgrading pip and installing dependencies..."
python -m pip install --upgrade pip wheel setuptools
pip install -r requirements.txt

echo "[3/4] Running unit tests..."
pytest -q

echo "[4/4] Running benchmark sweep & generating plots/summary..."
python -m src.benchmark --max-noise 0.30 --steps 11 --out plots/fidelity_sweep.png --json-out plots/results.json

echo ""
echo "Setup complete!"
echo "  - Plot:    plots/fidelity_sweep.png"
echo "  - Metrics: plots/results.json"
echo "  - Article: docs/linkedin-article.md"
echo "Activate venv anytime with: source .venv/bin/activate"
