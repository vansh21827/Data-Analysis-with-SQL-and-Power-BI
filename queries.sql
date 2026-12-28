-- =====================================================================
-- Week 4: Sales and Revenue Analysis - SQL queries (SQLite / ANSI-friendly)
-- Database: sales_revenue.db (star schema: fact_sales + 4 dimensions)
-- =====================================================================

-- Q1: Basic SELECT / WHERE / ORDER BY / LIMIT - 10 largest orders
SELECT Order_ID, Product_ID, Quantity, Revenue FROM fact_sales ORDER BY Revenue DESC LIMIT 10;

-- Q2: Headline KPIs (aggregate functions)
SELECT COUNT(*) AS Orders, ROUND(SUM(Revenue),2) AS Total_Revenue, ROUND(SUM(Profit),2) AS Total_Profit,
       ROUND(100.0*SUM(Profit)/SUM(Revenue),2) AS Profit_Margin_Pct, ROUND(AVG(Revenue),2) AS Avg_Order_Value,
       SUM(Quantity) AS Units_Sold, COUNT(DISTINCT Customer_ID) AS Customers
FROM fact_sales;

-- Q3: Revenue and profit by category (JOIN + GROUP BY)
SELECT p.Category, COUNT(*) AS Orders, ROUND(SUM(f.Revenue),2) AS Revenue, ROUND(SUM(f.Profit),2) AS Profit,
       ROUND(100.0*SUM(f.Profit)/SUM(f.Revenue),2) AS Margin_Pct,
       ROUND(100.0*SUM(f.Revenue)/(SELECT SUM(Revenue) FROM fact_sales),2) AS Revenue_Share_Pct
FROM fact_sales f JOIN dim_product p ON p.Product_ID=f.Product_ID
GROUP BY p.Category ORDER BY Revenue DESC;

-- Q4: Top products by revenue
SELECT p.Product, p.Category, SUM(f.Quantity) AS Units, ROUND(SUM(f.Revenue),2) AS Revenue, ROUND(SUM(f.Profit),2) AS Profit
FROM fact_sales f JOIN dim_product p ON p.Product_ID=f.Product_ID
GROUP BY p.Product, p.Category ORDER BY Revenue DESC;

-- Q5: Regional performance (JOIN, HAVING)
SELECT r.Region, COUNT(*) AS Orders, ROUND(SUM(f.Revenue),2) AS Revenue, ROUND(AVG(f.Revenue),2) AS Avg_Order_Value,
       ROUND(100.0*SUM(f.Profit)/SUM(f.Revenue),2) AS Margin_Pct
FROM fact_sales f JOIN dim_region r ON r.Region_ID=f.Region_ID
GROUP BY r.Region HAVING SUM(f.Revenue) > 0 ORDER BY Revenue DESC;

-- Q6: Monthly revenue trend with month-over-month growth (CTE + window function LAG)
WITH monthly AS (
  SELECT d.Year_Month, SUM(f.Revenue) AS Revenue, SUM(f.Profit) AS Profit
  FROM fact_sales f JOIN dim_date d ON d.Date_ID=f.Date_ID GROUP BY d.Year_Month)
SELECT Year_Month, ROUND(Revenue,2) AS Revenue, ROUND(Profit,2) AS Profit,
       ROUND(100.0*(Revenue-LAG(Revenue) OVER (ORDER BY Year_Month))/LAG(Revenue) OVER (ORDER BY Year_Month),2) AS MoM_Growth_Pct,
       ROUND(AVG(Revenue) OVER (ORDER BY Year_Month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW),2) AS Moving_Avg_3M
FROM monthly ORDER BY Year_Month;

-- Q7: Quarterly revenue by year (conditional aggregation / pivot)
SELECT d.Quarter,
       ROUND(SUM(CASE WHEN d.Year=2025 THEN f.Revenue END),2) AS Rev_2025,
       ROUND(SUM(CASE WHEN d.Year=2026 THEN f.Revenue END),2) AS Rev_2026
FROM fact_sales f JOIN dim_date d ON d.Date_ID=f.Date_ID GROUP BY d.Quarter ORDER BY d.Quarter;

