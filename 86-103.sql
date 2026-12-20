-- 86 创建事务
-- 事务：事务是访问并可能更新数据库中各种数据项的一个程序执行单元，由一系列操作组成。这些操作要么全部完成，要么全部不执行。
/*
ACID：
1. **原子性（Atomicity）**：事务是不可分割的整体，要么全部执行成功，要么全部回滚失败，不会出现做一半的情况。
2. **一致性（Consistency）**：事务执行前后，数据库从一个合法一致状态变到另一个合法一致状态，完整性约束不被破坏。
3. **隔离性（Isolation）**：多个并发事务之间互相隔离，一个事务看不到其他事务未提交的中间结果（隔离级别控制隔离程度）。
4. **持久性（Durability）**：事务一旦提交成功，修改就永久保存到数据库，后续故障也不会丢失。

*/

start transaction;

insert into orders (customer_id,order_date,status)
values (1,'2019-01-01',1);

insert into order_items
values(last_insert_id(),1,1,1);

commit;

-- 87 并发和锁定 
-- 并发是多个事务同时执行；锁是并发控制手段，通过对数据加锁，协调事务对数据的访问，避免并发带来的数据不一致。

-- 88 并发带来的问题

/*
丢失修改：两个事务同时修改同一数据，一个事务的修改被另一个覆盖而丢失
脏读：一个事务读取到另一个事务未提交的数据。
不可重复读：同一事务内，两次读取同一数据，期间其他事务修改并提交，两次结果不一致。
幻读：同一事务内，范围查询时，其他事务插入或删除符合条件的数据，再次查询结果集合发生变化。
*/

-- 89 事务隔离级别
/*
读未提交：都可能出现。
读已提交：解决脏读，剩下两种异常仍存在。
可重复读：解决脏读、不可重复读，幻读可能存在。
可串行化：全部三种异常都解决，一致性最高，并发最低。
*/

-- 90 读未提交隔离
set transaction isolation level read uncommitted;

-- 94 死锁
/*
死锁：多个进程（事务）互相等待对方占有的资源，
每个进程都持有别人想要的资源，
同时又在等别的进程释放自己需要的资源，
所有进程都无法继续推进，无限等待，这就是死锁。
*/

-- 96 MySQL 字符串类型及容量
/*CHAR (x)：固定长度字符串。
VARCHAR (x)：可变长度，最大 65535 字符（约 64KB）。
TINYTEXT：最大 255 字节。
TEXT：最大 64KB。
MEDIUMTEXT：最大 16MB。
LONGTEXT：最大 4GB。*/

-- 97-103 其他常用的数据类型
/*
### 整数类型
- TINYINT：1字节；有符号：-128～127，无符号：0～255
- SMALLINT：2字节；有符号：-32768～32767，无符号：0～65535
- INT：4字节；有符号：-2147483648～2147483647，无符号：0～4294967295
- BIGINT：8字节；范围很大，适合超大数值
- 选用：够用就选小的，节省空间、索引更快；不要一律BIGINT。

### 定点、浮点数
- FLOAT：4字节，近似值，有精度误差
- DOUBLE：8字节，精度比float更高，但依然有误差
- DECIMAL(p,s)：两个参数分别是：总位数 和小数位数 
按位数分配字节，精确，适合金额
DEC、NUMERIC、FIXED 都是定点数类型，是 DECIMAL别名
- 选用：金额用DECIMAL；科学估算用FLOAT/DOUBLE；小数优先选刚好满足精度的。

### 布尔
- BOOLEAN/BOOL：底层TINYINT，1字节；0假，非0真
- 选用：直接用即可，不用换更大类型。

### 枚举 ENUM / 集合 SET
- ENUM：枚举修改值要改表结构，迁移困难，灵活性差。
	-- 例如：
	CREATE TABLE student (
	gender ENUM('男','女','保密')
	);
	gender 只能填这三个里面其中一个，不能写别的值。
- SET：1/2/4/8字节，可以多选预设值
- 选用：选项固定少的时候用；选项多、经常变动不推荐。

### 日期时间
- DATE：3字节，只存日期 '2005-05-20'
- TIME：3字节，只存时间 '08:30:00'
- DATETIME：8字节，日期+时间，范围大 '2026-12-20 20:00:00'
- TIMESTAMP：4字节，时间戳，范围有限-2038，受时区影响
TIMESTAMP 就是先统一转成 UTC 再存，
UTC 就是世界标准时间，大家统一的基准时间，不分时区。
方便后面切换时区读出不同本地时间。
- 选用：需要时区转换选TIMESTAMP；要大范围日期时间选DATETIME。

### BLOB（二进制）
BLOB = Binary Large Object，二进制大对象。
用来存原始二进制数据，比如图片、音频、视频、文件。

- TINYBLOB：最大255B
- BLOB：最大64KB
- MEDIUMBLOB：最大16MB
- LONGBLOB：最大4GB
- 选用：尽量不往数据库存大文件；非要存就选刚好装下的。

### JSON
- JSON：存储长度随内容变化，有上限
- 选用：适合结构灵活的数据；结构固定就老老实实建表字段。
*/

-- json
update products
set properties='
{
	"dimensions":[1,2,3],
      "weight":10,
      "manufacturer":{"name":"sony"}
}
'
where product_id=1;

select *
from products;

SELECT product_id, JSON_EXTRACT(properties, '$.weight') as weight
-- 查询json对象还有更简单的方法：
-- properties ->'$.dimensions[0]' 
-- or
-- properties ->>'$.manufacturer.name'  --前面的两个箭头可以去掉双引号
FROM products
WHERE product_id = 1;
-- `JSON_EXTRACT(字段, 路径)`：从 JSON 里面取出指定内容。

-- `'$.weight'`：JSON 路径。`$` 代表整个 JSON 对象，
-- `.weight` 就是取里面 key 叫 `weight` 的值。

UPDATE products
SET properties = JSON_SET(
    properties,
    '$.weight', 20,
    '$.age', 10
)
WHERE product_id = 1;
-- JSON_SET(json字段, 路径1, 值1, 路径2, 值2 ...)

UPDATE products
SET properties = JSON_REMOVE(properties, '$.age')
WHERE product_id = 1;
-- `JSON_REMOVE`：删掉指定路径的数据