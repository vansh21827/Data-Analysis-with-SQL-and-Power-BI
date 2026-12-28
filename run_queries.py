import sqlite3, re, pandas as pd
sql = open("queries.sql").read(); con = sqlite3.connect("sales_revenue.db")
blocks = re.split(r"^-- (Q\d+): (.*)$", sql, flags=re.M)[1:]
import os; os.makedirs("query_results", exist_ok=True)
out=[]
for i in range(0,len(blocks),3):
    q,title,body = blocks[i],blocks[i+1],blocks[i+2].strip().rstrip(";")
    df = pd.read_sql_query(body, con); df.to_csv(f"query_results/{q}.csv",index=False)
    out.append(f"### {q}: {title}\n{df.head(12).to_string(index=False)}\n")
open("query_results/all_results.txt","w").write("\n".join(out)); print("\n".join(out)[:5500])
