/*
 * main.c - Ponto de entrada do analisador de codigo HTML.
 *
 * Uso:
 *   ./analisador arquivo.html     le o arquivo informado
 *   ./analisador                  le da entrada padrao (teclado)
 */
#include <stdio.h>
#include <stdlib.h>

#ifdef _WIN32
#include <io.h>
#define isatty _isatty
#define fileno _fileno
#else
#include <unistd.h>
#endif

#include "arvore.h"
#include "estatisticas.h"

/* Definidos no codigo gerado pelo Flex (lex.yy.c). */
extern FILE *yyin;
int yylex(void);

int main(int argc, char *argv[])
{
    if (argc > 2) {
        fprintf(stderr, "Uso: %s [arquivo.html]\n", argv[0]);
        return EXIT_FAILURE;
    }

    if (argc == 2) {
        yyin = fopen(argv[1], "r");
        if (yyin == NULL) {
            perror(argv[1]);
            return EXIT_FAILURE;
        }
    } else {
        yyin = stdin;
        if (isatty(fileno(stdin)))
            fprintf(stderr,
                    "Digite o codigo HTML. Para terminar: Ctrl+D (Linux) "
                    "ou Ctrl+Z e Enter (Windows).\n\n");
    }

    arvore_iniciar();
    yylex();

    arvore_imprimir();
    estat_imprimir();

    arvore_liberar();

    if (yyin != stdin)
        fclose(yyin);
    return EXIT_SUCCESS;
}