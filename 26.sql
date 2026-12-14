-- 26 自外连接
-- 哪个.mgr_id谁就是规定为员工
select 
	e.employee_id,
	e.first_name,
	m.first_name AS manager
from employees e
-- join employees m
-- 	on e.reports_to=m.employee_id
      -- 这个连接条件只会返回有管理员的雇员的信息
left join employees m
	on e.reports_to=m.employee_id;
      -- 返回所有的员工，无论是否有管理员信息

