#!/usr/bin/env bash
set -euo pipefail
source "$(cd "$(dirname "$0")/.." && pwd)/scripts/common.sh"
TASK_DIR="$ROOT/task_06_certificate_config"
make_output_dir "$TASK_DIR"
mkdir -p "$ROOT/shared/cert"

#CSR — это Certificate Signing Request, то есть запрос на подпись сертификата.
 #Проще:
 #у меня есть закрытый ключ и открытый ключ;
 #я формирую специальный файл-запрос;
 #в нём содержатся данные о владельце и открытый ключ;
 #этот запрос потом подписывается и на его основе выпускается сертификат.

print_header "Задание 06. Создание конфигурационного файла openssl.cnf"

cat > "$TASK_DIR/output/openssl.cnf" <<'CNF'
[ req ]
default_bits       = 2048
default_md         = sha256
default_keyfile    = rootCA.key
distinguished_name = req_distinguished_name
req_extensions     = v3_req
prompt             = no

[ req_distinguished_name ]
C  = RU
ST = Kirovskaya
L  = Kirov
O  = Student Lab
OU = Information Security
CN = Nikita Borisov OpenSSL Lab
emailAddress = student@example.local

[ v3_req ]
subjectAltName = @alt_names
basicConstraints = CA:FALSE
keyUsage = digitalSignature, keyEncipherment
extendedKeyUsage = serverAuth, clientAuth

[ alt_names ]
DNS.1 = localhost
DNS.2 = openssl-lab.local
IP.1  = 127.0.0.1
CNF

cp "$TASK_DIR/output/openssl.cnf" "$ROOT/shared/cert/openssl.cnf"

echo

echo "Конфигурационный файл создан: shared/cert/openssl.cnf"

