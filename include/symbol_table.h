#ifndef SYMBOL_TABLE_H
#define SYMBOL_TABLE_H

#define TABLE_SIZE 101

typedef enum {
    VARIABLE,
    CONSTANT,
    PROCEDURE
} SymbolKind;

typedef enum {
    INTEGER,
    BOOLEAN,
    VOID_TYPE
} DataType;

typedef struct Symbol {
    char *name;
    SymbolKind kind;
    DataType data_type;
    int value;
    struct Symbol *next;
} Symbol;

typedef struct {
    Symbol *buckets[TABLE_SIZE];
} SymbolTable;

void init_symbol_table(SymbolTable *table);

unsigned int hash_function(const char *name);

int insert_symbol(SymbolTable *table, const char *name,
                  SymbolKind kind, DataType type, int value);

Symbol *lookup_symbol(SymbolTable *table, const char *name);

void destroy_symbol_table(SymbolTable *table);

#endif