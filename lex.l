%{
#include <stdio.h>
#include <stdlib.h>
#include "parse.tab.h"
%}
%option noyywrap yylineno nounput noinput
%%
"input"      { return INPUT; }
"dense"      { return DENSE; }
"relu"       { yylval.act = 0; return ACT; }
"sigmoid"    { yylval.act = 1; return ACT; }
[0-9]+       { yylval.num = atoi(yytext); return NUM; }
"#".*        ;
[ \t\r\n]+   ;
.            { fprintf(stderr, "line %d: unknown character '%s'\n", yylineno, yytext); exit(1); }
%%
