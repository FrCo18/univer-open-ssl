#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/task_01_symmetric_password/_out"
mkdir -p "$OUT"
LOG="$OUT/symmetric_password_encrypt.log"
exec > >(tee "$LOG") 2>&1

PASSWORD="lab-password-123"
ALGORITHMS=(aes-256-cbc aria-256-cbc camellia-256-cbc)
FILES=(
  "$ROOT/samples/text-small.txt"
  "$ROOT/samples/data.csv"
  "$ROOT/samples/notes.json"
  "$ROOT/samples/binary-64kb.bin"
)

printf '%s\n' "$PASSWORD" > "$OUT/passphrase.txt"

echo "# Симметричное шифрование паролем"
echo "Пароль для учебной работы сохранён в $OUT/passphrase.txt"
echo

# Пример для запуска руками:
# openssl enc "-aes-256-cbc" \
# -salt -pbkdf2 -iter 100000 \
# -in "./samples/data.csv"  \
# -out "task_01_symmetric_password/_out/data.enc"  \
# -pass "pass:lab-password-123"

for file in "${FILES[@]}"; do
  base="$(basename "$file")"
  for alg in "${ALGORITHMS[@]}"; do
    encrypted="$OUT/${base}.${alg}.enc"
    echo "Команда: openssl enc -$alg -salt -pbkdf2 -iter 100000 -in $file -out $encrypted -pass pass:<password>"
    start_ns=$(date +%s%N)
    openssl enc "-$alg" -salt -pbkdf2 -iter 100000 \
      -in "$file" \
      -out "$encrypted" \
      -pass "pass:$PASSWORD"
    end_ns=$(date +%s%N)
    elapsed_ms=$(( (end_ns - start_ns) / 1000000 ))
    bytes=$(wc -c < "$file" | tr -d ' ')
    enc_bytes=$(wc -c < "$encrypted" | tr -d ' ')
    echo "OK: $base -> $(basename "$encrypted") | input=${bytes}B encrypted=${enc_bytes}B time=${elapsed_ms}ms"
    echo
  done
done

echo "# Итоговый список файлов"
ls -lh "$OUT"
echo
echo "Готово. Лог: $LOG"
