#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/scripts/common.sh"
TASK_DIR="$ROOT/task_01_hashing"
make_output_dir "$TASK_DIR"

print_header "Задание 01. Вычисление ХЭШ разными алгоритмами"

FILE1="$ROOT/samples/plain_text.txt"
FILE2="$ROOT/samples/table.csv"
FILE3="$ROOT/samples/binary_sample.bin"

require_file "$FILE1"
require_file "$FILE2"
require_file "$FILE3"

{
  echo "Исходные файлы:"
  ls -lh "$FILE1" "$FILE2" "$FILE3"
  echo

  echo "--- SHA-256 обычный вывод ---"
  openssl dgst -sha256 "$FILE1"
  echo

  echo "--- SHA-256 с двоеточиями по байтам (-c) ---"
  openssl dgst -sha256 -c "$FILE1"
  echo

  echo "--- SHA-512 ---"
  openssl dgst -sha512 "$FILE1"
  echo

  echo "--- MD5, только для сравнения в учебной работе ---"
  openssl dgst -md5 "$FILE1"
  echo

  echo "--- RIPEMD-160 ---"
  openssl dgst -ripemd160 "$FILE2"
  echo

  echo "--- SHA-256 бинарного файла ---"
  openssl dgst -sha256 "$FILE3"
} | tee "$TASK_DIR/output/01_hashes_screen.txt"

openssl dgst -sha256 -out "$TASK_DIR/output/plain_text.sha256.txt" "$FILE1"
# -c разделяет байты через двоеточия
openssl dgst -sha256 -c -out "$TASK_DIR/output/plain_text.sha256_colon.txt" "$FILE1"
openssl dgst -sha512 -out "$TASK_DIR/output/plain_text.sha512.txt" "$FILE1"
openssl dgst -md5 -out "$TASK_DIR/output/plain_text.md5.txt" "$FILE1"
openssl dgst -ripemd160 -out "$TASK_DIR/output/table.ripemd160.txt" "$FILE2"

# Бинарная форма хэша: на экран её обычно неудобно выводить, поэтому показываем hex-представление в человекочитаемом виде.
# od делает бинарные байты читаемыми как hex;
# tr убирает разделители, чтобы получилась сплошная hex-строка.
openssl dgst -sha256 -binary "$FILE1" > "$TASK_DIR/output/plain_text.sha256.bin"
od -An -tx1 -v "$TASK_DIR/output/plain_text.sha256.bin" | tr -d " \n" | tee "$TASK_DIR/output/plain_text.sha256_binary_as_hex.txt"; echo

echo

echo "Файлы с хэшами записаны в $TASK_DIR/output"

