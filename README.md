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
<img width="1445" height="803" alt="Screenshot 2026-12-28 223951" src="https://github.com/user-attachments/assets/15d1f534-8fcc-4690-906d-4685547f788e" />
<img width="1183" height="852" alt="Screenshot 2026-12-28 224020" src="https://github.com/user-attachments/assets/0909fb9d-343e-498b-89d3-1f886cd65bb9" />
<img width="1398" height="803" alt="Screenshot 2026-12-28 224046" src="https://github.com/user-attachments/assets/8ae9667c-25c3-4a5f-b546-767637a5fbaf" />
<img width="1397" height="846" alt="Screenshot 2026-12-28 224104" src="https://github.com/user-attachments/assets/b2431ba4-1d80-4dc6-ac3b-cc39e7e41d06" />
<img width="1441" height="302" alt="Screenshot 2026-12-28 224121" src="https://github.com/user-attachments/assets/bdb3e94f-d4c8-4877-ab1c-95d8587988ab" />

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
