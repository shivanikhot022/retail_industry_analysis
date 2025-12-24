select * from Customer360
select * from Order360
select * from Store360

--SHUBHAM\SQLEXPRESS
-----------------------------------------------
-------------EDA--------------
--------high level metrics------
SELECT 
  COUNT(*) AS Total_Customers,
  COUNT(CASE WHEN first_transactio_date = last_transacion_date THEN 1 END) AS One_Time_Customers,
  COUNT(CASE WHEN first_transactio_date != last_transacion_date THEN 1 END) AS Repeat_Customers,
  ROUND(SUM(Revenue),2) AS Total_Customer_Revenue,
  ROUND(AVG(Revenue),2) AS Avg_Revenue_Per_Customer,
  ROUND(MIN(Revenue),2) AS Min_Customer_Revenue,
  ROUND(MAX(Revenue),2) AS Max_Customer_Revenue,
  SUM(No_of_transaction) AS total_Transactions,
  AVG(No_of_transaction) AS avg_transactions_per_customer,
  SUM(no_of_items) AS total_items_sold,
  AVG(no_of_items) AS Avg_Items_Per_Customer,
  (SELECT ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM Customer360), 2) AS One_Time_Buyer_Percentage 
   FROM Customer360 
 WHERE customer_type='New_Customer') AS One_Time_Buyer_Percentage,
 (SELECT ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM Customer360), 2) AS One_Time_Buyer_Percentage 
   FROM Customer360 
 WHERE customer_type='Repeat_Customer') AS Repeat_Buyer_Percentage
FROM Customer360

select * from Order360
-------------------order360------------------
SELECT 
COUNT(DISTINCT order_id) AS Total_Orders,
COUNT(DISTINCT customer_id) AS Unique_Customers,       
(SELECT COUNT(DISTINCT channel)  FROM orders )AS Unique_Channels, 
(SELECT COUNT(DISTINCT Delivered_StoreID)  FROM orders )AS Unique_stores,
ROUND(SUM(total_amount),2) AS Total_Revenue,
ROUND(AVG(total_amount),2) AS Average_Revenue,
ROUND(MIN(total_amount),2) AS Min_Revenue,
ROUND(MAX(total_amount),2) AS Maximum_Revenue,
ROUND(SUM(total_profit),2) AS Total_Profit,
ROUND(AVG(total_profit),2) AS Average_Profit_Per_Order,
ROUND(SUM(total_discount),2) AS Total_Discount,
ROUND(AVG(total_discount),2) AS Average_Discount_Per_Order,
ROUND(SUM(no_of_products),2) AS Total_Items,
ROUND(AVG(no_of_products),2) AS Average_Items_Per_Order,
ROUND(SUM(total_quantity),2) AS Total_Quantity,
ROUND(AVG(total_quantity),2) AS Average_Quantity_Per_Order,
ROUND(AVG(distinct_categories),2) AS Average_Categories_Per_Order,
SUM(total_profit) * 100.0 / SUM(total_amount) AS Profit_Margin
FROM Order360





-------------------------store360
SELECT
  COUNT(StoreID) AS Number_of_Stores,
  COUNT(DISTINCT city) AS Total_city,
  COUNT(DISTINCT Region) AS Total_Regions,
  ROUND(SUM(Quantity),2) AS Total_quantity,
  ROUND(SUM(No_of_items),2) AS Total_products,
  ROUND(SUM(Total_Amount),2) AS Total_Sales,
  ROUND(SUM(total_profit),2) AS Total_Profit,
  ROUND(SUM(total_cost),2) AS Total_Cost,
  ROUND(SUM(discount),2) AS Total_Discount,
  ROUND(AVG(Avg_profit_per_transaction),2) AS Avg_Profit_Per_Transaction,
  AVG(Avg_rating_per_customer) AS Avg_Rating_Per_Customer
FROM Store360;


------ how many new customers acquired every month (who made transaction first time in the data)
SELECT FORMAT(first_transactio_date,'MMMM') as month_name,
count(customer_type) as count_new_customer
FROM Customer360
where customer_type='New_Customer'
GROUP BY FORMAT(first_transactio_date,'MMMM'),MONTH(first_transactio_date)
ORDER BY  MONTH(first_transactio_date)


