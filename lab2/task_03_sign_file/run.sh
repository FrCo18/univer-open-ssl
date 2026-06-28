#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/scripts/common.sh"
TASK_DIR="$ROOT/task_03_sign_file"
make_output_dir "$TASK_DIR"

print_header "Задание 03. Подписывание исходного файла цифровой подписью"

PRIVATE_KEY="$ROOT/shared/keys/private.pem"
PUBLIC_KEY="$ROOT/shared/keys/public.pem"
FILE_TO_SIGN="$ROOT/samples/plain_text.txt"
SIGNATURE="$TASK_DIR/output/plain_text.signature.bin"

if [[ ! -f "$PRIVATE_KEY" || ! -f "$PUBLIC_KEY" ]]; then
  echo "Ключей ещё нет, запускаю task_02_rsa_keys..."
  bash "$ROOT/task_02_rsa_keys/run.sh"
fi

require_file "$PRIVATE_KEY"
require_file "$PUBLIC_KEY"
require_file "$FILE_TO_SIGN"

openssl dgst -sha256 \
  -sign "$PRIVATE_KEY" \
  -out "$SIGNATURE" \
  "$FILE_TO_SIGN"

base64 "$SIGNATURE" > "$TASK_DIR/output/plain_text.signature.base64.txt"

openssl dgst -sha256 \
  -verify "$PUBLIC_KEY" \
  -signature "$SIGNATURE" \
  "$FILE_TO_SIGN" | tee "$TASK_DIR/output/verify_file_signature.txt"

echo

echo "Файл подписи: $SIGNATURE"
echo "Алгоритм подписи: RSA + SHA-256"
