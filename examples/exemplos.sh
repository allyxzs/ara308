#!/bin/sh
# Exemplos de uso do ARA 308.
# Rode da raiz do projeto (depois de `make`):
#   sh examples/exemplos.sh

BIN=./bin/ara308

"$BIN" "primo 97"
echo
"$BIN" "primos ate 100"
echo
"$BIN" "mdc de 48 e 180"
echo
"$BIN" "inverso de 3 mod 11"
echo
"$BIN" "totiente de 36"
echo
"$BIN" "fatorar 360"
echo
"$BIN" "rsa com p 61 e q 53 cifrar 42"
echo
"$BIN" "quantos primos ate 100"
