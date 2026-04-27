#!/usr/bin/env bash
set -euo pipefail

echo "AlphaFold 3 environment check"
echo

check_cmd() {
  local name="$1"
  if command -v "$name" >/dev/null 2>&1; then
    echo "[OK] $name: $(command -v "$name")"
  else
    echo "[MISSING] $name"
  fi
}

check_cmd git
check_cmd docker
check_cmd nvidia-smi
check_cmd wget
check_cmd zstd

echo
echo "Disk space:"
df -h .

echo
if command -v nvidia-smi >/dev/null 2>&1; then
  echo "GPU:"
  nvidia-smi --query-gpu=name,memory.total,compute_cap --format=csv,noheader || true
else
  echo "GPU: nvidia-smi not available in this shell"
fi

echo
if [[ -n "${MODEL_DIR:-}" ]]; then
  if [[ -d "$MODEL_DIR" ]]; then
    echo "[OK] MODEL_DIR exists: $MODEL_DIR"
  else
    echo "[MISSING] MODEL_DIR does not exist: $MODEL_DIR"
  fi
else
  echo "MODEL_DIR is not set"
fi

if [[ -n "${DB_DIR:-}" ]]; then
  if [[ -d "$DB_DIR" ]]; then
    echo "[OK] DB_DIR exists: $DB_DIR"
  else
    echo "[MISSING] DB_DIR does not exist: $DB_DIR"
  fi
else
  echo "DB_DIR is not set"
fi

