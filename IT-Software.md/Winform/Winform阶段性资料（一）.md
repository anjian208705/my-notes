# Winform阶段性资料（一）

# Program.cs

```C#
    internal static class Program
    {
		// 一些全项目可用的公共变量
        public static Employee user;
        public static FrmMain main;
        public static FrmAdmin admin;

        /// <summary>
        /// The main entry point for the application.
        /// </summary>
        [STAThread]
        static void Main()
        {
 			// 全局异常捕获
            Application.ThreadException += (o, e) => MessageBox.Show($"On exception, Please try again: {e.Exception.Message} {e.Exception.StackTrace}");
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            Application.Run(new FrmLogin());
        }
    }
```

**需要注意全局异常捕获的**​`: {e.Exception.Message} {e.Exception.StackTrace}`​**部分在发布或上交的时候需要删除，要不然看起来像报错**

# FrmTemplate

任何比赛项目中第一个要实现的窗体，作为后续所有窗体的Parent

```C#
    public partial class FrmTemplate : Form
    {
        public FrmTemplate()
        {
            InitializeComponent();
        }

		// 页面跳转
        public void Go(Form to)
        {
            to.Owner = this;
            Hide();
            to.Show();
        }

		// 自动返回上一页
        private void FrmTemplate_FormClosed(object sender, FormClosedEventArgs e)
        {
            Owner?.Show();
        }
    }
```

下面是两个函数的解析

## Go函数

```c#
        public void Go(Form to)
        {
			// 目标窗体的父级设置为当前窗体
            to.Owner = this;
			// 隐藏当前窗体
            Hide();
			// 显示目标窗体
            to.Show();
        }
```

## FrmTemplate_FormClosed函数

使用如下方法创建函数，**不要自己写**

![image](assets/image-20250215143736-61os6xa.png)

```c#
        private void FrmTemplate_FormClosed(object sender, FormClosedEventArgs e)
        {
			// 如果存在父级就显示父级窗口
            Owner?.Show();
        }
```

## 后续窗体

创建新窗体默认格式如下

```c#
    public partial class FrmNew : Form
    {
		// ...
    }
```

修改为

> 继承了FrmTemplate之后就可以访问FrmTemplate中所有允许访问的函数了

```c#
    public partial class FrmNew : FrmTemplate
    {
		// ...
    }
```

修改完毕之后可能设计器会报错，vs的顶部菜单栏选择Rebuild重新构建，构建完毕之后就可以了（可能需要重开vs或者设计器）

![image](assets/image-20250215143255-02wpgev.png)​

# 网络请求-简单方案

和上面的方案进行对比，看情况使用。这种方式的缺点是无法发起`DELETE`和`PUT`请求

客户端基本创建方式如下

```c#
// 客户端 写在Program.cs中
namespace XXXXX
{
    internal static class Program
    {
        public static string jwtToken = "123";
		// ...
    }

    public class MyWebClient : WebClient
    {
        private string _method;

        public MyWebClient(string method)
        {
            BaseAddress = "http://10.20.6.29/api/";
            Headers.Add(HttpRequestHeader.ContentType, "application/json");
			// 添加一些运行时动态逻辑
            Headers.Add(HttpRequestHeader.Authorization, Program.jwtToken);
            _method = method;
        }

        protected override WebRequest GetWebRequest(Uri address)
        {
            var request = base.GetWebRequest(address);
            request.Method = _method;
            return request;
        }
    }
}
// 序列化工具
JavaScriptSerializer ser = new JavaScriptSerializer()
{
    MaxJsonLength = int.MaxValue
};
```

可以在`FrmTemplate`中写一个公用函数，从而实现少些几个`new`关键字的优化

```c#
        public MyWebClient webClent(string method)
        {
            return new MyWebClient(method);
        }
```

下面的请求方式样例我都是使用少写`new`关键字的方法创建的

## GET请求

```c#
var result = webClent("get").DownloadString($"allOrders?key={key}");
```

## POST请求

```c#
            // 携带的json请求参数，使用JavaScriptSerializer序列化
			var body = ser.Serialize(new
            {
                date = DateTime.Now.ToString()
            });
            var res = webClent("post").UploadString("postDemo", body);
```

