#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

tasks=(
  task_00_check_openssl
  task_01_symmetric_password
  task_02_symmetric_decrypt
  task_03_session_key
  task_04_session_encrypt
  task_05_session_decrypt
  task_06_rsa_keys
  task_07_rsa_direct_test
  task_08_rsa_encrypt_session_key
  task_09_full_hybrid_procedure
  task_10_hash_and_signature
)

for task in "${tasks[@]}"; do
  echo
  echo "============================================================"
  echo "RUN: $task"
  echo "============================================================"
  bash "$ROOT/$task/run.sh"
done

echo
echo "Все задания выполнены. Результаты лежат в task_*/_out"
