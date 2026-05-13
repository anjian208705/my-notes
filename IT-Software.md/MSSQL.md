# MSSQL

### CTE（公用表表达式）

CTE（Common Table Expressions）是一种可以在 SQL 查询中临时定义的结果集，它就像一个临时表，能够在查询中多次引用。CTE 通常用于提高查询的可读性，特别是对于复杂的查询和递归查询。它用 `WITH` 关键字定义，并且可以在查询中像表一样使用。

#### 基本语法：

```sql
WITH CTE_Name AS (
    -- 这里是定义 CTE 的查询
    SELECT column1, column2
    FROM table_name
    WHERE condition
)
SELECT * FROM CTE_Name;
```

#### 例子：

假设你有一个员工表，想要查询部门内员工的平均工资，并找出高于该平均工资的员工。

```sql
WITH DeptAvgSalary AS (
    SELECT DepartmentID, AVG(Salary) AS AvgSalary
    FROM Employees
    GROUP BY DepartmentID
)
SELECT e.EmployeeID, e.EmployeeName, e.DepartmentID, e.Salary
FROM Employees e
JOIN DeptAvgSalary das ON e.DepartmentID = das.DepartmentID
WHERE e.Salary > das.AvgSalary;
```

- 在这个查询中，`DeptAvgSalary` CTE 计算了每个部门的平均工资。然后在外部查询中，我们将 `Employees` 表与 `DeptAvgSalary` 进行连接，以筛选出那些工资高于部门平均工资的员工。

#### 递归 CTE：

CTE 还可以用来进行递归查询，特别是在处理树状结构（例如，组织结构、分类目录等）时非常有用。递归 CTE 由两个部分组成：基础查询（Anchor Query）和递归查询（Recursive Query）。

#### 递归 CTE 示例：

假设我们有一个 `Employees` 表，其中包含员工和他们经理的关系：

```sql
WITH RecursiveEmployee AS (
    -- 基础查询: 选择所有没有经理的员工（顶层经理）
    SELECT EmployeeID, EmployeeName, ManagerID
    FROM Employees
    WHERE ManagerID IS NULL
  
    UNION ALL
  
    -- 递归查询: 找到所有直接下属并与递归结果连接
    SELECT e.EmployeeID, e.EmployeeName, e.ManagerID
    FROM Employees e
    INNER JOIN RecursiveEmployee re ON e.ManagerID = re.EmployeeID
)
SELECT * FROM RecursiveEmployee;
```

在这个例子中，`RecursiveEmployee` CTE 通过递归查询查找了所有员工及其层级关系，直到查找到最底层的员工。
