#ifndef ARVORE_H
#define ARVORE_H

/*
 * arvore.h - Arvore que representa a hierarquia do documento HTML.
 *
 * Cada no e uma tag ou um trecho de texto. As tags abertas ficam numa
 * pilha: o topo da pilha e o "pai" de tudo o que for lido em seguida.
 */

typedef enum { NO_TAG, NO_TEXTO } TipoNo;

typedef struct Atributo {
    char *nome;
    char *valor;                /* NULL em atributos sem valor (ex.: disabled) */
    struct Atributo *prox;
} Atributo;

typedef struct No {
    TipoNo tipo;
    char *conteudo;             /* nome da tag ou o texto */
    Atributo *atributos;        /* lista de atributos (so para tags) */
    Atributo *ultimo_atributo;
    struct No *filho;           /* primeiro filho */
    struct No *ultimo_filho;
    struct No *irmao;           /* proximo irmao */
} No;

void arvore_iniciar(void);
void arvore_definir_doctype(const char *doctype);
void arvore_abrir_tag(const char *nome);
void arvore_adicionar_atributo(const char *nome, const char *valor);
void arvore_fim_tag_abertura(int sem_conteudo);
void arvore_fechar_tag(const char *nome);
void arvore_adicionar_texto(const char *texto);
void arvore_imprimir(void);
void arvore_liberar(void);

/* Tags que nunca tem fechamento (<br>, <img>, <meta>, ...). */
int tag_eh_vazia(const char *nome);

#endif