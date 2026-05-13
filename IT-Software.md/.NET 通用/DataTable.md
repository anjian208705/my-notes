# DataTable

DataTable获取数据库数据，又称为T-SQL。可以用来替换EF操作，都是用来做查询的

写一个查询数据库到DataTable的工具类`SQLUtils`​

> ConfigurationManager.AppSettings["db"]是从App.config种读取名为db的数据
>
> ![image](assets/image-20250304224354-h94odlc.png)
>
> 连接字符串可以通过创建ADO.NET数据源的时候获取：
>
> ![image](assets/image-20250304224556-ommv93t.png)​

> ‍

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

还有一个相对简单的实现（没有考虑到 “SQL注入”）：

```c#
public DataTable GetTable(string sql)
{
    using var conn = new SqlConnection(ds);
    var adapter = new SqlDataAdapter(sql, conn);
    var dt = new DataTable();
    adapter.Fill(dt);
    return dt;
}
```

然后我们就可以这样使用这个工具类

绑定数据到DataGridView（简单的方式）：

```c#
var dt = GetTable("select * from [user]");
dataGridView1.DataSource = dt;
// 添加一些额外列
dataGridView1.Columns.Add(new DataGridViewButtonColumn
{
    Text = "Edit",
    Name = "Action",
    UseColumnTextForButtonValue = true,
});
```

还有一些高阶的用法如下：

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

‍
