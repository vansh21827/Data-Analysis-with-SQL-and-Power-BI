import sqlite3, pandas as pd, numpy as np
src = pd.read_csv("../week2_sales_data_python/sales_data.csv", parse_dates=["Order_Date"])
cust_rng = np.random.default_rng(5)
cities = {"North":["Delhi","Dehradun","Roorkee","Chandigarh"],"South":["Chennai","Bengaluru","Hyderabad","Kochi"],
          "East":["Patna","Kolkata","Muzaffarpur","Ranchi"],"West":["Mumbai","Pune","Ahmedabad","Jaipur"]}
# dim_region
dim_region = pd.DataFrame({"Region_ID":[1,2,3,4],"Region":["North","South","East","West"]})
rid = dict(zip(dim_region.Region, dim_region.Region_ID))
# dim_product
prod = src[["Product","Category"]].drop_duplicates().sort_values(["Category","Product"]).reset_index(drop=True)
prod.insert(0,"Product_ID",range(1,len(prod)+1)); pid=dict(zip(prod.Product,prod.Product_ID))
# dim_customer (each customer is tied to a home region/city)
c = src.groupby("Customer_ID")["Region"].agg(lambda s:s.mode()[0]).reset_index()
c["City"] = [cust_rng.choice(cities[r]) for r in c.Region]; c["Region_ID"]=c.Region.map(rid)
dim_customer = c[["Customer_ID","City","Region_ID"]]
# dim_date
d = pd.date_range(src.Order_Date.min().replace(day=1), src.Order_Date.max()+pd.offsets.MonthEnd(0))
dim_date = pd.DataFrame({"Date":d}); dim_date["Date_ID"]=dim_date.Date.dt.strftime("%Y%m%d").astype(int)
dim_date["Year"]=d.year; dim_date["Quarter"]="Q"+d.quarter.astype(str); dim_date["Month_No"]=d.month; dim_date["Month_Name"]=d.strftime("%b")
dim_date["Year_Month"]=d.strftime("%Y-%m"); dim_date["Weekday"]=d.strftime("%A"); dim_date["Is_Weekend"]=(d.weekday>=5).astype(int)
dim_date = dim_date[["Date_ID","Date","Year","Quarter","Month_No","Month_Name","Year_Month","Weekday","Is_Weekend"]]
# fact_sales
fact = pd.DataFrame({"Order_ID":src.Order_ID,"Date_ID":src.Order_Date.dt.strftime("%Y%m%d").astype(int),
    "Product_ID":src.Product.map(pid),"Customer_ID":src.Customer_ID,"Region_ID":src.Region.map(rid),
    "Payment_Method":src.Payment_Method,"Unit_Price":src.Unit_Price,"Quantity":src.Quantity,"Discount":src.Discount,
    "Revenue":src.Revenue,"Cost":src.Cost,"Profit":src.Profit})
for name,t in dict(dim_region=dim_region,dim_product=prod,dim_customer=dim_customer,dim_date=dim_date,fact_sales=fact).items():
    t.to_csv(f"data/{name}.csv",index=False)
con = sqlite3.connect("sales_revenue.db")
con.executescript(open("schema.sql").read())
for name,t in dict(dim_region=dim_region,dim_product=prod,dim_customer=dim_customer,dim_date=dim_date.assign(Date=dim_date.Date.dt.strftime("%Y-%m-%d")),fact_sales=fact).items():
    t.to_sql(name,con,if_exists="append",index=False)
con.commit(); print({n:con.execute(f"select count(*) from {n}").fetchone()[0] for n in ["dim_region","dim_product","dim_customer","dim_date","fact_sales"]})
