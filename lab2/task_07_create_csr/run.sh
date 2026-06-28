#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/scripts/common.sh"
TASK_DIR="$ROOT/task_07_create_csr"
make_output_dir "$TASK_DIR"
mkdir -p "$ROOT/shared/cert"

print_header "Задание 07. Создание закрытого ключа и запроса на сертификат CSR"

CONFIG="$ROOT/shared/cert/openssl.cnf"
if [[ ! -f "$CONFIG" ]]; then
  echo "Конфига ещё нет, запускаю task_06_certificate_config..."
  bash "$ROOT/task_06_certificate_config/run.sh"
fi

openssl genrsa -out "$TASK_DIR/output/rootCA.key" 2048 2>&1 | tee "$TASK_DIR/output/01_genrsa.log"

openssl req \
  -new \
  -key "$TASK_DIR/output/rootCA.key" \
  -out "$TASK_DIR/output/zapros.csr" \
  -config "$CONFIG" \
  2>&1 | tee "$TASK_DIR/output/02_create_csr.log"

openssl req -in "$TASK_DIR/output/zapros.csr" -noout -text | tee "$TASK_DIR/output/03_csr_text.txt"

cp "$TASK_DIR/output/rootCA.key" "$ROOT/shared/cert/rootCA.key"
cp "$TASK_DIR/output/zapros.csr" "$ROOT/shared/cert/zapros.csr"

echo

echo "CSR создан: shared/cert/zapros.csr"

