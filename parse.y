%{
#include <stdio.h>
#include <stdlib.h>
int yylex(void);
extern int yylineno;
void yyerror(const char *s) { fprintf(stderr, "line %d: %s\n", yylineno, s); }

/* the network, kept in memory for the next steps */
#define MAX_LAYERS 16
struct layer { int in, out, act; };
static struct layer net[MAX_LAYERS];
static int count, prev;

static void check_size(int n) {
    if (n < 1 || n > 1024) { yyerror("size must be between 1 and 1024"); exit(1); }
}
static void add_layer(int out, int act) {
    check_size(out);
    if (count == MAX_LAYERS) { yyerror("too many layers"); exit(1); }
    net[count].in  = prev;
    net[count].out = out;
    net[count].act = act;
    count++;
    prev = out;                /* this output feeds the next layer */
}
static void print_network(void) {
    int total = 0;
    for (int i = 0; i < count; i++) {
        int p = net[i].in * net[i].out + net[i].out;    /* weights + biases */
        printf("layer %d: %d -> %d  %-7s  %d params\n", i + 1, net[i].in,
               net[i].out, net[i].act ? "sigmoid" : "relu", p);
        total += p;
    }
    printf("total: %d params\n", total);
}
%}
%union { int num; int act; }
%token <num> NUM
%token <act> ACT
%token INPUT DENSE
%%
network: input layers          { print_network(); } ;
input:   INPUT NUM             { check_size($2); prev = $2; } ;
layers:  layer
       | layers layer
       ;
layer:   DENSE NUM ACT         { add_layer($2, $3); } ;
%%
int main(void) {
    return yyparse();
}
