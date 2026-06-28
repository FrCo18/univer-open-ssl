# Лабораторная работа: OpenSSL в Docker

Этот проект нужен, чтобы выполнить лабораторную по OpenSSL на macOS без настройки Windows.
Внутри Docker-контейнера запускается Linux + OpenSSL, а все результаты сохраняются в папках заданий.

## Что получится показать преподавателю

После запуска в каждой папке `task_*` появится каталог `_out` с:

- файлами, которые были зашифрованы и расшифрованы;
- RSA-ключами;
- сессионными ключами;
- логами выполнения команд;
- результатами сравнения исходных и расшифрованных файлов.

Скриншоты для отчёта удобно делать прямо из терминала после запуска конкретного задания.

## Быстрый запуск на macOS

Нужен установленный Docker Desktop.

```bash
cd openssl-docker-lab
make build
make run
```

Если хочется выполнять задания по одному:

```bash
make shell
bash task_00_check_openssl/run.sh
bash task_01_symmetric_password/run.sh
bash task_02_symmetric_decrypt/run.sh
bash task_03_session_key/run.sh
bash task_04_session_encrypt/run.sh
bash task_05_session_decrypt/run.sh
bash task_06_rsa_keys/run.sh
bash task_07_rsa_direct_test/run.sh
bash task_08_rsa_encrypt_session_key/run.sh
bash task_09_full_hybrid_procedure/run.sh
bash task_10_hash_and_signature/run.sh
```

## Как почистить результаты

```bash
make clean
```

## Структура проекта

```text
openssl-docker-lab/
├── Dockerfile
├── docker-compose.yml
├── Makefile
├── README.md
├── REPORT_TEMPLATE.md
├── samples/                         # исходные тестовые файлы
├── bin/run-all.sh                    # запуск всех заданий
├── task_00_check_openssl/            # версия, алгоритмы, speed
├── task_01_symmetric_password/       # симметричное шифрование паролем
├── task_02_symmetric_decrypt/        # расшифровка после задания 1
├── task_03_session_key/              # генерация сессионного ключа
├── task_04_session_encrypt/          # шифрование сессионным ключом
├── task_05_session_decrypt/          # расшифровка сессионным ключом
├── task_06_rsa_keys/                 # генерация RSA-ключей
├── task_07_rsa_direct_test/          # прямое RSA-шифрование и ограничение размера
├── task_08_rsa_encrypt_session_key/  # шифрование сессионного ключа RSA
├── task_09_full_hybrid_procedure/    # полная гибридная процедура
└── task_10_hash_and_signature/       # хэш и электронная подпись, доп. часть
```

## Важное пояснение для защиты

OpenSSL работает не только в Windows. В этой работе важна не операционная система, а выполнение команд OpenSSL:

- `openssl enc` — симметричное шифрование и расшифрование;
- `openssl rand` — генерация случайного сессионного ключа;
- `openssl genrsa` и `openssl rsa -pubout` — генерация RSA-ключей;
- `openssl rsautl` — шифрование/расшифровка маленьких данных RSA;
- `openssl dgst` — хэширование и цифровая подпись.

В OpenSSL 3 команда `rsautl` считается устаревшей, но она оставлена здесь специально, потому что в методичке используется именно она.
Для современных проектов вместо неё обычно используют `pkeyutl`, но для лабораторной логичнее сохранить команды, близкие к заданию.

## Как делать скриншоты

Для каждого задания можно выполнить:

```bash
make shell
bash task_XX_name/run.sh
```

После выполнения сфотографировать/заскринить терминал и папку `_out`.
В отчёт вставлять не весь лог целиком, а ключевые команды и результат: `OK`, список файлов, размеры ключей, ошибку RSA для большого файла.

## Пароли и ключи

В лабораторной используются учебные значения:

- пароль для симметричного шифрования: `lab-password-123`;
- сессионный ключ генерируется автоматически в `task_03_session_key/_out/session_key.b64`.

Для реальной безопасности нельзя хранить пароль в скрипте и нельзя передавать приватный RSA-ключ другим людям.
