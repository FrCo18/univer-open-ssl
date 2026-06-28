#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/scripts/common.sh"
TASK_DIR="$ROOT/task_08_create_certificate"
make_output_dir "$TASK_DIR"
mkdir -p "$ROOT/shared/cert"

print_header "Задание 08. Создание самоподписанного сертификата X.509"

CONFIG="$ROOT/shared/cert/openssl.cnf"
PRIVATE_KEY="$ROOT/shared/cert/rootCA.key"
CSR="$ROOT/shared/cert/zapros.csr"

if [[ ! -f "$CONFIG" ]]; then
  bash "$ROOT/task_06_certificate_config/run.sh"
fi
if [[ ! -f "$PRIVATE_KEY" || ! -f "$CSR" ]]; then
  bash "$ROOT/task_07_create_csr/run.sh"
fi

# здесь пример с самоподписанным сертификатом
# обычно используется ещё одна сторона в виде удостоверяющего центра CA
# в таком случае команда будет выглядеть примерно так:
# openssl x509 -req -in user.csr -CA ca.crt -CAkey ca.key -CAcreateserial -out user.crt -days 365
openssl x509 \
  -req \
  -days 365 \
  -in "$CSR" \
  -signkey "$PRIVATE_KEY" \
  -out "$TASK_DIR/output/certificate.pem" \
  -extfile "$CONFIG" \
  -extensions v3_req \
  2>&1 | tee "$TASK_DIR/output/01_create_certificate.log"

cp "$TASK_DIR/output/certificate.pem" "$TASK_DIR/output/certificate.crt"
cp "$TASK_DIR/output/certificate.pem" "$ROOT/shared/cert/certificate.pem"
cp "$TASK_DIR/output/certificate.crt" "$ROOT/shared/cert/certificate.crt"

echo

echo "Сертификат создан: shared/cert/certificate.pem и certificate.crt"

