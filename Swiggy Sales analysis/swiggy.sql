select * from swiggy_data

--Data validation and cleaning
--Null check 
select 
	sum(case when state is null then 1 else 0 end) as null_state,
	sum(case when city is null then 1 else 0 end) as null_city,
	sum(case when order_date is null then 1 else 0 end) as null_order_date,
	sum(case when Restaurant_name is null then 1 else 0 end) as null_resturant,
	sum(case when Location is null then 1 else 0 end) as null_location,
	sum(case when Category is null then 1 else 0 end) as null_category,
	sum(case when Dish_Name is null then 1 else 0 end) as null_dishname,
	sum(case when Price_INR is null then 1 else 0 end) as null_price,
	sum(case when rating is null then 1 else 0 end) as null_rating,
	sum(case when rating_Count is null then 1 else 0 end) as null_rating_count
from swiggy_data

--blank or empty strings 
select * 
from swiggy_data
where 
state=''or Restaurant_Name=''or Location=''or Category='' or Dish_Name='' 

--Duplicates detection 
select 
	State, city ,Order_Date,Location,Category,
	Dish_Name,Price_INR,Rating,Rating_Count,count(*) as CNT
from swiggy_data
Group by 
	State, city ,Order_Date,Location,Category,
	Dish_Name,Price_INR,Rating,Rating_Count
Having count(*)>1

--delete duplication 
with cte as (
select *, row_number() over(
	partition by State, city ,Order_Date,Location,Category,
	Dish_Name,Price_INR,Rating,Rating_Count
	order by (select null)
) as rn
from swiggy_data
)
delete from cte where rn>1 

--creating schema 
--dimension table 
-- Date Table 
create table dim_date (
	date_id int IDENTItY(1,1) Primary key,
	full_date date,
	year int,
	month int, 
	month_name varchar(20),
	quarter int, 
	day int,
	week int
)
select * from dim_date

--dim_location
create table dim_location(
	location_id int identity(1,1) primary key,
	state varchar(100),
	city varchar(100),
	location varchar(200)
)

--dim_restraunt 
create table dim_restaurant(
	restaurant_id int identity(1,1) primary key,
	restaurant_name varchar(200)
)

--dim_category
create table dim_category(
	category_id int identity(1,1) primary key,
	category varchar(200)
)

--dim_dish 
create table dim_dish (
	dish_id int identity(1,1) primary key,
	dish_name varchar(200)
)

--FACT TABLE 
create table fact_swiggy_order(
	order_id int identity(1,1) primary key,

	date_id int, 
	Price_INR decimal(10,2),
	Rating decimal(4,2),
	rating_count int ,

	location_id int,
	restaurant_id int,
	category_id int, 
	dish_id int, 

	foreign key (date_id) references dim_date(date_id),
	foreign key (location_id) references dim_location(location_id),
	foreign key (restaurant_id) references dim_restaurant(restaurant_id),
	foreign key (category_id) references dim_category(category_id),
	foreign key (dish_id) references dim_dish(dish_id)
)

--insert date in tables 

insert into dim_date(full_date,year,month,month_name,quarter,day,week)
select distinct 
	order_date,
	year(order_date),
	MONTH(order_date),
	DATENAME(month,order_date),
	datepart(quarter,order_date),
	day(order_date),
	datepart(week, order_date)
from swiggy_data
where Order_Date is not null;

--dim_location
insert into dim_location (state,city,location)
select distinct 
	state,
	city,
	Location 
from swiggy_data

--dim_restaurant
insert into dim_restaurant(restaurant_name)
select distinct 
	restaurant_name 
from swiggy_data

--dim_category 
insert into dim_category(category)
select distinct		
	category 
from swiggy_data

--dim-dish 
insert into dim_dish(dish_name)
select distinct 
	dish_name
from swiggy_data

--fact_table 
insert into fact_swiggy_order
(
	date_id,
	Price_INR,
	Rating,
	rating_count,
	location_id,
	restaurant_id,
	category_id,
	dish_id
)
select 
	dd.date_id,
	s.Price_INR,
	s.Rating,
	s.Rating_Count,

	dl.location_id,
	dr.restaurant_id,
	dc.category_id,
	dsh.dish_id
from swiggy_data s

join dim_date dd
	on dd.full_date = s.Order_Date
join dim_location dl 
	on dl.state = s.State
	and dl.city = s.City
	and dl.location = s.Location

