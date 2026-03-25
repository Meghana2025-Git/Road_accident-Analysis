create database Road_accident;
Use Road_accident;

truncate road_accident;

SHOW VARIABLES LIKE 'local_infile';
SET GLOBAL local_infile = 1;
LOAD DATA LOCAL INFILE "F:/Data Analyst - Meghana NR Course/My Learning projects/my end to end projects/Car Accident Data/road_accident.csv"
INTO TABLE road_accident
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;
USE Road_accident;
SHOW TABLES;

LOAD DATA LOCAL INFILE 'F:/Data Analyst - Meghana NR Course/My Learning projects/my end to end projects/Car Accident Data/road_accident.csv'
INTO TABLE road_accident
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

select * from road_accident;
select count(*) from road_accident;

desc road_accident;
update road_accident set accident_date = str_to_date(accident_date, '%d/%m/%y');
set sql_safe_updates = 0;
update road_accident set accident_date = str_to_date(accident_date, '%d-%m-%Y');
set sql_safe_updates = 1;

-- Find current year casualties in road_accident data
select sum(number_of_casualties) as CY_casualties from road_accident where year(accident_date) = "2022";

-- Find Previous year casualties in road_accident data
select sum(number_of_casualties) as PY_casualties from road_accident where year(accident_date) = 2021;

-- Find YoY Growth %

select * from road_accident limit 2;
-- CY Accidents
select count(accident_index) as CY_Accidents from road_accident where year(accident_date) = 2022;

-- CY Fatal casualties
select sum(number_of_casualties) as CY_Fatal_casualties from road_accident
where accident_severity = "Fatal" and year(accident_date) = 2022;

-- 2nd KPI Card
select distinct(vehicle_type) from road_accident where year(accident_date) = 2022;

select * from road_accident;
select case 
when vehicle_type in ("Agricultural vehicle") then "Agricultural"
when vehicle_type in ("Motorcycle 125cc and under", "Motorcycle 50cc and under", "Motorcycle 125cc and upto 500cc",
"Motorcycle over 500cc", "Pedal cycle") then "Bike"
when vehicle_type in ( "Bus or coach (17 or more pass seats)", "Minibus (8 - 16 passenger seats") then "Bus"
when vehicle_type in ( "Car", "Taxi/Private hire car") then "Car"
when vehicle_type in ( "Goods 7.5 tonnes mgw and over", "Goods over 3.5t and under 7.5t", "Van/Goods 3.5 tonnes mgw and under") then "Van"
else "Other"
end as vehicle_groups;

-- Top 10 Locations by no.of casualties
select * from road_accident limit 5;
select local_authority, sum(number_of_casualties) as Total_casualties from road_accident
group by local_authority order by Total_casualties desc limit 10;

-- Casualties by road type
select road_type, sum(number_of_casualties) as Total_casualties from road_accident group by road_type
order by total_casualties desc;

-- Casualties by Urban/Rural by %
select urban_or_rural_area, concat(round(sum(number_of_casualties)*100.0/(select sum(number_of_casualties)
from road_accident),2),"%")  as Total_casualties from road_accident 
group by urban_or_rural_area order by total_casualties desc;

-- Casualties by Day/Night
select distinct light_conditions from road_accident;
select case 
when light_conditions in ('Darkness - lights lit','Darkness - lighting unknown','Darkness - lights unlit',
'Darkness - no lighting') then 'Night'
else 'Day' end as light_conditions_group,
concat(round(sum(number_of_casualties)*100.0 / (select  sum(number_of_casualties) 
from road_accident),2),'%')
as Total_casualties from road_accident group by light_conditions_group;

-- CY casualties monthly trend
select monthname(accident_date) as month_name, sum(number_of_casualties) as cy_casualties from 
road_accident where year(accident_date) = 2022 group by monthname(accident_date);

