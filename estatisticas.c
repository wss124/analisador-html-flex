/*
 * estatisticas.c - Contagem de linhas, pares de tags e caracteres.
 */
#include <stdio.h>

#include "estatisticas.h"

static long quebras_de_linha = 0;
static int  ultimo_caractere = -1;   /* -1: nada foi lido ainda */
static int  pares = 0;
static long caracteres = 0;

/* Recebe todo trecho reconhecido pelo Flex (via YY_USER_ACTION). */
void estat_contar_linhas(const char *trecho, int tamanho)
{
    int i;
    for (i = 0; i < tamanho; i++)
        if (trecho[i] == '\n')
            quebras_de_linha++;
    if (tamanho > 0)
        ultimo_caractere = (unsigned char) trecho[tamanho - 1];
}

void estat_somar_par(void)
{
    pares++;
}

void estat_somar_caracteres(long quantidade)
{
    caracteres += quantidade;
}

/* Linhas = quebras de linha, mais 1 se a ultima linha nao termina em '\n'. */
long estat_total_linhas(void)
{
    if (ultimo_caractere == -1)
        return 0;
    return quebras_de_linha + (ultimo_caractere != '\n' ? 1 : 0);
}

int estat_total_pares(void)
{
    return pares;
}

long estat_total_caracteres(void)
{
    return caracteres;
}

void estat_imprimir(void)
{
    printf("\nESTATISTICAS\n");
    printf("============\n\n");
    printf("Quantidade de pares de tags HTML: %d;\n", estat_total_pares());
    printf("Quantidade de linhas: %ld;\n", estat_total_linhas());
    printf("Quantidade de caracteres do conteudo: %ld.\n", estat_total_caracteres());
}