<div align="center">

<img src="assets/logo.png" alt="ARA 308" width="180"/>

# ARA 308

### Um agente com uma função específica: **teoria dos números em Ada**

[![Ada](https://img.shields.io/badge/Ada-2012-8b5cf6?style=flat-square&logo=ada&logoColor=white)](https://ada-lang.io)
[![GNAT](https://img.shields.io/badge/GNAT-13-c084fc?style=flat-square)](https://gcc.gnu.org/wiki/GNAT)
[![Versão](https://img.shields.io/badge/versão-0.1.0-fbbf24?style=flat-square)](CHANGELOG.md)
[![Licença](https://img.shields.io/badge/licença-MIT-green?style=flat-square)](LICENSE)

Primos, MDC, totiente, fatoração, congruências e RSA — em **português**, com **passo a passo** e **LaTeX**.
Nada de dependências externas: só o compilador **GNAT** e a biblioteca padrão de Ada.

<img src="assets/banner.png" alt="ARA 308 — teoria dos números em Ada" width="100%"/>

</div>

---

## 🎬 Demonstração

<div align="center">

<img src="assets/demo.gif" alt="Demonstração do ARA 308" width="90%"/>

</div>

---

## ✨ O que ele faz

| Área | Operações |
|---|---|
| **Primalidade** | Miller-Rabin determinístico para 64 bits, crivo de Eratóstenes, próximo primo, n-ésimo primo e contagem π(x) |
| **Divisibilidade** | MDC, MMC e Euclides estendido (coeficientes de Bézout) |
| **Aritmética modular** | inverso modular, exponenciação modular rápida e totiente de Euler φ(n) |
| **Fatoração** | divisão por tentativa, número e soma de divisores |
| **Congruências** | congruências lineares e teorema chinês do resto |
| **RSA didático** | gera chaves a partir de p e q, cifra e decifra um número |

Tudo em **inteiros de 64 bits** (`Long_Long_Integer`), com **tipagem forte e checagem de intervalos em tempo de compilação** — do jeito Ada de ser: se compila, tem boas chances de estar certo.

## 🚀 Instalação

### Pré-requisitos

- **GNAT 13+** (vem com o GCC no Ubuntu/Debian)
- `make`

```bash
# Ubuntu / Debian
sudo apt install gnat
```

### Compilar

```bash
git clone https://github.com/allyxzs/ara308.git
cd ara308
make
```

O executável fica em `bin/ara308`.

## 💻 Como usar

### Pergunta única

```bash
./bin/ara308 "primo 97"
```

```text
ARA 308 · Primalidade
  Entrada  : 97 é primo?
  Resultado: Sim, 97 é primo
  Passo a passo:
    1. Testo a divisibilidade por primos pequenos.
    2. Aplico Miller-Rabin determinístico para 64 bits.
    3. Nenhuma base encontrou testemunha de composição.
  LaTeX    : 97 \in \mathbb{P}
```

### Modo conversa

```bash
./bin/ara308
```

```text
ARA 308 › fatorar 360
ARA 308 · Fatoração
  Resultado: 2^3 · 3^2 · 5
  ...
ARA 308 › sair
```

### Interface web local

```bash
./bin/ara308 --serve
# abra http://127.0.0.1:3080
```

A página aceita o pedido em linguagem natural e responde via `POST /api/solve` em JSON:

```bash
curl -X POST http://127.0.0.1:3080/api/solve \
  -H 'Content-Type: application/json' \
  -d '{"prompt": "rsa com p 61 e q 53 cifrar 42"}'
```

```json
{"operation": "RSA (cifrar)", "result": "2557", "latex": "c = 2557", "steps": ["..."]}
```

## 📸 Prints

### Interface web

![Interface web do ARA 308](assets/screenshot-web.png)

### Terminal

![ARA 308 no terminal](assets/screenshot-cli.png)

### Distribuição dos primos

![π(x) até 100 e a aproximação x / ln x](assets/screenshot-stats.png)

## 🧮 Exemplos

```bash
./bin/ara308 "primo 97"                            # → Sim, 97 é primo
./bin/ara308 "primos ate 100"                      # → 2, 3, 5, 7, 11, ... (25 primos)
./bin/ara308 "proximo primo de 100"                # → 101
./bin/ara308 "enesimo primo 10"                    # → 29
./bin/ara308 "quantos primos ate 100"              # → 25
./bin/ara308 "mdc de 48 e 180"                     # → 12
./bin/ara308 "mmc de 12 e 18"                      # → 36
./bin/ara308 "bezout 240 e 46"                     # → mdc = 2, x = -9, y = 47
./bin/ara308 "inverso de 3 mod 11"                 # → 4
./bin/ara308 "2^10 mod 1000"                       # → 24
./bin/ara308 "totiente de 36"                      # → 12
./bin/ara308 "fatorar 360"                         # → 2^3 · 3^2 · 5
./bin/ara308 "numero de divisores de 36"           # → 9
./bin/ara308 "soma de divisores de 36"             # → 91
./bin/ara308 "congruencia 3x = 6 mod 9"            # → x ≡ 2 (mod 3)
./bin/ara308 "crt 2 mod 3 e 3 mod 5"               # → x ≡ 8 (mod 15)
./bin/ara308 "rsa com p 61 e q 53 cifrar 42"       # → 2557
./bin/ara308 "rsa com p 61 e q 53 decifrar 2557"   # → 42
```

Ou rode todos de uma vez:

```bash
sh examples/exemplos.sh
```

## 🧪 Testes

```bash
make test
```

Os testes cobrem o motor de teoria dos números e o agente de ponta a ponta, com pedidos em português — 45 testes, incluindo o número de Carmichael 561 (que não é primo) e o primo de Mersenne 2³¹ − 1.

## 📁 Estrutura

```text
ara308/
├── src/
│   ├── ara308.ads                # pacote raiz e tipos comuns
│   ├── ara308-numbertheory.ads/adb # primos, mdc, modular, RSA...
│   ├── ara308-agent.ads/adb      # interpreta os pedidos em português
│   ├── ara308-cli.ads/adb        # terminal: pergunta única e modo conversa
│   ├── ara308-web.ads/adb        # servidor HTTP local (GNAT.Sockets)
│   └── ara308_main.adb           # ponto de entrada
├── tests/
│   └── test_ara308.adb           # testes (harness próprio, sem dependências)
├── examples/
│   └── exemplos.sh               # exemplos de uso no terminal
├── tools/
│   └── generate_assets.py        # gera logo, banner, prints e GIF
├── assets/                       # logo, banner, prints e GIF
├── Makefile
├── CHANGELOG.md
└── LICENSE
```

## 🧠 Por que Ada?

- **Tipos fortes e intervalos com checagem:** um índice fora do intervalo ou um módulo zero vira erro de compilação ou exceção clara, não resultado silenciosamente errado.
- **Sem dependências:** tudo usa a biblioteca padrão — o projeto inteiro compila com um único `make`.
- **Segurança aritmética:** a multiplicação modular usa "double-and-add" com adição sem overflow, então Miller-Rabin e RSA funcionam para qualquer módulo menor que 2⁶³ sem estourar o inteiro de 64 bits.

## 🔒 Segurança e limites

- A interface web escuta **apenas em `127.0.0.1`** — nada é exposto na rede.
- O RSA aqui é **didático**: usa primos pequenos e expoente público 17 (ou 65537 quando cabe). Não use para cifrar dados de verdade.
- A fatoração é por divisão por tentativa: rápida até ~10¹², lenta para primos gigantes.
- O crivo suporta listar primos até 100.000 (n-ésimo primo), π(x) até 10.000.000 e `Long_Long_Integer` (64 bits) em todas as operações; valores fora do intervalo geram erro em vez de resultado errado.

## 📜 Licença

MIT — veja [LICENSE](LICENSE).

---

<div align="center">

**ARA 308** · teoria dos números em Ada · projeto de **allyxzs**

</div>
