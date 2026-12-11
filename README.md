# UK rail dbt warehouse

A small analytics warehouse built the way analytics teams build them now: raw file → **dbt** staging and marts with tests and docs → a dashboard. It runs locally on **DuckDB**, so there's no cloud account or server to set up.

## The data

[UK Train Rides](https://mavenanalytics.io/data-playground) from the Maven Analytics data playground: about 31,000 National Rail tickets from January to April 2024 with purchase details, routes, scheduled and actual arrival times, delay reasons and refund requests. It's a sample dataset built for practice, not official operator data.

Download `railway.csv` from the playground (search "UK Train Rides") and save it as `data/raw/railway.csv`.

## The model

```
data/raw/railway.csv
  └─ stg_journeys              renamed, typed, one row per ticket (view)
       ├─ dim_station          every station with a key
       └─ fct_journeys         journeys with route, delay minutes, days booked ahead
            ├─ mart_route_performance   on-time %, cancellations, delay, revenue, refund exposure by route
            ├─ mart_delay_reasons       delays and cancellations by cause
            └─ mart_daily               journeys, revenue and on-time rate by day
```

Tests: unique and not-null keys, accepted journey statuses, station relationships, one row per route in the performance mart. `dbt build` runs every model and every test.

## Run it

```bash
python -m venv .venv && source .venv/bin/activate
make setup
make build    # dbt build: models + tests into rail.duckdb
make export   # CSVs for Power BI, charts, and the results below
make docs     # dbt docs with the lineage graph, served locally
```

## Dashboard

`make export` writes every mart to `results/*.csv`. In Power BI Desktop: **Get data → Text/CSV** on `fct_journeys.csv`, `dim_station.csv` and the marts, relate `fct_journeys.departure_station_id` to `dim_station.station_id`, and build the pages from `mart_route_performance` (reliability by route), `mart_delay_reasons` and `mart_daily`. `results/dashboard.png` is the same story in matplotlib for the README.

## Results

<!-- RESULTS:START -->
_Run `make build export` to fill this section with your numbers._
<!-- RESULTS:END -->

## Why dbt

Every number on the dashboard traces back through tested SQL to the raw file. When a definition changes (what counts as "on time", say) it changes in one model and every mart downstream picks it up.
