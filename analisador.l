%{
/*
 * analisador.l - Especificacao Flex do analisador de codigo HTML
 *
 * Trabalho Pratico II - Compiladores (UESPI)
 * Aluno: Wellyson dos Santos
 */
#include <stdio.h>
#include <ctype.h>

static void copiar_nome(char *destino, const char *origem, size_t max);
%}

%option noyywrap nounput noinput

ESP        [ \t\r\n\f]
NOME       [a-zA-Z][a-zA-Z0-9\-]*

%%

"</"{NOME}{ESP}*">"             {
                                    char nome[64];
                                    copiar_nome(nome, yytext + 2, sizeof nome);
                                    printf("Fechamento: %s\n", nome);
                                }

"<"{NOME}[^>]*">"               {
                                    char nome[64];
                                    copiar_nome(nome, yytext + 1, sizeof nome);
                                    printf("Abertura:   %s\n", nome);
                                }

.|\n                            { /* o resto ainda e ignorado */ }

%%

/* Copia o nome de uma tag em minusculas, parando no primeiro
 * caractere que nao faz parte do nome (espaco, '>', '/'). */
static void copiar_nome(char *destino, const char *origem, size_t max)
{
    size_t i = 0;
    while (i < max - 1 && (isalnum((unsigned char) origem[i]) || origem[i] == '-')) {
        destino[i] = (char) tolower((unsigned char) origem[i]);
        i++;
    }
    destino[i] = '\0';
}