%{
/*
 * analisador.l - Especificacao Flex do analisador de codigo HTML
 *
 * Trabalho Pratico II - Compiladores (UESPI)
 * Aluno: Wellyson dos Santos
 *
 * Estrategia: estados do Flex.
 *   INITIAL     -> texto da pagina, tags de fechamento, DOCTYPE e comentarios
 *   TAG         -> interior de uma tag de abertura (le os atributos nome=valor)
 *   COMENTARIO  -> interior de <!-- ... -->
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

#include "texto.h"

static char tag_atual[64];   /* tag de abertura que esta sendo lida */

static void copiar_nome(char *destino, const char *origem, size_t max);
static void tratar_texto(const char *texto);
static void tratar_atributo(const char *texto);
%}

%option noyywrap nounput noinput

%x COMENTARIO
%x TAG

ESP        [ \t\r\n\f]
NOME       [a-zA-Z][a-zA-Z0-9\-]*
ATR_NOME   [a-zA-Z_:@][a-zA-Z0-9_:.\-]*
VALOR      \"[^\"]*\"|\'[^\']*\'|[^ \t\r\n\f\"\'=<>`]+
DOCTYPE    [Dd][Oo][Cc][Tt][Yy][Pp][Ee]

%%

 /* ---------------- Fora das tags ---------------- */

"\xEF\xBB\xBF"                  { /* marca BOM do UTF-8: ignorada */ }

"<!"{DOCTYPE}[^>]*">"           { printf("DOCTYPE:    %s\n", yytext); }

"<!--"                          { BEGIN(COMENTARIO); }

"</"{NOME}{ESP}*">"             {
                                    char nome[64];
                                    copiar_nome(nome, yytext + 2, sizeof nome);
                                    printf("Fechamento: %s\n", nome);
                                }

"<"{NOME}                       {
                                    copiar_nome(tag_atual, yytext + 1, sizeof tag_atual);
                                    printf("Abertura:   %s\n", tag_atual);
                                    BEGIN(TAG);
                                }

[^<]+                           { tratar_texto(yytext); }

"<"                             { tratar_texto(yytext); /* '<' solto no texto */ }

 /* ---------------- Comentarios <!-- ... --> ---------------- */

<COMENTARIO>"-->"               { BEGIN(INITIAL); }
<COMENTARIO>[^-]+               { /* ignora */ }
<COMENTARIO>"-"                 { /* ignora */ }

 /* ---------------- Atributos de uma tag de abertura ---------------- */

<TAG>{ATR_NOME}{ESP}*"="{ESP}*{VALOR}  { tratar_atributo(yytext); }
<TAG>{ATR_NOME}                 { printf("    atributo: %s\n", yytext); }
<TAG>{ESP}+                     { /* espacos entre atributos */ }
<TAG>"/>"                       { BEGIN(INITIAL); }
<TAG>">"                        { BEGIN(INITIAL); }
<TAG>.                          { /* caractere inesperado: ignora */ }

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

/* Texto entre tags: normaliza os espacos como o navegador faz e,
 * se sobrar algo, exibe. */
static void tratar_texto(const char *texto)
{
    char *normal = normalizar_espacos(texto);
    if (normal[0] != '\0')
        printf("Texto:      \"%s\"\n", normal);
    free(normal);
}

/* Separa "nome = valor" e remove as aspas do valor. */
static void tratar_atributo(const char *texto)
{
    const char *igual = strchr(texto, '=');
    size_t tam_nome = (size_t) (igual - texto);
    const char *valor;
    size_t tam_valor;
    char *nome, *val;

    while (tam_nome > 0 && isspace((unsigned char) texto[tam_nome - 1]))
        tam_nome--;

    valor = igual + 1;
    while (isspace((unsigned char) *valor))
        valor++;
    tam_valor = strlen(valor);
    if (tam_valor >= 2 && (valor[0] == '"' || valor[0] == '\'')) {
        valor++;
        tam_valor -= 2;
    }

    nome = strndup(texto, tam_nome);
    val  = strndup(valor, tam_valor);
    printf("    atributo: %s = \"%s\"\n", nome, val);
    free(nome);
    free(val);
}