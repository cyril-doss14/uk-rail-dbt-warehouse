"""Export the marts to CSV (for Power BI) and draw the summary charts."""
import json
import sys
from pathlib import Path

import duckdb
import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt

sys.path.insert(0, str(Path(__file__).parent))
from readme import put_results  # noqa: E402

OUT = Path("results")
OUT.mkdir(exist_ok=True)
con = duckdb.connect("rail.duckdb", read_only=True)
for t in ["fct_journeys", "mart_route_performance", "mart_delay_reasons", "mart_daily", "dim_station"]:
    con.sql(f"select * from {t}").df().to_csv(OUT / f"{t}.csv", index=False)

tot = con.sql("""select count(*) n, avg(case when journey_status='On Time' then 1 else 0 end) ot,
                 sum(price_gbp) rev, sum(case when refund_requested then price_gbp else 0 end) as refund_exposure
                 from fct_journeys""").fetchall()[0]
routes = con.sql("select * from mart_route_performance where journeys >= 100 order by on_time_rate limit 10").df()
reasons = con.sql("select delay_reason, sum(journeys) j from mart_delay_reasons group by 1 order by 2 desc").df()
daily = con.sql("select * from mart_daily order by journey_date").df()

fig, ax = plt.subplots(1, 2, figsize=(12, 4.5))
ax[0].barh(routes["route"], routes["on_time_rate"] * 100)
ax[0].set(xlabel="On-time %", title="Least reliable routes (100+ journeys)")
ax[1].plot(daily["journey_date"], daily["on_time_rate"] * 100)
ax[1].set(ylabel="On-time %", title="On-time rate by day")
fig.autofmt_xdate()
fig.tight_layout()
fig.savefig(OUT / "dashboard.png", dpi=150)

m = {"journeys": int(tot[0]), "on_time_rate": float(tot[1]), "revenue_gbp": float(tot[2]), "refund_exposure_gbp": float(tot[3])}
(OUT / "metrics.json").write_text(json.dumps(m, indent=2))
rep = f"""### Results

{m['journeys']:,} journeys · on time **{m['on_time_rate']:.1%}** · revenue £{m['revenue_gbp']:,.0f} · refund exposure £{m['refund_exposure_gbp']:,.0f}

Least reliable routes (100+ journeys):

{routes[['route','journeys','on_time_rate','avg_delay_when_late_min','revenue_gbp']].to_markdown(index=False)}

Delays and cancellations by reason:

{reasons.to_markdown(index=False)}

![dashboard](results/dashboard.png)
"""
(OUT / "REPORT.md").write_text(rep)
put_results(rep)
print(json.dumps(m, indent=2))
