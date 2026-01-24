drop table if exists zetpo;
create table zepto(
sku_id SERIAL PRIMARY KEY,
category VARCHAR(120),
name VARCHAR(150) NOT NULL,
mrp NUMERIC(8,2),
discountPercent NUMERIC(5,2),
availableQuantity INTEGER,
discountedSellingPrice NUMERIC(8,2),
weightInGms INTEGER,
outofstock BOOLEAN,
quantity INTEGER
); 

--data exploration
--counts of row
select count(*) from zepto;

--sample data 
select * from zepto 
limit 10;

--null values 
select * from zepto 
where name is null 
or 
category is null 
or 
mrp is null
or
discountPercent is null 
or 
availableQuantity is null 
or 
discountedSellingPrice is null 
or 
weightInGms  is null 
or 
outofstock is null 
or 
quantity is null; 

-- different product categories 
select distinct category 
from zepto 
order by category;

--product in stock vs  out of stock 
select outofstock, count(sku_id)
from zepto
group by outofstock;

--product name present_multiple times 
select name,count(sku_id) as "Number of SKUs"
from zepto 
group by name 
having count(sku_id) > 1
order by count(sku_id) desc 

--data cleaning

--product with  price = 0
select * from zepto 
where mrp or  discountedSellingPrice = 0; 

delete from zepto 
where mrp = 0;

--convert paise to rupees 
update zepto 
set mrp = mrp/100.0,
discountedSellingPrice = discountedSellingPrice/100.0;

select mrp, discountedSellingPrice from zepto

-- Q1.Find the top 10 best-value products based on the discount percentage.
select distinct name,mrp,discountPercent 
from zepto 
order by discountPercent DESC 
limit  10;

--Q2.What are the Products with High MRP but Out of Stock
select distinct name,mrp
from zepto 
where outofStock = TRUE and mrp > 300
order by mrp DESC
--Q3.Calculate Estimated Revenue for each category
select  category,
sum(discountedSellingPrice * availableQuantity) as total_Revenue
from zepto 
group by category 
order by total_Revenue
-- Q4. Find all products where MRP is 
--greater than ₹500 and discount is less than 10%.
select mrp,discountPercent 
from zepto 
where mrp > 500 and discountPercent <10
order by mrp DESC, discountPercent DESC;
-- Q5. Identify the top 5 categories offering 
--the highest average discount percentage.
select category,
Round(avg(discountPercent),2) as Avg_discounted
from zepto 
GROUP BY category
ORDER BY avg_discounted DESC
LIMIT 5;
---- Q6. Find the price per gram for products 
--above 100g and sort by best value.
select distinct name,weightInGms,discountedSellingPrice,
Round(discountedSellingPrice/weightInGms,2) as price_per_gms
from zepto 
where weightInGms >= 1000
order by price_per_gms;
----Q7.Group the products into categories 
--like Low, Medium, Bulk.
select distinct name,weightInGms,
case when weightInGms < 1000 then 'LOW'
	when weightInGms < 5000 then 'Medium'
	else 'Bulk'
	END as weight_category 
from zepto;
--Q8.What is the Total Inventory Weight Per Category 
select category,
sum(weightInGms*availableQuantity) as total_weight
from zepto 
group by category 
order by total_weight;


