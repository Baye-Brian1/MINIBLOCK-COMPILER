%{
/*
 * MINIBLOCK lexical analyser
 *
 * Interface expected from parser.y:
 *   - parser.tab.h defines CONST, VAR, PROCEDURE, CALL, BEGIN_K, END_K,
 *     IF, THEN, WHILE, DO, ASSIGN, LE, GE, NE, IDENT and NUMBER.
 *   - YYSTYPE contains:
 *         char *text;
 *         int number;
 *   - Bison locations are enabled with %locations.
 *
 * Keep this file in sync with the group's parser.y.
 */

#include "parser.tab.h"

#include <errno.h>
#include <limits.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* Current position in the source file. */
static int scanner_line = 1;
static int scanner_column = 1;

/* Beginning position of a block comment, for an unterminated-comment error. */
static int comment_start_line = 1;
static int comment_start_column = 1;

/*
 * Update Bison's yylloc for every matched lexeme, including whitespace
 * and comments. The last position is inclusive.
 */
#define YY_USER_ACTION                                                     \
    do {                                                                   \
        int yy_i;                                                          \
        yylloc.first_line = scanner_line;                                  \
        yylloc.first_column = scanner_column;                              \
        yylloc.last_line = scanner_line;                                   \
        yylloc.last_column = scanner_column;                               \
        for (yy_i = 0; yy_i < yyleng; ++yy_i) {                            \
            yylloc.last_line = scanner_line;                               \
            yylloc.last_column = scanner_column;                           \
            if (yytext[yy_i] == '\n') {                                    \
                ++scanner_line;                                            \
                scanner_column = 1;                                        \
            } else {                                                       \
                ++scanner_column;                                          \
            }                                                              \
        }                                                                  \
    } while (0);

static void report_lexical_error(const char *message)
{
    fprintf(stderr, "Lexical error at line %d, column %d: %s\n",
            yylloc.first_line, yylloc.first_column, message);
}
%}

/* Flex options */
%option noyywrap
%option nounput
%option noinput
%option nodefault

%x COMMENT

/* Reusable regular expressions */
DIGIT       [0-9]
LETTER      [A-Za-z_]
IDENTIFIER  {LETTER}({LETTER}|{DIGIT})*

%%

    /* Whitespace: ignored, but YY_USER_ACTION still updates source positions. */
[ \t\r\n]+                  { /* Ignore whitespace. */ }

    /*
     * Comment handling (provisional convention):
     * Supports // line comments and C-style block comments.
     * Confirm these delimiters with the group if the language specification
     * defines a different comment syntax.
     */
"//"[^\r\n]*                { /* Ignore line comment. */ }

"/*"                        {
                                comment_start_line = yylloc.first_line;
                                comment_start_column = yylloc.first_column;
                                BEGIN(COMMENT);
                            }

<COMMENT>"*/"               { BEGIN(INITIAL); }
<COMMENT>[^*\n]+            { /* Ignore comment contents. */ }
<COMMENT>"*"                { /* Ignore asterisk inside comment. */ }
<COMMENT>\n                 { /* Ignore newline inside comment. */ }

<COMMENT><<EOF>>            {
                                fprintf(stderr,
                                        "Lexical error at line %d, column %d: "
                                        "unterminated block comment\n",
                                        comment_start_line,
                                        comment_start_column);
                                return 0;
                            }

    /* Reserved words: place these before the identifier rule. */
"const"                     { return CONST; }
"var"                       { return VAR; }
"procedure"                 { return PROCEDURE; }
"call"                      { return CALL; }
"begin"                     { return BEGIN_K; }
"end"                       { return END_K; }
"if"                        { return IF; }
"then"                      { return THEN; }
"while"                     { return WHILE; }
"do"                        { return DO; }

    /*
     * The supplied token interface does not define ODD.
     * Until Member 2 adds an ODD token to parser.y, "odd" is scanned as IDENT.
     */

    /* Multi-character operators must appear before single-character symbols. */
":="                        { return ASSIGN; }
"<="                        { return LE; }
">="                        { return GE; }
"<>"                        { return NE; }

    /* Identifiers carry an allocated copy of their spelling in yylval.text. */
{IDENTIFIER}                {
                                yylval.text = (char *)malloc((size_t)yyleng + 1);
                                if (yylval.text == NULL) {
                                    fprintf(stderr,
                                            "Lexer error: out of memory "
                                            "while storing identifier\n");
                                    exit(EXIT_FAILURE);
                                }

                                memcpy(yylval.text, yytext, (size_t)yyleng);
                                yylval.text[yyleng] = '\0';
                                return IDENT;
                            }

    /* Decimal integer literals carry their numeric value in yylval.number. */
{DIGIT}+                    {
                                char *endptr;
                                long value;

                                errno = 0;
                                value = strtol(yytext, &endptr, 10);

                                if (errno == ERANGE || value > INT_MAX ||
                                    value < INT_MIN || *endptr != '\0') {
                                    report_lexical_error(
                                        "integer literal is outside the supported range");
                                    return 0;
                                }

                                yylval.number = (int)value;
                                return NUMBER;
                            }

    /* Single-character punctuation and operators are returned as character tokens. */
[.,;=<>+*/()\-]             { return (unsigned char)yytext[0]; }

    /* Any character not recognised by the rules above is a lexical error. */
.                           {
                                char message[128];

                                if (yytext[0] == '\0') {
                                    report_lexical_error("invalid NUL character");
                                } else {
                                    snprintf(message, sizeof(message),
                                             "unexpected character '%c'",
                                             yytext[0]);
                                    report_lexical_error(message);
                                }

                                /* Return the character so Bison can also report
                                   a syntax error at the same source position. */
                                return (unsigned char)yytext[0];
                            }
%%
