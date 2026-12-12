# UK Rail Analytics Warehouse

A DuckDB and dbt warehouse with tested journey facts, station dimensions and reporting marts.

## Key results

<!-- KEY:START -->
| Metric | Value |
|---|---:|
| Sample journeys | 31,653 |
| On-time rate | 86.8% |
| Recorded ticket revenue | £741,921 |
| Refund requests exposure | £38,702 |
<!-- KEY:END -->

![Rail reliability by route and day](results/dashboard.png)

[![GitHub Actions](https://github.com/cyril-doss14/uk-rail-dbt-warehouse/actions/workflows/ci.yml/badge.svg)](https://github.com/cyril-doss14/uk-rail-dbt-warehouse/actions/workflows/ci.yml) ![Python 3.11](https://img.shields.io/badge/Python-3.11-3776AB) [![MIT licence](https://img.shields.io/badge/Licence-MIT-28704A)](LICENSE)

## Problem

Turn journey records into consistent route and reliability measures.

## Data

Maven Analytics [UK Train Rides](https://mavenanalytics.io/data-playground/uk-train-rides) is mock National Rail ticket data.

## Approach

Type and standardise raw records in staging, then build facts, dimensions and marts. Test row keys, station relationships and arrival-time boundaries.

## Results

<!-- RESULTS:START -->
31,653 journeys · on time **86.8%** · revenue £741,921 · refund exposure £38,702

Least reliable routes (100+ journeys):

| route                                         |   journeys |   on_time_rate |   avg_delay_when_late_min |   revenue_gbp |
|:----------------------------------------------|-----------:|---------------:|--------------------------:|--------------:|
| Liverpool Lime Street → London Euston         |       1097 |         0.1987 |                      36.6 |        113299 |
| Manchester Piccadilly → London Euston         |        345 |         0.2957 |                      24.1 |         33860 |
| Birmingham New Street → Manchester Piccadilly |        224 |         0.4911 |                      26.1 |          2507 |
| Manchester Piccadilly → Leeds                 |        142 |         0.5423 |                     143.7 |          1471 |
| Birmingham New Street → London Euston         |        125 |         0.608  |                      31.2 |          3594 |
| York → Doncaster                              |        211 |         0.8199 |                      68.9 |          1311 |
| Manchester Piccadilly → Nottingham            |        158 |         0.8354 |                      53.8 |          2208 |
| Oxford → Bristol Temple Meads                 |        144 |         0.8542 |                      19.3 |          2859 |
| Manchester Piccadilly → Liverpool Lime Street |       4628 |         0.8608 |                      67.2 |         17310 |
| London Paddington → Oxford                    |        485 |         0.8701 |                     nan   |         12859 |

Delays and cancellations by reason:

| delay_reason       |   j |
|:-------------------|----:|
| Weather            | 995 |
| Technical Issue    | 707 |
| Signal Failure     | 523 |
| Signal failure     | 447 |
| Staffing           | 410 |
| Staff Shortage     | 399 |
| Weather Conditions | 377 |
| Traffic            | 314 |


Verified with the 31,653-row Maven Analytics challenge CSV and a fresh `dbt build`. Six models and 15 data tests passed. The included chart uses matplotlib. Power BI setup is documented separately. The date boundary test assumes the actual arrival belongs to the nearest day because the source supplies times only.
<!-- RESULTS:END -->

## What I'd do next

Validate metrics against another period and build a Power BI report from the exported tables.

## How to run

The run downloads a pinned public-domain copy of the Maven rail CSV when no local file is present.

```bash
python3.11 -m venv .venv
source .venv/bin/activate
make setup
make run
make test
```

Metrics and charts go to `results/`. Runs update the results in this README.

## What I learned

- I write down the grain before designing a fact table.
- I test arrivals across midnight because a time-only column loses date context.
- I keep refund requests distinct from refunds actually paid.