-----Understand the retention of customers on month on month basis 
SELECT month_name,COUNT(Customer_id) AS retened_customers
FROM
(SELECT customer_id,FORMAT(bill_date_timestamp,'yyyy-MMMM') as month_name FROM Orders
GROUP BY customer_id,FORMAT(bill_date_timestamp,'yyyy-MMMM')) as t
GROUP BY month_name
ORDER BY month_name

--------How the revenues from existing/new customers on monthly basis 
SELECT MONTH(o.bill_date_timestamp) AS month_basis,c.customer_type,ROUND(SUM(Revenue),2) AS Total_Revenue
FROM Customer360 AS c
LEFT JOIN orders AS o
ON c.Customer_id=o.customer_id
WHERE c.customer_type='New_Customer'
GROUP BY customer_type,MONTH(o.bill_date_timestamp)
ORDER BY month_basis ASC ,customer_type ASC


----existing customers
SELECT MONTH(o.bill_date_timestamp) AS month_basis,c.customer_type,ROUND(SUM(Revenue),2) AS Total_Revenue
FROM Customer360 AS c
LEFT JOIN orders AS o
ON c.Customer_id=o.customer_id
WHERE c.customer_type='Repeat_Customer'
GROUP BY customer_type,MONTH(o.bill_date_timestamp)
ORDER BY month_basis ASC ,customer_type ASC


----Understand the trends/seasonality of sales, quantity by category, region, store,
--channel, payment method etc…

---sales and quantity by category
SELECT p.Category,
ROUND(SUM(o.Total_Amount),2) AS Total_Sales,SUM(o.Quantity) AS Total_Quantity 
FROM Orders AS o
LEFT JOIN ProductInfo AS p
ON o.product_id=p.product_id
GROUP BY p.Category
ORDER BY Total_Sales  DESC,Total_Quantity DESC

---sales and quantity by category and year
SELECT Year(o.bill_date_timestamp) AS year,p.Category,
ROUND(SUM(o.Total_Amount),2) AS Total_Sales,SUM(o.Quantity) AS Total_Quantity 
FROM orders AS o
LEFT JOIN ProductInfo AS p
ON o.product_id=p.product_id
GROUP BY p.Category,Year(o.bill_date_timestamp) 
ORDER BY year ASC,Total_Sales  DESC,Total_Quantity DESC



----------sales and quantity  weekday and weekends
SELECT YEAR(bill_date_timestamp) as year,
CASE WHEN weekend_trans_flag = 1 THEN 'Weekend' ELSE 'Weekday' END AS Day_Type,
ROUND(SUM(total_amount),2) AS Total_Sales,
SUM(total_quantity) AS Total_Quantity
FROM Order360
GROUP BY YEAR(bill_date_timestamp) ,weekend_trans_flag
ORDER BY year ASC ,Total_Sales  DESC,Total_Quantity DESC

select * from Order360
----------sales and quantity by category and day wise
SELECT YEAR(o.bill_date_timestamp) AS year, FORMAT(o.bill_date_timestamp,'dddd') as day_name,
ROUND(SUM(o.total_amount),2) AS Total_Sales,
SUM(o.Quantity) AS Total_Quantity
FROM orders AS o
GROUP BY YEAR(o.bill_date_timestamp) ,FORMAT(o.bill_date_timestamp,'dddd')
ORDER BY  year,day_name ASC ,Total_Sales  DESC,Total_Quantity DESC


----------SALES and Quantity By region
SELECT p.Region AS store_region,
ROUND(SUM(o.Total_Amount),2) AS Total_Sales,SUM(o.Quantity) AS Total_Quantity 
FROM Orders AS o
LEFT JOIN StoresInfo AS p
ON o.Delivered_StoreID=p.StoreID
GROUP BY p.Region
ORDER BY Total_Sales DESC,Total_Quantity DESC

-----------SALES and Quantity By store
SELECT p.StoreID AS store,
ROUND(SUM(o.Total_Amount),2) AS Total_Sales,SUM(o.Quantity) AS Total_Quantity 
FROM orders AS o
LEFT JOIN StoresInfo AS p
ON o.Delivered_StoreID=p.StoreID
GROUP BY p.StoreID
ORDER BY Total_Sales DESC,Total_Quantity DESC

