%{
#include <stdio.h>
#include "ast_api.h"

int yylex(void);
void yyerror(const char *message);
ASTNode *miniblock_root;
#define MB_LOC(l) ((SourceLoc){(l).first_line, (l).first_column, \
                               (l).last_line, (l).last_column})
%}

%code requires {
#include "ast_api.h"
}

%define parse.error detailed
%locations

%union {
    long number;
    char *text;
    ASTNode *node;
    ASTList *list;
}

%token CONST VAR PROCEDURE CALL BEGIN_K END_K IF THEN WHILE DO
%token ASSIGN LE GE NE
%token <text> IDENT
%token <number> NUMBER

%type <node> program block procedure_declaration statement assignment
%type <node> procedure_call compound_statement if_statement while_statement
%type <node> condition expression term factor
%type <list> declarations const_section const_section_opt const_items
%type <list> var_section var_section_opt var_items procedure_list statement_list

%start program

%%

program:
    block '.'                  { miniblock_root = ast_program($1, MB_LOC(@$)); }
;

block:
    declarations statement    { $$ = ast_block($1, $2, MB_LOC(@$)); }
;

declarations:
    const_section_opt var_section_opt procedure_list
                               {
                                   $$ = ast_list_new();
                                   if ($1) $$ = ast_list_append_list($$, $1);
                                   if ($2) $$ = ast_list_append_list($$, $2);
                                   if ($3) $$ = ast_list_append_list($$, $3);
                               }
;

/* Empty declaration sections are represented by NULL. */
const_section_opt:
    %empty                     { $$ = NULL; }
  | const_section              { $$ = $1; }
;

var_section_opt:
    %empty                     { $$ = NULL; }
  | var_section                { $$ = $1; }
;

const_section:
    CONST const_items ';'      { $$ = $2; }
;

const_items:
    IDENT '=' NUMBER           { $$ = ast_list_append(ast_list_new(), ast_const_item($1, $3, MB_LOC(@$))); }
  | const_items ',' IDENT '=' NUMBER
                               { $$ = ast_list_append($1, ast_const_item($3, $5, MB_LOC(@$))); }
;

var_section:
    VAR var_items ';'          { $$ = $2; }
;

var_items:
    IDENT                      { $$ = ast_list_append(ast_list_new(), ast_var_item($1, MB_LOC(@$))); }
  | var_items ',' IDENT        { $$ = ast_list_append($1, ast_var_item($3, MB_LOC(@$))); }
;

procedure_list:
    %empty                     { $$ = NULL; }
  | procedure_list procedure_declaration
                               { $$ = ast_list_append($1 ? $1 : ast_list_new(), $2); }
;

procedure_declaration:
    PROCEDURE IDENT ';' block ';'
                               { $$ = ast_procedure($2, $4, MB_LOC(@$)); }
;

statement:
    assignment                { $$ = $1; }
  | procedure_call            { $$ = $1; }
  | compound_statement        { $$ = $1; }
  | if_statement              { $$ = $1; }
  | while_statement           { $$ = $1; }
;

assignment:
    IDENT ASSIGN expression   { $$ = ast_assign($1, $3, MB_LOC(@$)); }
;

procedure_call:
    CALL IDENT                { $$ = ast_call($2, MB_LOC(@$)); }
;

compound_statement:
    BEGIN_K statement_list END_K
                              { $$ = ast_compound($2, MB_LOC(@$)); }
;

statement_list:
    statement                 { $$ = ast_list_append(ast_list_new(), $1); }
  | statement_list ';' statement
                              { $$ = ast_list_append($1, $3); }
;

if_statement:
    IF condition THEN statement
                              { $$ = ast_if($2, $4, MB_LOC(@$)); }
;

while_statement:
    WHILE condition DO statement
                              { $$ = ast_while($2, $4, MB_LOC(@$)); }
;

condition:
    expression '=' expression  { $$ = ast_binary("=",  $1, $3, MB_LOC(@$)); }
  | expression NE expression   { $$ = ast_binary("<>", $1, $3, MB_LOC(@$)); }
  | expression '<' expression  { $$ = ast_binary("<",  $1, $3, MB_LOC(@$)); }
  | expression LE expression   { $$ = ast_binary("<=", $1, $3, MB_LOC(@$)); }
  | expression '>' expression  { $$ = ast_binary(">",  $1, $3, MB_LOC(@$)); }
  | expression GE expression   { $$ = ast_binary(">=", $1, $3, MB_LOC(@$)); }
;

expression:
    term                      { $$ = $1; }
  | '+' term                  { $$ = ast_unary("+", $2, MB_LOC(@$)); }
  | '-' term                  { $$ = ast_unary("-", $2, MB_LOC(@$)); }
  | expression '+' term       { $$ = ast_binary("+", $1, $3, MB_LOC(@$)); }
  | expression '-' term       { $$ = ast_binary("-", $1, $3, MB_LOC(@$)); }
;

term:
    factor                    { $$ = $1; }
  | term '*' factor           { $$ = ast_binary("*", $1, $3, MB_LOC(@$)); }
  | term '/' factor           { $$ = ast_binary("/", $1, $3, MB_LOC(@$)); }
;

factor:
    IDENT                     { $$ = ast_identifier($1, MB_LOC(@$)); }
  | NUMBER                    { $$ = ast_number($1, MB_LOC(@$)); }
  | '(' expression ')'        { $$ = $2; }
;

%%

void yyerror(const char *message)
{
    fprintf(stderr, "%d:%d: syntax error: %s\n",
            yylloc.first_line, yylloc.first_column, message);
}
