/*
==========================================
Customer Shopping Analysis
Database : MySQL
Author   : Gaurav Sharma
Course   : MSc Data Science

Objective:
Analyze customer shopping behavior by organizing data into
a normalized database structure and extracting insights on
customer segments, loyalty, purchase drivers, sales
performance, and customer satisfaction.
==========================================
*/

-- test add

CREATE DATABASE crdb;
USE crdb;
SELECT * FROM crtable;
/*
=====================
Normalization
=====================
*/
-- Customers Table
CREATE TABLE customers
(
    Customer_ID INT PRIMARY KEY,
    Age INT,
    Gender VARCHAR(20),
    Location VARCHAR(50),
    Subscription_Status VARCHAR(10),
    Previous_Purchases INT
);

-- Populate Customers
INSERT INTO customers
(
    Customer_ID,
    Age,
    Gender,
    Location,
    Subscription_Status,
    Previous_Purchases
)
SELECT DISTINCT
    customer_id,
    age,
    gender,
    location,
    subscription_status,
    previous_purchases
FROM crtable;

-- Products Table
CREATE TABLE products
(
    Product_ID INT AUTO_INCREMENT PRIMARY KEY,
    Item_Purchased VARCHAR(100),
    Category VARCHAR(50),
    Size VARCHAR(20),
    Color VARCHAR(30)
);

-- Populate Products
INSERT INTO products
(
    Item_Purchased,
    Category,
    Size,
    Color
)
SELECT DISTINCT
    item_purchased,
    category,
    size,
    color
FROM crtable;

-- Transactions Table
CREATE TABLE transactions
(
    Transaction_ID INT AUTO_INCREMENT PRIMARY KEY,

    Customer_ID INT,

    Product_ID INT,

    Purchase_Amount DECIMAL(10,2),

    Season VARCHAR(20),

    Review_Rating DECIMAL(3,2),

    Payment_Method VARCHAR(30),

    Shipping_Type VARCHAR(30),

    Discount_Applied VARCHAR(10),

    Promo_Code_Used VARCHAR(10),

    Frequency_of_Purchases VARCHAR(30),

    FOREIGN KEY (Customer_ID)
        REFERENCES customers(Customer_ID),

    FOREIGN KEY (Product_ID)
        REFERENCES products(Product_ID)
);

-- Populate Transactions
INSERT INTO transactions
(
    Customer_ID,
    Product_ID,
    Purchase_Amount,
    Season,
    Review_Rating,
    Payment_Method,
    Shipping_Type,
    Discount_Applied,
    Promo_Code_Used,
    Frequency_of_Purchases
)
SELECT
    c.customer_id,
    p.Product_ID,
    c.purchase_amount_usd,
    c.season,
    c.review_rating,
    c.payment_method,
    c.shipping_type,
    c.discount_applied,
    c.promo_code_used,
    c.frequency_of_purchases
FROM crtable c
JOIN products p
ON c.item_purchased = p.Item_Purchased
AND c.category = p.Category
AND c.size = p.Size
AND c.color = p.Color;

-- Verify the Normalization

SELECT COUNT(*) AS Customers
FROM customers;

SELECT COUNT(*) AS Products
FROM products;

SELECT COUNT(*) AS Transactions
FROM transactions;

  /*
=====================
 ANALYSIS 
=====================
*/

-- Total Customers
SELECT COUNT(*) AS Total_Customers
FROM customers;

-- Gender Distribution
SELECT
    Gender,
    COUNT(*) AS Total_Customers
FROM customers
GROUP BY Gender;

-- Customer Distribution by Location
SELECT
    Location,
    COUNT(*) AS Total_Customers
FROM customers
GROUP BY Location
ORDER BY Total_Customers DESC;

-- Average Customer Age
SELECT
    ROUND(AVG(Age),2) AS Average_Age
FROM customers;

-- Top 10 Locations
SELECT
    Location,
    COUNT(*) AS Customers
FROM customers
GROUP BY Location
ORDER BY Customers DESC
LIMIT 10;

 /*
=============================
 Customer Loyalty Analysis
=============================
*/

-- Subscribers vs Non-Subscribers
SELECT
    Subscription_Status,
    COUNT(*) AS Customers
FROM customers
GROUP BY Subscription_Status;

-- Average Previous Purchases
SELECT
    ROUND(AVG(Previous_Purchases),2) AS Avg_Previous_Purchases
FROM customers;

-- Loyalty Based on Subscription
SELECT
    Subscription_Status,
    ROUND(AVG(Previous_Purchases),2) AS Avg_Previous_Purchases
