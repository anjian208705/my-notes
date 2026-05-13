# EF

# 创建

1. 首先添加一个 实体数据模型

![image](assets/image-20230714152049-rvtij0z.png)

2. 选择 来自数据库的EF设计器

![image](assets/image-20230714153504-vj8nuhs.png)​

3. 选择数据库连接并且选择数据库

![image](assets/image-20230714153654-74ndrgq.png)​

4. 选择表

![image](assets/image-20230714153731-cyuj5fr.png)​

这样就创建好了

![image](assets/image-20230714153938-qqnipwg.png)​

# 注意

在进行更新操作时，只可以操作基本字段，不可以操作有关联的字段（比如说关联记录列表）

# 使用

## 查询

这边比如说我登陆时查询用户是否存在：

```C#
            try
            {
                DBEntities db = new DBEntities();
                var singleUser = db.User.Single(u => u.Email.Equals("email") && u.Password.Equals("password"));
                if (singleUser.RoleId == 1)
                {
                    // Administrator
                }
                else
                {
                    // User
                }
            }
            catch {
                // 说明上面Single 没有获取 或者 获取到了多个 数据。抛出异常，登陆失败
                MessageBox.Show("Login field!Please check your password and email whether correct!");
            }
```

再比如说我要根据多个动态条件查询某张表

```C#
            DBEntities db = new DBEntities();
            IQueryable<Runner> dataRunner = db.Runner;
            var condition1 = false;
            var condition2 = true;
            //根据条件查询
            if (condition1)
                dataRunner = dataRunner.Where(a => a.Name.Contains("name"));
            if (condition2)
                dataRunner = dataRunner.Where(a => a.City.CityName.Equals("CityName"));
```

有一个点，如果两个Combox使用同一个`db.Runner`的话（form，to）。会导致操作一个，另一个也会响应的问题，使用LINQ可以解决这个问题

```C#
//两个combox使用不同的数据对象
var fromCity = from a in db.City select a;
var toCity = from b in db.City select b;
```

## 插入和修改

插入：

```C#
            DBEntities db = new DBEntities();
            var newCity = new City();
            newCity.CityId = 100;
            newCity.CityName = "NewCity";
            db.City.Add(newCity);
	    // 保存更改
            db.SaveChanges();
```

修改：

```C#
            DBEntities db = new DBEntities();
			// 获取第一个City
            var singleCity = db.City.First();
            singleCity.CityName = "ChangeName";
            // 保存更改
            db.SaveChanges();
```

## 删除

```C#
            DBEntities db = new DBEntities();
			// 获取第一个City
            var singleCity = db.City.First();
            db.City.Remove(singleCity);
            // 保存更改
            db.SaveChanges();
```

# 转字典

有时候我们需要将数据转换为Key-Value的键值对

```C#
db.Table.ToDictionary(a => a.ID, b => b.Name);
```

- ToDictionary的第一个参数是Key，第二个参数是Value

# DataTable（T-SQL）

DataTable获取数据库数据，又称为T-SQL。可以用来替换EF操作，都是用来做查询的

写一个查询数据库到DataTable的工具类`SQLUtils`​

```C#
    class SqlUtils
    {
        //数据库链接字符串
        public static string sqlcon = ConfigurationManager.AppSettings["db"];
        // query database
        public static DataTable GetTable(string sql,List<SqlParameter> ls)
        {
            using (var adapter = new SqlDataAdapter(sql,sqlcon))
            {
                if (ls != null)
                    adapter.SelectCommand.Parameters.AddRange(ls.ToArray());
                DataTable dt = new DataTable();
                //填充数据集
                adapter.Fill(dt);
                return dt;
            }
        }
    }
```

然后我们就可以这样使用这个工具类

```C#
            #region T-SQL实现
            //DataTable dt = SqlUtils.GetTable("select * from [User] where Email=@Email and password=@Password", new List<SqlParameter>()
            //{
            //    new SqlParameter("@Email",txtEmail.Text),
            //    new SqlParameter("@Password",txtPwd.Text),
            //});
            //if (dt.Rows.Count > 0)//登录成功
            //{
            //    Tools.email = dt.Rows[0]["Email"].ToString();
            //    //管理员
            //    if (dt.Rows[0]["RoleId"].ToString() == "1")
            //    {
            //        Tools.Go(this, new FrmAdmin());
            //    }
            //    else//Runner
            //    {
            //        Tools.Go(this, new FrmRunnerMenu());
            //    }
            //}
            #endregion
```

# EF6的事务与回滚

```c#
using (var db = new DemoEntities1())
using (var transaction = db.Database.BeginTransaction()) // <--- 显式开启事务
{
    try
    {
        // ... 进行各种修改 ...
        // var user = db.Users.Single(a => a.Id == 1);
        // user.Name = "New Name";

        db.SaveChanges(); // <--- 更改被发送到数据库，但事务尚未提交

        // ... 可能还有其他操作，甚至其他 SaveChanges() ...

        if (/* 用户决定完成 */)
        {
            transaction.Commit(); // <--- 此时，所有更改（包括 SaveChanges 的结果）才真正永久保存
        }
        else
        {
            transaction.Rollback(); // <--- 撤销事务中的所有更改，包括之前 SaveChanges() 的效果
        }
    }
    catch
    {
        transaction.Rollback(); // 发生错误也回滚
        throw;
    }
}
```

# Entry快速更新记录

> 需要引入System.Data，这样写的更方便

可以通过ef的`Entry`实现数据的快速更新。首先是一个更新products记录的接口，将State配置为`EntityState.Modified`EF就会认为你修改了指定元素

> 更新，删除主要指定主键。添加不需要

```c#
[HttpPut]
public IHttpActionResult product(int id, Product product)
{
    db.Entry(product).State = EntityState.Modified;
    db.SaveChanges();
    return Json(product);
}
```

下面是一个删除product的接口：

```c#
[HttpDelete]
public IHttpActionResult product(int id)
{
    db.Entry(new Product
    {
        ProductID = id
    }).State = System.Data.EntityState.Deleted;
    db.SaveChanges();
    return Json(id);
}
```

# TransactionScope

写起来更轻松，更加现代化的事务处理机制。主要作用就是在指定范围内，如果没有调用`Complete()`函数，就会回滚一切ef行为：

> 注意：如果需要路由到其他窗体，需要使用ShowDialog()这样的函数实现阻塞，要不然就会没有效果

```c#
using (var scope = new TransactionScope())
{
    var db = new DemoEntities();
    var target = new Table_1
    {
        name = "demo",
        description = "faefasdfs"
    };
    db.Table_1.Add(target);
    db.SaveChanges();
    if (MessageBox.Show($"Hello Tabel_1 item {target.id}.", "", MessageBoxButtons.OKCancel) == DialogResult.OK)
    {
        scope.Complete();
    }
    else
    {
        MessageBox.Show("Canceled.");
    }
}
```

# 自动映射

为了避免在序列化对象为JSON字符串的时候，可以将`db.Configuration.ProxyCreationEnabled`配置为false，就可以关闭ef对对象关联关系的映射。一对多会编成空列表，一对一会变成null

```c#
public ValuesController()
{
    db.Configuration.ProxyCreationEnabled = false;
}
```
