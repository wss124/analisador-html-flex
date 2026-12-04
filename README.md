# Analisador de Código HTML com Flex

Trabalho Prático II — Compiladores — UESPI
Aluno: Wellyson dos Santos

Analisador léxico construído com **Flex** que lê um documento HTML e exibe:

- a **estrutura hierárquica** do documento (tags, atributos e textos);
- a **quantidade de linhas** do arquivo;
- a **quantidade de pares de tags** HTML;
- a **quantidade de caracteres do conteúdo** exibido pela página.

## Como compilar e executar

Requisitos: `flex`, `gcc` e `make` (no Ubuntu/WSL: `sudo apt install flex gcc make`).

```bash
make                                  # compila
./analisador exemplos/exemplo.html    # lê um arquivo
./analisador                          # lê do teclado (Ctrl+D para terminar)
./analisador < exemplos/simples.html  # lê da entrada padrão redirecionada
make teste                            # compila e roda o exemplo
make clean                            # apaga os arquivos gerados
```

## Exemplo de saída

```
<html>
|-- <head>
|   `-- <title>
|       `-- "Olá"
`-- <body>
    |-- <p>
    |   |-- "Primeiro"
    |   `-- <b>
    |       `-- "teste"
    |-- <br>
    `-- <img src="a.png">

Quantidade de pares de tags HTML: 8;
Quantidade de linhas: 10;
Quantidade de caracteres do conteudo: 16.
```

## Arquivos

| Arquivo | Conteúdo |
|---|---|
| `analisador.l` | Especificação Flex: expressões regulares e estados |
| `main.c` | Leitura do argumento (arquivo ou entrada padrão) e chamada de `yylex()` |
| `arvore.c` / `arvore.h` | Árvore da hierarquia (pilha de tags abertas) e impressão |
| `estatisticas.c` / `estatisticas.h` | Contadores de linhas, pares e caracteres |
| `texto.c` / `texto.h` | Normalização de espaços e contagem de caracteres visíveis |
| `Makefile` | Compilação com `make` |
| `exemplos/` | Arquivos HTML de teste |

## Estratégia

Foram usados **estados do Flex**:

| Estado | Quando está ativo | O que reconhece |
|---|---|---|
| `INITIAL` | fora das tags | texto, `</tag>`, `<!DOCTYPE ...>`, início de comentário e de tag |
| `TAG` | depois de `<nome` | atributos `nome="valor"`, `nome='valor'`, `nome=valor` e `nome` sozinho, até `>` ou `/>` |
| `COMENTARIO` | depois de `<!--` | tudo até `-->` (ignorado) |
| `BRUTO` | dentro de `<script>` e `<style>` | código JS/CSS, ignorado até a tag de fechamento correspondente |

Expressões regulares principais:

```
NOME      [a-zA-Z][a-zA-Z0-9\-]*
ATR_NOME  [a-zA-Z_:@][a-zA-Z0-9_:.\-]*
VALOR     \"[^\"]*\"|\'[^\']*\'|[^ \t\r\n\f\"\'=<>`]+
atributo  {ATR_NOME}{ESP}*"="{ESP}*{VALOR}
```

A hierarquia é montada com uma **pilha**: cada tag de abertura vira filha do
topo da pilha e é empilhada; cada tag de fechamento desempilha até a tag
correspondente. Tags sem fechamento (`<br>`, `<img>`, `<meta>`, `<link>`,
`<input>`, `<hr>` etc.) entram na árvore mas não são empilhadas.

## Critérios de contagem

- **Linhas:** número de quebras de linha do arquivo, mais 1 se a última linha
  não terminar com quebra de linha (mesmo resultado de abrir o arquivo num editor).
- **Pares de tags:** cada tag de fechamento `</tag>` conta um par. `<br>` e
  `<img>` contam um par cada, conforme o enunciado. Tags escritas no formato
  `<div/>` também contam um par. Outras tags sem fechamento (`<meta>`,
  `<link>`, `<input>`...) não contam, pois o enunciado cita apenas `<br>` e `<img>`.
- **Caracteres do conteúdo:** apenas o texto que aparece na página:
  - as marcações, comentários, DOCTYPE e o código de `<script>`/`<style>` não contam;
  - espaços, tabs e quebras de linha seguidos viram um único espaço, e os
    espaços do início e do fim de cada trecho são removidos (como o navegador exibe);
  - letras acentuadas contam como 1 caractere (o arquivo é lido em UTF-8);
  - entidades como `&amp;`, `&copy;` e `&#169;` contam como 1 caractere.

Conforme o enunciado, o analisador não valida o HTML: supõe que o documento
está bem formado.