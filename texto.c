/*
 * texto.c - Tratamento do conteudo textual da pagina.
 */
#include <stdlib.h>
#include <string.h>

#include "texto.h"

static int eh_espaco(char c)
{
    return c == ' ' || c == '\t' || c == '\n' || c == '\r' || c == '\f';
}

char *normalizar_espacos(const char *texto)
{
    char *saida = malloc(strlen(texto) + 1);
    size_t j = 0;
    int espaco_pendente = 0;

    for (; *texto != '\0'; texto++) {
        if (eh_espaco(*texto)) {
            espaco_pendente = 1;
        } else {
            if (espaco_pendente && j > 0)
                saida[j++] = ' ';
            espaco_pendente = 0;
            saida[j++] = *texto;
        }
    }
    saida[j] = '\0';
    return saida;
}