-- 41 聚合函数
-- 聚合函数里面填的是字段名或者字段名的算式
select 
	MAX(invoice_total) as hightest,
      MIN(invoice_total) as lowest,
      AVG(invoice_total) as Averge,
      COUNT(*) AS total_records , -- 返回记录的条数
	COUNT(DISTINCT client_id) as total_clients
from invoices
where invoice_date >'2019-01-01';


-- excercise:
select 
	'First half of 2019' as date_range
      ,SUM(payment_total) as total_sales
      ,SUM(invoice_total) as total_payments
      ,SUM(invoice_total - payment_total) AS what_we_exp
from invoices
where invoice_date 
	between '2019-01-01' and '2019-06-30'
UNION
select 
	'Second half of 2019' as date_range
      ,SUM(payment_total) as total_sales
      ,SUM(invoice_total) as total_payments
      ,SUM(invoice_total - payment_total) AS what_we_exp
from invoices
where invoice_date 
	between '2019-07-01' and '2019-12-31'
UNION
select 
	'Total of 2019' as date_range
      ,SUM(payment_total) as total_sales
      ,SUM(invoice_total) as total_payments
      ,SUM(invoice_total - payment_total) AS what_we_exp
from invoices;


-- 42 group by 子句
select
	Client_id,
      SUM(invoice_total) as total_sales
from invoices
-- where 加在from后面
where invoice_date >'2019-07-01'
group by client_id
order by total_sales DESC;	      
      -- order by在最后面
	
select 
	state,
      city,
      SUM(invoice_total) as total_sales
from invoices i
join clients c 
	using(client_id)
group by state,city;-- 会得到state city的各种组合并对应进行聚合

-- excercise：
select 
	date,
      pa.name as payment_method,
      sum(p.amount) as total_payments
from payments p
join payment_methods pa 
	on pa.payment_method_id=p.payment_method
group by date,payment_method
order by date;

-- 43 having 子句
-- having是对聚合的结果进行筛选的
select 
	client_id,
      sum(invoice_total) as total_sales,
      count(*) as number_of_invoices
from invoices
group by client_id
having total_sales >500 and number_of_invoices >=6;

-- excercise:
select 
	first_name,
      last_name,
	state,
	sum(quantity*unit_price) as total_cost
from customers c
join orders o
	using(customer_id)
join order_items ord
	using(order_id)
where state='VA'
group by customer_id
having total_cost >100;

-- 44 rollup运算符
SELECT
    state,
    city,
    SUM(invoice_total) AS total_sales
FROM invoices i
JOIN clients c USING (client_id)
GROUP BY state, city WITH ROLLUP;

-- excercise：
SELECT 
	pm.name as payment_method,
      sum(pa.amount) as total
from payments pa
join payment_methods pm
	on pm.payment_method_id=pa.payment_method
group by payment_method with rollup;

-- 46 子查询
SELECT *
FROM products
WHERE unit_price > (
    SELECT unit_price
    FROM products
    WHERE product_id = 3
);

-- excercise:
select 
	first_name,
      last_name
from employees
where salary >(select 
			AVG(salary) as paycheck
		from employees
           );

-- 47 IN 运算符
SELECT *
FROM products
WHERE product_id NOT IN (
    SELECT DISTINCT product_id
    FROM order_items
);

-- 48 IN vs 连接
SELECT *
FROM clients
LEFT JOIN invoices USING (client_id)
WHERE invoice_id IS NULL;

select customer_id,first_name,last_name
from customers
where customer_id in (
		select customer_id
            from orders
            where order_id in(select order_id
					from order_items
                              where product_id=3));-- 也可以直接写连接的，代码更简单

-- 49 ALL关键字
SELECT *
FROM invoices
WHERE invoice_total > ALL (
    SELECT invoice_total
    FROM invoices
    WHERE client_id = 3
);

-- 50 ANY 关键字
--  =ANY  和  IN 关键字等价

SELECT *
FROM clients
WHERE client_id = ANY (
    SELECT client_id
    FROM invoices
    GROUP BY client_id
    HAVING COUNT(*) >= 2
);

-- 51 相关子查询

select *
from employees e
where salary >(
	select AVG(salary)
      from employees
      where office_id=e.office_id);
      
-- excercise:
select *
from invoices inn
where invoice_total>(
	select AVG(invoice_total)
      from invoices
      where client_id=inn.client_id);


-- 52 Exists 运算符
-- 找出(没)有订单的客户，如果用in查询，当有订单的客户很多很多时查询会很费时and
-- exists会快很多
SELECT *
FROM customers c
WHERE not EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id
);

-- 54 select子句中的子查询
SELECT
    invoice_id,
    invoice_total,
    (SELECT AVG(invoice_total)
     FROM invoices) AS invoice_average,
    invoice_total - (SELECT AVG(invoice_total)
                     FROM invoices) AS difference
FROM invoices;


-- excercise:
select 
	client_id,
      name,
      (select sum(invoice_total)
      from invoices
      where client_id=c.client_id) as total_sales,
      (select AVG(invoice_total) from invoices) as average
      ,(select total_sales-average) as difference
from clients c;

-- 50 from子句中使用子查询
-- 把上面查询到的表当作一个“虚拟表”，下面其他的查询，基于上面那个表
select *
from (select 
	client_id,
      name,
      (select sum(invoice_total)
      from invoices
      where client_id=c.client_id) as total_sales,
      (select AVG(invoice_total) from invoices) as average
      ,(select total_sales-average) as difference
from clients c
) as sales_summary  -- 给这个查询起别名
where total_sales >800;