#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/task_03_session_key/_out"
mkdir -p "$OUT"
LOG="$OUT/session_key.log"
exec > >(tee "$LOG") 2>&1

KEY="$OUT/session_key.b64"
RAW="$OUT/session_key.raw.bin"

echo "# Генерация сессионного ключа"
echo "Команда: openssl rand -base64 -out $KEY 32"
openssl rand -base64 -out "$KEY" 32

echo "Команда: openssl rand -out $RAW 32"
openssl rand -out "$RAW" 32

echo
echo "# Сессионный ключ в base64"
cat "$KEY"

echo
echo "# Сырой ключ в hex-виде"
od -An -tx1 "$RAW" | head

echo
ls -lh "$OUT"
echo
echo "Готово. Лог: $LOG"
