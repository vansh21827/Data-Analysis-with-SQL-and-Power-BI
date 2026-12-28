import sqlite3, pandas as pd, matplotlib.pyplot as plt, matplotlib.ticker as mt
con=sqlite3.connect("sales_revenue.db"); q=lambda s: pd.read_sql_query(s,con)
k=q("select sum(Revenue) r,sum(Profit) p,count(*) o,avg(Revenue) a,count(distinct Customer_ID) c from fact_sales").iloc[0]
mon=q("select d.Year_Month m,sum(f.Revenue) r,sum(f.Profit) p from fact_sales f join dim_date d using(Date_ID) group by 1 order by 1")
cat=q("select p.Category c,sum(f.Revenue) r from fact_sales f join dim_product p using(Product_ID) group by 1 order by 2")
reg=q("select r.Region c,sum(f.Revenue) r from fact_sales f join dim_region r using(Region_ID) group by 1 order by 2")
top=q("select p.Product c,sum(f.Revenue) r from fact_sales f join dim_product p using(Product_ID) group by 1 order by 2 desc limit 6").iloc[::-1]
pay=q("select Payment_Method c,sum(Revenue) r from fact_sales group by 1")
NAVY,GOLD,GREY="#1F3A93","#F5B014","#F3F5FA"
fig=plt.figure(figsize=(16,9),facecolor=GREY); fig.suptitle("Sales & Revenue Analysis Dashboard",fontsize=22,fontweight="bold",color=NAVY,x=0.04,ha="left",y=0.985)
fig.text(0.04,0.915,"Next Gen Software Hub Pvt. Ltd. | Data Analytics Internship - Week 4 Final Project (Jan 2025 - Jun 2026)",fontsize=10.5,color="#555")
cards=[("Total Revenue",f"Rs {k.r/1e7:.2f} Cr"),("Total Profit",f"Rs {k.p/1e7:.2f} Cr"),("Profit Margin",f"{k.p/k.r*100:.1f}%"),("Orders",f"{int(k.o):,}"),("Avg Order Value",f"Rs {k.a:,.0f}"),("Customers",f"{int(k.c):,}")]
for i,(t,v) in enumerate(cards):
    ax=fig.add_axes([0.04+i*0.1585,0.78,0.148,0.115]); ax.set_facecolor("white"); ax.set_xticks([]); ax.set_yticks([])
    for s in ax.spines.values(): s.set_color("#DDD")
    ax.text(.5,.66,v,ha="center",va="center",fontsize=19,fontweight="bold",color=NAVY); ax.text(.5,.22,t,ha="center",va="center",fontsize=10.5,color="#666")
    ax.add_patch(plt.Rectangle((0,0.94),1,0.06,color=GOLD,transform=ax.transAxes))
def panel(rect,title):
    ax=fig.add_axes(rect); ax.set_facecolor("white"); ax.set_title(title,loc="left",fontsize=11.5,fontweight="bold",color=NAVY)
    for s in ["top","right"]: ax.spines[s].set_visible(False)
    return ax
a=panel([0.05,0.40,0.5,0.31],"Monthly Revenue & Profit (Rs lakh)")
a.plot(mon.m,mon.r/1e5,color=NAVY,marker="o",lw=2,label="Revenue"); a.plot(mon.m,mon.p/1e5,color=GOLD,marker="o",lw=2,label="Profit")
a.set_xticks(range(0,len(mon),2)); a.set_xticklabels(mon.m[::2],rotation=45,fontsize=8); a.legend(frameon=False); a.grid(axis="y",alpha=.3)
b=panel([0.61,0.40,0.16,0.31],"Revenue by Category"); b.barh(cat.c,cat.r/1e7,color=NAVY); b.set_xlabel("Rs crore",fontsize=8)
for i,v in enumerate(cat.r/1e7): b.text(v,i,f" {v:.1f}",va="center",fontsize=8)
c=panel([0.82,0.40,0.14,0.31],"Revenue by Region"); c.bar(reg.c,reg.r/1e7,color=GOLD); c.set_ylabel("Rs crore",fontsize=8)
d=panel([0.11,0.06,0.25,0.26],"Top Products by Revenue (Rs crore)"); d.barh(top.c,top.r/1e7,color=NAVY)
e=fig.add_axes([0.42,0.04,0.2,0.27],facecolor="white"); e.set_title("Payment Method Mix",loc="center",pad=14,fontsize=11.5,fontweight="bold",color=NAVY)
e.pie(pay.r,labels=pay.c,autopct="%1.0f%%",colors=[NAVY,GOLD,"#7A8FD6","#FBD98B"],startangle=90,wedgeprops={"width":.45,"edgecolor":"white"},textprops={"fontsize":8.5})
g=panel([0.7,0.06,0.26,0.26],"Quarterly Revenue (Rs crore)")
qq=q("select d.Year||'-'||d.Quarter q,sum(f.Revenue) r from fact_sales f join dim_date d using(Date_ID) group by 1 order by 1")
g.bar(qq.q,qq.r/1e7,color=[NAVY if "2025" in x else GOLD for x in qq.q]); g.tick_params(axis="x",labelsize=8)
fig.savefig("charts/dashboard_preview.png",dpi=130,facecolor=GREY); print("ok")
