"""Weekly store report for Zara. Uses only Pandas, NumPy, Matplotlib and built-ins.

Needs sales_clean.csv and stores.csv in the same folder. To make sales_clean.csv,
run this once at the end of Zara_EDA.ipynb:
tx[['date','store_id','transaction_type','quantity','line_total_usd']].to_csv('sales_clean.csv', index=False)
"""
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt

WEEK = '2025-03-10'          # Monday of the week to report on
SALES_DROP = -10.0           # alert if change vs same week last year is below this %
RETURN_LIMIT = 7.0           # alert if return rate is above this %

tx = pd.read_csv('sales_clean.csv', parse_dates=['date'],
                 dtype={'store_id': 'int16', 'transaction_type': 'category'})
tx['date'] = pd.to_datetime(tx['date'], format='ISO8601')   # dates with and without a time
tx['week'] = tx.date.dt.normalize() - pd.to_timedelta(tx.date.dt.dayofweek, unit='D')
ret = tx.transaction_type.eq('Return')
tx['sold'] = np.where(ret, 0, tx.quantity)
tx['returned'] = np.where(ret, tx.quantity, 0)
weekly = tx.groupby(['store_id', 'week'], as_index=False)[['line_total_usd', 'sold', 'returned']].sum()
weekly = weekly.rename(columns={'line_total_usd': 'net_sales'})

week = pd.Timestamp(WEEK)
if week.dayofweek != 0:
    raise SystemExit('WEEK must be a Monday')
last = week - pd.Timedelta(weeks=52)
now = weekly[weekly.week == week].copy()
if now.empty:
    raise SystemExit(f'No sales found for week {WEEK}')
prev = weekly[weekly.week == last][['store_id', 'net_sales']].rename(columns={'net_sales': 'same_week_last_year'})
rep = now.merge(prev, on='store_id', how='left')
rep['change_pct'] = (rep.net_sales / rep.same_week_last_year - 1) * 100
rep['return_rate_pct'] = rep.returned / rep.sold.replace(0, np.nan) * 100

stores = pd.read_csv('stores.csv').rename(columns={'Store ID': 'store_id', 'Store Name': 'store', 'Country': 'country'})
stores['country'] = stores.country.replace({'Deutschland': 'Germany', 'España': 'Spain', '中国': 'China'})
rep = rep.merge(stores[['store_id', 'store', 'country']], on='store_id')

low = rep.change_pct < SALES_DROP
high = rep.return_rate_pct > RETURN_LIMIT
rep['reason'] = np.select([low & high, low, high], ['sales down and high returns', 'sales down', 'high returns'], '')
cols = ['store', 'country', 'net_sales', 'same_week_last_year', 'change_pct', 'return_rate_pct', 'reason']
alerts = rep[low | high][cols].sort_values('change_pct').round(1)
alerts.to_csv('store_alerts.csv', index=False, encoding='utf-8-sig')

totals = rep.groupby('country')[['net_sales', 'same_week_last_year']].sum()
totals['change_pct'] = (totals.net_sales / totals.same_week_last_year.replace(0, np.nan) - 1) * 100
table = alerts.to_string(index=False) if len(alerts) else 'No store crossed a threshold.'
prompt = f"""You are a retail operations analyst at Zara.
Week starting {WEEK}, compared with the week starting {last.date()}. Money is in USD.
Rules: sales alert if net sales change is below {SALES_DROP}%; return alert if return rate is above {RETURN_LIMIT}% (returned units / sold units).
For EACH store in the table, write a note to its manager of at most 60 words with:
1) what happened, using only numbers from the table, 2) two checks to make this week, 3) no guessed causes stated as fact.
Format: Store | Note

{table}"""
with open('store_report.txt', 'w', encoding='utf-8') as f:
    f.write(f'WEEKLY STORE REPORT, week starting {WEEK}\n\nCountry totals (USD)\n')
    f.write(totals.round(1).to_string())
    f.write(f'\n\nStores flagged: {len(alerts)}\n\n--- PROMPT TO PASTE INTO AN AI CHAT ---\n{prompt}\n')

totals[['same_week_last_year', 'net_sales']].rename(columns={'same_week_last_year': 'Same week last year', 'net_sales': 'This week'}).plot(kind='bar', figsize=(10, 5))
plt.title(f'Weekly net sales by country, week of {WEEK}')
plt.xlabel('Country'); plt.ylabel('Net sales (USD)'); plt.xticks(rotation=0); plt.tight_layout()
plt.savefig('weekly_sales_by_country.png', dpi=150)
print(f'Done. {len(alerts)} stores flagged.')
