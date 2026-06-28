#!/usr/bin/env bash
set -euo pipefail

repo_root() {
  local script_dir
  script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  cd "$script_dir/.." && pwd
}

ROOT="$(repo_root)"

make_output_dir() {
  local task_dir="$1"
  mkdir -p "$task_dir/output"
}

require_file() {
  local path="$1"
  local hint="${2:-}"
  if [[ ! -f "$path" ]]; then
    echo "Не найден файл: $path" >&2
    if [[ -n "$hint" ]]; then
      echo "$hint" >&2
    fi
    exit 1
  fi
}

print_header() {
  echo
  echo "============================================================"
  echo "$1"
  echo "============================================================"
}
