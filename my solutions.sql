-- monday coffee -- data analysis  

SELECT * FROM city;
SELECT * FROM products;
SELECT * FROM customers;
SELECT * FROM sales;

 -- Reports & Data Analysis
-- Q1 Coffee Consumers Count
-- HOW many peopel in each city are estimated to consume coffee ,given that 25% of the population  does?   
SELECT 
    city_name,
    ROUND((population * 0.25) / 1000000, 2) AS Consumers_in_millions,
    city_rank
FROM
    city
ORDER BY 2 DESC;

-- Q2 Total Revenue from coffee Sales
-- What is the total revenue generated from coffee sales across all cities in the last quarter of 2023?


SELECT 
    city_name, SUM(total)
FROM
    sales AS s
        JOIN
    customers AS cu ON s.customer_id = cu.customer_id
        JOIN
    city AS c ON cu.city_id = c.city_id
WHERE
    QUARTER(sale_date) = 4
        AND 
	YEAR(sale_date) = 2023
GROUP BY city_name
order by 2 DESC;

-- Q.3
-- Sales Count for Each Product
-- How many units of each coffee product have been sold?

SELECT 
    s.product_id,
    product_name,
   SUM(total) / Price AS qunty,
  sum( total )AS TOTAL_REV
FROM
    sales AS s
        JOIN
    products AS p ON s.product_id = p.product_id
group by product_id
ORDER BY 3 DESC;

-- Q.4
-- Average Sales Amount per City
-- What is the average sales amount per customer in each city?

-- city and total sale
-- no of customer in each these city

SELECT 
    city_name,
    SUM(total) AS total_sales,
    COUNT(DISTINCT s.customer_id) AS no_of_customer,
    ROUND(SUM(total) / COUNT(DISTINCT s.customer_id),
            2) AS avg_sales_per_customer
FROM
    city AS c
        JOIN
    customers AS cus ON c.city_id = cus.city_id
        JOIN
    sales AS s ON cus.customer_id = s.customer_id
GROUP BY city_name
ORDER BY 2 DESC;

-- Q.5
-- City Population and Coffee Consumers (25%)
-- Provide a list of cities along with their populations and estimated coffee consumers.
-- return city_name, total current cx, estimated coffee consumers (25%)

SELECT 
    city_name,
    COUNT(DISTINCT s.customer_id) AS no_of_customer,
	((population) * 0.25)/1000000 AS coffee_consumers_in_M
FROM
    city AS c
        JOIN
    customers AS cus ON c.city_id = cus.city_id
        JOIN
    sales AS s ON cus.customer_id = s.customer_id
GROUP BY city_name,3
ORDER BY 3 DESC;

-- -- Q6
-- Top Selling Products by City
-- What are the top 3 selling products in each city based on sales volume?

SELECT *
FROM
	(SELECT city_name, 
	product_name,
	count(sale_id) as total_order,
	dense_rank() over(partition by city_name order by count(sale_id) desc) as Crank
	FROM products as p
	JOIN sales as s
	on p.product_id = s.product_id
	join customers as cus
	on s.customer_id = cus.customer_id
	join city as c
	on cus.city_id = c.city_id
	group by product_name,city_name
	-- order by 1,3  ;
	) AS T1
WHERE CRANK <=3;

-- Q.7
-- Customer Segmentation by City
-- How many unique customers are there in each city who have purchased coffee products?


SELECT 
	ci.city_name,
	COUNT(DISTINCT c.customer_id) as unique_cx
FROM city as ci
 JOIN
customers as c
ON c.city_id = ci.city_id
JOIN sales as s
ON s.customer_id = c.customer_id
WHERE 
	s.product_id IN (1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14)
GROUP BY 1;


-- -- Q.8
-- Average Sale vs Rent
-- Find each city and their average sale per customer and avg rent per customer

  SELECT city_name,
  estimated_rent,
  count(distinct s.customer_id) as unique_customer,
  round( avg(estimated_rent)/ count(distinct s.customer_id) ,2) as avg_rent,
  round(sum(total)/count(distinct s.customer_id),2 )as avg_sale
from city as c
join customers as cus
on c.city_id = cus.city_id
join sales as s
on cus.customer_id = s.customer_id
group by 1,2;

-- Q.9
-- Monthly Sales Growth
-- Sales growth rate: Calculate the percentage growth (or decline) in sales over different time periods (monthly)
-- by each city

SELECT * FROM city;
SELECT * FROM sales;

with c1
as
(SELECT city_name as c_name,
 month(sale_date)as m,
 year(sale_date) as y,
 sum(total) as monthly_sale,
 lag(sum(total),1 ) over(partition by city_name order by year(sale_date),month(sale_date) ) as last_monyth_sale
 FROM city AS c
 JOIN customers AS cus
 ON c.city_id = cus.city_id
 JOIN sales AS s
 ON cus.customer_id = s.customer_id
 GROUP BY 1,2,3)
 SELECT c_name,
 Y,
 M,
 monthly_sale,
last_monyth_sale,
round((monthly_sale - last_monyth_sale)/last_monyth_sale *100,2 ) as groeth_rate
FROM c1
ORDER BY 1,2,3;
 
-- Q.10
-- Market Potential Analysis
-- Identify top 3 city based on highest sales, return city name, total sale, total rent, total customers, estimated coffee consumer  
 
 SELECT city_name,
 sum(total) AS total_revenue,
 ESTIMATED_RENT AS TOTAL_RENT,
 count(distinct s.customer_id) AS UNIQUE_CUS,
 ROUND((population *0.25 )/1000000,2) AS CONSUMER_IN_M,
 ROUND(SUM(TOTAL)/count(distinct s.customer_id),2) AS AVG_SALE_PER_CUS,
 ROUND(AVG(estimated_rent)/count(distinct s.customer_id),2) AS AVG_RENT
 FROM city AS c
 JOIN customers AS cus
 ON c.city_id = cus.city_id
 JOIN sales AS s
 ON cus.customer_id = s.customer_id
 GROUP BY 1,3,5
 ORDER BY 2 DESC;

/*
-- Recomendation
City 1: Pune
	1.Average rent per customer is very low.
	2.Highest total revenue.
	3.Average sales per customer is also high.

City 2: Delhi
	1.Highest estimated coffee consumers at 7.7 million.
	2.Highest total number of customers, which is 68.
	3.Average rent per customer is 330 (still under 500).

City 3: Jaipur
	1.Highest number of customers, which is 69.
	2.Average rent per customer is very low at 156.
	3.Average sales per customer is better at 11.6k.








