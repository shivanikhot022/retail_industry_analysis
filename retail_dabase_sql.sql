SELECT * FROM customers
SELECT * FROM orders
SELECT * FROM orderpayments
SELECT * FROM OrderReview_Ratings
SELECT * FROM StoreInfo
SELECT * FROM  ProductInfo

--count of records in each table before cleaning
SELECT count(custid) as records FROM customers
SELECT count(order_id) as records  FROM orders
SELECT count(order_id) as records  FROM orderpayments
SELECT count(order_id) as records  FROM OrderReview_Ratings
SELECT count(StoreID) as records  FROM StoresInfo
SELECT  count(product_id) as records  FROM  ProductInfo

------------------DATA CHECKS FOR CUSTOMER TABLE -----------

SELECT COUNT( Distinct Custid) as count_customers
FROM customers

--duplicates
SELECT Custid,customer_city,customer_state,Gender,COUNT(*) as duplicates FROM customers
GROUP BY Custid,customer_city,customer_state,Gender
HAVING COUNT(*)>1

--null values
SELECT * FROM customers
WHERE  customer_city IS NULL 
OR customer_state IS NULL
OR Gender IS NULL

--NA VALUES
SELECT * FROM customers
WHERE customer_city LIKE '%N/A%'
OR customer_state  LIKE '%N/A%'
OR Gender  LIKE '%N/A%'

--special characters
SELECT * FROM customers
WHERE  customer_city LIKE '%[^a-zA-Z0-9 ]%' 
OR customer_state  LIKE '%[^a-zA-Z0-9 ]%' 
OR Gender  LIKE '%[^a-zA-Z0-9 ]%'

-----18 rows that contains @ symbol in city
SELECT * FROM customers
WHERE customer_city LIKE '% @%'
OR customer_state  LIKE '% @%'
OR Gender  LIKE '% @%'

--CUSTOMERS THAT NOT HAVE ANY RECORDS IN ORDERS TABLE no .of such records are 866
SELECT * FROM customers AS c
LEFT JOIN orders AS  o
ON c.Custid=o.Customer_id
WHERE o.Customer_id IS NULL


--the customers  which do not have any records in orderpayment no .of such records are 866
SELECT DISTINCT c.Custid ,p.payment_type,p.payment_value    
FROM customers AS c
LEFT JOIN orders AS  o
ON c.Custid=o.Customer_id
LEFT JOIN orderpayments AS p
ON o.order_id=p.order_id
WHERE o.Customer_id IS NULL

------------------DATA CHECKS FOR ORDERS TABLE -----------

--duplicates
SELECT order_id,product_id,Customer_id,Quantity,MRP,Total_Amount,Cost_Per_Unit,Channel,Delivered_StoreID,
Bill_date_timestamp,count(*) as duplicates FROM orders
GROUP BY order_id,product_id,Customer_id,Quantity,MRP,Total_Amount,Cost_Per_Unit,Channel,Delivered_StoreID,Bill_date_timestamp
HAVING COUNT(*)>1

--null values
SELECT * FROM orders
WHERE Customer_id IS NULL 
OR order_id IS NULL
OR product_id IS NULL
OR Quantity IS NULL
OR Cost_Per_Unit IS NULL
OR MRP IS NULL
OR Total_Amount IS NULL
OR Channel IS NULL
OR Delivered_StoreID IS NULL
OR Bill_date_timestamp IS NULL

--NA VALUES
SELECT * FROM orders
WHERE order_id LIKE '%N/A%'
OR product_id  LIKE '%N/A%'
OR Customer_id  LIKE '%N/A%'
OR QUANTITY LIKE '%N/A%'
OR Discount LIKE '%N/A%'
OR Cost_Per_Unit LIKE '%N/A%'
OR Total_Amount LIKE '%N/A%'
OR Channel LIKE '%N/A%'
OR Delivered_StoreID LIKE '%N/A%'
OR Bill_date_timestamp LIKE '%N/A%'

--SPECIAL CHARACTERS
SELECT * FROM orders
WHERE order_id LIKE  '%[^a-zA-Z0-9 ]%' 
OR product_id  LIKE  '%[^a-zA-Z0-9 ]%' 
OR Customer_id  LIKE  '%[^a-zA-Z0-9 ]%' 
OR QUANTITY LIKE  '%[^a-zA-Z0-9 ]%' 
OR Discount LIKE  '%[^a-zA-Z0-9 ]%' 
OR Cost_Per_Unit LIKE  '%[^a-zA-Z0-9 ]%' 
OR Total_Amount LIKE  '%[^a-zA-Z0-9 ]%' 
OR Channel LIKE  '%[^a-zA-Z0-9 ]%' 
OR Delivered_StoreID LIKE  '%[^a-zA-Z0-9 ]%' 
OR Bill_date_timestamp LIKE  '%[^a-zA-Z0-9 ]%' 

