# Отчёт по лабораторной работе

## Тема

Криптографическая библиотека OpenSSL: хэш-функции, цифровая подпись и цифровой сертификат.

## Цель работы

Приобрести практические навыки использования криптографической библиотеки OpenSSL для вычисления хэшей, создания и проверки цифровой подписи, а также создания запроса на сертификат и самого сертификата.

## Среда выполнения

Работа выполнена на macOS с использованием Docker-контейнера.

Внутри контейнера используется Linux и установленная библиотека OpenSSL.

Команды запуска:

```bash
make build
make run
```

## 1. Проверка работоспособности OpenSSL

Команды:

```bash
openssl version -a
openssl list -digest-commands
openssl list -cipher-commands
openssl speed -seconds 1 sha256 aes-256-cbc rsa2048
```

Скриншот: вставить вывод терминала.

Пояснение: команда `openssl version -a` показывает версию OpenSSL, команды `openssl list` выводят доступные алгоритмы, а `openssl speed` тестирует скорость выполнения алгоритмов.

## 2. Вычисление ХЭШ разными алгоритмами

Команды:

```bash
openssl dgst -sha256 samples/plain_text.txt
openssl dgst -sha256 -c samples/plain_text.txt
openssl dgst -sha512 samples/plain_text.txt
openssl dgst -md5 samples/plain_text.txt
openssl dgst -ripemd160 samples/table.csv
```

Скриншот: вставить вывод `task_01_hashing`.

Пояснение: хэш — это контрольная сумма файла. При изменении содержимого файла хэш изменяется, поэтому хэш используют для проверки целостности.

## 3. Генерация ключей RSA

Команды:

```bash
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out private.pem
openssl rsa -in private.pem -pubout -out public.pem
```

Скриншот: показать создание файлов `private.pem` и `public.pem`.

Пояснение: закрытый ключ используется для создания цифровой подписи, открытый ключ используется для проверки подписи.

## 4. Подписывание файла цифровой подписью

Команда:

```bash
openssl dgst -sha256 -sign private.pem -out plain_text.signature.bin plain_text.txt
```

Проверка:

```bash
openssl dgst -sha256 -verify public.pem -signature plain_text.signature.bin plain_text.txt
```

Скриншот: результат `Verified OK` или `Verification OK`.

Пояснение: цифровая подпись подтверждает, что файл был подписан владельцем закрытого ключа и после подписи не изменялся.

## 5. Подписывание контрольной суммы

Команды:

```bash
openssl dgst -sha256 -r plain_text.txt > plain_text.sha256.txt
openssl dgst -sha256 -sign private.pem -out plain_text.sha256.signature.bin plain_text.sha256.txt
openssl dgst -sha256 -verify public.pem -signature plain_text.sha256.signature.bin plain_text.sha256.txt
```

Скриншот: показать файл с хэшем и успешную проверку подписи.

Пояснение: можно подписывать не только исходный файл, но и файл с его контрольной суммой.

## 6. Передача файла и проверка на другом рабочем месте

В проекте это имитируется папками:

```text
task_05_transfer_and_verify/sender_a
task_05_transfer_and_verify/transfer_package
task_05_transfer_and_verify/receiver_b
```

На стороне получателя выполняются проверки:

```bash
openssl dgst -sha256 -r plain_text.txt > plain_text.recomputed.sha256.txt
diff -u plain_text.sha256.txt plain_text.recomputed.sha256.txt
openssl dgst -sha256 -verify public.pem -signature plain_text.signature.bin plain_text.txt
openssl dgst -sha256 -verify public.pem -signature plain_text.sha256.signature.bin plain_text.sha256.txt
```

Скриншот: успешная проверка целостности и подписи.

## 7. Создание конфигурационного файла

Файл:

```text
shared/cert/openssl.cnf
```

Скриншот: показать содержимое файла.

Пояснение: конфигурационный файл содержит параметры для запроса сертификата: страну, область, город, организацию, подразделение, CN и e-mail.

## 8. Создание запроса на сертификат CSR

Команды:

```bash
openssl genrsa -out rootCA.key 2048
openssl req -new -key rootCA.key -out zapros.csr -config openssl.cnf
openssl req -in zapros.csr -noout -text
```

Скриншот: показать создание `zapros.csr` и его просмотр.

Пояснение: CSR — это запрос на выпуск сертификата. В нём содержится открытый ключ и сведения о владельце сертификата.

## 9. Создание сертификата

Команда:

```bash
openssl x509 -req -days 365 -in zapros.csr -signkey rootCA.key -out certificate.pem
```

В проекте также используются расширения из конфигурационного файла:

```bash
-extfile openssl.cnf -extensions v3_req
```

Скриншот: показать создание `certificate.pem` / `certificate.crt`.

## 10. Просмотр сертификата

Команды:

```bash
openssl x509 -in certificate.pem -noout -text
openssl x509 -in certificate.pem -noout -subject -issuer -dates -fingerprint -sha256
```

Скриншот: вставить вывод сертификата.

## 11. Проверка реакции на изменение файла

В задании `task_10_negative_check` файл сначала подписывается, затем изменяется. После изменения проверка подписи должна завершиться ошибкой.

Ожидаемый результат:

```text
Verified OK
Verification failure
```

Пояснение: если файл изменён после создания подписи, подпись больше не соответствует содержимому файла.

## Вывод

В ходе лабораторной работы были изучены команды OpenSSL для вычисления хэшей, создания и проверки цифровой подписи, генерации RSA-ключей, создания конфигурационного файла, CSR-запроса и самоподписанного сертификата X.509. Работа показала, что хэш позволяет проверять целостность данных, цифровая подпись подтверждает подлинность и неизменность файла, а сертификат связывает открытый ключ с информацией о владельце.
