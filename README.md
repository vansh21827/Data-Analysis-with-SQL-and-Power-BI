# 💰 Sales and Revenue Analysis

> **Week 4** · Data Analytics Internship · Next Gen Software Hub Pvt. Ltd.

Querying a star-schema sales database with SQL and planning a Power BI dashboard.

## 🎯 Objective
Show where revenue and profit come from: category, product, region, time and customer.

## 🛠️ Tools
SQL (SQLite), Python, Power BI (build guide)

## 🗂️ Dataset
- **Source:** the synthetic Week 2 sales data
- **Size:** 5,000 sales rows, 1,194 customers, 12 products, 4 regions
- **Model:** `fact_sales` with date, product, customer and region dimensions

## ⚙️ Approach
1. Built a SQLite star schema
2. Wrote 16 queries using joins, CTEs and window functions
3. Exported query results to CSV
4. Prepared DAX measures and a report layout for Power BI

## 📸 Screenshots

### Dashboard preview (made with Matplotlib, the target layout for Power BI)
![Dashboard preview (made with Matplotlib, the target layout for Power BI)](screenshots/dashboard_preview.png)

### Category query result
![Category query result](screenshots/02_category_query.png)

### Region query result
![Region query result](screenshots/03_region_query.png)

## 💡 Key Insights
- Revenue ₹11.29 crore, profit ₹2.90 crore, margin 25.7%
- Electronics contributes 52.15% of revenue; Laptop is the top product
- West leads with ₹3.42 crore
- UPI is the most used payment method (40.3% of orders)
- The top 10% of customers bring 26% of revenue

## 📌 Power BI Status
The `.pbix` file is not included yet. Steps to build it are in [the Power BI guide](docs/POWERBI_GUIDE.md).

## ▶️ How to Run
Run all commands from the repository root.

```bash
pip install -r requirements.txt
python src/build_database.py
python src/run_queries.py
python src/build_dashboard_preview.py
```

## 📁 Project Structure
```text
Data-Analysis-with-SQL-and-Power-BI/
├── data/          CSV tables and SQLite database
├── sql/           schema and queries
├── src/           build and query scripts
├── query_results/
├── docs/POWERBI_GUIDE.md
├── screenshots/
├── requirements.txt
└── README.md
```

## 👤 Author
**Vansh Bansal**, B.Tech CSE, Haridwar University
