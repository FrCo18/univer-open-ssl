# Шпаргалка команд OpenSSL из проекта

## Проверка

```bash
openssl version -a
openssl enc -list
openssl speed -seconds 1 aes-128-cbc aes-256-cbc rsa2048
```

## Симметричное шифрование паролем

```bash
openssl enc -aes-256-cbc -salt -pbkdf2 -iter 100000 \
  -in samples/text-small.txt \
  -out text-small.txt.aes.enc \
  -pass pass:lab-password-123
```

## Симметричное расшифрование паролем

```bash
openssl enc -d -aes-256-cbc -pbkdf2 -iter 100000 \
  -in text-small.txt.aes.enc \
  -out text-small.decrypted.txt \
  -pass pass:lab-password-123
```

## Сессионный ключ

```bash
openssl rand -base64 -out session_key.b64 32
```

## Шифрование сессионным ключом

```bash
openssl enc -aes-256-cbc -salt -pbkdf2 -iter 100000 \
  -in samples/text-small.txt \
  -out text-small.session.enc \
  -pass file:session_key.b64
```

## RSA-ключи

```bash
openssl genrsa -out private.pem 2048
openssl rsa -in private.pem -pubout -out public.pem
```

## Шифрование сессионного ключа открытым RSA-ключом

```bash
openssl rsautl -encrypt -inkey public.pem -pubin \
  -in session_key.b64 \
  -out session_key.b64.rsa.enc
```

## Расшифрование сессионного ключа закрытым RSA-ключом

```bash
openssl rsautl -decrypt -inkey private.pem \
  -in session_key.b64.rsa.enc \
  -out session_key.decrypted.b64
```

## Хэш и подпись

```bash
openssl dgst -sha256 samples/text-small.txt
openssl dgst -sha256 -sign private.pem -out file.sig samples/text-small.txt
openssl dgst -sha256 -verify public.pem -signature file.sig samples/text-small.txt
```
