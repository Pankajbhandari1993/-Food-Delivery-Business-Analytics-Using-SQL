--  Indian Food Restuarant

-- Question 1: Top Cities by Number of Orders

SELECT 
    city, COUNT(Order_ID) AS Total_Orders
FROM
    fact_orders
GROUP BY City
ORDER BY Total_Orders DESC;

-- Question 2: Restaurant Performance Analysis

SELECT 
    R.Restaurant_ID,
    R.Cuisine,
    COUNT(O.Order_ID) AS Total_Orders,
    ROUND(AVG(R.Average_Rating), 2) AS Avg_Rating
FROM
    dim_restaurant AS R
        JOIN
    fact_orders AS O ON R.Restaurant_ID = O.Restaurant_ID
GROUP BY R.Restaurant_ID , R.Cuisine
ORDER BY R.Restaurant_ID;

-- Question 3: Customer Spending Analysis

SELECT 
    C.Customer_ID,
    ROUND(SUM(O.order_Value), 2) AS Total_Order_Value,
    ROUND(AVG(O.order_Value), 2) AS Avg_Order_Value
FROM
    dim_customer AS C
        JOIN
    fact_orders AS O ON C.Customer_ID = O.Customer_ID
GROUP BY C.Customer_ID
ORDER BY Total_Order_Value DESC;
 
 -- Or
 
select Customer_ID, round(sum(order_Value),2) as T_Order_Value, Round(avg(order_Value),2) as Avg_Value from fact_orders group by Customer_ID order by T_Order_Value desc;

-- Question 4: Delivery Partner Performance

SELECT 
    Delivery_Partner,
    COUNT(Order_ID) AS Total_Order,
    ROUND(SUM(Order_Value), 2) AS Total_Value,
    ROUND(AVG(Delivery_Time_Minutes), 2) AS Avg_Delivery_Time
FROM
    fact_orders
GROUP BY Delivery_Partner
ORDER BY Total_Order DESC;

-- Question 5: Most Popular Cuisine

SELECT 
    R.Cuisine,
    ROUND(AVG(R.Average_Rating), 2) AS Avg_Rating,
    COUNT(O.Order_ID) AS Total_Orders,
    ROUND(SUM(o.Order_Value), 2) AS Total_Value
FROM
    dim_restaurant AS R
        LEFT JOIN
    fact_orders AS O ON R.Restaurant_ID = O.Restaurant_ID
GROUP BY R.Cuisine
ORDER BY Total_Value DESC;

-- Question 6: Customers Spending Above Average

SELECT 
    C.customer_ID,
    ROUND(SUM(O.Order_Value), 2) AS Total_Spendings
FROM
    dim_customer AS C
        JOIN
    fact_orders AS O ON C.Customer_ID = O.Customer_ID
WHERE
    O.Order_Value > (SELECT 
            AVG(Order_Value)
        FROM
            fact_orders)
GROUP BY C.Customer_ID
ORDER BY Total_Spendings DESC;


-- Question 7: Restaurants Performing Better Than Their City's Average

with Cte as(
select City, restaurant_ID, Average_Rating, round(avg(Average_Rating) over(partition by city),2) as City_Avg from dim_restaurant)

select * from Cte where Average_Rating > City_Avg;

-- Question 8: Monthly Revenue Analysis

SELECT 
    YEAR(Order_Date) AS Order_Year,
    MONTH(order_Date) AS Month_No,
    MONTHNAME(Order_Date) AS Month_Name,
    ROUND(SUM(order_Value), 2) AS Total_Order_Value
FROM
    fact_orders
GROUP BY Order_Year , Month_No , Month_Name
ORDER BY Order_Year , Month_No;


-- Question 9: Repeat Customers

SELECT 
    Customer_ID, COUNT(Order_ID) AS Total_Order_Count
FROM
    fact_orders
GROUP BY Customer_ID
HAVING Total_Order_Count >= 5
ORDER BY Total_Order_Count DESC;

-- Question 10: Impact of Discounts on Customer Ratings

SELECT
    CASE
        WHEN Discount < 50 THEN 'Less than 50'
        WHEN Discount BETWEEN 50 AND 100 THEN '50 to 100'
        ELSE 'More than 100'
    END AS Discount_Category,
    ROUND(AVG(customer_Rating),2) AS Avg_Rating,
    COUNT(Order_ID) AS Total_Orders,
    ROUND(SUM(Order_Value),2) AS Total_Revenue
FROM fact_orders
GROUP BY Discount_Category
order by Avg_Rating desc;



-- Question 11: Top 3 Restaurants in Every City
with Cte as(
select City,Restaurant_ID, round(Sum(Order_Value),2) as Total_Revenue,
 rank() over(partition by City order by Sum(Order_Value) desc) as Rnk from fact_orders group by City,Restaurant_ID)
 
 Select * from Cte where Rnk <= 3;
 
 
 -- Question 12: Customer Lifetime Value Ranking
 
 
 select Customer_ID, round(Sum(order_Value),2) as Total_Value, rank() over(order by round(Sum(order_Value),2) desc) as Rnk from fact_orders group by Customer_ID;
 
 
 -- Question 13: Running Revenue Analysis
 
 With Cte as(
 select year(Order_Date) as Order_Year, month(order_Date) as Month_No, monthname(order_Date) as Month_Name , round(Sum(Order_Value),2) as Total_Value from fact_orders group by Order_Year,Month_No, Month_Name)
 
 select *, round(sum(Total_Value) over(order by Order_Year,Month_No),2) as Running_Total from Cte;
 
 
 -- Question 14: Fastest Restaurant in Each City
 
with Cte as(
select  city, Restaurant_ID, avg(Delivery_Time_Minutes) as Avg_Delivery_Time from fact_orders group by city, Restaurant_ID),

Cte2 as(
select *, rank() over(partition by city order by Avg_Delivery_Time) as Rnk from cte)

select * from Cte2 where  Rnk =1;

 
 
 -- Question 15: Order Value Quartile Analysis
 
SELECT
    Order_ID,
    Customer_ID,
    Order_Value,
    NTILE(4) OVER(ORDER BY Order_Value ASC) AS Quartile
FROM fact_orders
ORDER BY Order_Value ASC;


-- Question 16: Restaurant Revenue Contribution

SELECT
    Restaurant_ID,
    ROUND(SUM(Order_Value),2) AS Total_Value,
    ROUND(SUM(SUM(Order_Value)) OVER(),2) AS Overall_Total,
    ROUND(
        (SUM(Order_Value) / SUM(SUM(Order_Value)) OVER()) * 100,
        2
    ) AS Contribution_Percentage
FROM fact_orders
GROUP BY Restaurant_ID
ORDER BY Total_Value DESC;


-- Question 17: Customer Retention & Order Gap Analysis

WITH CTE AS
(
    SELECT
        Customer_ID,
        Order_ID,
        Order_Date,
        LAG(Order_Date) OVER(
            PARTITION BY Customer_ID
            ORDER BY Order_Date
        ) AS Previous_Order_Date
    FROM fact_orders
)

SELECT *,
       DATEDIFF(Order_Date, Previous_Order_Date) AS Gap_Days
FROM CTE
ORDER BY Gap_Days desc;

 
 
 
 

select * from dim_customer;
select * from dim_restaurant;
select * from fact_orders;
