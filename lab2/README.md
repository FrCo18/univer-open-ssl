# Лабораторная работа OpenSSL через Docker

Тема: **хэш-функции, цифровая подпись, проверка подлинности, CSR и сертификат X.509**.

Проект сделан так, чтобы не настраивать Windows и не ставить OpenSSL вручную. Всё выполняется внутри Docker-контейнера с Linux и OpenSSL.

## Что нужно установить на macOS

Нужен только Docker Desktop.

Проверка:

```bash
docker --version
docker compose version
```

## Быстрый запуск всей лабораторной

```bash
cd openssl-docker-lab-hash-sign-cert
make build
make run
```

После запуска результаты появятся в папках:

```text
task_*/output/
shared/keys/
shared/cert/
```

## Интерактивный режим

Чтобы зайти внутрь контейнера и выполнять команды руками:

```bash
make shell
```

Дальше можно запускать отдельные задания:

```bash
bash task_00_check_openssl/run.sh
bash task_01_hashing/run.sh
bash task_02_rsa_keys/run.sh
bash task_03_sign_file/run.sh
bash task_04_sign_hash/run.sh
bash task_05_transfer_and_verify/run.sh
bash task_06_certificate_config/run.sh
bash task_07_create_csr/run.sh
bash task_08_create_certificate/run.sh
bash task_09_inspect_certificate/run.sh
bash task_10_negative_check/run.sh
```

## Структура проекта

```text
.
├── Dockerfile
├── docker-compose.yml
├── Makefile
├── run_all.sh
├── samples/                         # исходные файлы для хэша и подписи
├── shared/                          # общие файлы между заданиями
│   ├── keys/                        # RSA-ключи для подписи
│   └── cert/                        # openssl.cnf, CSR, сертификат
├── task_00_check_openssl/           # проверка OpenSSL, алгоритмов и speed
├── task_01_hashing/                 # хэши разными алгоритмами
├── task_02_rsa_keys/                # RSA private/public key
├── task_03_sign_file/               # подпись исходного файла
├── task_04_sign_hash/               # подпись контрольной суммы
├── task_05_transfer_and_verify/     # имитация передачи соседу и проверка
├── task_06_certificate_config/      # создание openssl.cnf
├── task_07_create_csr/              # создание CSR-запроса
├── task_08_create_certificate/      # создание сертификата
├── task_09_inspect_certificate/     # просмотр сертификата
└── task_10_negative_check/          # проверка, что изменение файла ломает подпись
```

## Что соответствует пунктам методички

| Пункт работы | Где выполнено |
|---|---|
| Проверить работу OpenSSL, вывести алгоритмы и speed | `task_00_check_openssl` |
| Вычислить ХЭШ файла разными алгоритмами | `task_01_hashing` |
| Вывести ХЭШ на экран и в файл | `task_01_hashing/output` |
| Подписать файл цифровой подписью | `task_03_sign_file` |
| Подписать контрольную сумму файла | `task_04_sign_hash` |
| Передать файл, хэш и подписи на соседнее рабочее место | `task_05_transfer_and_verify` |
| Проверить подлинность файла и хэша | `task_05_transfer_and_verify` |
| Создать конфигурационный файл | `task_06_certificate_config` |
| Создать запрос на сертификат | `task_07_create_csr` |
| Создать сертификат | `task_08_create_certificate` |
| Посмотреть содержимое сертификата | `task_09_inspect_certificate` |

## Что говорить на защите

Работа выполнена в контейнеризированной среде Docker. Это не меняет сути лабораторной, потому что OpenSSL является кроссплатформенной консольной библиотекой. В методичке требуется показать практическое использование команд OpenSSL: вычисление хэшей, создание цифровой подписи, проверку подписи, создание конфигурационного файла, CSR и сертификата. Все эти действия выполняются теми же командами, только не в Windows CMD, а в Linux shell внутри Docker.

## Почему некоторые команды отличаются от методички

В старых методичках часто встречаются команды вида:

```bash
openssl list-message-digest-commands
openssl md5 -c -out hash.bin file
```

В современных версиях OpenSSL корректнее использовать:

```bash
openssl list -digest-commands
openssl dgst -md5 -c -out hash.bin file
```

Смысл тот же: первая команда показывает доступные алгоритмы хэширования, вторая вычисляет хэш файла.

Также в работе используется RSA 2048 бит вместо 1024 бит. 1024 бит оставлен во многих старых примерах, но для современных демонстраций лучше использовать 2048 бит.

## Очистка результатов

```bash
make clean
```

Полная очистка контейнера:

```bash
make reset
```
