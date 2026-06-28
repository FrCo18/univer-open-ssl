# Шпаргалка команд OpenSSL для отчёта

## Проверка OpenSSL

```bash
openssl version -a
openssl list -digest-commands
openssl list -cipher-commands
openssl ciphers HIGH
openssl speed -seconds 1 sha256 aes-256-cbc rsa2048
```

## Вычисление хэша

```bash
openssl dgst -sha256 samples/plain_text.txt
openssl dgst -sha256 -c samples/plain_text.txt
openssl dgst -sha512 samples/plain_text.txt
openssl dgst -md5 samples/plain_text.txt
openssl dgst -ripemd160 samples/table.csv
```

Запись результата в файл:

```bash
openssl dgst -sha256 -out task_01_hashing/output/plain_text.sha256.txt samples/plain_text.txt
```

Бинарная форма хэша:

```bash
openssl dgst -sha256 -binary samples/plain_text.txt > task_01_hashing/output/plain_text.sha256.bin
od -An -tx1 -v task_01_hashing/output/plain_text.sha256.bin | tr -d " \n"
```

## Генерация RSA-ключей

Современный вариант:

```bash
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out shared/keys/private.pem
openssl rsa -in shared/keys/private.pem -pubout -out shared/keys/public.pem
```

Близко к старой методичке:

```bash
openssl genrsa -out private.key 2048
openssl rsa -in private.key -pubout -out public.pem
```

## Подпись файла

```bash
openssl dgst -sha256 \
  -sign shared/keys/private.pem \
  -out task_03_sign_file/output/plain_text.signature.bin \
  samples/plain_text.txt
```

## Проверка подписи файла

```bash
openssl dgst -sha256 \
  -verify shared/keys/public.pem \
  -signature task_03_sign_file/output/plain_text.signature.bin \
  samples/plain_text.txt
```

Успешный результат:

```text
Verified OK
```

или в некоторых версиях:

```text
Verification OK
```

## Подпись контрольной суммы

```bash
openssl dgst -sha256 -r samples/plain_text.txt > task_04_sign_hash/output/plain_text.sha256.txt
openssl dgst -sha256 -sign shared/keys/private.pem \
  -out task_04_sign_hash/output/plain_text.sha256.signature.bin \
  task_04_sign_hash/output/plain_text.sha256.txt
```

Проверка подписи контрольной суммы:

```bash
openssl dgst -sha256 \
  -verify shared/keys/public.pem \
  -signature task_04_sign_hash/output/plain_text.sha256.signature.bin \
  task_04_sign_hash/output/plain_text.sha256.txt
```

## Создание конфигурационного файла

Файл создаётся в:

```text
shared/cert/openssl.cnf
```

Ключевые поля:

```ini
[ req ]
default_bits       = 2048
default_md         = sha256
distinguished_name = req_distinguished_name
prompt             = no

[ req_distinguished_name ]
C  = RU
ST = Kirovskaya
L  = Kirov
O  = Student Lab
OU = Information Security
CN = Nikita Borisov OpenSSL Lab
emailAddress = student@example.local
```

## Создание CSR

```bash
openssl genrsa -out shared/cert/rootCA.key 2048
openssl req -new \
  -key shared/cert/rootCA.key \
  -out shared/cert/zapros.csr \
  -config shared/cert/openssl.cnf
```

Просмотр CSR:

```bash
openssl req -in shared/cert/zapros.csr -noout -text
```

## Создание сертификата

```bash
openssl x509 -req \
  -days 365 \
  -in shared/cert/zapros.csr \
  -signkey shared/cert/rootCA.key \
  -out shared/cert/certificate.pem \
  -extfile shared/cert/openssl.cnf \
  -extensions v3_req
```

Просмотр сертификата:

```bash
openssl x509 -in shared/cert/certificate.pem -noout -text
openssl x509 -in shared/cert/certificate.pem -noout -subject -issuer -dates -fingerprint -sha256
```
