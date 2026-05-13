# 					sql 语法

## 约束：

| 概念         | 作用                         | 规则                          | 关键字                   | 简单示例                                |
| ------------ | ---------------------------- | ----------------------------- | ------------------------ | --------------------------------------- |
| 主键         | 表的唯一标识                 | 唯一 + 非空 + 一张表只能 1 个 | PRIMARY KEY              | id INT PRIMARY KEY                      |
| 自增         | 数据库自动编号 1,2,3…        | 不重复、可不为主键            | AUTO_INCREMENT           | id INT AUTO_INCREMENT                   |
| 唯一约束     | 单个字段不能重复             | 唯一 + 允许 NULL + 可多个     | UNIQUE                   | phone VARCHAR(20) UNIQUE                |
| 联合唯一约束 | 多个字段组合不重复           | 组合唯一 + 允许 NULL          | UNIQUE KEY               | UNIQUE KEY(sid,cid)                     |
| 非空约束     | 字段必须有值，不能空         | 不允许为 NULL                 | NOT NULL                 | name VARCHAR(20) NOT NULL               |
| 默认值       | 不填时自动用预设值           | 未赋值则取默认                | DEFAULT                  | status INT DEFAULT 1                    |
| 外键         | 关联另一张表的主键           | 引用值必须存在，保证数据关联  | FOREIGN KEY … REFERENCES | FOREIGN KEY(sid) REFERENCES student(id) |
| **检查约束** | 限制字段取值范围             | 满足自定义条件才允许存入      | CHECK                    | age INT CHECK (age >= 0 AND age <= 120) |
| **枚举约束** | 限定字段只能取枚举列表中的值 | 只能选列表里的选项            | ENUM                     | gender ENUM (' 男 ',' 女 ',' 保密 ')    |
| **复合索引** | 加速多字段组合查询           | 不约束唯一性，仅优化查询速度  | INDEX                    | INDEX idx_name_age (name, age)          |

## DDL库表操作：

|    功能    | SQL 语句（统一示例）                                         |
| :--------: | ------------------------------------------------------------ |
| 创建数据库 | CREATE DATABASE student DEFAULT CHARACTER SET utf8mb4;       |
| 使用数据库 | USE student;                                                 |
| 创建学生表 | CREATE TABLE student(id INT PRIMARY KEY AUTO_INCREMENT,name VARCHAR(20) NOT NULL,age INT DEFAULT 0,gender ENUM (' 男 ',' 女 ',' 保密 '),phone VARCHAR(20) UNIQUE); |
| 创建课程表 | CREATE TABLE course(cid INT PRIMARY KEY AUTO_INCREMENT,cname VARCHAR(30) NOT NULL); |
| 创建成绩表 | CREATE TABLE score(id INT PRIMARY KEY AUTO_INCREMENT,sid INT NOT NULL,cid INT NOT NULL,score INT DEFAULT 0,UNIQUE KEY uk_sid_cid(sid,cid),FOREIGN KEY(sid) REFERENCES student(id),FOREIGN KEY(cid) REFERENCES course(cid)); |
|   删除表   | DROP TABLE score;                                            |
| 清空表数据 | TRUNCATE TABLE score;                                        |
|  新增字段  | ALTER TABLE student ADD email VARCHAR(50);                   |
|  修改字段  | ALTER TABLE student MODIFY age TINYINT NOT NULL;             |
|  删除字段  | ALTER TABLE student DROP email;                              |

## DML增删改查：

### 查询（SELECT）

| 功能           | SQL 语句                                                     |
| -------------- | ------------------------------------------------------------ |
| 查询所有学生   | SELECT * FROM student;                                       |
| 查询姓名和年龄 | SELECT name,age FROM student;                                |
| 条件查询       | SELECT * FROM student WHERE age>18;                          |
| 模糊查询       | SELECT * FROM student WHERE name LIKE ' 张 %';               |
| 范围查询       | SELECT * FROM student WHERE age BETWEEN 18 AND 25;           |
| 空值判断       | SELECT * FROM student WHERE phone IS NULL;                   |
| 排序           | SELECT * FROM student ORDER BY age DESC;                     |
| 分页           | SELECT * FROM student LIMIT 0,10;                            |
| 统计总数       | SELECT COUNT(*) FROM student;                                |
| 分组统计       | SELECT gender,COUNT(*) FROM student GROUP BY gender;         |
| 内连接查询     | SELECT s.name,sc.score FROM student s JOIN score sc ON s.id=sc.sid; |
| 左连接查询     | SELECT s.name,sc.score FROM student s LEFT JOIN score sc ON s.id=sc.sid; |

### 新增（INSERT）

| 功能         | SQL 语句                                                     |
| ------------ | ------------------------------------------------------------ |
| 插入单条数据 | INSERT INTO student (name,age) VALUES (' 张三 ',20);         |
| 批量插入     | INSERT INTO student (name,age) VALUES (' 李四 ',21),(' 王五 ',19); |

### 修改（UPDATE）

| 功能       | SQL 语句                                           |
| ---------- | -------------------------------------------------- |
| 按 id 修改 | UPDATE student SET age=22 WHERE id=1;              |
| 修改多列   | UPDATE student SET phone='13800001111' WHERE id=2; |

### 删除（DELETE）

| 功能           | SQL 语句                        |
| -------------- | ------------------------------- |
| 按 id 删除     | DELETE FROM student WHERE id=3; |
| 清空表（逐行） | DELETE FROM student;            |