SELECT * FROM orders
WHERE Discount LIKE  '%[^a-zA-Z0-9 ]%' 
OR Cost_Per_Unit LIKE '%[^a-zA-Z0-9 .]%'
OR Total_Amount LIKE  '%[^a-zA-Z0-9 .]%'

---incorrect total amount
SELECT order_id,Total_Amount,(Quantity*(MRP-Discount)) as correct_total_amount
FROM orders
WHERE Total_Amount<>(Quantity*(MRP-Discount))

SELECT order_id,Total_Amount,(Quantity*(MRP-Discount))as correct_total_amount,
(Total_Amount-(Quantity*(MRP-Discount))) AS DIFF
FROM orders
WHERE (Total_Amount-(Quantity*(MRP-Discount)))>1

---order that are not in orderspayment  NO OF SUCH RECORDS ARE 3
SELECT * FROM orders AS o
LEFT JOIN orderpayments AS p
ON o.order_id=P.order_id
WHERE p.order_id IS NULL

--orderid that have multiple customers  NO OF SUCH RECORDS ARE 5
SELECT order_id,COUNT(DISTINCT customer_id) AS customer_count
FROM Orders
GROUP BY order_id
HAVING COUNT(DISTINCT customer_id) > 1;



------------------DATA CHECKS FOR ORDERPAYMENT -----------

SELECT COUNT(order_id) AS total_orders,COUNT( Distinct order_id) as distinct_count_orders
FROM orderpayments

--duplicates  NO of records are 308
SELECT order_id, payment_type, payment_value, COUNT(*)
FROM OrderPayments
GROUP BY order_id, payment_type, payment_value
HAVING COUNT(*) > 1


--null values
SELECT * FROM orderpayments
WHERE  order_id IS NULL 
OR payment_type IS NULL
OR payment_value IS NULL

--NA VALUES
SELECT * FROM orderpayments
WHERE order_id LIKE '%N/A%'
OR payment_type  LIKE '%N/A%'
OR payment_value  LIKE '%N/A%'

--special characters
SELECT * FROM customers
WHERE  customer_city LIKE '%[^a-zA-Z0-9 ]%' 
OR customer_state  LIKE '%[^a-zA-Z0-9 ]%' 
OR Gender  LIKE '%[^a-zA-Z0-9 ]%' 

--ORDERS THAT CONATINS PAYMENT VALUE 0   no of such records 9
SELECT * FROM orderpayments
WHERE payment_value =0

--orders in payment table that are not in orders table  no of such records 830
SELECT * FROM orderpayments AS o
LEFT JOIN orders AS p
ON o.order_id=p.order_id
WHERE p.order_id IS NULL

------------------DATA CHECKS FOR ORDER REVIEW RATINGS TABLE -----------

SELECT COUNT(order_id) AS total_orders,COUNT( Distinct order_id) as distinct_count_orders
FROM OrderReview_Ratings

--duplicates   348 duplicates records
SELECT order_id, Customer_Satisfaction_Score,COUNT(*)
FROM OrderReview_Ratings
GROUP BY order_id, Customer_Satisfaction_Score
HAVING COUNT(*) > 1


--null values
SELECT * FROM OrderReview_Ratings
WHERE  order_id IS NULL 
OR Customer_Satisfaction_Score IS NULL


--NA VALUES
SELECT * FROM OrderReview_Ratings
WHERE order_id LIKE '%N/A%'
OR Customer_Satisfaction_Score  LIKE '%N/A%'

--special characters
SELECT * FROM OrderReview_Ratings
WHERE  order_id LIKE '%[^a-zA-Z0-9 ]%' 
OR Customer_Satisfaction_Score  LIKE '%[^a-zA-Z0-9 ]%' 

--orders id that are not have any details in orders table  no of such records 778
SELECT * FROM orders AS o
right JOIN OrderReview_Ratings AS r
ON o.order_id=r.order_id
WHERE o.order_id IS NULL

--orders that are not have any ratings
SELECT *
FROM Orders o
LEFT JOIN OrderReview_Ratings r
ON o.order_id = r.order_id
WHERE r.order_id IS NULL;

--orders that have more customer ratings  no of such records 552
SELECT DISTINCT r.order_id
FROM OrderReview_Ratings as r
INNER JOIN orders AS o ON r.order_id = o.order_id
INNER JOIN customers AS c ON o.Customer_id = c.Custid
WHERE r.order_id IN (
    SELECT order_id
    FROM OrderReview_Ratings
    GROUP BY order_id
    HAVING COUNT(*) > 1
);

-------------------------------------------------------------------------
--                    DATA CLEANING 
--------------------------------------------------------------------------


---DATA CLEANING FOR THE CUSTOMER TABLE
SELECT * FROM customers

