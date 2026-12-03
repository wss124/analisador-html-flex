#ifndef TEXTO_H
#define TEXTO_H

/*
 * texto.h - Tratamento do conteudo textual da pagina.
 */

/* Junta sequencias de espacos/tabs/quebras em um unico espaco e remove
 * os espacos do inicio e do fim (como o navegador exibe o texto).
 * Retorna uma nova string, que deve ser liberada com free(). */
char *normalizar_espacos(const char *texto);

/* Conta os caracteres que aparecem na tela:
 *   - letras acentuadas (UTF-8) contam como 1 caractere;
 *   - entidades como &amp; &nbsp; &#169; contam como 1 caractere. */
long contar_caracteres_visiveis(const char *texto);

#endif