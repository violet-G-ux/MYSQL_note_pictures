-- 27 using 子句
-- `USING` 用来简化连接：
-- 当两张表连接字段名字完全一样时，可以代替 `ON`，自动拿这个相等字段做连接。
SELECT
    o.order_id,
    c.first_name,
    sh.name as shipper 
FROM orders o
JOIN customers c
    USING (customer_id)
left JOIN shippers sh
    USING (shipper_id);  -- 用shipper内连接只能连接到有数据的，
    -- 所以用左外连接，即使右表有的为null 也能显示出来

-- excercise :(因为使用不同数据库所以注释掉了)
-- select pa.date
-- 	,c.name as client
--       ,pa.amount
--       ,pm.name as payment_method
-- from payments pa
-- join clients c
-- 	using(client_id)
-- join payment_methods pm
-- 	on pa.payment_method=pm.payment_method_id
--       



-- 28 自然连接
SELECT
    o.order_id,
    c.first_name
FROM orders o
NATURAL JOIN customers c;
-- 动把两张表中**字段名相同**的列做等值连接，
-- 并且结果里重复的同名字段只保留一份。


/*
普通 `JOIN ... ON` 理论上两边都有 `customer_id`，是两个独立的列：
`orders.customer_id`、`customers.customer_id`。

自然连接 `NATURAL JOIN`：
这两个名字一样、用来匹配的列，合并成只保留一列 `customer_id`，
不再重复出现两份，这个就是删除重复列。
*/

-- 29 交叉连接
-- 交叉连接（CROSS JOIN）的结果就是笛卡尔积。
-- 显示交叉连接：
SELECT
    c.first_name AS customer,
    p.name AS product
FROM customers c
CROSS JOIN products p

ORDER BY c.first_name;
-- 隐式交叉连接：
/*
SELECT *
FROM 表1, 表2;
这种逗号写法，等价于 `CROSS JOIN`，结果就是笛卡尔积。
*/
	
-- 30 联合Union
-- `UNION`：把**多个 `SELECT` 查询的结果集纵向合并（上下摞在一起）**。

SELECT
    order_id,
    order_date,
    'Active' AS status
FROM orders
WHERE order_date >= '2019-01-01'
UNION
SELECT
    order_id,
    order_date,
    'Archived' AS status
FROM orders
WHERE order_date < '2019-01-01';

-- excercise :
select customer_id,first_name,points,'Bronze' as type
from customers
where points<2000
UNION
select customer_id,first_name,points,'Silver' as type
from customers
where points>=2000 and points <3000
UNION 
select customer_id,first_name,points,'Golden' as type
from customers
where points>=3000 
order by first_name;