--NO NEED TO CLEAN THE DATA

----------**************************************------------------------

------DATA CLEANING FOR THE STORESINFO TABLE
WITH DUPLICATE_RECORDS AS  ---REMOVING DUPLICATE RECORD
(
SELECT *,
ROW_NUMBER() OVER ( PARTITION BY StoreID, seller_city, seller_state, Region
ORDER BY (SELECT NULL)   
) AS rn
FROM StoresInfo
)
DELETE FROM DUPLICATE_RECORDS WHERE rn > 1;

--adding constraint primary key
ALTER TABLE StoresInfo
ADD CONSTRAINT store_primary PRIMARY KEY ([StoreID]);


----------***********************************------------------------

------DATA CLEANING FOR THE PRODUCTINFO TABLE

UPDATE ProductInfo
SET Category='Others'
WHERE Category LIKE '%N/A%'

----------****************************************------------------------

-------DATA CLEANING FOR THE [dbo].[OrderReview_Ratings] TABLE

---FINDING THE RECORDS WHICH ARE NOT IN ORDERS TABLE  no of such records 778
SELECT * FROM OrderReview_Ratings
WHERE order_id NOT IN (SELECT DISTINCT order_id FROM orders)

--DELETING THE RECORDS WHICH ARE NOT IN ORDERS TABLE
DELETE FROM OrderReview_Ratings
WHERE order_id NOT IN (SELECT DISTINCT order_id FROM orders)

---CALCULATING THE AVERAGE RATE PER ORDERS
SELECT DISTINCT  order_id,CAST(AVG(Customer_Satisfaction_Score) AS float) AS avg_ratings
FROM OrderReview_Ratings
GROUP BY order_id

--creating new table to store avg_ratings    98666 RECORDS INSERTED INTO NEW TABLE

SELECT DISTINCT  order_id,CAST(AVG(Customer_Satisfaction_Score) AS float) AS avg_ratings
INTO OrderReview_Ratings_New
FROM OrderReview_Ratings
GROUP BY order_id






---CREATING THE OTHER TABLE to store particualr_ratings
SELECT
order_id,
SUM(CASE WHEN Customer_Satisfaction_Score = 1 THEN 1 ELSE 0 END) AS rate_1,
SUM(CASE WHEN Customer_Satisfaction_Score = 2 THEN 1 ELSE 0 END) AS rate_2,
SUM(CASE WHEN Customer_Satisfaction_Score = 3 THEN 1 ELSE 0 END) AS rate_3,
SUM(CASE WHEN Customer_Satisfaction_Score = 4 THEN 1 ELSE 0 END) AS rate_4,
SUM(CASE WHEN Customer_Satisfaction_Score = 5 THEN 1 ELSE 0 END) AS rate_5,
 AVG(Customer_Satisfaction_Score) AS "Total_Avg_Rating"
 INTO particualr_ratings
FROM OrderReview_Ratings
GROUP BY order_id
ORDER BY order_id;

SELECT * FROM particualr_ratings

---------*****************************************------------------------

----------DATA CLEANING FOR [dbo].[orders] THE TABLE

--proper date format   42551 records affected
UPDATE orders
SET Bill_date_timestamp = FORMAT(CONVERT(datetime, Bill_date_timestamp, 105), 'MM-dd-yyyy HH:mm')
WHERE Bill_date_timestamp LIKE '[0-9][0-9]-[0-9][0-9]-[0-9][0-9][0-9][0-9] %';

UPDATE orders
SET Bill_date_timestamp = FORMAT(CAST(Bill_date_timestamp AS datetime), 'yyyy-MM-dd HH:mm')
WHERE ISDATE(Bill_date_timestamp) = 1;

--changing the datatype
ALTER TABLE orders
ALTER COLUMN Bill_date_timestamp datetime2;

--drop the records which are no in time periods   13 rows deleted
DELETE FROM orders
WHERE Bill_date_timestamp NOT BETWEEN '2021-09-01' AND '2023-12-31'

----comparing the total amount with formula
select order_id,Total_Amount,Quantity*(MRP-Discount) as correct
from orders
where Total_Amount<>Quantity*(MRP-Discount) 

---comapring the total_amount and payment_values
WITH CTE AS
(
SELECT o.order_id,SUM(Total_amount) AS final_amount,SUM(p.payment_value) as payment_value
FROM orders AS o
LEFT JOIN orderpayments AS p
ON o.order_id=p.order_id
GROUP BY o.order_id
)
SELECT * FROM CTE
WHERE final_amount <> payment_value
--- to remove cumulative records   10223 records deleted
WITH cte1 AS (
SELECT *,
        ROW_NUMBER() OVER (PARTITION BY order_id, product_id ORDER BY quantity DESC) AS rn
    FROM orders
)
DELETE FROM cte1
WHERE rn > 1;