-----------SALES and Quantity By store_state
-----------SALES and Quantity By store
SELECT p.seller_state AS  state,
ROUND(SUM(o.Total_Amount),2) AS Total_Sales,SUM(o.Quantity) AS Total_Quantity 
FROM orders AS o
LEFT JOIN StoresInfo AS p
ON o.Delivered_StoreID=p.StoreID
GROUP BY p.seller_state
ORDER BY Total_Sales DESC,Total_Quantity DESC

------------SALES and Quantity By channel
SELECT o.Channel ,
ROUND(SUM(o.Total_Amount),2) AS Total_Sales,SUM(o.Quantity) AS Total_Quantity 
FROM Orders AS o
GROUP BY o.Channel
ORDER BY Total_Sales DESC,Total_Quantity DESC

--------------------SALES and Quantity By payment_method
SELECT p.payment_type,
ROUND(SUM(o.Total_Amount),2) AS Total_Sales,SUM(o.Quantity) AS Total_Quantity 
FROM orders AS o
LEFT JOIN orderpayments  AS p
ON o.order_id=p.order_id
GROUP BY p.payment_type
ORDER BY Total_Sales DESC,Total_Quantity DESC


---------------Total_Sales ANd Total_Quantity By customer Type
SELECT c.customer_type,COUNT(distinct o.Customer_id) AS No_of_customers,
ROUND(SUM(o.total_amount),2) AS Total_Sales,
SUM(o.total_quantity) AS Total_Quantity
FROM Customer360 AS c
RIGHT JOIN order360 AS o
ON c.Customer_id=o.customer_id
GROUP BY customer_type
ORDER BY Total_Sales DESC

----------------top 10 customers
SELECT TOP 10 c.Customer_id,
ROUND(o.Total_Amount,2) AS Total_Revenue
FROM Customer360 AS c
LEFT  JOIN  orders AS o
ON c.Customer_id=o.customer_id
ORDER BY Total_Revenue DESC
--------------------------------------
SELECT 
Gender,customer_state,COUNT(*) AS Customer_Count,
AVG(Revenue) AS Avg_Revenue,AVG(Total_profit_for_seller) AS Avg_Profit,
AVG(No_of_transaction) AS Avg_Transactions,AVG(avg_rating) AS Avg_Rating
FROM Customer360
GROUP BY Gender, customer_state
ORDER BY Customer_Count DESC

--------------------------------------------------
------------------weekday and weekend analysis
SELECT 
CASE WHEN weekend_trans_flag = 1 THEN 'Weekend' ELSE 'Weekday' END AS Day_Type,
COUNT(*) AS Order_Count,
ROUND(SUM(total_amount),2) AS Total_Sales,
ROUND(AVG(total_amount),2) AS Avg_Order_Value,
ROUND(SUM(total_profit),2) AS Total_Profit,
ROUND(AVG(total_profit),2) AS Avg_Profit_Per_Order,
ROUND(AVG(no_of_products),2) AS Avg_Items_Per_Order
FROM Order360
GROUP BY weekend_trans_flag



--------TOP 10 ORDERS
SELECT TOP 10 o.order_id,ROUND(SUM(o.Total_Amount),2) AS Total_Revenue
FROM Orders AS o
GROUP BY o.order_id
ORDER BY Total_Revenue DESC





------MONTHLY AND YEAR WIES ANALYSIS
SELECT YEAR(bill_date_timestamp) AS Year,
MONTH(bill_date_timestamp) AS Month_number,
FORMAT(bill_date_timestamp,'MMMM') AS Month_name,
COUNT(*) AS Order_Count,
ROUND(SUM(total_amount),2) AS Total_Sales,
ROUND(AVG(total_amount),2) AS Avg_Order_Value,
ROUND(SUM(total_profit),2) AS Total_Profit,
ROUND(SUM(total_discount),2) AS Total_Discount,
ROUND(AVG(no_of_products),2) AS Avg_Items_Per_Order
FROM Order360
GROUP BY YEAR(bill_date_timestamp), MONTH(bill_date_timestamp),FORMAT(bill_date_timestamp,'MMMM')
ORDER BY Year, Month_number,Total_Sales DESC

----year wise analysis
SELECT YEAR(bill_date_timestamp) AS Year,
COUNT(*) AS Order_Count,
SUM(total_amount) AS Total_Sales,
AVG(total_amount) AS Avg_Order_Value,
SUM(total_profit) AS Total_Profit,
SUM(total_discount) AS Total_Discount,
AVG(no_of_products) AS Avg_Items_Per_Order
FROM Order360
GROUP BY YEAR(bill_date_timestamp)
ORDER BY Year

