
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "../include/symbol_table.h"

// Initialize the symbol table
void init_symbol_table(SymbolTable *table) {
    for (int i = 0; i < TABLE_SIZE; i++) {
        table->buckets[i] = NULL;
    }
}

// Calculate the hash value of a name
unsigned int hash_function(const char *name) {
    unsigned long hash = 5381;
    int c;

    while ((c = *name++)) {
        hash = ((hash << 5) + hash) + c;
    }

    return hash % TABLE_SIZE;
}

// Insert a new symbol into the table
int insert_symbol(SymbolTable *table, const char *name,
                  SymbolKind kind, DataType type, int value) {

    unsigned int index = hash_function(name);

    // Check whether the symbol already exists
    Symbol *current = table->buckets[index];

    while (current != NULL) {
        if (strcmp(current->name, name) == 0) {
            return 0; // Duplicate symbol
        }
        current = current->next;
    }

    // Allocate memory for the new symbol
    Symbol *new_symbol = malloc(sizeof(Symbol));

    if (new_symbol == NULL) {
        return 0;
    }

    new_symbol->name = malloc(strlen(name) + 1);

    if (new_symbol->name == NULL) {
        free(new_symbol);
        return 0;
    }

    strcpy(new_symbol->name, name);

    new_symbol->kind = kind;
    new_symbol->data_type = type;
    new_symbol->value = value;

    // Add the symbol to the beginning of the bucket
    new_symbol->next = table->buckets[index];
    table->buckets[index] = new_symbol;

    return 1; // Successful insertion
}

// Search for a symbol
Symbol *lookup_symbol(SymbolTable *table, const char *name) {
    unsigned int index = hash_function(name);

    Symbol *current = table->buckets[index];

    while (current != NULL) {
        if (strcmp(current->name, name) == 0) {
            return current;
        }

        current = current->next;
    }

    return NULL;
}

// Free all memory used by the symbol table
void destroy_symbol_table(SymbolTable *table) {
    for (int i = 0; i < TABLE_SIZE; i++) {
        Symbol *current = table->buckets[i];

        while (current != NULL) {
            Symbol *temp = current;
            current = current->next;

            free(temp->name);
            free(temp);
        }

        table->buckets[i] = NULL;
    }
}
