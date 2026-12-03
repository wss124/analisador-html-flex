# Makefile - Analisador de codigo HTML com Flex
#
#   make          compila o programa
#   make teste    compila e executa com o arquivo de exemplo
#   make clean    remove os arquivos gerados

CC     = gcc
CFLAGS = -Wall -Wextra -O2
LEX    = flex
ALVO   = analisador
OBJS   = lex.yy.o main.o arvore.o estatisticas.o texto.o

all: $(ALVO)

$(ALVO): $(OBJS)
	$(CC) $(CFLAGS) -o $@ $(OBJS)

lex.yy.c: analisador.l arvore.h estatisticas.h texto.h
	$(LEX) analisador.l

lex.yy.o: lex.yy.c
	$(CC) $(CFLAGS) -Wno-unused-function -Wno-sign-compare -c lex.yy.c

main.o: main.c arvore.h estatisticas.h
	$(CC) $(CFLAGS) -c main.c

arvore.o: arvore.c arvore.h
	$(CC) $(CFLAGS) -c arvore.c

estatisticas.o: estatisticas.c estatisticas.h
	$(CC) $(CFLAGS) -c estatisticas.c

texto.o: texto.c texto.h
	$(CC) $(CFLAGS) -c texto.c

teste: $(ALVO)
	./$(ALVO) exemplos/exemplo.html

clean:
	rm -f $(ALVO) $(ALVO).exe $(OBJS) lex.yy.c

.PHONY: all teste clean