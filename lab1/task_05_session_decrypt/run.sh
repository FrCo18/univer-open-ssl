#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KEY="$ROOT/task_03_session_key/_out/session_key.b64"
RAW_KEY="$ROOT/task_03_session_key/_out/session_key.raw.bin"
DEP="$ROOT/task_04_session_encrypt/_out"
OUT="$ROOT/task_05_session_decrypt/_out"
mkdir -p "$OUT"
LOG="$OUT/session_decrypt.log"
exec > >(tee "$LOG") 2>&1

if [ ! -f "$KEY" ] || [ ! -f "$RAW_KEY" ]; then
  bash "$ROOT/task_03_session_key/run.sh"
fi
if ! compgen -G "$DEP/*.session.pass.enc" > /dev/null || ! compgen -G "$DEP/*.session.key.enc" > /dev/null; then
  bash "$ROOT/task_04_session_encrypt/run.sh"
fi

ALGORITHM="aes-256-cbc"
KEY_HEX="$(od -An -tx1 -v "$RAW_KEY" | tr -d ' \n')"
IV_HEX="$(sed -n 's/^IV для прямого шифрования (-K\/-iv): //p' "$DEP/session_encrypt.log" | tail -n 1)"
if [ -z "$IV_HEX" ]; then
  echo "Не удалось определить IV из $DEP/session_encrypt.log"
  exit 1
fi
FILES=(
  "$ROOT/samples/text-small.txt"
  "$ROOT/samples/binary-64kb.bin"
)

echo "# Расшифрование сессионным ключом"
echo "Алгоритм: $ALGORITHM"
echo "IV для прямого расшифрования (-K/-iv): $IV_HEX"
echo

for file in "${FILES[@]}"; do
  base="$(basename "$file")"
  encrypted="$DEP/${base}.session.pass.enc"
  decrypted="$OUT/${base}.session.pass.decrypted"
  direct_encrypted="$DEP/${base}.session.key.enc"
  direct_decrypted="$OUT/${base}.session.key.decrypted"

  echo "Команда: openssl enc -d -$ALGORITHM -pbkdf2 -iter 100000 -in $encrypted -out $decrypted -pass file:$KEY"
  openssl enc -d "-$ALGORITHM" -pbkdf2 -iter 100000 \
    -in "$encrypted" \
    -out "$decrypted" \
    -pass "file:$KEY"
  if cmp -s "$file" "$decrypted"; then
    echo "OK: $base после расшифрования через -pass совпадает с исходником"
  else
    echo "ERROR: $base после расшифрования через -pass отличается от исходника"
    exit 1
  fi
  echo

  echo "Команда: openssl enc -d -$ALGORITHM -in $direct_encrypted -out $direct_decrypted -K $KEY_HEX -iv $IV_HEX"
  openssl enc -d "-$ALGORITHM" \
    -in "$direct_encrypted" \
    -out "$direct_decrypted" \
    -K "$KEY_HEX" \
    -iv "$IV_HEX"
  if cmp -s "$file" "$direct_decrypted"; then
    echo "OK: $base после расшифрования через -K/-iv совпадает с исходником"
  else
    echo "ERROR: $base после расшифрования через -K/-iv отличается от исходника"
    exit 1
  fi
  echo
done

ls -lh "$OUT"
echo
echo "Готово. Лог: $LOG"
