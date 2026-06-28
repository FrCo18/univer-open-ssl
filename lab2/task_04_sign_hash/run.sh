#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/scripts/common.sh"
TASK_DIR="$ROOT/task_04_sign_hash"
make_output_dir "$TASK_DIR"

print_header "Задание 04. Подписывание контрольной суммы файла"

PRIVATE_KEY="$ROOT/shared/keys/private.pem"
PUBLIC_KEY="$ROOT/shared/keys/public.pem"
FILE_TO_HASH="$ROOT/samples/plain_text.txt"
HASH_FILE="$TASK_DIR/output/plain_text.sha256.txt"
HASH_SIGNATURE="$TASK_DIR/output/plain_text.sha256.signature.bin"

if [[ ! -f "$PRIVATE_KEY" || ! -f "$PUBLIC_KEY" ]]; then
  echo "Ключей ещё нет, запускаю task_02_rsa_keys..."
  bash "$ROOT/task_02_rsa_keys/run.sh"
fi

# Формат -r удобен для передачи: сначала хэш, потом имя файла.
(
  cd "$ROOT/samples"
  openssl dgst -sha256 -r "plain_text.txt"
) | tee "$HASH_FILE"

openssl dgst -sha256 \
  -sign "$PRIVATE_KEY" \
  -out "$HASH_SIGNATURE" \
  "$HASH_FILE"

base64 "$HASH_SIGNATURE" > "$TASK_DIR/output/plain_text.sha256.signature.base64.txt"

openssl dgst -sha256 \
  -verify "$PUBLIC_KEY" \
  -signature "$HASH_SIGNATURE" \
  "$HASH_FILE" | tee "$TASK_DIR/output/verify_hash_signature.txt"

echo

echo "Контрольная сумма: $HASH_FILE"
echo "Подпись контрольной суммы: $HASH_SIGNATURE"

