#!/usr/bin/env bash
set -euo pipefail

TASKS=(
  task_00_check_openssl
  task_01_hashing
  task_02_rsa_keys
  task_03_sign_file
  task_04_sign_hash
  task_05_transfer_and_verify
  task_06_certificate_config
  task_07_create_csr
  task_08_create_certificate
  task_09_inspect_certificate
  task_10_negative_check
)

for task in "${TASKS[@]}"; do
  echo
  echo "### Запуск $task"
  bash "$task/run.sh"
done

echo

echo "Готово. Результаты лежат в папках task_*/output и shared/."
echo "Для отчёта делай скриншоты терминала и файлов из output."
