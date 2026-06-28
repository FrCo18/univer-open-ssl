#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/scripts/common.sh"
TASK_DIR="$ROOT/task_00_check_openssl"
make_output_dir "$TASK_DIR"

print_header "Задание 00. Проверка OpenSSL, алгоритмов и скорости"

openssl version -a | tee "$TASK_DIR/output/01_openssl_version.txt"

{
  echo "--- Доступные алгоритмы хэширования ---"
  openssl list -digest-commands
  echo
  echo "--- Доступные алгоритмы шифрования ---"
  openssl list -cipher-commands
  echo
  echo "--- Группы TLS-шифров HIGH ---"
  openssl ciphers HIGH
} | tee "$TASK_DIR/output/02_algorithms.txt"

# -seconds 1 нужен, чтобы команда не выполнялась слишком долго
openssl speed -seconds 1 sha256 aes-256-cbc rsa2048 | tee "$TASK_DIR/output/03_speed.txt"

echo


