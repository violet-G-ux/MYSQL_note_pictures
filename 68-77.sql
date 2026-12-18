use sql_invoicing;
-- 69 创建存储过程-- 修改默认分隔符
delimiter //  
create procedure get_clients()
begin 
	select * from clients;
end //

delimiter ; 
-- 把分隔符还改回去

/*
 `DELIMITER` 是为了让 MySQL 知道，存储过程内部的分号不是整个创建语句的结束标志。
它只影响当前会话的语句解析，不会修改数据库中的数据或存储过程。*/

call get_clients;
-- 执行存储过程

-- excercise:
-- Create a stored procedure called
--     get_invoices_with_balance
--     to return all the invoices with a balance > 0
delimiter $$
create procedure get_invoices_with_balance()
begin
	select *
	from invoices
	where invoice_total-payment_total>0;
end$$

delimiter ;

-- 70
-- 使用mysql工作台来创建存储过程，直接右击-创建 ，
-- 这样我们只需要写select子句 不需要关心分隔符了

-- 71 删除存储过程
drop procedure if exists new_procedure;
-- 注意创建存储过程的时候需要加上小括号，删除的时候只需要写名字不需要小括号

-- 72 存储过程的参数(1)
-- 参数名可以不同，类型也可以不完全相同，但类型要兼容
DELIMITER $$

CREATE PROCEDURE get_clients_by_state(state CHAR(2))
BEGIN
    SELECT * FROM clients c
    WHERE c.state = state;
END $$
DELIMITER ;

call get_clients_by_state('CA'); -- 调用存储过程，返回所在城市为  VA的信息
-- 73 存储过程的参数（2）
-- 带默认值的参数 
drop procedure if exists get_clients_by_state;
DELIMITER $$
CREATE PROCEDURE get_clients_by_state(state CHAR(2))
BEGIN
	if state is null then
		set state='CA';
	end if;
      
      SELECT * FROM clients c
      WHERE c.state = state;
END $$

call get_clients_by_state(null);

-- 如果想让默认值是返回很多数据呢？
DELIMITER $$
CREATE PROCEDURE get_clients_by_state(state CHAR(2))
BEGIN
	if state is null then
		select * from clients;
	else 
		SELECT * FROM clients c
		WHERE c.state = state;
	end if;
END $$

-- 但是上面的代码有些冗余，可以合并成一段代码
-- ifnull(c.state,state)意思是，如果参数为空，返回参数对应的查询结果 
-- 如果参数为空，ifnull 永真，返回所有的，即这个where子句无用了
DELIMITER $$
CREATE PROCEDURE get_clients_by_state(state CHAR(2))
BEGIN
	
	SELECT * FROM clients c
	WHERE c.state = ifnull(c.state,state);
END $$

-- excercise:
/*
Write a stored procedure called get_payments
with two parameters

    client_id => INT
    payment_method_id => TINYINT
*/
drop procedure if exists get_payments;
delimiter $$
create procedure get_payments(client_id INT,payment_method_id TINYINT)
begin 
	select *
      from payments pa
      where pa.client_id=client_id and pa.payment_method=payment_method_id;
end$$
delimiter ;

call get_payments(5,2);

-- 74 参数验证
-- 参数验证就是在存储过程或函数执行核心逻辑前，检查传入的参数是否合法。如果不合法，就提前报错或返回默认结果，避免产生错误数据。

-- 工作台代码：
/*
CREATE DEFINER=`root`@`localhost` PROCEDURE `new_procedure`(
	invoice_id INT,
    payment_amount DECIMAL(9,2),
    payment_date DATE)
BEGIN
	IF payment_amount <=0 then
		signal sqlstate '22003'
			set message_text='Invalid payment amount';
	end if ;
    
    update invoices i 
    set 
		i.payment_total=payment_amount,
        i.payment_date=payment_date;
END*/

-- 75 输出参数 
drop procedure if exists get_unpaid_invoices;
DELIMITER $$

CREATE PROCEDURE get_unpaid_invoices(
    client_id INT,
    OUT invoices_count INT,
    OUT invoices_total DECIMAL(9, 2)
)
BEGIN
    SELECT COUNT(*), SUM(invoice_total)
    INTO invoices_count, invoices_total
    FROM invoices i
    WHERE i.client_id = client_id
      AND payment_total = 0;
END $$

DELIMITER ;

/*
set @invoices_count = 0;
set @invoices_total = 0;
call sql_invoicing.get_unpaid_invoices(5, @invoices_count, @invoices_total);
select @invoices_count, @invoices_total;
-- 上面是执行存储过程后的代码，其中 @A  代表A是变量 @用来定义变量
*/

-- 76 变量
/*
控制台代码：
CREATE PROCEDURE get_risk_factor ()
BEGIN
    DECLARE risk_factor DECIMAL(9, 2) DEFAULT 0;
    DECLARE invoices_total DECIMAL(9, 2);
    DECLARE invoices_count INT;
    
--  `DECLARE`：声明变量。
--  `DECIMAL(9, 2)`：变量类型为定点小数。
--  `9`：总共最多保存 9 位数字。
--  `2`：小数点后保留 2 位。

    SELECT COUNT(*), SUM(invoice_total)
    INTO invoices_count, invoices_total
    FROM invoices;

    SET risk_factor = invoices_total / invoices_count * 5;


set子句也可以这样：
SELECT invoices_total / invoices_count * 5
INTO risk_factor
FROM invoices;



    SELECT risk_factor;
END*/

-- 77 函数

DROP FUNCTION IF EXISTS get_risk_factor_for_client;

DELIMITER $$

CREATE FUNCTION get_risk_factor_for_client
(
    client_id INT
)
RETURNS DECIMAL(9, 2)
READS SQL DATA -- 只读取数据，不修改数据
BEGIN
    DECLARE risk_factor DECIMAL(9, 2) DEFAULT 0;
    DECLARE invoices_total DECIMAL(9, 2);
    DECLARE invoices_count INT;

    SELECT COUNT(*), SUM(invoice_total)
    INTO invoices_count, invoices_total
    FROM invoices i
    WHERE i.client_id = client_id;

    SET risk_factor = invoices_total / invoices_count * 5;

    RETURN ifnull(risk_factor,0);
END$$

DELIMITER ;

-- 调用函数
select 
	client_id,
      name,
      get_risk_factor_for_client(client_id)
from clients
-- 删除函数和删除存储过程一样
-- drop function if exists get_risk_factor_for_client;