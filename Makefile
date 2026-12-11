.PHONY: setup build test docs export all
export DBT_PROFILES_DIR := $(CURDIR)
setup:
	python -m pip install -r requirements.txt
build:
	dbt build
docs:
	dbt docs generate && dbt docs serve
export:
	python scripts/export.py
all: build export
