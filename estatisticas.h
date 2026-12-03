#ifndef ESTATISTICAS_H
#define ESTATISTICAS_H

/*
 * estatisticas.h - Contadores exibidos ao final da analise.
 */

void estat_contar_linhas(const char *trecho, int tamanho);
void estat_somar_par(void);
void estat_somar_caracteres(long quantidade);

long estat_total_linhas(void);
int  estat_total_pares(void);
long estat_total_caracteres(void);

void estat_imprimir(void);

#endif