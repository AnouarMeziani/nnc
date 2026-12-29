%{
#include <stdio.h>
#include <stdlib.h>
int yylex(void);
extern int yylineno;
void yyerror(const char *s) { fprintf(stderr, "line %d: %s\n", yylineno, s); }

static int prev, layer, params;

static void check_size(int n) {
    if (n < 1 || n > 1024) { yyerror("size must be between 1 and 1024"); exit(1); }
}
static void add_layer(int out, int act) {
    check_size(out);
    int p = prev * out + out;              /* weights + biases */
    printf("layer %d: %d -> %d  %-7s  %d params\n",
           ++layer, prev, out, act ? "sigmoid" : "relu", p);
    params += p;
    prev = out;
}
%}
%union { int num; int act; }
%token <num> NUM
%token <act> ACT
%token INPUT DENSE
%%
network: input layers          { printf("total: %d params\n", params); } ;
input:   INPUT NUM             { check_size($2); prev = $2; } ;
layers:  layer
       | layers layer
       ;
layer:   DENSE NUM ACT         { add_layer($2, $3); } ;
%%
int main(void) { return yyparse(); }