-------Popular categories/Popular Products by store
SELECT s.StoreID,
p.Category,
COUNT(o.order_id) AS Total_Orders,
ROUND(SUM(o.Total_Amount),2) AS Total_Sales
FROM orders AS o
LEFT JOIN StoresInfo AS s ON o.Delivered_StoreID = s.StoreID
LEFT JOIN ProductInfo AS p ON o.product_id = p.product_id
GROUP BY s.StoreID, p.Category
ORDER BY  Total_Sales DESC,Total_Orders DESC;


---------Popular categories/Popular Products by city.
SELECT s.seller_city,
p.Category,
COUNT(o.order_id) AS Total_Orders,
ROUND(SUM(o.Total_Amount),2) AS Total_Sales
FROM orders AS o
LEFT JOIN StoresInfo AS s ON o.Delivered_StoreID = s.StoreID
LEFT JOIN ProductInfo AS p ON o.product_id = p.product_id
GROUP BY s.seller_city, p.Category
ORDER BY  Total_Sales DESC,Total_Orders DESC;

-----------Popular categories/Popular Products by state
SELECT s.seller_state,
p.Category,
COUNT(o.order_id) AS Total_Orders,
ROUND(SUM(o.Total_Amount),2) AS Total_Sales
FROM orders AS o
LEFT JOIN StoresInfo AS s ON o.Delivered_StoreID = s.StoreID
LEFT JOIN ProductInfo AS p ON o.product_id = p.product_id
GROUP BY s.seller_state, p.Category
ORDER BY  Total_Sales DESC,Total_Orders DESC;

---------Popular categories/Popular Products by region
SELECT s.Region,
p.Category,
COUNT(o.order_id) AS Total_Orders,
ROUND(SUM(o.Total_Amount),2) AS Total_Sales
FROM orders AS o
LEFT JOIN StoresInfo AS s ON o.Delivered_StoreID = s.StoreID
LEFT JOIN ProductInfo AS p ON o.product_id = p.product_id
GROUP BY s.Region, p.Category
ORDER BY  Total_Sales DESC,Total_Orders DESC;







-----Top 10 most expensive products & contribution to sales
SELECT TOP 10 p.product_id,p.category,ROUND(o.MRP,2) AS Price,
ROUND(SUM(o.Total_Amount),2) AS Total_Sales,SUM(o.Quantity) AS Total_Quantity
FROM ProductInfo p
RIGHT JOIN orders o 
ON p.product_id = o.product_id
GROUP BY p.product_id, p.category, o.MRP
ORDER BY o.MRP DESC;

-------
-- Top 10 performing stores
SELECT TOP 10 s.StoreID,ROUND(SUM(o.Total_Amount),2) AS Total_Sales
FROM Store360 AS s
RIGHT JOIN orders AS o
ON s.StoreID=o.Delivered_StoreID
GROUP BY s.StoreID
ORDER BY Total_Sales DESC;

-- Worst 10 performing stores
SELECT TOP 10 s.StoreID,ROUND(SUM(o.Total_Amount),2) AS Total_Sales
FROM StoresInfo AS s
 JOIN orders AS o
ON s.StoreID=o.Delivered_StoreID
GROUP BY s.StoreID
ORDER BY Total_Sales ASC;

---- top 10  stores by total_customers
SELECT  TOP 10 t.Delivered_StoreID AS store,COUNT(o.customer_id) AS total_customers 
from Order360 AS o
LEFT  JOIN orders AS t
ON o.order_id=t.order_id
LEFT JOIN  StoresInfo AS s
ON t.Delivered_StoreID=s.StoreID
GROUP BY t.Delivered_StoreID 
ORDER BY total_customers DESC

------- top   stores_city  by total_customers

SELECT  s.seller_city AS store_city,COUNT(o.customer_id) AS total_customers 
from Order360 AS o
LEFT  JOIN orders AS t
ON o.order_id=t.order_id
LEFT JOIN  StoresInfo AS s
ON t.Delivered_StoreID=s.StoreID
GROUP BY s.seller_city
ORDER BY total_customers DESC

---most customer from which state
SELECT   c.customer_state ,COUNT(o.customer_id) AS total_customers 
from Order360 AS o
LEFT JOIN Customer360 AS c
ON o.customer_id=c.Customer_id
GROUP BY c.customer_state 
ORDER BY total_customers DESC