select * from road_accident limit 5;
-- total number of accidents
select count(accident_index) from road_accident;
-- find total casualties
select sum(number_of_casualties) as total_casualties from road_accident;
-- show accidents grouped by urban and rural
select urban_or_rural_area, sum(number_of_casualties) as total_casualties from road_accident group by urban_or_rural_area;
-- find accidents by road type
select road_type, sum(number_of_casualties) as total_casualties from road_accident group by road_type;
-- Show top 5 districts with highest casualties.
select local_authority, sum(number_of_casualties) as total_casualties from road_accident
 group by local_authority order by total_casualties desc limit 5;
 
 -- year wise total casualties
 select year(accident_date) as 'Year', sum(number_of_casualties) as total_casualties 
 from road_accident group by year(accident_date) order by total_casualties;
 -- find monthly accident trend (year + month)
 select year(accident_date) as year, month(accident_date) as month, monthname(accident_date) as month_name, sum(number_of_casualties) as total_casualties
 from road_accident group by year(accident_date), month(accident_date), monthname(accident_date) order by year,month;
 -- find percentage of casualties by road type
 select road_type, concat(round(sum(number_of_casualties) * 100 / (select sum(number_of_casualties) from road_accident),2),"%") 
 as total_casualties from road_accident group by road_type order by total_casualties;
 
 -- Find top 3 dangerous road types per year (use RANK)
with cte as ( select year(accident_date) as year, road_type, sum(number_of_casualties) as total_casualties,
rank() over(partition by year(accident_date) order by sum(number_of_casualties) desc) as rnk from road_accident
group by year(accident_date), road_type)
select * from cte where rnk <=3;

-- find cy vs py casualties
select year(accident_date) as Year, sum(number_of_casualties) as Total_casualties from road_accident
group by year(accident_date) order by total_casualties desc;

-- Calculate YoY growth % in SQL. (cy-py)/py
select year, total_casualties, lag(total_casualties) over(order by year) as PY_casualties,
round((total_casualties) - lag(total_casualties) over(order by year) / lag(total_casualties) over(order by year)*100,2)
as YOY_growth from ( select year(accident_date) as year, sum(number_of_casualties) as total_casualties 
from road_accident group by year(accident_date)) t;

-- Find most dangerous month in each year.
select year, month_name,total_casualties from (select year(accident_date) as year, monthname(accident_date) as month_name,
sum(number_of_casualties) as total_casualties, rank() over(partition by year(accident_date) order by 
sum(number_of_casualties) desc) as rnk from road_accident group by year(accident_date), monthname(accident_date)) t where rnk = 1;

-- Average casualties per road type
select road_type, avg(number_of_casualties) as avg_casualties from road_accident group by road_type;
-- Districts with casualties > 500
select * from road_accident limit 4;
select local_authority, sum(number_of_casualties) as total_casualties from road_accident group by local_authority 
having sum(number_of_casualties) >500;

-- top 10 accidents  with hightest casualties 
select accident_index, sum(number_of_casualties) as total_casualties from road_accident
group by accident_index order by total_casualties desc limit 10;

-- Show accidents higher than average casualties
select accident_index, number_of_casualties from road_accident where number_of_casualties >
(select avg(number_of_casualties) from road_accident);

-- Find top 3 districts using subquery
select local_authority from road_accident limit 2;
select * from ( select local_authority, sum(number_of_casualties) as total_casualties from road_accident group by local_authority
order by sum(number_of_casualties)) t limit 3;

-- Find bottom 3 districts with lowest casualties using subquery.
select * from ( select local_authority, sum(number_of_casualties) as total_casualties from road_accident
group by local_authority order by total_casualties desc) t limit 3;

-- Top 3 road types per year using subquery
select year, road_type, total_casualties from ( select year(accident_date) as year, road_type, 
sum(number_of_casualties) as total_casualties, rank() over (partition by year(accident_date) order by 
sum(number_of_casualties) desc) as rnk from road_accident group by year(accident_date), road_type ) t
where rnk <=3;

-- Write SQL to find total accidents per year
select year(accident_date) as year, sum(number_of_casualties) as total_casualties from road_accident
group by year(accident_date) order by total_casualties; 

-- Find top 5 districts with highest casualties.
select local_authority, sum(number_of_casualties) as total_casualties from road_accident group by 
local_authority order by total_casualties desc limit 5;

-- Rank districts based on total casualties
select local_authority, sum(number_of_casualties) as total_casualties,
 rank() over(order by sum(number_of_casualties) desc) as rnk from road_accident group by local_authority;
