/*
 * arvore.c - Construcao e impressao da hierarquia do documento HTML.
 */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "arvore.h"

#define MAX_PROFUNDIDADE 1024

static No raiz;                          /* no ficticio: pai de <html> */
static No *pilha[MAX_PROFUNDIDADE];      /* tags abertas */
static int topo = 0;
static No *tag_pendente = NULL;          /* tag cuja abertura esta sendo lida */
static char *doctype = NULL;

static const char *TAGS_VAZIAS[] = {
    "area", "base", "br", "col", "embed", "hr", "img", "input",
    "link", "meta", "param", "source", "track", "wbr", NULL
};

int tag_eh_vazia(const char *nome)
{
    int i;
    for (i = 0; TAGS_VAZIAS[i] != NULL; i++)
        if (strcmp(nome, TAGS_VAZIAS[i]) == 0)
            return 1;
    return 0;
}

static No *novo_no(TipoNo tipo, const char *conteudo)
{
    No *no = calloc(1, sizeof(No));
    if (no == NULL) {
        perror("calloc");
        exit(EXIT_FAILURE);
    }
    no->tipo = tipo;
    no->conteudo = strdup(conteudo);
    return no;
}

static void adicionar_filho(No *pai, No *filho)
{
    if (pai->ultimo_filho == NULL)
        pai->filho = filho;
    else
        pai->ultimo_filho->irmao = filho;
    pai->ultimo_filho = filho;
}

void arvore_iniciar(void)
{
    memset(&raiz, 0, sizeof raiz);
    pilha[0] = &raiz;
    topo = 0;
}

void arvore_definir_doctype(const char *texto)
{
    free(doctype);
    doctype = strdup(texto);
}

void arvore_abrir_tag(const char *nome)
{
    tag_pendente = novo_no(NO_TAG, nome);
    adicionar_filho(pilha[topo], tag_pendente);
}

void arvore_adicionar_atributo(const char *nome, const char *valor)
{
    Atributo *a;
    if (tag_pendente == NULL)
        return;
    a = calloc(1, sizeof(Atributo));
    a->nome = strdup(nome);
    a->valor = valor ? strdup(valor) : NULL;
    if (tag_pendente->ultimo_atributo == NULL)
        tag_pendente->atributos = a;
    else
        tag_pendente->ultimo_atributo->prox = a;
    tag_pendente->ultimo_atributo = a;
}

void arvore_fim_tag_abertura(int sem_conteudo)
{
    /* Tags com conteudo viram o novo pai; <br>, <img>, <x/> nao. */
    if (!sem_conteudo && topo < MAX_PROFUNDIDADE - 1)
        pilha[++topo] = tag_pendente;
    tag_pendente = NULL;
}

void arvore_fechar_tag(const char *nome)
{
    int i;
    /* Procura a tag correspondente do topo para baixo e desempilha ate ela. */
    for (i = topo; i > 0; i--) {
        if (strcmp(pilha[i]->conteudo, nome) == 0) {
            topo = i - 1;
            return;
        }
    }
    /* Fechamento sem abertura: ignorado (o documento e considerado valido). */
}

void arvore_adicionar_texto(const char *texto)
{
    adicionar_filho(pilha[topo], novo_no(NO_TEXTO, texto));
}

/* ------------------------- Impressao ------------------------- */

static void imprimir_rotulo(const No *no)
{
    const Atributo *a;

    if (no->tipo == NO_TEXTO) {
        printf("\"%s\"\n", no->conteudo);
        return;
    }
    printf("<%s", no->conteudo);
    for (a = no->atributos; a != NULL; a = a->prox) {
        if (a->valor != NULL)
            printf(" %s=\"%s\"", a->nome, a->valor);
        else
            printf(" %s", a->nome);
    }
    printf(">\n");
}

/* Desenha os filhos de 'pai' com conectores:
 *   |-- filho que tem irmaos depois dele
 *   `-- ultimo filho                          */
static void imprimir_filhos(const No *pai, const char *prefixo)
{
    const No *f;
    size_t tam = strlen(prefixo) + 5;
    char *novo_prefixo = malloc(tam);

    for (f = pai->filho; f != NULL; f = f->irmao) {
        int ultimo = (f->irmao == NULL);
        printf("%s%s", prefixo, ultimo ? "`-- " : "|-- ");
        imprimir_rotulo(f);
        snprintf(novo_prefixo, tam, "%s%s", prefixo, ultimo ? "    " : "|   ");
        imprimir_filhos(f, novo_prefixo);
    }
    free(novo_prefixo);
}

void arvore_imprimir(void)
{
    const No *f;

    printf("ESTRUTURA HIERARQUICA DO DOCUMENTO\n");
    printf("==================================\n\n");
    if (doctype != NULL)
        printf("%s\n", doctype);
    for (f = raiz.filho; f != NULL; f = f->irmao) {
        imprimir_rotulo(f);
        imprimir_filhos(f, "");
    }
}

/* ------------------------- Liberacao ------------------------- */

static void liberar_no(No *no)
{
    No *f = no->filho;
    Atributo *a = no->atributos;

    while (f != NULL) {
        No *prox = f->irmao;
        liberar_no(f);
        free(f);
        f = prox;
    }
    while (a != NULL) {
        Atributo *prox = a->prox;
        free(a->nome);
        free(a->valor);
        free(a);
        a = prox;
    }
    free(no->conteudo);
}

void arvore_liberar(void)
{
    liberar_no(&raiz);
    memset(&raiz, 0, sizeof raiz);
    free(doctype);
    doctype = NULL;
}