-- Q8: Rank products within each category (window function RANK)
SELECT Category, Product, Revenue, RANK() OVER (PARTITION BY Category ORDER BY Revenue DESC) AS Rank_In_Category
FROM (SELECT p.Category, p.Product, ROUND(SUM(f.Revenue),2) AS Revenue
      FROM fact_sales f JOIN dim_product p ON p.Product_ID=f.Product_ID GROUP BY p.Category, p.Product)
ORDER BY Category, Rank_In_Category;

-- Q9: Top 10 customers and their share of revenue (JOIN + subquery)
SELECT c.Customer_ID, c.City, r.Region, COUNT(*) AS Orders, ROUND(SUM(f.Revenue),2) AS Revenue,
       ROUND(100.0*SUM(f.Revenue)/(SELECT SUM(Revenue) FROM fact_sales),2) AS Share_Pct
FROM fact_sales f JOIN dim_customer c ON c.Customer_ID=f.Customer_ID JOIN dim_region r ON r.Region_ID=c.Region_ID
GROUP BY c.Customer_ID, c.City, r.Region ORDER BY Revenue DESC LIMIT 10;

-- Q10: Discount impact on quantity and margin
SELECT ROUND(Discount*100) AS Discount_Pct, COUNT(*) AS Orders, ROUND(AVG(Quantity),2) AS Avg_Qty,
       ROUND(100.0*SUM(Profit)/SUM(Revenue),2) AS Margin_Pct, ROUND(SUM(Revenue),2) AS Revenue
FROM fact_sales GROUP BY Discount ORDER BY Discount;

-- Q11: Payment method mix
SELECT Payment_Method, COUNT(*) AS Orders, ROUND(SUM(Revenue),2) AS Revenue,
       ROUND(100.0*COUNT(*)/(SELECT COUNT(*) FROM fact_sales),1) AS Order_Share_Pct
FROM fact_sales GROUP BY Payment_Method ORDER BY Revenue DESC;

-- Q12: Weekday vs weekend performance
SELECT CASE WHEN d.Is_Weekend=1 THEN 'Weekend' ELSE 'Weekday' END AS Day_Type, COUNT(*) AS Orders,
       ROUND(SUM(f.Revenue),2) AS Revenue, ROUND(AVG(f.Revenue),2) AS Avg_Order_Value
FROM fact_sales f JOIN dim_date d ON d.Date_ID=f.Date_ID GROUP BY Day_Type;

-- Q13: Cumulative (running) revenue by month (window SUM)
WITH m AS (SELECT d.Year_Month, SUM(f.Revenue) AS Revenue FROM fact_sales f JOIN dim_date d ON d.Date_ID=f.Date_ID GROUP BY d.Year_Month)
SELECT Year_Month, ROUND(Revenue,2) AS Revenue, ROUND(SUM(Revenue) OVER (ORDER BY Year_Month),2) AS Cumulative_Revenue FROM m ORDER BY Year_Month;

-- Q14: Customer segmentation by lifetime revenue (CTE + CASE + NTILE)
WITH cust AS (SELECT Customer_ID, SUM(Revenue) AS Rev FROM fact_sales GROUP BY Customer_ID),
tiles AS (SELECT Customer_ID, Rev, NTILE(10) OVER (ORDER BY Rev DESC) AS Decile FROM cust)
SELECT CASE WHEN Decile=1 THEN 'Top 10%' WHEN Decile<=3 THEN 'Next 20%' ELSE 'Remaining 70%' END AS Segment,
       COUNT(*) AS Customers, ROUND(SUM(Rev),2) AS Revenue, ROUND(100.0*SUM(Rev)/(SELECT SUM(Rev) FROM cust),1) AS Revenue_Share_Pct
FROM tiles GROUP BY Segment ORDER BY Revenue DESC;

-- Q15: Region x Category matrix of revenue (multi-table JOIN)
SELECT r.Region, p.Category, ROUND(SUM(f.Revenue),2) AS Revenue
FROM fact_sales f JOIN dim_region r ON r.Region_ID=f.Region_ID JOIN dim_product p ON p.Product_ID=f.Product_ID
GROUP BY r.Region, p.Category ORDER BY r.Region, Revenue DESC;

-- Q16: Products never sold in a region (LEFT JOIN / NOT EXISTS data-quality check)
SELECT r.Region, p.Product FROM dim_region r CROSS JOIN dim_product p
WHERE NOT EXISTS (SELECT 1 FROM fact_sales f WHERE f.Region_ID=r.Region_ID AND f.Product_ID=p.Product_ID);
