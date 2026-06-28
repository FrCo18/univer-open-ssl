#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KEY="$ROOT/task_03_session_key/_out/session_key.b64"
KEYS="$ROOT/task_06_rsa_keys/_out"
OUT="$ROOT/task_08_rsa_encrypt_session_key/_out"
mkdir -p "$OUT"
LOG="$OUT/rsa_encrypt_session_key.log"
exec > >(tee "$LOG") 2>&1

if [ ! -f "$KEY" ]; then
  bash "$ROOT/task_03_session_key/run.sh"
fi
if [ ! -f "$KEYS/private_2048.pem" ]; then
  bash "$ROOT/task_06_rsa_keys/run.sh"
fi

PRIVATE="$KEYS/private_2048.pem"
PUBLIC="$KEYS/public_2048.pem"
ENC_KEY="$OUT/session_key.b64.rsa.enc"
DEC_KEY="$OUT/session_key.b64.decrypted"

echo "# Шифрование сессионного ключа открытым RSA-ключом"
echo "Команда: openssl rsautl -encrypt -inkey $PUBLIC -pubin -in $KEY -out $ENC_KEY"
openssl rsautl -encrypt -inkey "$PUBLIC" -pubin \
  -in "$KEY" \
  -out "$ENC_KEY"

echo
echo "# Расшифрование сессионного ключа закрытым RSA-ключом"
echo "Команда: openssl rsautl -decrypt -inkey $PRIVATE -in $ENC_KEY -out $DEC_KEY"
openssl rsautl -decrypt -inkey "$PRIVATE" \
  -in "$ENC_KEY" \
  -out "$DEC_KEY"

if cmp -s "$KEY" "$DEC_KEY"; then
  echo "OK: расшифрованный сессионный ключ совпадает с исходным"
else
  echo "ERROR: сессионный ключ после RSA отличается"
  exit 1
fi

echo
ls -lh "$OUT"
echo
echo "Готово. Лог: $LOG"
