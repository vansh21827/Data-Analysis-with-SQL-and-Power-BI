DROP TABLE IF EXISTS fact_sales; DROP TABLE IF EXISTS dim_region; DROP TABLE IF EXISTS dim_product; DROP TABLE IF EXISTS dim_customer; DROP TABLE IF EXISTS dim_date;
CREATE TABLE dim_region   (Region_ID INTEGER PRIMARY KEY, Region TEXT NOT NULL);
CREATE TABLE dim_product  (Product_ID INTEGER PRIMARY KEY, Product TEXT NOT NULL, Category TEXT NOT NULL);
CREATE TABLE dim_customer (Customer_ID TEXT PRIMARY KEY, City TEXT, Region_ID INTEGER REFERENCES dim_region(Region_ID));
CREATE TABLE dim_date     (Date_ID INTEGER PRIMARY KEY, Date TEXT NOT NULL, Year INTEGER, Quarter TEXT, Month_No INTEGER, Month_Name TEXT, Year_Month TEXT, Weekday TEXT, Is_Weekend INTEGER);
CREATE TABLE fact_sales (
  Order_ID TEXT PRIMARY KEY, Date_ID INTEGER REFERENCES dim_date(Date_ID), Product_ID INTEGER REFERENCES dim_product(Product_ID),
  Customer_ID TEXT REFERENCES dim_customer(Customer_ID), Region_ID INTEGER REFERENCES dim_region(Region_ID),
  Payment_Method TEXT, Unit_Price REAL, Quantity INTEGER, Discount REAL, Revenue REAL, Cost REAL, Profit REAL);
CREATE INDEX idx_fact_date ON fact_sales(Date_ID); CREATE INDEX idx_fact_prod ON fact_sales(Product_ID); CREATE INDEX idx_fact_region ON fact_sales(Region_ID);
