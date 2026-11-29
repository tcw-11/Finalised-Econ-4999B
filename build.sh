#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

mode="${1:-html}"
case "${mode}" in
  html|pdf|data|all) ;;
  *)
    echo "Usage: ./build.sh [html|pdf|data|all]" >&2
    exit 2
    ;;
esac

if ! command -v uv >/dev/null 2>&1; then
  echo "uv is required: https://docs.astral.sh/uv/" >&2
  exit 1
fi

if [[ "${mode}" != "data" ]] && ! command -v quarto >/dev/null 2>&1; then
  echo "Quarto is required: https://quarto.org/docs/get-started/" >&2
  exit 1
fi

echo "=== Syncing locked Python dependencies ==="
uv sync --locked

run_data() {
  echo "=== Rebuilding 3NF tables from input/ ==="
  uv run python scripts/pipeline/clean_data.py
  echo "=== Estimating ==="
  uv run python scripts/report/estimate_model.py
  echo "=== Generating figures ==="
  uv run python scripts/report/make_figures.py
}

run_render() {
  local format="$1"
  echo "=== Rendering paper and codebook to ${format} ==="
  export QUARTO_PYTHON
  QUARTO_PYTHON="$(uv run python -c 'import sys; print(sys.executable)')"
  quarto render paper.qmd --to "${format}"
  quarto render report/codebook.qmd --to "${format}"

  local paper_output="paper.${format}"
  local codebook_output="report/codebook.${format}"
  if [[ ! -s "${paper_output}" ]]; then
    echo "Expected output was not created: ${paper_output}" >&2
    exit 1
  fi
  if [[ ! -s "${codebook_output}" ]]; then
    echo "Expected output was not created: ${codebook_output}" >&2
    exit 1
  fi
  echo "=== Created ${paper_output} and ${codebook_output} ==="
}

case "${mode}" in
  data)
    run_data
    ;;
  all)
    run_data
    run_render html
    ;;
  html|pdf)
    run_render "${mode}"
    ;;
esac
