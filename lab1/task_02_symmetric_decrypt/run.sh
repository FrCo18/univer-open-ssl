#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEP="$ROOT/task_01_symmetric_password/_out"
OUT="$ROOT/task_02_symmetric_decrypt/_out"
mkdir -p "$OUT"
LOG="$OUT/symmetric_password_decrypt.log"
exec > >(tee "$LOG") 2>&1

if ! compgen -G "$DEP/*.enc" > /dev/null; then
  echo "Нет файлов из задания 1. Запускаю task_01_symmetric_password..."
  bash "$ROOT/task_01_symmetric_password/run.sh"
fi

PASSWORD="lab-password-123"
ALGORITHMS=(aes-256-cbc aria-256-cbc camellia-256-cbc)
FILES=(
  "$ROOT/samples/text-small.txt"
  "$ROOT/samples/data.csv"
  "$ROOT/samples/notes.json"
  "$ROOT/samples/binary-64kb.bin"
)

echo "# Расшифрование файлов"
for file in "${FILES[@]}"; do
  base="$(basename "$file")"
  for alg in "${ALGORITHMS[@]}"; do
    encrypted="$DEP/${base}.${alg}.enc"
    decrypted="$OUT/${base}.${alg}.decrypted"
    echo "Команда: openssl enc -d -$alg -pbkdf2 -iter 100000 -in $encrypted -out $decrypted -pass pass:<password>"
    openssl enc -d "-$alg" -pbkdf2 -iter 100000 \
      -in "$encrypted" \
      -out "$decrypted" \
      -pass "pass:$PASSWORD"
    if cmp -s "$file" "$decrypted"; then
      echo "OK: $base успешно расшифрован алгоритмом $alg"
    else
      echo "ERROR: $base отличается после расшифрования алгоритмом $alg"
      exit 1
    fi
    echo
  done
done

echo "# Итоговый список файлов"
ls -lh "$OUT"
echo
echo "Готово. Лог: $LOG"
