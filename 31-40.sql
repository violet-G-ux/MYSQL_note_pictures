-- 32 插入数据
insert into customers(
	first_name
      ,last_name
      ,birth_date
      ,address
      ,city
      ,state)-- 这样插入时可以不按照customers表里面的属性的顺序，可以自己指定select
value(
	'John'
      ,'Smith'
      ,'1990-01-01'
      ,'address'
      ,'city'
      ,'VA'
      );
-- 33 插入多条数据
Insert into shippers (name)
values ('shipper1'),
	('shipper2')
      ,('shipper3');
      
-- 34 向多表插入数据
INSERT INTO orders (customer_id, order_date, status)
VALUES (1, '2019-01-02', 1);

INSERT INTO order_items
VALUES
  (LAST_INSERT_ID(), 1, 1, 2.95),
  (LAST_INSERT_ID(), 2, 1, 3.95);

-- 35 创建表复制
-- create table orders_archived as 
-- select * from orders;
	-- 只会复制数据，属性，比如主键，AI等不会复制

insert into orders_archived
select *
from orders o
where o.order_date<'2019-01-01';

-- excerise:
insert into invoices_archived
select invoice_id 
	,number  
	,cl.name as client
-,invoice_total  -
	,payment_total  
	,invoice_date 
	,due_date 
	,payment_date
from invoices i
join clients cl 
	using(client_id)
where payment_total <> 0;	

-- 36 更新单行
update invoices
set payment_total=10,payment_date='2019-01-03'
where invoice_id=1;

-- 37 更新多行
UPDATE invoices
SET
    payment_total = invoice_total * 0.5,
    payment_date = due_date
WHERE client_id = 3 ;-- 对应多行

-- excercise：
-- Write a SQL statement to
-- give any customers born before 1990
-- 50 extra points
update customers 
set
	points=points+50
where birth_date<'1990-01-01';

-- 38 在update 中使用子查询

-- 更新Myworks这个顾客的id
UPDATE invoices
SET
    payment_total = invoice_total * 0.5,
    payment_date = due_date
WHERE client_id =  -- 如果返回的不是一个就不能用 =  应该用 in
	(select client_id
      from clients
      where name='Myworks');

-- excercise:
update orders
set comments='Golden customer'
where customer_id in 
	(select customer_id
      from customers  -- 在顾客表里面查积分大于三千的顾客id，对应去修改orders表中的comments
      where points>3000);

-- 39 删除行
delete from invoices
where invoice_id=1;

DELETE FROM invoices
WHERE client_id = (
    SELECT client_id
    FROM clients
    WHERE name = 'Myworks'
)

-- 40 恢复数据库