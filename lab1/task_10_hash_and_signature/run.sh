#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KEYS="$ROOT/task_06_rsa_keys/_out"
OUT="$ROOT/task_10_hash_and_signature/_out"
mkdir -p "$OUT"
LOG="$OUT/hash_and_signature.log"
exec > >(tee "$LOG") 2>&1

if [ ! -f "$KEYS/private_2048.pem" ]; then
  bash "$ROOT/task_06_rsa_keys/run.sh"
fi

PRIVATE="$KEYS/private_2048.pem"
PUBLIC="$KEYS/public_2048.pem"
FILE="$ROOT/samples/text-small.txt"

echo "# Расчёт SHA-256 хэша"
echo "Команда: openssl dgst -sha256 $FILE"
openssl dgst -sha256 "$FILE" | tee "$OUT/text-small.sha256.txt"

echo
echo "# Создание электронной подписи закрытым ключом"
echo "Команда: openssl dgst -sha256 -sign $PRIVATE -out $OUT/text-small.sig $FILE"
openssl dgst -sha256 -sign "$PRIVATE" \
  -out "$OUT/text-small.sig" \
  "$FILE"

echo
echo "# Проверка электронной подписи открытым ключом"
echo "Команда: openssl dgst -sha256 -verify $PUBLIC -signature $OUT/text-small.sig $FILE"
openssl dgst -sha256 -verify "$PUBLIC" \
  -signature "$OUT/text-small.sig" \
  "$FILE"

echo
ls -lh "$OUT"
echo
echo "Готово. Лог: $LOG"