---deleting orders that are not in orders
DELETE FROM orderpayments
WHERE order_id not in(select order_id from orders)

---droping the records which are not in orderpayments
DELETE FROM orders
WHERE order_id NOT IN (SELECT order_id FROM orderpayments)

---RECORDS WHICH ARE NOT IN CUSTOMERS
SELECT * FROM orders
WHERE Customer_id NOT IN (SELECT Custid FROM customers)

----comparing total_amount with payment value 6389
WITH cte1 AS (
SELECT  o.order_id,SUM(c.Total_Amount) AS total_amount,SUM(o.payment_value) as total_payment 
FROM orders AS c
INNER JOIN orderpayments AS o
ON c.order_id=o.order_id
GROUP BY o.order_id)

SELECT * from cte1
where ( total_amount-total_payment)>1

SELECT 
  t2.order_id,
  t1.total_amount,
  t2.total_payment,
  (t1.total_amount - t2.total_payment) AS diff
FROM
  (SELECT order_id, SUM(Total_Amount) AS total_amount
   FROM orders
   GROUP BY order_id) AS t1
LEFT JOIN
  (SELECT order_id, SUM(payment_value) AS total_payment
   FROM [dbo].[orderpayments]
   GROUP BY order_id) AS t2
ON t1.order_id = t2.order_id
WHERE t2.order_id IS NOT NULL
  AND (t1.total_amount - t2.total_payment) NOT BETWEEN -1 AND 1;


----changing the stores where maximum total amount per order
WITH Ranked AS (
SELECT *,ROW_NUMBER() OVER ( PARTITION BY customer_id, order_id ORDER BY Total_Amount DESC, Quantity DESC ) AS rn
FROM orders
),
Preferred AS (
SELECT customer_id, order_id, Delivered_StoreID AS PreferredStore
FROM Ranked
WHERE rn = 1
)
-- To perform the update, repeat the CTE definition:  1109 rows affected
UPDATE o
SET Delivered_StoreID = p.PreferredStore
FROM orders o
JOIN Preferred p
ON o.customer_id = p.customer_id
AND o.order_id = p.order_id
WHERE o.Delivered_StoreID <> p.PreferredStore;

--------changing first occurance of date which have maximum amount
-- Preview: See original and new Bill_date_timestamp values
SELECT order_id,product_id,Quantity,Total_Amount,Delivered_StoreID,Bill_date_timestamp AS OriginalDate,
MIN(Bill_date_timestamp) OVER (PARTITION BY order_id) AS NewDate
FROM orders;

-- Performing  the update   102413  records updated
UPDATE o
SET Bill_date_timestamp = d.FirstDate
FROM orders o
JOIN (
SELECT order_id, MIN(Bill_date_timestamp) AS FirstDate
FROM orders
GROUP BY order_id
) d ON o.order_id = d.order_id;


---replace lower amount from customer get replaced with high amount customerid  ---102413  records affected
WITH Customer_OrderTotal AS (
SELECT order_id,Customer_ID,SUM(Total_Amount) AS Total_Amount,
ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY SUM(Total_Amount) DESC
) AS rn
FROM Orders
GROUP BY order_id, Customer_ID
)
-- now update the same
UPDATE o
SET o.Customer_ID = c.Customer_ID
FROM Orders o
INNER JOIN Customer_OrderTotal c
ON o.order_id = c.order_id
WHERE c.rn = 1;


----------******************************------------------------

-------DATA CLEANING FOR [dbo].[orderpayments] THE  TABLE
SELECT * FROM orderpayments
SELECT order_id FROM orderpayments
WHERE order_id NOT IN (SELECT order_id FROM orders)

--deleting the records which are not present in orders table
DELETE FROM orderpayments
WHERE order_id NOT IN (SELECT order_id FROM orders)

---creating a  order_diff_payments table to store the order_id with their different types total amount  
--99440 records present in order_diff_payments  table
CREATE TABLE order_diff_payments([order_id] nvarchar(50),
credit_card float,voucher float,
debit_card float,[UPI/Cash] float)

INSERT INTO order_diff_payments([order_id] ,
credit_card ,voucher,
debit_card ,[UPI/Cash] )
select order_id,
SUM(CASE
WHEN payment_type='credit_card' THEN payment_value ELSE 0 END) AS credit_card ,
SUM(CASE
WHEN payment_type='voucher' THEN payment_value ELSE 0 END) AS voucher,
SUM(CASE
WHEN payment_type='debit_card' THEN payment_value ELSE 0 END) AS debit_card,
SUM(CASE
WHEN payment_type='UPI/Cash' THEN payment_value ELSE 0 END) AS 'UPI/Cash'
from orderpayments
GROUP BY order_id
ORDER BY order_id

SELECT * FROM order_diff_payments

---***************************************************************************************----------
