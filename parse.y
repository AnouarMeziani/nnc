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
/* reads the trained numbers, layer by layer, neuron by neuron */
static double *weights;

static void load_weights(const char *path) {
    int total = 0;
    for (int i = 0; i < count; i++)
        total += net[i].in * net[i].out + net[i].out;
    FILE *f = fopen(path, "r");
    if (!f) { perror(path); exit(1); }
    weights = malloc(total * sizeof *weights);
    if (!weights) { perror("malloc"); exit(1); }
    for (int i = 0; i < total; i++)
        if (fscanf(f, "%lf", &weights[i]) != 1) {
            fprintf(stderr, "%s: expected %d numbers, got %d\n", path, total, i);
            exit(1);
        }
    double extra;
    if (fscanf(f, " %lf", &extra) != EOF) {
        fprintf(stderr, "%s: more than %d numbers\n", path, total);
        exit(1);
    }
    fclose(f);
    printf("loaded %d weights from %s\n", total, path);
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
int main(int argc, char **argv) {
    if (yyparse() != 0) return 1;
    if (argc > 1) load_weights(argv[1]);
    return 0;
}
