# Проверка, что работа выполнена правильно

После `make run` должны появиться такие признаки успешного выполнения:

## 1. OpenSSL работает

Файл:

```text
task_00_check_openssl/output/01_openssl_version.txt
```

Внутри должна быть версия OpenSSL.

## 2. Хэши посчитаны

Папка:

```text
task_01_hashing/output/
```

Должны быть файлы:

```text
plain_text.sha256.txt
plain_text.sha256_colon.txt
plain_text.sha512.txt
plain_text.md5.txt
plain_text.sha256.bin
```

## 3. RSA-ключи созданы

Папка:

```text
shared/keys/
```

Должны быть файлы:

```text
private.pem
public.pem
```

## 4. Подпись файла проходит проверку

Файл:

```text
task_03_sign_file/output/verify_file_signature.txt
```

Должен содержать успешную проверку:

```text
Verified OK
```

или:

```text
Verification OK
```

## 5. Подпись хэша проходит проверку

Файл:

```text
task_04_sign_hash/output/verify_hash_signature.txt
```

Должен содержать успешную проверку.

## 6. Имитация передачи прошла успешно

Файл:

```text
task_05_transfer_and_verify/output/receiver_verification.txt
```

Должен показывать:

- совпадение хэша;
- успешную проверку подписи файла;
- успешную проверку подписи файла с хэшем.

## 7. Сертификат создан

Папка:

```text
shared/cert/
```

Должны быть файлы:

```text
openssl.cnf
rootCA.key
zapros.csr
certificate.pem
certificate.crt
```

## 8. Сертификат читается

Файл:

```text
task_09_inspect_certificate/output/01_certificate_text.txt
```

Должен содержать текст сертификата X.509.

## 9. Изменённый файл не проходит проверку

Файл:

```text
task_10_negative_check/output/negative_check.txt
```

Должен показывать успешную проверку оригинала и ошибку проверки изменённого файла.