FROM customers
GROUP BY Subscription_Status;

-- Top 10 Loyal Customers
SELECT
    Customer_ID,
    Previous_Purchases
FROM customers
ORDER BY Previous_Purchases DESC
LIMIT 10;

-- Purchase Drivers Analysis

-- Revenue by Category
SELECT
    p.Category,
    SUM(t.Purchase_Amount) AS Revenue
FROM transactions t
JOIN products p
ON t.Product_ID = p.Product_ID
GROUP BY p.Category
ORDER BY Revenue DESC;

-- Average Purchase by Season
SELECT
    Season,
    ROUND(AVG(Purchase_Amount),2) AS Avg_Purchase
FROM transactions
GROUP BY Season
ORDER BY Avg_Purchase DESC;

-- Does Discount Affect Spending?
SELECT 
	Discount_Applied,
    ROUND(AVG(Purchase_Amount),2) AS Avg_Purchase
FROM transactions
GROUP BY Discount_Applied;

-- Promo Code Usage
SELECT
    Promo_Code_Used,
    COUNT(*) AS Transactions
FROM transactions
GROUP BY Promo_Code_Used;

-- Preferred Payment Method
SELECT
    Payment_Method,
    COUNT(*) AS Transactions
FROM transactions
GROUP BY Payment_Method
ORDER BY Transactions DESC;

-- Preferred Shipping Method
SELECT
    Shipping_Type,
    COUNT(*) AS Orders
FROM transactions
GROUP BY Shipping_Type
ORDER BY Orders DESC;

-- Highest Revenue Products
SELECT
    p.Item_Purchased,
    SUM(t.Purchase_Amount) AS Revenue
FROM transactions t
JOIN products p
ON t.Product_ID = p.Product_ID
GROUP BY p.Item_Purchased
ORDER BY Revenue DESC
LIMIT 10;

-- Revenue by Season
SELECT
    Season,
    SUM(Purchase_Amount) AS Revenue
FROM transactions
GROUP BY Season
ORDER BY Revenue DESC;

-- Average Rating by Category
SELECT
    p.Category,
    ROUND(AVG(t.Review_Rating),2) AS Average_Rating
FROM transactions t
JOIN products p
ON t.Product_ID = p.Product_ID
GROUP BY p.Category
ORDER BY Average_Rating DESC;

-- Average Rating by Payment Method
SELECT
    Payment_Method,
    ROUND(AVG(Review_Rating),2) AS Average_Rating
FROM transactions
GROUP BY Payment_Method
ORDER BY Average_Rating DESC;

-- Average Rating by Shipping Type
SELECT
    Shipping_Type,
    ROUND(AVG(Review_Rating),2) AS Average_Rating
FROM transactions
GROUP BY Shipping_Type
ORDER BY Average_Rating DESC;

-- Rating by Season
SELECT
    Season,
    ROUND(AVG(Review_Rating),2) AS Average_Rating
FROM transactions
GROUP BY Season
ORDER BY Average_Rating DESC;

/*
================================
 CUSTOMER + PRODUCT ANALYSIS
================================
*/

-- Revenue by Gender
SELECT
    c.Gender,
    SUM(t.Purchase_Amount) AS Revenue
FROM customers c
JOIN transactions t
ON c.Customer_ID = t.Customer_ID
GROUP BY c.Gender;

-- Average Purchase by Gender
SELECT
    c.Gender,
    ROUND(AVG(t.Purchase_Amount),2) AS Average_Purchase
FROM customers c
JOIN transactions t
ON c.Customer_ID = t.Customer_ID
GROUP BY c.Gender;

-- Revenue by Subscription Status
SELECT
    c.Subscription_Status,
    SUM(t.Purchase_Amount) AS Revenue
FROM customers c
JOIN transactions t
ON c.Customer_ID = t.Customer_ID
GROUP BY c.Subscription_Status;

-- Average Purchase by Subscription Status
SELECT
    c.Subscription_Status,
    ROUND(AVG(t.Purchase_Amount),2) AS Average_Purchase
FROM customers c
JOIN transactions t
ON c.Customer_ID = t.Customer_ID
GROUP BY c.Subscription_Status;

/*
================================
 PRODUCT ANALYSIS
================================
*/

-- Top Selling Categories
SELECT
    p.Category,
    COUNT(*) AS Orders
FROM products p
JOIN transactions t
ON p.Product_ID = t.Product_ID
GROUP BY p.Category
ORDER BY Orders DESC;

