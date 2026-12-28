# Power BI Build Guide - Sales & Revenue Dashboard (Week 4)

`.pbix` files can only be authored in **Power BI Desktop** (Windows; free). All data, the model design, DAX and layout are ready here - building takes ~30-40 minutes.
`charts/dashboard_preview.png` is the target layout.

## Step 1 - Load data (Get Data -> Text/CSV)
Load all five files from `data/`: `fact_sales.csv`, `dim_date.csv`, `dim_product.csv`, `dim_customer.csv`, `dim_region.csv`.
(Alternative: Get Data -> ODBC/SQLite connector with `sales_revenue.db`.) In Power Query set types: `Date` = Date, `Revenue/Cost/Profit/Unit_Price` = Fixed decimal, `Discount` = Percentage.

## Step 2 - Model view (star schema)
Create these one-to-many (single direction) relationships, dimension -> fact:
| From (1) | To (*) |
|---|---|
| dim_date[Date_ID] | fact_sales[Date_ID] |
| dim_product[Product_ID] | fact_sales[Product_ID] |
| dim_region[Region_ID] | fact_sales[Region_ID] |
| dim_customer[Customer_ID] | fact_sales[Customer_ID] |

Mark `dim_date` as the **Date table** (Table tools -> Mark as date table -> `Date`). Sort `Month_Name` by `Month_No`.

## Step 3 - DAX measures (New measure on `fact_sales`)
```DAX
Total Revenue   = SUM ( fact_sales[Revenue] )
Total Cost      = SUM ( fact_sales[Cost] )
Total Profit    = SUM ( fact_sales[Profit] )
Profit Margin % = DIVIDE ( [Total Profit], [Total Revenue] )
Orders          = DISTINCTCOUNT ( fact_sales[Order_ID] )
Units Sold      = SUM ( fact_sales[Quantity] )
Customers       = DISTINCTCOUNT ( fact_sales[Customer_ID] )
Avg Order Value = DIVIDE ( [Total Revenue], [Orders] )

Revenue LY      = CALCULATE ( [Total Revenue], SAMEPERIODLASTYEAR ( dim_date[Date] ) )
Revenue YoY %   = DIVIDE ( [Total Revenue] - [Revenue LY], [Revenue LY] )
Revenue MTD     = TOTALMTD ( [Total Revenue], dim_date[Date] )
Revenue YTD     = TOTALYTD ( [Total Revenue], dim_date[Date] )
Revenue Prev Month = CALCULATE ( [Total Revenue], DATEADD ( dim_date[Date], -1, MONTH ) )
Revenue MoM %   = DIVIDE ( [Total Revenue] - [Revenue Prev Month], [Revenue Prev Month] )
Revenue 3M Avg  = DIVIDE ( CALCULATE ( [Total Revenue], DATESINPERIOD ( dim_date[Date], MAX ( dim_date[Date] ), -3, MONTH ) ), 3 )   -- use with Year_Month on the axis

Revenue % of Total = DIVIDE ( [Total Revenue], CALCULATE ( [Total Revenue], ALL ( fact_sales ) ) )
Product Rank    = RANKX ( ALL ( dim_product[Product] ), [Total Revenue], , DESC, Dense )
Avg Discount %  = AVERAGE ( fact_sales[Discount] )
Target Revenue  = 1.10 * [Revenue LY]      -- illustrative 10% growth target
Target Status   = IF ( [Total Revenue] >= [Target Revenue], "On Target", "Below Target" )
```
Format: revenue/profit as `₹ #,0`, margin and growth as `0.0%`.

## Step 4 - Report page layout (16:9, canvas background #F3F5FA)
| Visual | Fields |
|---|---|
| 6 x **Card** (top row) | Total Revenue, Total Profit, Profit Margin %, Orders, Avg Order Value, Customers |
| **Line chart** | X: dim_date[Year_Month]; Y: Total Revenue, Total Profit |
| **Clustered bar** | Y: dim_product[Category]; X: Total Revenue |
| **Column chart** | X: dim_region[Region]; Y: Total Revenue |
| **Bar chart (Top N = 6)** | Y: dim_product[Product]; X: Total Revenue (Filters -> Top N) |
| **Donut** | Legend: fact_sales[Payment_Method]; Values: Total Revenue |
| **Clustered column** | X: dim_date[Quarter]; Legend: dim_date[Year]; Y: Total Revenue |
| **Matrix** (page 2) | Rows: Region; Columns: Category; Values: Total Revenue (conditional formatting -> background scale) |
| **Slicers** | Year, Quarter, Region, Category |
| **Gauge / KPI** (page 2) | Value: Total Revenue; Target: Target Revenue |

Page 2 "Drill-down": add **Decomposition tree** (Analyze: Total Revenue; Explain by: Region, Category, Product) and a **Table** of top customers (Customer_ID, City, Total Revenue).
Colours: navy `#1F3A93`, gold `#F5B014`.

## Step 5 - Publish & submit
1. File -> Save as `Sales_Revenue_Dashboard.pbix`.
2. Home -> Publish -> My workspace (needs a work/school Microsoft account), or submit the `.pbix` + screenshots of each page.
3. Export a PDF: File -> Export -> PDF.
