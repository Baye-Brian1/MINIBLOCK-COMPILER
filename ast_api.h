#ifndef MINIBLOCK_AST_API_H
#define MINIBLOCK_AST_API_H

typedef struct ASTNode ASTNode;
typedef struct ASTList ASTList;
typedef struct SourceLoc {
    int first_line, first_column, last_line, last_column;
} SourceLoc;

/* Constructors own their child nodes/lists and identifier strings. Every
 * node must retain SourceLoc for later semantic errors. Lists preserve source
 * order; append_list moves source items onto destination. */
ASTList *ast_list_new(void);
ASTList *ast_list_append(ASTList *list, ASTNode *node);
ASTList *ast_list_append_list(ASTList *destination, ASTList *source);
ASTNode *ast_const_item(char *name, long value, SourceLoc loc);
ASTNode *ast_var_item(char *name, SourceLoc loc);
ASTNode *ast_procedure(char *name, ASTNode *body, SourceLoc loc);
ASTNode *ast_block(ASTList *declarations, ASTNode *statement, SourceLoc loc);
ASTNode *ast_program(ASTNode *block, SourceLoc loc);
ASTNode *ast_assign(char *name, ASTNode *value, SourceLoc loc);
ASTNode *ast_call(char *name, SourceLoc loc);
ASTNode *ast_compound(ASTList *statements, SourceLoc loc);
ASTNode *ast_if(ASTNode *condition, ASTNode *body, SourceLoc loc);
ASTNode *ast_while(ASTNode *condition, ASTNode *body, SourceLoc loc);
ASTNode *ast_binary(const char *operator, ASTNode *left, ASTNode *right, SourceLoc loc);
ASTNode *ast_unary(const char *operator, ASTNode *operand, SourceLoc loc);
ASTNode *ast_identifier(char *name, SourceLoc loc);
ASTNode *ast_number(long value, SourceLoc loc);

#endif
