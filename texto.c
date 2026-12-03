/*
 * texto.c - Tratamento do conteudo textual da pagina.
 */
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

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

/* Se texto[i] comeca uma entidade (&nome; &#123; &#x1F;), devolve o
 * tamanho dela; senao devolve 0. */
static size_t tamanho_entidade(const char *texto)
{
    size_t i = 1;

    if (texto[0] != '&')
        return 0;
    if (texto[i] == '#') {
        i++;
        if (texto[i] == 'x' || texto[i] == 'X') {
            i++;
            if (!isxdigit((unsigned char) texto[i]))
                return 0;
            while (isxdigit((unsigned char) texto[i]))
                i++;
        } else {
            if (!isdigit((unsigned char) texto[i]))
                return 0;
            while (isdigit((unsigned char) texto[i]))
                i++;
        }
    } else {
        if (!isalpha((unsigned char) texto[i]))
            return 0;
        while (isalnum((unsigned char) texto[i]))
            i++;
    }
    return texto[i] == ';' ? i + 1 : 0;
}

long contar_caracteres_visiveis(const char *texto)
{
    long total = 0;
    size_t i = 0;

    while (texto[i] != '\0') {
        size_t ent = tamanho_entidade(texto + i);
        if (ent > 0) {
            total++;
            i += ent;
            continue;
        }
        /* Bytes de continuacao do UTF-8 (10xxxxxx) nao iniciam caractere. */
        if (((unsigned char) texto[i] & 0xC0) != 0x80)
            total++;
        i++;
    }
    return total;
}