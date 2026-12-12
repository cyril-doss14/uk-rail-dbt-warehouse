.PHONY: setup data build run test docs export all
export DBT_PROFILES_DIR := $(CURDIR)
setup:
	python -m pip install -r requirements.txt
data: data/raw/railway.csv

data/raw/railway.csv:
	mkdir -p data/raw
	curl -fLSs https://raw.githubusercontent.com/theravendrasahu/UK-Train-Analysis-Power-BI-Dashboard/57c0abe4b32bd886aab04530e1b2c000f8dca451/railway.csv -o data/raw/railway.csv.part
	mv data/raw/railway.csv.part data/raw/railway.csv

build: data
	dbt build

run: build
	$(MAKE) export

test:
	dbt test
docs:
	dbt docs generate && dbt docs serve
export:
	python scripts/export.py
all: build export
