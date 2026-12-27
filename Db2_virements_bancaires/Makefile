SHELL := /bin/bash

GIXSQL_HOME ?= $(HOME)/.local/gixsql
GIXSQL      := $(GIXSQL_HOME)/bin/gixsql
GIXSQL_LIB  := $(GIXSQL_HOME)/lib
GIXSQL_COPY := $(GIXSQL_HOME)/share/gixsql/copy

SOURCE      := src/banque.cbl
PREPROCESSED := src/banque-prep.cbl
PROGRAM     := src/banque

.PHONY: all setup preprocess run clean

all: $(PROGRAM)

setup:
	@if [ -f .env ]; then \
	  echo ".env existe déjà ; fichier laissé inchangé."; \
	else \
	  cp .env.example .env; \
	  echo "Fichier .env créé. Renseigne DB2_PASSWORD avant de démarrer DB2."; \
	fi

preprocess: $(PREPROCESSED)

$(PREPROCESSED): $(SOURCE) Makefile
	@test -x "$(GIXSQL)" || { echo "GixSQL introuvable : $(GIXSQL)" >&2; exit 1; }
	"$(GIXSQL)" "$(SOURCE)" "$@" -z a -S

$(PROGRAM): $(PREPROCESSED)
	cobc -x "$(PREPROCESSED)" \
	  -I"$(GIXSQL_COPY)" \
	  -L"$(GIXSQL_LIB)" -lgixsql \
	  -o "$@"

run: $(PROGRAM)
	@test -f .env || { echo "Fichier .env introuvable à la racine du projet." >&2; exit 1; }
	@if [ ! -e "$(GIXSQL_LIB)/libgixsql-odbc.so" ] && [ ! -L "$(GIXSQL_LIB)/libgixsql-odbc.so" ]; then \
	  ln -s "$(GIXSQL_LIB)/libgixsql-odbc.dylib" "$(GIXSQL_LIB)/libgixsql-odbc.so"; \
	fi
	@set -e; \
	set -a; source .env; set +a; \
	if [ -z "$${DB2_PASSWORD:-}" ]; then echo "DB2_PASSWORD est absent ou vide dans .env." >&2; exit 1; fi; \
	if [ -n "$${DYLD_LIBRARY_PATH:-}" ]; then \
	  export DYLD_LIBRARY_PATH="$(GIXSQL_LIB):$${DYLD_LIBRARY_PATH}"; \
	else \
	  export DYLD_LIBRARY_PATH="$(GIXSQL_LIB)"; \
	fi; \
	./$(PROGRAM)

clean:
	rm -f "$(PREPROCESSED)" "$(PROGRAM)"
