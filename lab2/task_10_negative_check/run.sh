#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/scripts/common.sh"
TASK_DIR="$ROOT/task_10_negative_check"
make_output_dir "$TASK_DIR"

print_header "Задание 10. Демонстрация ошибки при изменении подписанного файла"

PUBLIC_KEY="$ROOT/shared/keys/public.pem"
PRIVATE_KEY="$ROOT/shared/keys/private.pem"
ORIGINAL="$ROOT/samples/plain_text.txt"
SIGNATURE="$TASK_DIR/output/original.signature.bin"
BROKEN="$TASK_DIR/output/plain_text_modified.txt"

if [[ ! -f "$PUBLIC_KEY" || ! -f "$PRIVATE_KEY" ]]; then
  bash "$ROOT/task_02_rsa_keys/run.sh"
fi

cp "$ORIGINAL" "$BROKEN"
openssl dgst -sha256 -sign "$PRIVATE_KEY" -out "$SIGNATURE" "$ORIGINAL"

echo "Проверка оригинального файла:" | tee "$TASK_DIR/output/negative_check.txt"
openssl dgst -sha256 -verify "$PUBLIC_KEY" -signature "$SIGNATURE" "$ORIGINAL" | tee -a "$TASK_DIR/output/negative_check.txt"

echo "" | tee -a "$TASK_DIR/output/negative_check.txt"
echo "Меняем файл после подписи..." | tee -a "$TASK_DIR/output/negative_check.txt"
echo "Эта строка добавлена после создания подписи." >> "$BROKEN"

echo "Проверка изменённого файла:" | tee -a "$TASK_DIR/output/negative_check.txt"
set +e
openssl dgst -sha256 -verify "$PUBLIC_KEY" -signature "$SIGNATURE" "$BROKEN" >> "$TASK_DIR/output/negative_check.txt" 2>&1
# сохраняем код возврата последней выполненной команды shell
STATUS=$?
set -e

cat "$TASK_DIR/output/negative_check.txt"

if [[ "$STATUS" -eq 0 ]]; then
  echo "Ошибка: изменённый файл неожиданно прошёл проверку." >&2
  exit 1
else
  echo
  echo "Ожидаемый результат: изменённый файл не прошёл проверку подписи."
fi


