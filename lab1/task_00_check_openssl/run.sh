#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
echo "Переменная ROOT"
echo $ROOT

OUT="$ROOT/task_00_check_openssl/_out"
echo "Переменная OUT"
echo $OUT
mkdir -p "$OUT"

LOG="$OUT/check_openssl.log"
# очистка файла
: > "$LOG"

# запись в лог файл
exec > >(tee "$LOG") 2>&1

echo "# Версия OpenSSL"
openssl version -a

echo
echo "# Список доступных симметричных алгоритмов enc"
openssl enc -list | sed -n '1,120p'

echo
echo "# Список cipher-algorithms"
openssl list -cipher-algorithms | sed -n '1,120p'

echo
echo "# Тест скорости: AES и RSA"
openssl speed -seconds 1 aes-128-cbc aes-256-cbc rsa2048

echo
echo "Готово. Лог: $LOG"
