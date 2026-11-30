%{
/*
 * analisador.l - Especificacao Flex do analisador de codigo HTML
 *
 * Trabalho Pratico II - Compiladores (UESPI)
 * Aluno: Wellyson dos Santos
 */
#include <stdio.h>
%}

%option noyywrap nounput noinput

%%

.|\n                            { /* por enquanto, apenas percorre a entrada */ }

%%