------customer behaviour
--Segment the customers (divide the customers into groups) based on the revenue
SELECT customer_id,ROUND(Revenue,2) Total_Revenue, CASE WHEN Revenue>=100000 THEN 'Premium' 
WHEN Revenue >=50000 THEN 'Gold'
WHEN Revenue >=10000 THEN 'Silver'
ELSE 'Standard'
END AS revenue_Segment
FROM customer360

------groups
SELECT revenue_segment,Count(customer_id) AS total_customer_segment
FROM
(SELECT customer_id,ROUND(Revenue,2) Total_Revenue, CASE WHEN Revenue>=12000 THEN 'Premium' 
WHEN Revenue >=9000 THEN 'Gold'
WHEN Revenue >=5000 THEN 'Silver'
ELSE 'Standard'
END AS revenue_Segment
FROM customer360) AS t
GROUP BY revenue_segment



-----count of customer by gender
WITH TotalSales AS (
    SELECT SUM(Total_Amount) AS Grand_Total_Sales
    FROM Orders
)
SELECT c.gender, COUNT(DISTINCT o.Customer_id) AS Total_customers,
ROUND(SUM(o.Total_Amount),2) AS total_Sales,
ROUND(SUM(o.Total_Amount) * 100.0 / ts.Grand_Total_Sales,2) AS sales_percentage
FROM Orders AS o
LEFT JOIN Customers AS c 
ON o.Customer_id = c.Custid
CROSS JOIN TotalSales ts
GROUP BY c.gender, ts.Grand_Total_Sales

---Find out the number of customers who purchased in all the channels and find the key metrics.
SELECT o.customer_id
FROM Orders AS o
GROUP BY o.customer_id
HAVING COUNT(DISTINCT o.channel) = (
SELECT COUNT(DISTINCT channel) FROM orders
)

--Understand the behavior of one time buyers and repeat buyers
SELECT o.customer_id,
CASE WHEN c.first_transactio_date=c.last_transacion_date  THEN ' one time buyers' ELSE 'repeat buyers' END AS buyers
FROM orders AS o
LEFT JOIN Customer360 AS c
ON o.customer_id=c.Customer_id
GROUP BY o.customer_id, c.first_transactio_date,c.last_transacion_date

------HOW MANY one time buyers and repeat buyers
SELECT buyers_type,COUNT(customer_id) AS Total_buyers ,ROUND(SUM(Revenue),2) AS total_Sales,SUM(Quantity) AS Total_Quantity FROM 
(SELECT o.customer_id,c.Revenue,o.Quantity,
CASE WHEN c.first_transactio_date=c.last_transacion_date THEN ' one time buyers' ELSE 'repeat buyers' END AS buyers_type
FROM Orders AS o
LEFT JOIN Customer360 AS c
ON o.customer_id=c.Customer_id
GROUP BY o.customer_id,c.first_transactio_date,c.last_transacion_date,c.Revenue,o.Quantity) AS t
GROUP BY buyers_type

--Understand the behavior of discount seekers & non discount seekers
SELECT o.customer_id,
CASE WHEN o.total_discount >0 THEN 'discount seekers ' ELSE 'non discount seekers' END AS seekers
FROM Order360 AS o
LEFT JOIN Customer360 AS c
ON o.customer_id=c.Customer_id
GROUP BY o.customer_id, o.total_discount

------HOW much discount seekers & non discount seekers
SELECT seekers,COUNT(customer_id) AS Total_customers
FROM
(SELECT o.customer_id,
CASE WHEN o.total_discount >0 THEN 'discount seekers ' ELSE 'non discount seekers' END AS seekers
FROM Order360 AS o
LEFT JOIN Customer360 AS c
ON o.customer_id=c.Customer_id
GROUP BY o.customer_id, o.total_discount) AS t
GROUP BY seekers

--Understand the behavior of customers who purchased one category and purchased multiple categories
SELECT category_count ,COUNT(customer_id) AS Total_customer,
CASE WHEN category_count=1 THEN 'purchased one category' ELSE 'purchased multiple categories' END  AS category_type
FROM Customer360
GROUP BY category_count

