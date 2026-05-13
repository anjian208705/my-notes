# Session3

做完用时5小时（规定3个半小时）。145%的规定时间

# 问题

1. SQL语法：查询指定数据表的自动增量

    ```sql
    -- 查询指定表的自动增量
    DBCC CHECKIDENT ('表名', NORESEED);
    -- 修改指定表的自动增量为100
    DBCC CHECKIDENT ('表名', RESEED, 100);
    ```
2. SQL语法：查询结果去重

    ```sql
    SELECT DISTINCT * FROM original_table;
    ```
3. SQL语法：清空数据表中的所有行

    ```sql
    DELETE FROM 表名;
    ```
4. SQL其他：无法使用设计器插入ID的原因

    ID列被设置为了自增
5. WebClient客户端无法指定请求头

    ```c#
    protected override WebRequest GetWebRequest(Uri address)
    {
        var target = base.GetWebRequest(address);
    	// 在这里指定请求头
        target.ContentType = "application/json";
        target.Method = _method;
        return target;
    }
    ```
6. 单元测试项目无法使用dynamic数据类型

# 收获

1. 使用全局异常捕获实现消息提示

    ```c#
    Application.ThreadException += (s, e) =>
    {
        MessageBox.Show(e.Exception.Message);
    };
    // ...
    if (name.Length == 0 || name.Length > 100)
    {
        throw new InvalidOperationException("Product name is required, max 100 characters.");
    }
    ```
2. 使用事件委派实现多窗体之间的数据刷新

    ```c#
    var target = new FrmOrderDetail(id);
    target.FormClosed += (s, e) =>
    {
        Search();
    };
    Go(target);
    ```
3. 全新的自定义WebClient写法

    ```c#
    public class IWebClient: WebClient
    {
        string _method;

        public IWebClient(string method)
        {
            _method = method;
            BaseAddress = "http://localhost/ProductManagementWebAPI/api/";
        }

        protected override WebRequest GetWebRequest(Uri address)
        {
            var target = base.GetWebRequest(address);
            target.ContentType = "application/json";
            target.Method = _method;
            return target;
        }
    }
    public partial class FrmTemplate : Form
    {
        public IWebClient get = new IWebClient("GET");
        public IWebClient post = new IWebClient("POST");
        public IWebClient put = new IWebClient("PUT");
        public IWebClient delete = new IWebClient("DELETE");
        public JavaScriptSerializer ser = new JavaScriptSerializer
        {
            MaxJsonLength = int.MaxValue
        };
    }
    ```

‍

# 接下来的任务

1. 单元测试写法明确

‍

‍
