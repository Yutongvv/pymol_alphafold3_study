#!/usr/bin/env bash
set -euo pipefail

WORK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Edit these three paths before running.
JSON_PATH="${JSON_PATH:-$WORK_DIR/inputs/my_protein.json}"
OUTPUT_DIR="${OUTPUT_DIR:-$WORK_DIR/outputs}"
MODEL_DIR="${MODEL_DIR:-/path/to/af3_models}"
DB_DIR="${DB_DIR:-/path/to/public_databases}"

if [[ ! -f "$JSON_PATH" ]]; then
  echo "Input JSON not found: $JSON_PATH" >&2
  exit 1
fi

if [[ ! -d "$MODEL_DIR" ]]; then
  echo "Model directory not found: $MODEL_DIR" >&2
  echo "Set MODEL_DIR=/real/path/to/models or edit this script." >&2
  exit 1
fi

if [[ ! -d "$DB_DIR" ]]; then
  echo "Database directory not found: $DB_DIR" >&2
  echo "Set DB_DIR=/real/path/to/public_databases or edit this script." >&2
  exit 1
fi

mkdir -p "$OUTPUT_DIR"

docker run --rm -it \
  --volume "$(dirname "$JSON_PATH"):/root/af_input:ro" \
  --volume "$OUTPUT_DIR:/root/af_output" \
  --volume "$MODEL_DIR:/root/models:ro" \
  --volume "$DB_DIR:/root/public_databases:ro" \
  --gpus all \
  alphafold3 \
  python run_alphafold.py \
    --json_path="/root/af_input/$(basename "$JSON_PATH")" \
    --model_dir=/root/models \
    --db_dir=/root/public_databases \
    --output_dir=/root/af_output

