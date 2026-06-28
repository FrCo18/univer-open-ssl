#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
KEYS="$ROOT/task_06_rsa_keys/_out"
OUT="$ROOT/task_07_rsa_direct_test/_out"
mkdir -p "$OUT"
LOG="$OUT/rsa_direct_test.log"
exec > >(tee "$LOG") 2>&1

if [ ! -f "$KEYS/private_2048.pem" ]; then
  bash "$ROOT/task_06_rsa_keys/run.sh"
fi

PRIVATE="$KEYS/private_2048.pem"
PUBLIC="$KEYS/public_2048.pem"
TINY="$OUT/tiny_message.txt"
LARGE="$OUT/too_large_for_rsa.bin"

echo "Hello RSA. This message is intentionally small." > "$TINY"
# взять первые 1024 байта
head -c 1024 /dev/urandom > "$LARGE"

echo "# RSA: шифрование маленького сообщения открытым ключом"
echo "Команда: openssl rsautl -encrypt -inkey $PUBLIC -pubin -in $TINY -out $OUT/tiny_message.rsa.enc"
openssl rsautl -encrypt -inkey "$PUBLIC" -pubin \
  -in "$TINY" \
  -out "$OUT/tiny_message.rsa.enc"

echo "Команда: openssl rsautl -decrypt -inkey $PRIVATE -in $OUT/tiny_message.rsa.enc -out $OUT/tiny_message.decrypted.txt"
openssl rsautl -decrypt -inkey "$PRIVATE" \
  -in "$OUT/tiny_message.rsa.enc" \
  -out "$OUT/tiny_message.decrypted.txt"

if cmp -s "$TINY" "$OUT/tiny_message.decrypted.txt"; then
  echo "OK: маленькое сообщение RSA расшифровано правильно"
else
  echo "ERROR: маленькое сообщение после RSA отличается"
  exit 1
fi

echo
echo "# RSA: попытка зашифровать большой файл напрямую"
echo "Команда: openssl rsautl -encrypt -inkey $PUBLIC -pubin -in $LARGE -out $OUT/large.rsa.enc"
set +e
openssl rsautl -encrypt -inkey "$PUBLIC" -pubin \
  -in "$LARGE" \
  -out "$OUT/large.rsa.enc" \
  > "$OUT/large_rsa_stdout.txt" 2> "$OUT/large_rsa_error.txt"
rc=$?
set -e
if [ "$rc" -ne 0 ]; then
  echo "Ожидаемый результат: большой файл напрямую RSA не зашифровался. Код ошибки: $rc"
  echo "Текст ошибки:"
  cat "$OUT/large_rsa_error.txt"
else
  echo "Неожиданно большой файл зашифровался. Проверьте размер входного файла и ключа."
fi

echo
echo "# Подпись закрытым ключом и проверка открытым ключом"
echo "Команда: openssl rsautl -sign -inkey $PRIVATE -in $TINY -out $OUT/tiny_message.sign"
openssl rsautl -sign -inkey "$PRIVATE" \
  -in "$TINY" \
  -out "$OUT/tiny_message.sign"

echo "Команда: openssl rsautl -verify -inkey $PUBLIC -pubin -in $OUT/tiny_message.sign -out $OUT/tiny_message.verified.txt"
openssl rsautl -verify -inkey "$PUBLIC" -pubin \
  -in "$OUT/tiny_message.sign" \
  -out "$OUT/tiny_message.verified.txt"

if cmp -s "$TINY" "$OUT/tiny_message.verified.txt"; then
  echo "OK: данные, подписанные закрытым ключом, проверены открытым ключом"
else
  echo "ERROR: проверка подписи через rsautl дала другой результат"
  exit 1
fi

echo
echo "Вывод: RSA подходит для маленьких данных, например для шифрования сессионного ключа, но не для больших файлов напрямую."
ls -lh "$OUT"
echo
echo "Готово. Лог: $LOG"
