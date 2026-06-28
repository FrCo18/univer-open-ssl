#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/scripts/common.sh"
TASK_DIR="$ROOT/task_05_transfer_and_verify"
make_output_dir "$TASK_DIR"

print_header "Задание 05. Имитация передачи на соседнее рабочее место и проверка"

PRIVATE_KEY="$ROOT/shared/keys/private.pem"
PUBLIC_KEY="$ROOT/shared/keys/public.pem"
FILE_SOURCE="$ROOT/samples/plain_text.txt"

if [[ ! -f "$PRIVATE_KEY" || ! -f "$PUBLIC_KEY" ]]; then
  echo "Ключей ещё нет, запускаю task_02_rsa_keys..."
  bash "$ROOT/task_02_rsa_keys/run.sh"
fi

rm -rf "$TASK_DIR/sender_a" "$TASK_DIR/transfer_package" "$TASK_DIR/receiver_b"
mkdir -p "$TASK_DIR/sender_a" "$TASK_DIR/transfer_package" "$TASK_DIR/receiver_b"

# Рабочее место A: готовит файл, хэш и подписи.
cp "$FILE_SOURCE" "$TASK_DIR/sender_a/plain_text.txt"
cp "$PUBLIC_KEY" "$TASK_DIR/sender_a/public.pem"

(
  cd "$TASK_DIR/sender_a"
  openssl dgst -sha256 -r plain_text.txt > plain_text.sha256.txt
  openssl dgst -sha256 -sign "$PRIVATE_KEY" -out plain_text.signature.bin plain_text.txt
  openssl dgst -sha256 -sign "$PRIVATE_KEY" -out plain_text.sha256.signature.bin plain_text.sha256.txt
  printf 'Алгоритм подписи: RSA + SHA-256\nАлгоритм хэша: SHA-256\n' > algorithm_info.txt
)

# Условная передача: копируем только то, что должен получить сосед.
cp "$TASK_DIR/sender_a/plain_text.txt" "$TASK_DIR/transfer_package/"
cp "$TASK_DIR/sender_a/plain_text.sha256.txt" "$TASK_DIR/transfer_package/"
cp "$TASK_DIR/sender_a/plain_text.signature.bin" "$TASK_DIR/transfer_package/"
cp "$TASK_DIR/sender_a/plain_text.sha256.signature.bin" "$TASK_DIR/transfer_package/"
cp "$TASK_DIR/sender_a/public.pem" "$TASK_DIR/transfer_package/"
cp "$TASK_DIR/sender_a/algorithm_info.txt" "$TASK_DIR/transfer_package/"

cp -R "$TASK_DIR/transfer_package/." "$TASK_DIR/receiver_b/"

# Рабочее место B: проверяет целостность и подписи.
(
  cd "$TASK_DIR/receiver_b"
  echo "--- Полученные файлы ---"
  ls -lh
  echo

  echo "--- Проверка целостности: пересчёт SHA-256 и сравнение с полученным хэшем ---"
  openssl dgst -sha256 -r plain_text.txt > plain_text.recomputed.sha256.txt
  diff -u plain_text.sha256.txt plain_text.recomputed.sha256.txt
  echo "Хэш совпал: файл не изменён"
  echo

  echo "--- Проверка подписи исходного файла ---"
  openssl dgst -sha256 -verify public.pem -signature plain_text.signature.bin plain_text.txt
  echo

  echo "--- Проверка подписи файла с контрольной суммой ---"
  openssl dgst -sha256 -verify public.pem -signature plain_text.sha256.signature.bin plain_text.sha256.txt
) | tee "$TASK_DIR/output/receiver_verification.txt"

echo

echo "Имитация передачи выполнена. См. sender_a, transfer_package и receiver_b."

