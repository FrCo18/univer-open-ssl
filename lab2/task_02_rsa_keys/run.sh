#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/scripts/common.sh"
TASK_DIR="$ROOT/task_02_rsa_keys"
make_output_dir "$TASK_DIR"
mkdir -p "$ROOT/shared/keys"

print_header "Задание 02. Генерация пары ключей RSA для цифровой подписи"

# Генерируем закрытый ключ RSA 2048 бит. В методичке часто встречается genrsa 1024,
# но 2048 бит лучше подходит для современного OpenSSL и нормальной демонстрации.
openssl genpkey -algorithm RSA \
  -pkeyopt rsa_keygen_bits:2048 \
  -out "$TASK_DIR/output/private.pem" \
  2>&1 | tee "$TASK_DIR/output/01_generate_private_key.log"

openssl rsa \
  -in "$TASK_DIR/output/private.pem" \
  -pubout \
  -out "$TASK_DIR/output/public.pem" \
  2>&1 | tee "$TASK_DIR/output/02_extract_public_key.log"

openssl pkey -in "$TASK_DIR/output/private.pem" -text -noout > "$TASK_DIR/output/03_private_key_text.txt"
openssl pkey -pubin -in "$TASK_DIR/output/public.pem" -text -noout > "$TASK_DIR/output/04_public_key_text.txt"

cp "$TASK_DIR/output/private.pem" "$ROOT/shared/keys/private.pem"
cp "$TASK_DIR/output/public.pem" "$ROOT/shared/keys/public.pem"

echo

echo "Ключи сохранены также в shared/keys/private.pem и shared/keys/public.pem"
