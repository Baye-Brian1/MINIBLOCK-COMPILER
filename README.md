# MINIBLOCK-COMPILER

CENP4111 Group 3 — MINIBLOCK Compiler Project

This repository contains the Member 2 parser draft and its grammar documentation.
The parser uses Bison-style productions to build an AST through the interface in
`ast_api.h`; a scanner and AST implementation are expected from the corresponding
project components.

## Files

- `grammar.md` defines the supported MINIBLOCK syntax and scanner tokens.
- `parser.y` contains the Bison grammar and AST construction actions.
- `ast_api.h` declares the AST constructors used by the grammar.
- `parser_tests.md` lists parser-level acceptance and rejection cases.
- `parsing_theory.md` explains the bottom-up parsing approach and expression precedence.
- `examples/countdown.mb` demonstrates declarations, a procedure, assignment, and a loop.
