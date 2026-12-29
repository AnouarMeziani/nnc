nnc: lex.l parse.y
	bison -d parse.y
	flex lex.l
	$(CC) -o nnc parse.tab.c lex.yy.c

clean:
	rm -f nnc parse.tab.c parse.tab.h lex.yy.c
