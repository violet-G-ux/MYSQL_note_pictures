-- 7(视频序号)
-- use sql_store;

-- select * from customers
-- where customer_id =1

-- 8 选择子句
select last_name
	,first_name
      ,points
      ,(points+10)*100 AS  `discount factor`-- discunt_factor 
      -- 查询到的列的顺序和select 后面的顺序是一样的 
      -- 如果想要令命名为一个有空格的名字  比如discount factor 应该加上单或双引号
from customers;

select distinct state
from customers;  -- 不想有重复的，加distinct
-- excercise
select name ,unit_price ,unit_price*1.1 AS new_price
from products;

-- 9 where子句
select *
from customers
-- where state='va'
where birth_date > '1986-06-12';

-- excerise 查询订单
select *
from orders
where order_date >= '2026-01-01' ;

-- 10 AND OR NOT 运算符
select *
from customers
where NOT(birth_date>'1990-01-01' OR 
		(state='VA' AND points >1000));

-- excerise:
-- From the order_items table, get the items
-- for order #6
-- where the total price is greater than 30
select *
from order_items
where order_id='6' AND unit_price*quantity>30;


-- 11 IN 运算符
select *
from customers
where state not in ('VA','GA','FL');

-- excerise :
-- Return products with
-- quantity in stock equal to 49, 38, 72
select * 
from products
where quantity_in_stock in (49,38,72);

-- 12 Between 运算符
select *
from customers
where points between 1000 and 3000;-- 包含两端

-- excerise :
-- Return customers born
-- between 1/1/1990 and 1/1/2000
select *
from customers 
where birth_date between '1990-01-01' and '2000-01-01';

-- 13 LIKE 运算符
select *
from customers
-- where last_name like '%b%';-- %可以代表0个 1个或多个字符 like 后面不区分大小写 
where last_name like 'b____y';-- 一个 _代表一个字符

-- excerise :
-- Get the customers whose
-- addresses contain TRAIL or AVENUE
-- phone numbers end with 9

select *
from customers 
where address like '%trail%' or address like '%avenue%';
-- `WHERE address LIKE '%a%' OR '%b%'` 这种写法是错的。

select * from customers 
-- where phone like '%9';
where phone not like '%9';

-- 14 regexp运算符 (regular expression 正则表达式)
select * from customers

-- 以 field 开头:
-- where last_name regexp '^field';

-- 以 field结尾:
-- where last_name regexp 'field$';

-- 里面有 field或mac或rose：
-- where last_name regexp 'field|mac|rose';

-- 开头有field或mac或rose
-- where last_name regexp '^field|mac$|rose';

-- 里面有前面是g或i或m 后面是e
-- where last_name regexp '[gim]e';-- 也可以e[gim]
where last_name regexp '[a-h]e';-- 即abcdefg e

-- excerise :
-- Get the customers whose
-- first names are ELKA or AMBUR
-- last names end with EY or ON
-- last names start with MY or contains SE
-- last names contain B followed by R or U
select * from customers
-- where first_name regexp 'ELKA|AMBUR';
-- where last_name regexp 'ey$|on$';
-- where last_name regexp '^my|se';
where last_name regexp 'b[ru]';

-- 15 IS NULL 运算符
select * from customers
where phone is null ;

-- excerise :
-- Get the orders that are not shipped 
select * from orders
where shipped_date is null ;

-- 16 order by 子句
select * from customers 
order by state ,first_name DESC;

select first_name ,last_name ,10 as points 
-- `10 AS points`：**给每一行都新增一列，列名叫 points，这一列的值固定写死是 10**
from customers 
order by 1,2 ; --  1 代表 first_name 2 代表 last_name

-- excerise :
select *,quantity*unit_price as total from order_items
where order_id=2
order by total DESC;

-- 17 Limit 子句
select * from customers 
-- limit 3;-- 获取前3条
limit 6,3; -- 跳过前六条 获取三条

-- excerise 
-- Get top 3 loyal customers 
select * from customers 
order by points DESC 
limit 3;

-- 18 inner join内连接
select order_id,first_name,last_name
from orders o
join customers c
	on c.customer_id= o.customer_id;
      -- `ON` = 两张表的匹配标准。
      
-- excerise:
select p.product_id ,name ,quantity,o.unit_price
from products p
join order_items o 
	on p.product_id=o.product_id;
      
-- 19 跨数据库连接
-- 需要给不在当前数据库的表加上数据库名前缀
select * 
from sql_inventory.products p
  -- 当前在sql_store数据库
join products pp
	on p.product_id =pp.product_id;
      
