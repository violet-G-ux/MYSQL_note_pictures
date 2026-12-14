-- 20 Self joins自连接
-- use sql_hr;
--   
-- select e.employee_id ,e.first_name,ee.first_name as manager		-- employees表自连接找管理人员
-- from employees e
-- join employees ee
-- 	on ee.employee_id = e.reports_to;
--       
-- 21 多表连接
-- select 
-- 	o.order_id,
--       o.order_date,
--       c.first_name,
--       c.last_name,
--       od.name as status
-- from orders o
-- join customers c
-- 	on o.customer_id=c.customer_id
-- join order_statuses od
-- 	on o.status=od.order_status_id

-- excercise:
-- select 
-- 	cl.name,
--       pm.name as pay_method
-- from clients cl
-- join payments pa
-- 	on cl.client_id=pa.client_id
-- join payment_methods pm
-- 	on pa.payment_method=pm.payment_method_id

-- 22 复合连接
SELECT *
FROM order_items oi
JOIN order_item_notes oin
    ON oi.order_id = oin.order_id
    AND oi.product_id = oin.product_id;
-- `JOIN`：**全部订单明细，各自带上属于它的所有备注**
-- 查找最后出来的，就是**有备注的那些明细**；没有备注的明细直接不显示。

-- 23 隐式连接语法
select *
from orders o,customers c
where o.customer_id=c.customer_id;

-- 24 外连接(左外连接和右外连接outer可以省略)
SELECT
    c.customer_id,
    c.first_name,
    o.order_id
FROM customers c     -- 左表
LEFT JOIN orders o   -- 右表
-- 当使用左连接时，左表的数据，不论是否满足连接条件，都会显示出来（不论是否有订单，所有顾客信息都会返回）
    ON c.customer_id = o.customer_id
ORDER BY c.customer_id;

SELECT
    c.customer_id,
    c.first_name,
    o.order_id
FROM customers c     -- 左表
RIGHT JOIN orders o   -- 右表
-- 当使用右连接时，右表的数据，不论是否满足连接条件，都会显示出来（所有的订单都会显示）
    ON c.customer_id = o.customer_id
ORDER BY c.customer_id;

-- `A LEFT JOIN B` 等价于 `B RIGHT JOIN A`。

-- excercise ：
select p.product_id,p.name,o.quantity
from products p
left join order_items o
	on p.product_id=o.product_id;
      -- 无论某个产品在 订单条目里面是否有数据，都要显示出来
      
-- 25 多表外连接
SELECT
    c.customer_id,
    c.first_name,
    o.order_id,
    sh.name as shipper
FROM customers c     -- 左表
LEFT JOIN orders o   -- 右表
-- 当使用左连接时，左表的数据，不论是否满足连接条件，都会显示出来（不论是否有订单，所有顾客信息都会返回）
    ON c.customer_id = o.customer_id
left join shippers sh
	on o.shipper_id=sh.shipper_id
-- 无论这个货物有没有被发走（有无发货人）都显示出来
ORDER BY c.customer_id;

-- excercise:
-- 找的是不论有没有发走的订单信息
select o.order_date
	,o.order_id
	,c.first_name
      ,sh.name as shipper
      ,os.name as status
from customers c
join orders o
	on c.customer_id=o.customer_id
left join shippers sh
	on o.shipper_id=sh.shipper_id -- **左外连接**，以前面的结果为左表；如果订单没有对应的托运商，`shipper` 这一列是 `NULL`
join order_statuses os
	on o.status=os.order_status_id
order by order_id
