#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/scripts/common.sh"
TASK_DIR="$ROOT/task_09_inspect_certificate"
make_output_dir "$TASK_DIR"

print_header "Задание 09. Просмотр и проверка сертификата"

CERT="$ROOT/shared/cert/certificate.pem"
PRIVATE_KEY="$ROOT/shared/cert/rootCA.key"

if [[ ! -f "$CERT" ]]; then
  bash "$ROOT/task_08_create_certificate/run.sh"
fi

openssl x509 -in "$CERT" -noout -text | tee "$TASK_DIR/output/01_certificate_text.txt"

#openssl x509
 #команда для работы с сертификатами X.509.
 #-in "$CERT" берёт сертификат из файла.
 #-noout не выводит сам PEM-блок сертификата.
 #-subject показывает, кому выдан сертификат.
 #-issuer показывает, кем сертификат подписан.
 #-dates выводит срок действия: notBefore, notAfter
 #-fingerprint выводит отпечаток сертификата.
 #-sha256 задаёт, что отпечаток нужно считать алгоритмом SHA-256.
openssl x509 -in "$CERT" -noout -subject -issuer -dates -fingerprint -sha256 | tee "$TASK_DIR/output/02_certificate_short_info.txt"

# получаем публичный ключ из сертификата
openssl x509 -in "$CERT" -pubkey -noout > "$TASK_DIR/output/cert_public_key.pem"

# получаем правильный публичный ключ из приватного ключа подписанта
openssl pkey -in "$PRIVATE_KEY" -pubout > "$TASK_DIR/output/private_key_public_part.pem"

# проверяем совпали ли публичные ключи
if diff -u "$TASK_DIR/output/cert_public_key.pem" "$TASK_DIR/output/private_key_public_part.pem" > "$TASK_DIR/output/03_public_key_compare.diff"; then
  echo "Публичный ключ в сертификате соответствует закрытому ключу" | tee "$TASK_DIR/output/04_certificate_key_match.txt"
else
  echo "Публичный ключ в сертификате НЕ соответствует закрытому ключу" | tee "$TASK_DIR/output/04_certificate_key_match.txt"
  exit 1
fi

echo


