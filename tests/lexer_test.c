
#include <stdio.h>
#include <stdlib.h>

#include "../parser.tab.h"

extern int yylex(void);
YYSTYPE yylval;
YYLTYPE yylloc;

static const char *token_name(int token)
{
    switch (token) {
        case CONST: return "CONST";
        case VAR: return "VAR";
        case PROCEDURE: return "PROCEDURE";
        case CALL: return "CALL";
        case BEGIN_K: return "BEGIN_K";
        case END_K: return "END_K";
        case IF: return "IF";
        case THEN: return "THEN";
        case WHILE: return "WHILE";
        case DO: return "DO";
        case ASSIGN: return "ASSIGN";
        case LE: return "LE";
        case GE: return "GE";
        case NE: return "NE";
        case IDENT: return "IDENT";
        case NUMBER: return "NUMBER";
        case YYUNDEF: return "YYUNDEF";
        default: return "CHARACTER";
    }
}

int main(void)
{
    int token;

    printf("MINIBLOCK Lexer Test\n");
    printf("--------------------\n");

    while ((token = yylex()) != 0) {
        printf("Token: %-12s", token_name(token));

        if (token == IDENT) {
            printf(" Value: %s", yylval.text);
            free(yylval.text);
        } else if (token == NUMBER) {
            printf(" Value: %ld", yylval.number);
        } else if (token < 256) {
            printf(" Value: %c", token);
        }

        printf(" | Line: %d, Column: %d\n",
               yylloc.first_line,
               yylloc.first_column);
    }

    printf("End of input.\n");

    return 0;
}
