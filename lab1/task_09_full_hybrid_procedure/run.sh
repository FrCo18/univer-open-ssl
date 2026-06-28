#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/task_09_full_hybrid_procedure/_out"
A="$OUT/workplace_a_sender"
B="$OUT/workplace_b_receiver"
TRANSFER="$OUT/transfer_package"
mkdir -p "$A" "$B" "$TRANSFER"
LOG="$OUT/full_hybrid_procedure.log"
exec > >(tee "$LOG") 2>&1

ALGORITHM="aes-256-cbc"
SOURCE="$ROOT/samples/notes.json"

echo "# 1. Получатель B генерирует пару RSA-ключей"
echo "Команда: openssl genrsa -out $B/b_private.pem 2048"
openssl genrsa -out "$B/b_private.pem" 2048
echo "Команда: openssl rsa -in $B/b_private.pem -pubout -out $B/b_public.pem"
openssl rsa -in "$B/b_private.pem" -pubout -out "$B/b_public.pem"

echo
echo "# 2. Получатель B передаёт открытый ключ отправителю A"
cp "$B/b_public.pem" "$A/b_public_received.pem"
ls -lh "$A/b_public_received.pem"

echo
echo "# 3. Отправитель A генерирует сессионный ключ"
echo "Команда: openssl rand -base64 -out $A/session_key_for_file.b64 32"
openssl rand -base64 -out "$A/session_key_for_file.b64" 32

echo
echo "# 4. Отправитель A шифрует файл симметричным алгоритмом"
echo "Команда: openssl enc -$ALGORITHM -salt -pbkdf2 -iter 100000 -in $SOURCE -out $A/notes.json.enc -pass file:$A/session_key_for_file.b64"
openssl enc "-$ALGORITHM" -salt -pbkdf2 -iter 100000 \
  -in "$SOURCE" \
  -out "$A/notes.json.enc" \
  -pass "file:$A/session_key_for_file.b64"

echo
echo "# 5. Отправитель A шифрует сессионный ключ открытым RSA-ключом получателя B"
echo "Команда: openssl rsautl -encrypt -inkey $A/b_public_received.pem -pubin -in $A/session_key_for_file.b64 -out $A/session_key_for_file.b64.rsa.enc"
openssl rsautl -encrypt -inkey "$A/b_public_received.pem" -pubin \
  -in "$A/session_key_for_file.b64" \
  -out "$A/session_key_for_file.b64.rsa.enc"

echo
echo "# 6. Отправитель A передаёт получателю B пакет: файл + зашифрованный ключ + название алгоритма"
cp "$A/notes.json.enc" "$TRANSFER/notes.json.enc"
cp "$A/session_key_for_file.b64.rsa.enc" "$TRANSFER/session_key_for_file.b64.rsa.enc"
echo "$ALGORITHM" > "$TRANSFER/algorithm.txt"
ls -lh "$TRANSFER"

echo
echo "# 7. Получатель B расшифровывает сессионный ключ своим закрытым RSA-ключом"
cp "$TRANSFER/session_key_for_file.b64.rsa.enc" "$B/session_key_for_file.b64.rsa.enc"
echo "Команда: openssl rsautl -decrypt -inkey $B/b_private.pem -in $B/session_key_for_file.b64.rsa.enc -out $B/session_key_for_file.decrypted.b64"
openssl rsautl -decrypt -inkey "$B/b_private.pem" \
  -in "$B/session_key_for_file.b64.rsa.enc" \
  -out "$B/session_key_for_file.decrypted.b64"

echo
echo "# 8. Получатель B расшифровывает файл сессионным ключом"
cp "$TRANSFER/notes.json.enc" "$B/notes.json.enc"
echo "Команда: openssl enc -d -$ALGORITHM -pbkdf2 -iter 100000 -in $B/notes.json.enc -out $B/notes.decrypted.json -pass file:$B/session_key_for_file.decrypted.b64"
openssl enc -d "-$ALGORITHM" -pbkdf2 -iter 100000 \
  -in "$B/notes.json.enc" \
  -out "$B/notes.decrypted.json" \
  -pass "file:$B/session_key_for_file.decrypted.b64"

echo
echo "# 9. Проверка результата"
if cmp -s "$SOURCE" "$B/notes.decrypted.json"; then
  echo "OK: получатель B успешно восстановил исходный файл"
else
  echo "ERROR: файл после гибридной процедуры отличается"
  exit 1
fi

echo
echo "# Итоговая структура"
find "$OUT" -maxdepth 2 -type f -print | sort
echo
echo "Готово. Лог: $LOG"
