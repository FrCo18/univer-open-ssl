#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/task_06_rsa_keys/_out"
mkdir -p "$OUT"
LOG="$OUT/rsa_keys.log"
exec > >(tee "$LOG") 2>&1

echo "# Генерация RSA-ключей"
for bits in 1024 2048 4096; do
  private="$OUT/private_${bits}.pem"
  public="$OUT/public_${bits}.pem"
  echo "Команда: openssl genrsa -out $private $bits"
  openssl genrsa -out "$private" "$bits"
  echo "Команда: openssl rsa -in $private -pubout -out $public"
  openssl rsa -in "$private" -pubout -out "$public"
  echo "OK: создана пара RSA $bits бит"
  ls -lh "$private" "$public"
  echo
done

echo "# Краткая информация о ключе 2048 бит"
openssl rsa -in "$OUT/private_2048.pem" -text -noout | sed -n '1,35p'

echo
echo "Готово. Лог: $LOG"