join dim_restaurant dr
	on dr.restaurant_name = s.Restaurant_Name

join dim_category dc 
		on dc.category = s.Category

join dim_dish dsh 
	on dsh.dish_name = s.Dish_Name

select * from fact_swiggy_order

select * from fact_swiggy_order f 
join dim_date d on f.date_id = d.date_id
join dim_location l on f.location_id = l.location_id
join dim_restaurant r on f.restaurant_id = r.restaurant_id
join dim_category c on f.category_id = c.category_id
join dim_dish di on f.dish_id = di.dish_id

--KPI's 
--Total orders
select count(*) as total_orders 
from fact_swiggy_order 

--total revenue (inr million)
select 
FORMAT(sum(convert(float,price_inr))/1000000, 'N2') + 'INR Million'
	as total_revenue 
from fact_swiggy_order

--Average dish price 
FORMAT(AVG(convert(float,price_inr)), 'N2') + 'INR'
	as total_revenue 
from fact_swiggy_order

--Average rating
select 
avg(rating)
from fact_swiggy_order 

--Deep dive into business analysis 

--Monthly order trends 
select 
	d.year,
	d.month,
	d.month_name,
count(*) as total_order
from fact_swiggy_order f
join dim_date d on f.date_id = d.date_id
group by 
	d.year,
	d.month,
	d.month_name
order by count(*) desc;

--Quarterly trend 
select 
	d.year,
	d.quarter,
count(*) as total_order
from fact_swiggy_order f
join dim_date d on f.date_id = d.date_id
group by 
	d.year,
	d.quarter
order by count(*) desc;

--yearly trends 
select 
	d.year,
count(*) as total_order
from fact_swiggy_order f
join dim_date d on f.date_id = d.date_id
group by 
	d.year
order by count(*) desc;

--order by day of week (mon-sun)
select 
		DATENAME(Weekday, d.full_date) as day_name,
		count(*) as total_orders
from fact_swiggy_order f
join dim_date d on f.date_id = d.date_id
group by DATENAME(weekday,d.full_date),DATEPART(weekday,d.full_date)
Order by datepart(weekday,d.full_date); 

--Location based analaysis 

--top 10 cities by order volume 
select top 10
l.city ,
count(*) as total_order 
from fact_swiggy_order f
join dim_location l
on l.location_id =  f.location_id
group by l.city 
order by count(*) desc

--revenue contributaion by states 
select 
l.state,
sum(f.price_INR) as total_order from fact_swiggy_order f
join dim_location l
on l.location_id =  f.location_id
group by l.state
order by sum(f.price_INR)desc

--top 10 resturants by orders 
select 
r.restaurant_name,
sum(f.price_INR) as total_order from fact_swiggy_order f
join dim_restaurant r
on r.restaurant_id  = f.restaurant_id
group by r.restaurant_name
order by sum(f.price_INR)desc

--top catergories by order volume 
select 
	c.category,
	count(*) as total_orders
from fact_swiggy_order f 
join dim_category c on f.category_id = c.category_id
group by c.category
order by total_orders desc 

--most ordered dish 
select 
	d.dish_name,
	count(*) as order_count 
from fact_swiggy_order f 
join dim_dish d on f.dish_id = d.dish_id
group by d.dish_name
order by order_count desc

--cuisine performance (orders+avg rating)
select 
	c.category,
	count(*) as total_order,
	avg(convert(float,f.rating)) as avg_rating
from fact_swiggy_order f 
join dim_category c on f.category_id = c.category_id 
group by c.category 
order by total_order desc

--customer spending insights 
select 
	case 
		 when convert(float,price_inr) <100 then 'under 100'
		 when convert(float,price_inr) between 100 and 199 then '100-199'
		 when convert(float,price_inr) between 200 and 299 then '200-299'
		 when convert(float,price_inr) between 300 and 499 then '300-499'
		 Else '500+'
	end as price_range,
	count(*) as total_orders
from fact_swiggy_order
group by 
	case 
		 when convert(float,price_inr) <100 then 'under 100'
		 when convert(float,price_inr) between 100 and 199 then '100-199'
		 when convert(float,price_inr) between 200 and 299 then '200-299'
		 when convert(float,price_inr) between 300 and 499 then '300-499'
		 Else '500+'
	END 
order by total_orders desc;

--rating count distribution(1-5)
select 
	rating,
	count(*) as rating_count 
from fact_swiggy_order 
group by rating 
order by count(*) desc;