## POST请求单文件上传

```c#
            var dialog = new OpenFileDialog();
            if (dialog.ShowDialog() == DialogResult.OK)
            {
                var result = new MyWebClient("post").UploadFile("upload", dialog.FileName);
                var filename = Encoding.UTF8.GetString(result).Trim('"');
                MessageBox.Show(baseURL + "App_Data/" + filename);
            }
```

> 使用`Encoding.UTF8.GetString`将byte[]转换为string

文件上传接口参见：((20241128084409-vkqu9pr '文件上传接口'))

## DELETE与PUT请求

没什么特别的，就是传入的method参数改变一下

```c#
webClent("delete")
webClent("put")
```

# 反序列化

上面获取到的数据都是String字符串（JSON格式），如果需要正常使用就需要反序列化为正常的对象

序列化可以直接使用`System.Web.Script.Serialization.JavaScriptSerializer`进行序列化（有时候需要手动使用using引入）：

```c#
using System.Web.Script.Serialization;

var JavaScriptSerializer ser = new JavaScriptSerializer
{
	// MaxLength最大长度设置为int的最大值是防止字符串过长导致报错
    MaxJsonLength = int.MaxValue
};

var result = webClient.DownloadString("products");
// 反序列化为List<Product>类型
var des = ser.Deserialize<List<Product>>(result);
for (int i = 0; i < 3; i++)
{
    MessageBox.Show(des[i].ProductName);
}
```

使用这种序列化需要注意，源json串的结构一定要和目标对象的结构相同，要不然会序列化无效

# 使用EF手动映射加载数据到表格

何为手动映射加载数据呢？我认为的手动加载是：可以手动添加各种类型的列（不只是TextBox），可以实现某些特殊的需求（比如说需要checkbox）

基本使用代码如下（前提是你先要创建好每列）：

```c#
            db.Activities.Where(a => a.UserID == Common.user.ID).ToList().ForEach(a => {
                var err = a.End == null;
                dgv.Rows.Add(new object[] { 
                    a.Start.ToString("yyyy-MM-dd"),
                    a.Start.ToString("HH:mm:ss"),
                    err ? "**" : a.End?.ToString("HH:mm:ss"),
                    err ? "**" : new TimeSpan(0,0,0,(int)a.DurationSeconds).ToString(@"hh\:mm\:ss"),
                    a.Reson,
		    		false
                });
                if (err)
                {
		    		// 定制化样式
                    dgv.Rows[dgv.Rows.Count - 1].DefaultCellStyle.BackColor = Color.Red;
                }
            });
```

效果大致如下：

![image](assets/image-20240416162719-bhc0o1p.png)​

# UserControl

主要使用的方向就是在FlowLayoutPanel中动态的添加内容，实现列表之类的功能

首先使用如下方式创建UserControl：

![image](assets/image-20250106193823-h38mtwi.png)​

简单修改一下内容：

```c#
    public partial class ItemUser : UserControl
    {
        int targetId = -1;

        public ItemUser(int id)
        {
			targetId = id;
            InitializeComponent(); 
			Controls.Add(new Label
			{
			    Text = $"My Id: {mine.MID}"
			});
			BackColor = Color.White;
        }
	}
```

然后往FlowLayoutPanel中添加如下内容：

```c#
        public void RefreshData()
        {
            db = new SessionEntities();
            flp.Controls.Clear();
            foreach (var item in db.User.ToList())
            {
                flp.Controls.Add(new ItemUser(item.Id));
            }
        }
```

就可以实现类似于这样的效果：

![image](assets/image-20250106194438-zeb3sct.png)​

> 注意：其中的滚动条需要将FlowLayoutPanel.AutoScroll设置为True，让其自动滚动

# 事件

## Form.Shown事件

这个事件主要会在视图完全第一次渲染完毕之后触发。我们主要在这个事件中处理一些动态布局相关的内容，比如：

- 子组件Dock属性配置为非none（大小动态变化），在**Shown**事件中就可以获取到真实的大小

所以，一般遇到一些动态的组件大小、位置的需求时。可以考虑这个**Shown**事件

![image](assets/image-20250110141944-plsskfx.png)​
