# 			Winform + EF 常用LINQ语句

## 查询类：

### where条件查询

```c#
// 筛选：状态=1的订单
var list = db.SalesOrders.Where(o => o.Status == 1);
```

### Any判断是否存在（返回true or false）

```c#
bool exists = db.Users.Any(u => u.Account == "admin");
```

### First / FirstOrDefault 取第一条

```c#
// 找到就返回，找不到 → 报错
var user = db.Users.First(u => u.ID == 1);

// 找到就返回，找不到 → 返回null（推荐用）
var user = db.Users.FirstOrDefault(u => u.ID == 1);
```

### Single / SingleOrDefault 唯一一条

```c#
var order = db.SalesOrders.SingleOrDefault(o => o.ID == 5);
```

### Count 计数（几条数据）

```c#
int count = db.Users.Count(u => u.Role == 0);
```

### Sum 求和（数字相加）

```c#
int total = db.StockInfos.Sum(s => s.MaterialCount);
```

### Max / Min / Average 最大 / 最小 / 平均

```c#
int max = db.SalesOrderItems.Max(o => o.OrderCount);
int min = db.SalesOrderItems.Min(o => o.OrderCount);
double avg = db.SalesOrderItems.Average(o => o.OrderCount);
```

## 排序类

### OrderBy 升序（从小到大）

```c#
var list = db.Products.OrderBy(p => p.Price).ToList();
```

### OrderByDescending 降序（从大到小）

```c#
var list = db.Products.OrderByDescending(p => p.Price).ToList();
```

## 限制结果

###  Take 取前 N 条

```c#
var top10 = db.Orders.Take(10).ToList();
```

### Skip 跳过前 N 条

```c#
var list = db.Orders.Skip(5).Take(10).ToList();
```

## 判断 / 分组

### Contains 包含（模糊查询）

```c#
var list = db.Products.Where(p => p.Name.Contains("苹果")).ToList();
```

## 分组（常用）

### GroupBy 分组（按某个字段分组统计）

```c#
var group = db.SalesOrderItems
    .GroupBy(o => o.MaterialID)
    .Select(g => new { 
        MaterialID = g.Key, 
        TotalCount = g.Sum(o => o.OrderCount) 
    }).ToList();
```

## 投影（自定义返回结果）

### Select 选择字段

```c#
var list = db.Users.Select(u => new {
    u.ID,
    u.UserName,
    u.Account
}).ToList();
```

SQL -> LINQ对照代码（功能相同）

| 功能场景             | SQL 语句                                | LINQ 写法                                             | 说明                    |      |      |
| -------------------- | --------------------------------------- | ----------------------------------------------------- | ----------------------- | ---- | ---- |
| **查询所有**         | `SELECT * FROM Users`                   | `db.Users.ToList();`                                  | 查询整张表数据          |      |      |
| **查询指定列**       | `SELECT ID,UserName FROM Users`         | `db.Users.Select(u=>new {u.ID,u.UserName}).ToList();` | 只查需要的字段          |      |      |
| **去重查询**         | `SELECT DISTINCT Role FROM Users`       | `db.Users.Select(u=>u.Role).Distinct().ToList();`     | 去掉重复数据            |      |      |
| **条件查询**         | `SELECT * FROM Users WHERE Role=0`      | `db.Users.Where(u=>u.Role==0).ToList();`              | 筛选符合条件数据        |      |      |
| **多条件 AND**       | `WHERE Role=0 AND Status=1`             | `Where(u=>u.Role==0 && u.Status==1)`                  | 同时满足多个条件        |      |      |
| **多条件 OR**        | `WHERE Role=0 OR Status=1`              | `Where(u=>u.Role==0 || u.Status==1)`                  | 满足任一条件            |      |      |
| **模糊查询（包含）** | `LIKE '%张%'`                           | `u.UserName.Contains("张")`                           | 包含某段文字            |      |      |
| **模糊查询（开头）** | `LIKE '张%'`                            | `u.UserName.StartsWith("张")`                         | 以某文字开头            |      |      |
| **模糊查询（结尾）** | `LIKE '%张'`                            | `u.UserName.EndsWith("张")`                           | 以某文字结尾            |      |      |
| **空值判断**         | `IS NULL`                               | `u.ID == null`                                        | 判断字段为空            |      |      |
| **非空判断**         | `IS NOT NULL`                           | `u.ID != null`                                        | 判断字段不为空          |      |      |
| **IN 查询**          | `ID IN (1,2,3)`                         | `new[] {1,2,3}.Contains(u.ID)`                        | 在多个值范围内          |      |      |
| **取第一条数据**     | `SELECT TOP 1 * ...`                    | `FirstOrDefault(u=>u.ID==5)`                          | 取单条，找不到返回 null |      |      |
| **统计总数**         | `SELECT COUNT(*) FROM Users`            | `db.Users.Count()`                                    | 统计总条数              |      |      |
| **条件统计**         | `COUNT(*) WHERE Role=0`                 | `Count(u=>u.Role==0)`                                 | 统计符合条件条数        |      |      |
| **求和**             | `SELECT SUM(Price) FROM Products`       | `Sum(p=>p.Price)`                                     | 数字字段相加            |      |      |
| **最大值**           | `MAX(Price)`                            | `Max(p=>p.Price)`                                     | 取字段最大值            |      |      |
| **最小值**           | `MIN(Price)`                            | `Min(p=>p.Price)`                                     | 取字段最小值            |      |      |
| **平均值**           | `AVG(Price)`                            | `Average(p=>p.Price)`                                 | 取字段平均值            |      |      |
| **升序排序**         | `ORDER BY ID ASC`                       | `OrderBy(u=>u.ID)`                                    | 从小到大排序            |      |      |
| **降序排序**         | `ORDER BY ID DESC`                      | `OrderByDescending(u=>u.ID)`                          | 从大到小排序            |      |      |
| **取前 N 条**        | `SELECT TOP 5 * ...`                    | `Take(5)`                                             | 只取前 5 条数据         |      |      |
| **分页查询**         | `OFFSET 10 ROWS FETCH NEXT 5 ROWS ONLY` | `OrderBy(o=>o.ID).Skip(10).Take(5)`                   | 跳过 10 条取 5 条       |      |      |
| **判断是否存在**     | `EXISTS(SELECT ...)`                    | `Any(u=>u.Account=="admin")`                          | 返回 true/false         |      |      |
| **分组查询**         | `GROUP BY MaterialID`                   | `GroupBy(o=>o.MaterialID)`                            | 按字段分组统计          |      |      |