-- Top Selling Colors
SELECT
    p.Color,
    COUNT(*) AS Orders
FROM products p
JOIN transactions t
ON p.Product_ID = t.Product_ID
GROUP BY p.Color
ORDER BY Orders DESC;

-- Top Selling Sizes
SELECT
    p.Size,
    COUNT(*) AS Orders
FROM products p
JOIN transactions t
ON p.Product_ID = t.Product_ID
GROUP BY p.Size
ORDER BY Orders DESC;
/*
============================
 ADVANCED BUSINESS ANALYSIS
============================
*/
-- Customers Spending More Than Average
SELECT
    Customer_ID,
    Purchase_Amount
FROM transactions
WHERE Purchase_Amount >
(
    SELECT AVG(Purchase_Amount)
    FROM transactions
);

-- Customers with More Than 30 Previous Purchases
SELECT
    Customer_ID,
    Previous_Purchases
FROM customers
WHERE Previous_Purchases > 30;

-- Categories Generating More Than $50,000 Revenue
SELECT
    p.Category,
    SUM(t.Purchase_Amount) AS Revenue
FROM products p
JOIN transactions t
ON p.Product_ID = t.Product_ID
GROUP BY p.Category
HAVING Revenue > 50000;

-- Top 5 Highest Revenue Locations
SELECT
    c.Location,
    SUM(t.Purchase_Amount) AS Revenue
FROM customers c
JOIN transactions t
ON c.Customer_ID = t.Customer_ID
GROUP BY c.Location
ORDER BY Revenue DESC
LIMIT 5;

-- Revenue by Category and Gender
SELECT
    c.Gender,
    p.Category,
    SUM(t.Purchase_Amount) AS Revenue
FROM customers c
JOIN transactions t
ON c.Customer_ID = t.Customer_ID
JOIN products p
ON t.Product_ID = p.Product_ID
GROUP BY c.Gender, p.Category
ORDER BY Revenue DESC;

-- Highest Spending Customers
SELECT
    c.Customer_ID,
    SUM(t.Purchase_Amount) AS Total_Spent
FROM customers c
JOIN transactions t
ON c.Customer_ID = t.Customer_ID
GROUP BY c.Customer_ID
ORDER BY Total_Spent DESC
LIMIT 10;

-- Revenue by Payment Method
SELECT
    Payment_Method,
    SUM(Purchase_Amount) AS Revenue
FROM transactions
GROUP BY Payment_Method
ORDER BY Revenue DESC;

-- Average Purchase by Category
SELECT
    p.Category,
    ROUND(AVG(t.Purchase_Amount),2) AS Average_Purchase
FROM products p
JOIN transactions t
ON p.Product_ID = t.Product_ID
GROUP BY p.Category
ORDER BY Average_Purchase DESC;

-- Revenue by Shipping Type
SELECT
    Shipping_Type,
    SUM(Purchase_Amount) AS Revenue
FROM transactions
GROUP BY Shipping_Type
ORDER BY Revenue DESC;

-- Customer Count by Category
SELECT
    p.Category,
    COUNT(DISTINCT t.Customer_ID) AS Customers
FROM products p
JOIN transactions t
ON p.Product_ID = t.Product_ID
GROUP BY p.Category;


-- Report Query

SELECT
    c.Gender,
    p.Category,
    COUNT(*) AS Orders,
    ROUND(AVG(t.Purchase_Amount),2) AS Avg_Purchase,
    SUM(t.Purchase_Amount) AS Revenue
FROM customers c
JOIN transactions t
ON c.Customer_ID = t.Customer_ID
JOIN products p
ON t.Product_ID = p.Product_ID
GROUP BY
    c.Gender,
    p.Category
ORDER BY Revenue DESC;


-- Database Validation
SELECT COUNT(*) FROM customers;
SELECT COUNT(*) FROM products;
SELECT COUNT(*) FROM transactions;
SELECT
    COUNT(DISTINCT Product_ID)
FROM products;


-- Final Summary
SELECT
    COUNT(DISTINCT c.Customer_ID) AS Total_Customers,
    COUNT(DISTINCT p.Product_ID) AS Total_Products,
    COUNT(t.Transaction_ID) AS Total_Transactions,
    ROUND(SUM(t.Purchase_Amount),2) AS Total_Revenue,
    ROUND(AVG(t.Purchase_Amount),2) AS Average_Purchase
FROM customers c
JOIN transactions t
ON c.Customer_ID = t.Customer_ID
JOIN products p
ON t.Product_ID = p.Product_ID;

