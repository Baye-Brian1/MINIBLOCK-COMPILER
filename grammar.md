# MINIBLOCK grammar (Member 2 draft)

This document defines the syntax used by `parser.y`. The grammar is PL/0-style and uses a Flex scanner to return the tokens listed below. Keywords are lowercase and reserved. Identifiers are case-sensitive. Numbers are decimal integers.

## Program shape

A program is one block followed by a period. A block has declarations followed by exactly one statement. Declarations are ordered: an optional `const` section, an optional `var` section, then zero or more procedure declarations. Each procedure body is itself a block.

```text
const limit = 10;
var count;

procedure increment;
  begin count := count + 1 end;

begin
  count := 0;
  while count < limit do call increment
end.
```

## EBNF

```ebnf
program        = block, "." ;
block          = declarations, statement ;
declarations   = [ const_section ], [ var_section ], { procedure_declaration } ;
const_section  = "const", const_item, { ",", const_item }, ";" ;
const_item     = identifier, "=", number ;
var_section    = "var", identifier, { ",", identifier }, ";" ;
procedure_declaration = "procedure", identifier, ";", block, ";" ;

statement      = assignment
               | procedure_call
               | compound_statement
               | if_statement
               | while_statement ;
assignment     = identifier, ":=", expression ;
procedure_call = "call", identifier ;
compound_statement = "begin", statement, { ";", statement }, "end" ;
if_statement   = "if", condition, "then", statement ;
while_statement = "while", condition, "do", statement ;

condition      = expression, relation, expression ;
relation       = "=" | "<>" | "<" | "<=" | ">" | ">=" ;
expression     = [ "+" | "-" ], term, { ( "+" | "-" ), term } ;
term           = factor, { ( "*" | "/" ), factor } ;
factor         = identifier | number | "(", expression, ")" ;
```

`*` and `/` bind more tightly than `+` and `-`; operators at each level group left to right. A leading sign is accepted only at the start of an expression. A condition contains exactly one relational operator. There is no `else`, boolean operator, `odd`, parameter, or empty statement in this version. `begin` requires at least one statement. These limits keep the initial grammar small and unambiguous; the team can extend them deliberately.

## Tokens expected from Flex

`IDENT` carries an allocated identifier string in `yylval.text`; `NUMBER` carries an integer in `yylval.number`. Flex returns `CONST`, `VAR`, `PROCEDURE`, `CALL`, `BEGIN_K`, `END_K`, `IF`, `THEN`, `WHILE`, `DO`, `ASSIGN` (`:=`), `LE` (`<=`), `GE` (`>=`), and `NE` (`<>`) for those spellings. Single-character punctuation/operators (`. , ; = < > + - * / ( )`) are returned as their character token. The scanner should track line and column and populate `yylloc` so parser errors can report positions. The scanner and parser must share the token declarations (normally by including the generated `parser.tab.h` from the Flex file).

## Error and semantic checks

The parser handles syntax only. Name declaration, declaration-before-use, scope visibility, shadowing, and procedure-call validity belong to semantic analysis and the scoped symbol table. Syntax diagnostics include the parser location; semantic diagnostics should use AST source locations retained by the AST layer.