----how much customers who purchased one category and purchased multiple categories
SELECT 
CASE WHEN category_count = 1 THEN 'purchased one category' ELSE 'purchased multiple categories' END AS category_type,
COUNT(Distinct customer_id) AS Total_customer
FROM Customer360
GROUP BY CASE WHEN category_count = 1 THEN 'purchased one category' ELSE 'purchased multiple categories' END;


----revenue based customers and total_customers
SELECT revenue_based_customers,ROUND(SUM(Total_Amount),2) AS Total_Sales,COUNT(distinct customer_id) AS Total_Customers , 
ROUND(COUNT(DISTINCT customer_id)*100.0  / (SELECT Count(*) FROM customers), 2) AS percentage
FROM (
SELECT c.customer_id,o.Total_Amount,
CASE WHEN SUM(o.Total_Amount)>=3000 THEN 'high_revenue_customers'
WHEN SUM(o.Total_Amount)>=1500 THEN 'medium_revenue_customers'
Else 'low_revenue_customers'
END AS revenue_based_customers
from orders as o
LEFT JOIN Customer360 AS c
ON o.Customer_id=c.Customer_id
GROUP BY c.Customer_id,o.Total_Amount) AS t
GROUP BY revenue_based_customers

----------revenue based customers
SELECT revenue_based_customers,ROUND(SUM(Total_Amount),2) AS Total_Sales, 
ROUND(sum(Total_Amount)*100.0  / (SELECT sum(Total_Amount) FROM orders), 2) AS percentage
FROM (
SELECT c.customer_id,o.Total_Amount,
CASE WHEN SUM(o.Total_Amount)>=3000 THEN 'high_revenue_customers'
WHEN SUM(o.Total_Amount)>=1500 THEN 'medium_revenue_customers'
Else 'low_revenue_customers'
END AS revenue_based_customers
from orders as o
LEFT JOIN Customer360 AS c
ON o.Customer_id=c.Customer_id
GROUP BY c.Customer_id,o.Total_Amount) AS t
GROUP BY revenue_based_customers


--Divide the customers into groups based on Recency, Frequency, and Monetary (RFM Segmentation) 
create table RFM_segment_table(Customer_id VARCHAR(50),
last_transaction_date DATETIME2,
max_transaction_date  DATETIME2,
Recency INT ,
Frequency INT,
Monetory Decimal(10,2),
recency_seg_words VARCHAR(50),
recency_seg_value INT,
frequency_seg_words VARCHAR(50),
frequency_seg_value INT,
monetary_seg_words VARCHAR(50),
monetary_seg_value INT,
final_segment_value INT,
FM_segment VARCHAR(100),
final_segmentation VARCHAR(100),
Total_Sales float
)

INSERT INTO RFM_segment_table(Customer_id ,
last_transaction_date , Max_Transaction_date,
Recency,
Frequency,Monetory ,recency_seg_words ,recency_seg_value,
frequency_seg_words ,frequency_seg_value,monetary_seg_words ,monetary_seg_value,
final_segment_value ,FM_segment ,final_segmentation,Total_Sales )

SELECT c.Customer_id,MAX(o.Bill_date_timestamp) AS last_transaction_date ,'2023-09-30 00:00:00' AS Max_Transaction_date,
DATEDIFF(day,MAX(o.Bill_date_timestamp),'2023-09-30 00:00:00' ) AS Recency,
COUNT(o.order_id) AS Frequency,SUM(o.Total_amount) AS Monetary,
CASE
WHEN DATEDIFF(day, MAX(o.Bill_date_timestamp) , '2023-09-30 00:00:00') <= 30 THEN 'Active'
WHEN DATEDIFF(day, MAX(o.Bill_date_timestamp) , '2023-09-30 00:00:00') <= 100 THEN 'At Risk'
ELSE 'Churn'
END AS recency_seg_words,

CASE
WHEN DATEDIFF(day, MAX(o.Bill_date_timestamp) , '2023-09-30 00:00:00') <= 30 THEN 3
WHEN DATEDIFF(day, MAX(o.Bill_date_timestamp) , '2023-09-30 00:00:00') <= 100 THEN 2
WHEN DATEDIFF(day, MAX(o.Bill_date_timestamp) , '2023-09-30 00:00:00') >100 THEN 1
END AS recency_seg_value,


CASE 
WHEN COUNT(o.order_id)>=7 THEN 'High'
WHEN COUNT(o.order_id) between 4 and 6 THEN 'medium'
WHEN COUNT(o.order_id) between 1 and 3 THEN 'low'
END AS frequency_seg_words,

