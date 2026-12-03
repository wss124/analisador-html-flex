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
 *   BRUTO       -> conteudo de <script> e <style> (nao e texto exibido)
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

#include "arvore.h"
#include "estatisticas.h"
#include "texto.h"

/* Executado antes de toda acao: conta as quebras de linha do trecho lido. */
#define YY_USER_ACTION estat_contar_linhas(yytext, yyleng);

static char tag_atual[64];   /* tag de abertura que esta sendo lida  */
static char tag_bruta[64];   /* script/style cujo conteudo e pulado  */

static void copiar_nome(char *destino, const char *origem, size_t max);
static void tratar_texto(const char *texto);
static void tratar_atributo(const char *texto);
static void finalizar_abertura(int auto_fechada);
%}

%option noyywrap nounput noinput

%x COMENTARIO
%x TAG
%x BRUTO

ESP        [ \t\r\n\f]
NOME       [a-zA-Z][a-zA-Z0-9\-]*
ATR_NOME   [a-zA-Z_:@][a-zA-Z0-9_:.\-]*
VALOR      \"[^\"]*\"|\'[^\']*\'|[^ \t\r\n\f\"\'=<>`]+
DOCTYPE    [Dd][Oo][Cc][Tt][Yy][Pp][Ee]

%%

 /* ---------------- Fora das tags ---------------- */

"\xEF\xBB\xBF"                  { /* marca BOM do UTF-8: ignorada */ }

"<!"{DOCTYPE}[^>]*">"           { arvore_definir_doctype(yytext); }

"<!--"                          { BEGIN(COMENTARIO); }

"</"{NOME}{ESP}*">"             {
                                    char nome[64];
                                    copiar_nome(nome, yytext + 2, sizeof nome);
                                    arvore_fechar_tag(nome);
                                    estat_somar_par();
                                }

"<"{NOME}                       {
                                    copiar_nome(tag_atual, yytext + 1, sizeof tag_atual);
                                    arvore_abrir_tag(tag_atual);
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
<TAG>{ATR_NOME}                 { arvore_adicionar_atributo(yytext, NULL); }
<TAG>{ESP}+                     { /* espacos entre atributos */ }
<TAG>"/>"                       { finalizar_abertura(1); }
<TAG>">"                        { finalizar_abertura(0); }
<TAG>.                          { /* caractere inesperado: ignora */ }

 /* ---------------- Conteudo de <script> e <style> ---------------- */

<BRUTO>"</"{NOME}{ESP}*">"      {
                                    char nome[64];
                                    copiar_nome(nome, yytext + 2, sizeof nome);
                                    if (strcmp(nome, tag_bruta) == 0) {
                                        arvore_fechar_tag(nome);
                                        estat_somar_par();
                                        BEGIN(INITIAL);
                                    }
                                }
<BRUTO>[^<]+                    { /* codigo JS/CSS: nao e conteudo exibido */ }
<BRUTO>"<"                      { }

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
 * se sobrar algo, coloca na arvore e soma os caracteres. */
static void tratar_texto(const char *texto)
{
    char *normal = normalizar_espacos(texto);
    if (normal[0] != '\0') {
        arvore_adicionar_texto(normal);
        estat_somar_caracteres(contar_caracteres_visiveis(normal));
    }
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
    arvore_adicionar_atributo(nome, val);
    free(nome);
    free(val);
}

/* Chamado no '>' ou '/>' que termina a tag de abertura. */
static void finalizar_abertura(int auto_fechada)
{
    int vazia = tag_eh_vazia(tag_atual);

    arvore_fim_tag_abertura(vazia || auto_fechada);

    /* <br> e <img> contam como um par, conforme o enunciado.
     * Uma tag comum escrita como <div/> tambem abre e fecha. */
    if (strcmp(tag_atual, "br") == 0 || strcmp(tag_atual, "img") == 0)
        estat_somar_par();
    else if (auto_fechada && !vazia)
        estat_somar_par();

    if (!auto_fechada &&
        (strcmp(tag_atual, "script") == 0 || strcmp(tag_atual, "style") == 0)) {
        strcpy(tag_bruta, tag_atual);
        BEGIN(BRUTO);
    } else {
        BEGIN(INITIAL);
    }
}