-- 79 触发器 trigger
-- 触发器就是 “表数据发生变化时，自动执行的存储过程”。
-- 一般这样命名：表名_时机_操作
/*
例如：
invoices_before_insert
invoices_after_update
payments_after_delete
*/

-- 下面建立一个触发器 
-- `BEGIN ... END` 里面写的是**触发器被触发后自动执行的操作**。
-- 在这个例子里，New是新插入的行
delimiter $$

create trigger payments_after_insert
	after insert on payments
      for each row 
begin 
	update invoices
      set payment_total=payment_total+new.amount
      where invoice_id=new.invoice_id;
end$$
delimiter ;
-- 注意！ 不能在触发器里直接修改 “正在触发它的那张表”。
-- 也就是说不可以UPDATE payments

insert into payments
values(DEFAULT, 5, 3, '2019-01-01', 10, 1);
-- 执行之后，invoices里面的payment_total 在原有基础上加了十

-- 80 查看触发器
show triggers;
-- 可以用如下方法查找 
show triggers like 'payments%';
-- 81 删除触发器方法同存储过程以及函数
drop trigger if exists payments_after_insert;-- 注意这个不加s

-- 82 触发器审计
-- 自动记录数据表的增、删、改操作，方便事后追踪、排查和恢复。
delimiter $$
drop trigger if exists payments_after_insert;
create trigger payments_after_insert
	after insert on payments
      for each row 
begin 
	update invoices
      set payment_total=payment_total+new.amount
      where invoice_id=new.invoice_id;
      
      INSERT INTO payments_audit
	VALUES (NEW.client_id, NEW.date, NEW.amount, 'INSERT', NOW());

end$$
delimiter ;
-- 查看审计表会发现有我们刚刚进行的操作数据

-- 83 事件 ：事件是根据计划执行的任务或一堆SQL代码
-- 下面是建立事件，用来定期删除，超过一年的审计记录
show variables;
-- 可以查看系统变量
delimiter $$
create event yearly_delete_stale_audit_rows
on schedule
    -- AT '2019-05-01'
    EVERY 1 YEAR STARTS '2019-01-01' ENDS '2029-01-01'
DO 
BEGIN
    DELETE FROM payments_audit
    WHERE action_date < NOW() - INTERVAL 1 YEAR;
END $$

DELIMITER ;

-- 查看，删除，更改事件
show events;
-- 查看以年为单位进行操作的事件：
show events like 'yearly%';-- 因为我们在命名一个事件的时候是根据这个时间的周期型来定的
-- DROP EVENT 事件名;  -- 彻底删除
-- 暂时停用 事件
ALTER EVENT yearly_delete_stale_audit_rows DISABLE;