CASE
WHEN COUNT(o.order_id)>=7 THEN 3
WHEN COUNT(o.order_id)>=4 THEN 2
ELSE 1
END AS frequency_seg_value,

CASE 
WHEN  SUM(o.Total_amount)>=5000 THEN 'High'
WHEN SUM(o.Total_amount) between 1000 and 4999 THEN 'medium'
WHEN SUM(o.Total_amount) <1000 THEN 'low'
END AS monetary_seg_words,

CASE
WHEN SUM(o.Total_amount) >= 5000 THEN 3
WHEN SUM(o.Total_amount) >= 1000 THEN 2
ELSE 1
END AS monetary_seg_value,

CASE
WHEN DATEDIFF(day, MAX(o.Bill_date_timestamp) , '2023-09-30 00:00:00') <= 30 THEN 3
WHEN DATEDIFF(day,MAX(o.Bill_date_timestamp) , '2023-09-30 00:00:00') <= 100 THEN 2
WHEN DATEDIFF(day, MAX(o.Bill_date_timestamp) , '2023-09-30 00:00:00') >100 THEN 1
END  +
CASE
WHEN COUNT(o.order_id)>=7 THEN 3
WHEN COUNT(o.order_id)>=4 THEN 2
ELSE 1
END +
CASE
WHEN SUM(o.Total_amount) >= 5000 THEN 3
WHEN SUM(o.Total_amount) >= 1000 THEN 2
ELSE 1
END AS final_segment_value,

CASE
WHEN SUM(o.Total_amount) >= 5000 AND COUNT(o.order_id) >= 7 THEN 'Platinum'
WHEN SUM(o.Total_amount) >= 5000 AND COUNT(o.order_id) >= 4 THEN 'Gold'
WHEN SUM(o.Total_amount) >= 1000 AND COUNT(o.order_id) >= 4 THEN 'Silver'
ELSE 'Standard'
END AS FM_segment,

CONCAT(
CASE
WHEN DATEDIFF(day,  MAX(o.Bill_date_timestamp) , '2023-09-30 00:00:00') <= 30 THEN 'Active'
WHEN DATEDIFF(day,  MAX(o.Bill_date_timestamp) ,'2023-09-30 00:00:00') <= 100 THEN 'At Risk'
ELSE 'Churn'
END,
'_',
 CASE
WHEN SUM(o.Total_amount) >= 5000 AND COUNT(o.order_id) >= 7 THEN 'Platinum'
WHEN SUM(o.Total_amount) >= 5000 AND COUNT(o.order_id) >= 4 THEN 'Gold'
WHEN SUM(o.Total_amount) >= 1000 AND COUNT(o.order_id) >= 4 THEN 'Silver'
ELSE 'Standard'
END
) AS final_segmentation,
SUM(c.Revenue) AS Total_Sales

FROM Customer360 AS c
 JOIN orders AS o
ON c.Customer_id=o.Customer_id
WHERE o.Bill_date_timestamp BETWEEN '2023-04-01 00:00:00' AND '2023-09-30 00:00:00'
GROUP BY c.Customer_id


select * from rfm_segment_table

------No Of Customers new buers By Each Stores

SELECT s.StoreID,COUNT(distinct c.Customer_id) AS no_of_customers
FROM Customer360 AS c
JOIN orders AS o
ON c.Customer_id=o.Customer_id
JOIN StoresInfo AS s
ON o.Delivered_StoreID=s.StoreID
where c.customer_type='New_Customer'
GROUP BY s.StoreID

-----------No Of Customers new buers By region
SELECT s.Region,COUNT(distinct c.Customer_id) AS no_of_customers
FROM Customer360 AS c
JOIN orders AS o
ON c.Customer_id=o.Customer_id
JOIN StoresInfo AS s
ON o.Delivered_StoreID=s.StoreID
where c.customer_type='New_Customer'
GROUP BY s.Region

-----------No Of Customers new buers By Each state
SELECT s.seller_state,COUNT(distinct c.Customer_id) AS no_of_customers
FROM Customer360 AS c
JOIN orders AS o
ON c.Customer_id=o.Customer_id
JOIN StoresInfo AS s
ON o.Delivered_StoreID=s.StoreID
where c.customer_type='New_Customer'
GROUP BY s.seller_state

