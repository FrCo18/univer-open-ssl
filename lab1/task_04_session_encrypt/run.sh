#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KEY="$ROOT/task_03_session_key/_out/session_key.b64"
RAW_KEY="$ROOT/task_03_session_key/_out/session_key.raw.bin"
OUT="$ROOT/task_04_session_encrypt/_out"
mkdir -p "$OUT"
LOG="$OUT/session_encrypt.log"
exec > >(tee "$LOG") 2>&1

if [ ! -f "$KEY" ] || [ ! -f "$RAW_KEY" ]; then
  echo "Сессионный ключ не найден. Запускаю task_03_session_key..."
  bash "$ROOT/task_03_session_key/run.sh"
fi

ALGORITHM="aes-256-cbc"
IV_HEX="$(openssl rand -hex 16)"
KEY_HEX="$(od -An -tx1 -v "$RAW_KEY" | tr -d ' \n')"
FILES=(
  "$ROOT/samples/text-small.txt"
  "$ROOT/samples/binary-64kb.bin"
)

echo "# Шифрование сессионным ключом"
echo "Ключ: $KEY"
echo "Сырой ключ: $RAW_KEY"
echo "Алгоритм: $ALGORITHM"
echo "IV для прямого шифрования (-K/-iv): $IV_HEX"
echo

for file in "${FILES[@]}"; do
  base="$(basename "$file")"
  encrypted="$OUT/${base}.session.pass.enc"
  direct_encrypted="$OUT/${base}.session.key.enc"

  echo "Команда: openssl enc -$ALGORITHM -salt -pbkdf2 -iter 100000 -in $file -out $encrypted -pass file:$KEY"
  openssl enc "-$ALGORITHM" -salt -pbkdf2 -iter 100000 \
    -in "$file" \
    -out "$encrypted" \
    -pass "file:$KEY"
  echo "OK: $base -> $(basename "$encrypted")"
  echo

  echo "Команда: openssl enc -$ALGORITHM -in $file -out $direct_encrypted -K $KEY_HEX -iv $IV_HEX"
  openssl enc "-$ALGORITHM" \
    -in "$file" \
    -out "$direct_encrypted" \
    -K "$KEY_HEX" \
    -iv "$IV_HEX"
  echo "OK: $base -> $(basename "$direct_encrypted")"
  echo
done

ls -lh "$OUT"
echo
echo "Готово. Лог: $LOG"
