-- 55 数值函数
-- 1
select ROUND(5.755,1) ; -- 四舍五入保留小数
-- 2
select TRUNCATE(5.3756,2) ; -- 直接截断，不四舍五入
-- 3
select CEILING(6.3325); -- 向上取整,只需输出一个参数 
-- 4 
select floor(8.941);-- 向下取整
-- 5
select abs(-63.7);-- 绝对值
-- 6
select rand(); -- 生成0-1之间的随机数

-- 56 字符串函数

-- 1 变小写字母
select lower('SKy');
-- 2 左修整函数ltrim:移除字符串左侧的空白字符或其他预定义字符
select ltrim('   top');
-- 3 右修整
select rtrim('top   ');
--  
select trim(' top ');-- 删除前后的空格
-- 4 left --返回左边的k个字符 
select left('kindergarten',5);
-- right 同理
-- 5 substring 阶段字符串中任意位置的 
select substring('bamboo',2,4);
-- 位置是从 1 开始的
-- 如果只写一个参数，会返回从k开始一直到最后的所有字符
-- 6 locate 返回所在位置
select locate('n','KIndergarten');-- 3
select locate('gar','kindergarten');-- 7
-- 该查找不区分大小写 ，返回第一个查找到的字符或字符串的位置
select locate('e','huijikon'); -- 返回零，这一点与其他编程语言不同

-- 7 替换replace 
select replace('kindergarten','kin','Kin');

-- 8 concat 连接
select concat('kin','dom');

use sql_store;
select concat(first_name,' ',last_name) as fullname
from customers;

-- 57 日期函数
select now() ;-- '2026-12-18 11:08:54'
select year(now());
select dayname(now());
select monthname(now());

-- extract
select extract(year from now());

-- excercise :查询今年的订单
select *
from orders
where year(order_date)>year(now());

-- 58 格式化日期和时间 
select date_format(now(),'%y');-- 只返回年份的后两位
-- '%Y' 返回四位的年份
select date_format(now(),'%M %d %Y');

-- 59 计算日期和时间 
select date_add(now(),interval 1 day);
select date_sub(now(),interval 1 day);

-- datediff 返回两个日期的间隔天数 
select datediff('2005-12-18 9:00','2005-12-11 18:00');

-- time_to_sec 返回今天过了多少秒了，从零点开始计算 
select time_to_sec('9:00');

-- 60 ifnull 和 coalesce
-- IFNULL (值，替代值)。如果第一个参数不是 NULL，就返回原值；如果是 NULL，就返回第二个参数。
select 
	order_id,
      ifnull(shipper_id,'not assigned') as shipper 
from orders;

-- COALESCE (值 1, 值 2, 值 3, ...)。它会从左到右依次判断，返回第一个不为 NULL 的值；如果所有参数都是 NULL，则返回 NULL。
select 
	order_id,
      coalesce(shipper_id,comments,'not assigned') as shipper 
from orders;

-- excercise:
select 
	distinct(concat(first_name,' ',last_name)) as customer,
	ifnull(phone,'Unkonwn') as phone
from customers;

-- 61 if 函数
select 
	order_id,
      order_date,
      if(
		month(order_date)=month(now()),
            'active',
            'archived') as state
from orders;

-- 62 case 运算符
select 
	order_id,
      case 
		when year(order_date) = year(now()) then 'active'
            when year(order_date) = year(now())-1 then 'last year'
            when year(order_date) < year(now())-1 then 'archived'
		else 'future'
	end as status
from orders; 
           