-----sales trends and patterns
SELECT FORMAT(Bill_date_timestamp,'dddd') AS day_name,ROUND(SUM(Total_Amount),2) AS total_SALES ,
ROUND(SUM(Total_Amount) * 100.0 /(SELECT SUM(Total_Amount) FROM orders), 2) AS sales_percentage
from orders
GROUP BY FORMAT(Bill_date_timestamp,'dddd') 

-----sales trends and patterns  by month
SELECT FORMAT(Bill_date_timestamp,'MMMM') AS day_name,ROUND(SUM(Total_Amount),2) AS total_SALES ,
ROUND(SUM(Total_Amount) * 100.0 /(SELECT SUM(Total_Amount) FROM orders), 2) AS sales_percentage
from orders
GROUP BY FORMAT(Bill_date_timestamp,'MMMM') 

-----sales trends and patterns  by  year month
SELECT FORMAT(Bill_date_timestamp,'yyyy-MMMM') AS day_name,ROUND(SUM(Total_Amount),2) AS total_SALES ,
ROUND(SUM(Total_Amount) * 100.0 /(SELECT SUM(Total_Amount) FROM orders), 2) AS sales_percentage
from orders
GROUP BY FORMAT(Bill_date_timestamp,'yyyy-MMMM') 


------------pareto analysis
WITH category_sales AS (
SELECT p.category,ROUND(SUM(o.Total_Amount),2) AS sales
FROM
Orders o
INNER JOIN ProductInfo p
ON o.product_id = p.product_id
GROUP BY p.category
),
category_sales_ranked AS (
SELECT category,sales,SUM(sales) OVER (ORDER BY sales DESC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_sales,
SUM(sales) OVER () AS total_sales
FROM category_sales
)
SELECT category,sales,cumulative_sales,ROUND(cumulative_sales * 100.0 / total_sales, 2) AS cumulative_pct_of_sales
FROM category_sales_ranked
ORDER BY sales DESC

------cross selling products
SELECT *
FROM (
SELECT main.category AS Main_Category,p.category AS Sold_With_Category,
COUNT(DISTINCT o1.order_id) AS Orders_Count,ROW_NUMBER() OVER (PARTITION BY main.category ORDER BY COUNT(DISTINCT o1.order_id) DESC) AS rn
FROM Orders o1
JOIN ProductInfo main 
ON o1.product_id = main.product_id
JOIN Orders o2 
ON o1.order_id = o2.order_id AND o1.product_id <> o2.product_id
JOIN ProductInfo p 
ON o2.product_id = p.product_id
GROUP BY main.category,p.category
) ranked
WHERE ranked.rn <= 5
ORDER BY Main_Category, Orders_Count DESC

SELECT  *
FROM (
SELECT main.category AS Main_Category,cros.category AS Sold_With_Category,
COUNT(DISTINCT o1.order_id) AS Orders_Count,ROW_NUMBER() OVER (PARTITION BY main.category 
ORDER BY COUNT(DISTINCT o1.order_id) DESC
) AS rn
FROM Orders o1
JOIN ProductInfo main ON o1.product_id = main.product_id
JOIN Orders o2 ON o1.order_id = o2.order_id AND o1.product_id <> o2.product_id
JOIN ProductInfo cros ON o2.product_id = cros.product_id
GROUP BY main.category,cros.category
) ranked
WHERE rn <= 5
ORDER BY Main_Category, Orders_Count DESC

----cross selling products
-- Top 10 product pairs sold together
SELECT o1.product_id AS product_id_1,o2.product_id AS product_id_2,COUNT(DISTINCT o1.order_id) AS num_orders
FROM Orders o1
JOIN Orders o2 ON o1.order_id = o2.order_id AND o1.product_id < o2.product_id
GROUP BY o1.product_id, o2.product_id
ORDER BY num_orders DESC


-- Top 10 product trios sold together
SELECT top 10 o1.product_id AS product_id_1,o2.product_id AS product_id_2,o3.product_id AS product_id_3,
COUNT(DISTINCT o1.order_id) AS num_orders
FROM Orders o1 
JOIN Orders o2 
ON o1.order_id = o2.order_id AND o1.product_id < o2.product_id
JOIN Orders o3 
ON o1.order_id = o3.order_id AND o2.product_id < o3.product_id
GROUP BY o1.product_id, o2.product_id, o3.product_id
ORDER BY num_orders DESC



