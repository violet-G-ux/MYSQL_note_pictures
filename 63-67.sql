-- 63 创建视图
create or replace view sales_by_client as 
select 
	c.client_id,
      c.name,
      SUM(invoice_total) as total
from clients c
join invoices i using(client_id)
group by client_id,name;

-- excercise:
-- Create a view to see the balance
-- for each client.
--
-- clients_balance
--
-- client_id
-- name
-- balance
create view clients_balance as 
select 
	client_id,name,(sum(invoice_total-payment_total)) as balance
from clients c 
join invoices i using(client_id)  
group by client_id;

-- 64 删除视图
-- drop view sales_by_client;

-- 65 可更新视图
-- 更新视图时，实际修改的是底层基础表。如果视图包含计算字段、聚合结果或分组统计，就不能直接更新。

-- delete from invoices_with_balance
-- where invoice_id=1;

-- update invoices_with_balance
-- set due_date=DATE_ADD(due_date,interval 1 day)
-- where invoice_id=1

-- 66 with check option
/*`WITH CHECK OPTION` 
用于限制通过视图进行的增删改操作，
确保修改后的数据仍然满足视图的 `WHERE` 条件。*/
CREATE OR REPLACE VIEW invoices_with_balance AS
SELECT
    invoice_id,
    number,
    client_id,
    invoice_total,
    payment_total,
    invoice_total - payment_total AS balance,
    invoice_date,
    due_date,
    payment_date
FROM invoices
WHERE (invoice_total - payment_total) > 0
WITH CHECK OPTION;
/*
update invoices_with_balance
SET payment_total = invoice_total + 100
where invoice_id=3;*/

-- 67 视图的作用：
/*1. Simplify queries：简化查询。
将多表连接、计算和筛选等复杂逻辑封装到视图中，后续只需查询视图即可。
2. Reduce the impact of changes：降低表结构变化的影响。
底层表结构发生变化时，只要视图定义保持稳定，上层程序通常不需要大幅修改。
3. Restrict access to the data：限制数据访问。
视图可以只开放部分字段或部分记录，隐藏敏感数据，并结合数据库权限控制用户的访问范围。*/
