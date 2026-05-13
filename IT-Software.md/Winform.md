# Winform

# 注意

在winform中如果要在组件文本区域中加入`&`符号是不可以直接加入的，需要使用`&&`替代

|特殊字符|如何书写 (示例)|原因及说明|
| ----------| ------------------------------------| -------------------------------------------------------------------------------------------------------------------------------------------------|
|&|Tea && Coffee|访问键 (Access Key) 符号。单个 & 会将其后的字符变为快捷键 (带下划线)，并且 & 本身不显示。使用  **&amp;&amp;**  来显示一个字面上的 & 符号。|
|{ }|string.Format("Value is  **{{** {0} **}}** ", 100)|字符串格式化占位符。仅在 String.Format 或插值字符串等格式化场景中需要注意。要显示 { 或 } 本身，需使用  **{{**  或  **}}**  进行转义。在直接赋值文本时无需处理。|

> winform中单元格数据在类型转换的时候，可以参考数据库或者ef中的数据类型。比如说一个id列中的5，如果ef中的类型为long的话我们转换为int就会报错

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

```C#
    public partial class FrmTemplate : Form
    {
		// JSON序列化器
        JavaScriptSerializer ser = new JavaScriptSerializer()
        {
            MaxJsonLength = int.MaxValue
        };
		// http请求客户端
        HttpClient client = new HttpClient();
        string baseURL = "http://10.20.6.29/";

        public dynamic Fetch(
            string url,
            HttpMethod method = null,
			// 请求体或者文件名
            string body = null,
			// 文件完整路径
            string file = null )
        {
            try
            {
                var request = new HttpRequestMessage(method ?? HttpMethod.Get, $"{baseURL}api/{url}");
                // 文件上传或者普通请求二选一
				if (file != null)
                {
                    request.Content = new ByteArrayContent(File.ReadAllBytes(file));
                    request.Headers.Add("FileName", body);
                }
                else if (body != null)
                {
                    request.Content = new StringContent(body, Encoding.UTF8, "application/json");
                }
                var response = client.SendAsync(request).Result;
                var str = response.Content.ReadAsStringAsync().Result;
                return new
                {
                    obj = ser.Deserialize<dynamic>(str),
                    str,
                    response
                };
            }
            catch (Exception e)
            {
                MessageBox.Show(e.Message);
                return null;
            }
        }

		// JSON TO OBJECT 类型转换
        public static T As<T>(Dictionary<string, object> map) where T : new()
        {
            T result = new T();
            var type = typeof(T);
            foreach (var kvp in map)
            {
                var property = type.GetProperty(kvp.Key);
                if (property != null && property.CanWrite && kvp.Value != null)
                {
                    var targetType = Nullable.GetUnderlyingType(property.PropertyType) ?? property.PropertyType;
                    try
                    {
                        var value = Convert.ChangeType(kvp.Value, targetType);
                        property.SetValue(result, value);
                    }
                    catch
                    {
						// 这里忽略了转换出现错误的时候的异常
                        // ignore
                    }
                }
            }
            return result;
        }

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
            client.Dispose();
            Owner?.Show();
        }
    }
```

## 类型转换函数As

基本使用方式：

- 使用Fetch函数进行http请求
- 将dynamic类型的返回值进行预处理（如果是数组就遍历获取到一个个JSONObject）
- 在指定目标类型的情况下使用`As`函数进行转换

下面是一个例子：

```kotlin
            Fetch("orders", res =>
            {
                foreach (var item in res)
                {
                    var order = To<Orders>(item);
					// 二次类型转换
                    order.Customers = To<Customers>(item["Customer"]);
                    orders.Add(order);
                }
            });
```

应为请求返回的类型是dynamic类型所以可以直接转换为函数需要的`Map`类型参数

# 使用DocumentOutline实现布局Debug

如果我们需要直观地操作复杂的组件结构，直接在设计器上配置很容易出错。使用DocumentOutline就可以更直观地修改组件的结构树。在View -> Other Windows中打开DocumentOutline：

![image](assets/image-20250317140356-187lvdp.png)​

然后这个窗体就会出现在侧边栏：

![image](assets/image-20250317140458-e1r77t9.png)​

# 网络请求-通用方案

在比方`FrmTemplate.cs`中配置一个静态的通用客户端

```c#
static HttpClient client = new HttpClient()
{
    BaseAddress = new Uri("http://localhost/FormDataDemoMVC/"),
    DefaultRequestHeaders =
    {
        Authorization = new AuthenticationHeaderValue("Bearer", "Token"),
    }
};
```

然后就可以这样使用了：

```c#
private async void btnRequest_Click(object sender, EventArgs e)
{
    var content = new MultipartFormDataContent();
    foreach (var item in filenames)
    {
        var fc = new ByteArrayContent(File.ReadAllBytes(item));
        content.Add(fc, "files", Path.GetFileName(item));
    }
    content.Add(new StringContent(tbName.Text), "Name");
    content.Add(new StringContent(numAge.Value.ToString()), "Age");
    var res = await client.PostAsync("post", content);
    MessageBox.Show(await res.Content.ReadAsStringAsync());
}
```

常用Content：

- StringContent：一般携带JSON数据

  ```c#
  var json = "{\"name\":\"ChatGPT\",\"age\":3}";
  var content = new StringContent(json, Encoding.UTF8, "application/json");
  ```
- FormUrlEncodedContent：URL编码参数，体现在请求URL上

  ```c#
  var values = new Dictionary<string, string>
  {
      { "username", "test" },
      { "password", "123456" }
  };
  var content = new FormUrlEncodedContent(values);
  ```
- ByteArrayContent：直接发送文件的字节流，但文件上传可能会用到
- StreamContent：直接发送流，一般发送大文件
- PushStreamContent：流式上传

## 自定义WebClient

```c#
public class IWebClient(string method = "GET") : WebClient
{
    protected override WebRequest GetWebRequest(Uri address)
    {
        var target = base.GetWebRequest(address);
        Encoding = Encoding.UTF8;
        target.Method = method;
        return target;
    }
}
```

# 网络请求-复杂方案

```c#
static JavaScriptSerializer ser = new();
static HttpClient client = new HttpClient();
static string BASE_URL = "http://localhost/RESTAPI/";

public static async Task<string> Request(string url, object body = null, List<(string, object)> form = null)
{
    var parts = url.Split(new[] { "??" }, 2, StringSplitOptions.None);
    var (method, path) = parts.Length == 2 ? (parts[0].ToUpper(), parts[1]) : ("GET", url);
    using var req = new HttpRequestMessage(new HttpMethod(method), BASE_URL + path);
    if (body != null)
        req.Content = new StringContent(ser.Serialize(body), Encoding.UTF8, "application/json");
    else if (form != null)
    {
        var content = new MultipartFormDataContent();
        foreach (var (k, v) in form)
            if (v is FileInfo file)
                content.Add(new StreamContent(file.OpenRead()), k, file.Name);
            else
                content.Add(new StringContent(v.ToString()), k);
        req.Content = content;
    }

    using var resp = await client.SendAsync(req);
    resp.EnsureSuccessStatusCode();
    return await resp.Content.ReadAsStringAsync();
}
```

使用样例：

> 使用URLParameter这种，需要使用`WebUtility.UrlEncode("your-url");`去先加密之后在使用（使用??分割之前），比如：
>
> ```c#
> $"POST??{WebUtility.UrlEncode("your-url")}"
> ```

```c#
// json
private async void btnRequest_Click(object sender, EventArgs e)
{
    var res = await Request("post??json", new
    {
        demo = "fawafwa"
    });
    tbResult.Text = res;
}

// multipart/form-data
private async void btnRequestWithFile_Click(object sender, EventArgs e)
{
    var dialog = new OpenFileDialog();
    if (dialog.ShowDialog() == DialogResult.OK)
    {
        var res = await Request("post??post", form: new List<(string, object)>
        {
            ("age", 12),
            ("name", "afeaf"),
            ("profile", new FileInfo(dialog.FileName))
        });
        tbResult.Text = res;
    }
}
```

# <span id="20241227194321-cvm97re" style="display: none;"></span>网络请求-简单方案

和上面的方案进行对比，看情况使用。这种方式的缺点是无法一些复杂的请求：

- 上传一个文件列表
- 上传数组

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
}
// 序列化工具 以及 预定义请求工具，一般放到FrmTemplate中
public IWebClient get = new IWebClient("GET");
public IWebClient post = new IWebClient("POST");
public IWebClient put = new IWebClient("PUT");
public IWebClient delete = new IWebClient("DELETE");
public JavaScriptSerializer ser = new JavaScriptSerializer
{
    MaxJsonLength = int.MaxValue
};
```

下面的请求方式样例我都是使用少写`new`关键字的方法创建的

## GET请求

```c#
var result = get.DownloadString($"allOrders?key={key}");
```

## POST请求

```c#
            // 携带的json请求参数，使用JavaScriptSerializer序列化
			var body = ser.Serialize(new
            {
                date = DateTime.Now.ToString()
            });
            var res = post.UploadString("postDemo", body);
```

## POST FormData

```c#
            var dialog = new OpenFileDialog();
            if (dialog.ShowDialog() == DialogResult.OK)
            {
  	          	client.QueryString = new NameValueCollection()
	            {
	                { "Name", tbName.Text },
	                { "Age", numAge.Value.ToString() }
	            };
	            var res = await client.UploadFileTaskAsync($"post", dialog.FileName);
            }
```

![image](assets/image-20250413213855-d63s8w5.png)​

> 使用`Encoding.UTF8.GetString`将byte[]转换为string

文件上传接口参见：[请求体Model](MVC%20&%20WebAPI.md#20250413213945-llvr3cr)

# 反序列化

上面获取到的数据都是String字符串（JSON格式），如果需要正常使用就需要反序列化为正常的对象

序列化可以直接使用`System.Web.Script.Serialization.JavaScriptSerializer`进行序列化：

```c#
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

# 本地数据持久化

一般用于用户登录时的记住我功能

首先进入Debug Properties页面

![image](assets/image-20250522095523-95rq641.png)​

切换到settings，输入所需配置的键，这里是`CurrentImage`​

![image](assets/image-20250522100138-uonqv0g.png)​

然后在代码里进行处理

```c#
// 读取
var saved = Settings.Default.CurrentImage;

// 修改、保存
Settings.Default.CurrentImage = 100;
Settings.Default.Save();
```

# Interaction高效API

## InputBox

弹出一个输入框获取用户输入并返回

```c#
string input = Interaction.InputBox("你好");
```

## MsgBox

弹出一个消息提示框，可以加入一些事件判断（用户是否确认）

```c#
var result = Interaction.MsgBox(input, MsgBoxStyle.OkCancel);
if (result == MsgBoxResult.Ok)
{
	// 用户点击确认按钮
}
```

## Shell

执行Shell脚本或者Shell脚本文件

```c#
// 打开记事本
Interaction.Shell("notepad.exe");
// 执行Powershell Shell脚本
Interaction.Shell("powershell.exe 脚本的绝对路径");
```

# 媒体

## 图片灰度

将图片转换为灰度图，代码如下：

```c#
public Image toGray(Image img)
{
    using var g = Graphics.FromImage(img);
    using var attr = new ImageAttributes();
    var red = .3f;
    var green = .6f;
    var blue = .1f;

    attr.SetColorMatrix(new ColorMatrix(
    [
        [red, red, red, 0, 0],
        [green, green, green, 0, 0],
        [blue, blue, blue, 0, 0],
        [0, 0, 0, 1, 0],
        [0, 0, 0, 0, 1],
    ]));
    g.DrawImage(
        img, new Rectangle(0, 0, img.Width, img.Height),
        0,0,img.Width,img.Height,GraphicsUnit.Pixel,attr
    );
    return img;
}
```

使用方式：

```c#
pImg.BackgroundImage = toGray(Image.FromFile("图片的绝对路径"));
```

![image](assets/image-20250522095159-xd061cn.png)​

## 视频播放

使用COM组件中的Windows Media Player实现媒体的播放

首先右键ToolBox窗口的区域，选中`Choose items...`​

![image](assets/image-20250324141234-9mks6c5.png)​

在弹出的窗口中切换至`COM Components`，滑动到底部，启用Windows Media Player。最后点击 OK

![image](assets/image-20250324141414-jzf7g0z.png)​

添加的组件在Toolbox选项卡中的General下

![image](assets/image-20250324141456-ax2fstg.png)​

然后像这样托几个组件出来：

![image](assets/image-20250324141553-9a2es1i.png)​

在代码中指定数据源：

```c#
            axWindowsMediaPlayer1.URL = "http://10.20.7.110:6989/video.mp4";

			// 关闭自动播放
            axWindowsMediaPlayer2.settings.autoStart = false;
            axWindowsMediaPlayer2.URL = "http://10.20.7.110:6989/audio.mp3";
```

![image](assets/image-20250324141648-h7wlx7m.png)​

# DataGridView大数据加载

```c#
        private void Search()
        {
            SetLoading(true);

            var key = tbKey.Text;
            var result = new MyWebClient("get").DownloadString($"allOrders?key={key}");
            var orders = ser.Deserialize<List<Order>>(result);
	
			// 关键代码SuspendLayout，停止dgv布局渲染，大幅优化性能
            dgv.SuspendLayout();
            dgv.Rows.Clear();
            foreach (var row in orders)
            {
                dgv.Rows.Add(new object[]
                {
                    row.TransactionId,
                    $"{row.Customer.FirstName} {row.Customer.LastName}",
                    row.OrderDate,
                    row.TotalAmount,
                    row.Status,
                    "Order Detail"
                });
            }
            dgv.RowCount = orders.Count;
			// 关键代码ResumeLayout，重新开启dgv布局渲染，大幅优化性能
            dgv.ResumeLayout();

            SetLoading(false);
        }

        public void SetLoading(bool status)
        {
			// 显示加载的提示文字
            lblLoading.Visible = status;
			// 将整个窗口禁用，无法点击
            Enabled = !status;
        }
```

主要就是一个加载逻辑（防止用户多次点击）以及渲染性能优化的逻辑（**SuspendLayout**与**ResumeLayout**）

‍

# 使用EF手动映射加载数据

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

# MaskedTextBox数据格式化

选中 `MaskedTextBox` 控件，然后在属性窗口中找到 `Mask` 属性。这是你要设置的最重要的属性，它确定了用户输入的文本格式。你可以使用预定义的掩码模式，也可以创建自定义的掩码。

- 预定义的掩码示例：

  - `99/99/9999`：日期格式
  - `(999) 000-0000`：电话号码格式
  - `00:00`：时间格式
- 自定义掩码示例：

  - `L-0000-AAAA`：其中 `L` 表示字母，`0` 表示数字，`A` 表示字母或数字。

所有的格式化语法：

1. **0 (数字占位符)** ：表示必须输入一个数字 (0-9)。  
    示例：`00` 表示必须输入两个数字。
2. **9 (可选数字占位符)** ：表示可以输入一个数字 (0-9)，但是不是必需的。  
    示例：`99` 表示可以输入一个或两个数字。
3.  **# (数字或空格占位符)** ：表示可以输入一个数字 (0-9) 或一个空格。  
    示例：`###` 表示可以输入三个数字，也可以输入三个空格。
4. **L (字母占位符)** ：表示必须输入一个字母 (A-Z，a-z)。  
    示例：`LL` 表示必须输入两个字母。
5.  **? (可选字母占位符)** ：表示可以输入一个字母 (A-Z，a-z)，但不是必需的。  
    示例：`??` 表示可以输入零个、一个或两个字母。
6. **A (字母或数字占位符)** ：表示必须输入一个字母或数字。  
    示例：`AA` 表示必须输入两个字母或数字。
7. **C (任意字符占位符)** ：表示可以输入任意字符 (字母、数字、符号等)。  
    示例：`CC` 表示可以输入两个任意字符。
8.  **\ (转义字符)** ：如果你需要在掩码中使用上述占位符作为普通字符，可以使用反斜杠进行转义。例如，`\\` 表示一个普通的反斜杠字符。
9. **其他字符**：除了上述占位符，`Mask` 属性还允许包含其他字符，这些字符将在掩码中保持不变。例如，`-` 或 `/` 可以用于分隔日期、电话号码等。

# 响应式布局

## TableLayoutPanel+Anchor+Dock

- TableLayoutPanel：先想好要几行几列，让后用百分比创建（尽量不要手动托，浪费时间）
- Anchor：一般给组件用于左右居中、上下居中以及绝对居中使用的
- Dock：一般用于占满Panel剩余空间

# 奇形怪状的组件

如果遇到了奇形怪状的组件，无从下手的时候。可以尝试使用多个组件将这个复杂的组件拼出来。比如下图就是拼出来了一个有两个滑块的范围选择器：

![image](assets/image-20250312211614-7pe1qzf.png)​

# 视图路由

有时候会遇到需要在同一个窗体内切换多次组件内容的就可以使用TabLayout+Panel的形式实现，比如：

![image](assets/image-20250312211840-y8dzoj5.png)​

- **就是用了一个panle把顶部的tab栏个遮住了**

# 表单验证

可以利用组件的Validating事件来做输入校验反馈

需要现在页面中创建errorProvider，然后绑定事件到对应的组件上

![image](assets/image-20241229210139-nwydwae.png)​

绑定事件：

![image](assets/image-20241229210203-yq90spk.png)​



下面是一个为空校验的事件绑定逻辑

```c#
        private void EmptyValidate(object sender, CancelEventArgs e)
        {
            var tv = (sender as TextBox);
            if (string.IsNullOrWhiteSpace(tv.Text))
            {
                errorProvider1.SetError(tv, "This field cannot be empty.");
                e.Cancel = true;
            } 
            else
            {
                errorProvider1.SetError(tv, "");
            }
        }
```

效果图：![image](assets/image-20241229205944-d058i9u.png)​

也有一种写法是直接MessageBox提示：

```c#
private void EmptyValidate(object sender, CancelEventArgs e)
{
    var tv = (sender as TextBox);
    if (string.IsNullOrWhiteSpace(tv.Text))
    {
        MessageBox.Show("Error");
        e.Cancel = true;
    }
}
```

触发函数的方式如下：

```c#
this.ValidateChildren()
```

> 这个`this`就是当前Form

# 验证码

验证码多用于登录，注册等需要进行人机验证的环节

## 文字验证码

```c#
        public void RenderPic()
        {
			// 随机字符生成代码
            var code = "";	
            var rand = new Random();
            for (int i = 0; i < 4; i++)
            {
                var type = rand.Next(0, 3);
                var c = rand.Next('a', 'z');
                switch (type)
                {
                    case 0:
                        c = rand.Next('A', 'Z');
                        break;
                    case 1:
                        c = rand.Next('0', '9');
                        break;
                }
                code += (char) c;
            }

			// 图片绘制代码
            var bit = new Bitmap(pbCap.Width, pbCap.Height);
            var g = Graphics.FromImage(bit);
            for (int i = 0; i < code.Length; i++)
            {
                g.DrawString(code[i].ToString(), Font, Brushes.Black, new Point(15*i+10, 5));
            }
            // pbCap: PictureBox
			pbCap.Image = bit;
        }
```

上面的例子是一个比较基本的文字验证码，没有任何的干扰，就是一些随机字符

如果想要加上一些干扰，比如一些线条，就可以这么做：

```c#
			g.DrawLine(Pens.Red, new Point(0, rand.Next(pbCap.Height)), new Point(rand.Next(pbCap.Width), rand.Next(pbCap.Height)));
            g.DrawLine(Pens.Blue, new Point(0, rand.Next(pbCap.Height)), new Point(rand.Next(pbCap.Width), rand.Next(pbCap.Height)));
            g.DrawLine(Pens.Yellow, new Point(0, rand.Next(pbCap.Height)), new Point(rand.Next(pbCap.Width), rand.Next(pbCap.Height)));
```

上面的代码就是在基础的图像上面再在随机位置的地方画上了三根不同颜色的线条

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

## <span id="20250110140943-2esaq4x" style="display: none;"></span>Form.Shown事件

这个事件主要会在视图完全第一次渲染完毕之后触发。我们主要在这个事件中处理一些动态布局相关的内容，比如：

- 子组件Dock属性配置为非none（大小动态变化），在**Shown**事件中就可以获取到真实的大小

所以，一般遇到一些动态的组件大小、位置的需求时。可以考虑这个**Shown**事件

![image](assets/image-20250110141944-plsskfx.png)​

# <span id="20250110141947-2pvi180" style="display: none;"></span>随机汉字生成

有时候会遇到需要随机生成一些汉字，那么在winform中可以这样实现：

```c#
var rand = new Random();
var charVlaue = (char)rand.Next(0x4E00, 0x9FA6);
```

这个**charValue**就是我们生成的随机汉字，需要记住的主要就是两个16进制：

- 0x4E00
- 0x9FA6

# DataGrdiView格式化

有时候会需要某一列使用特殊的格式，比如金额。我们可以使用图中的流程进行格式化的处理，从而节省时间

![image](assets/image-20250125205916-b8mlfqt.png)​

# 图表

## 使用ChartAreas实现自动布局

```c#
ChartArea area1 = new ChartArea("DS");
area1.Position.Auto = true;
chart.ChartAreas.Add(area1);

ChartArea area2 = new ChartArea("SS");
area2.Position.Auto = true;
chart.ChartAreas.Add(area2);

// 为Area1添加Titles
Title title1 = new Title("Daily Sales")
{
    DockedToChartArea = "DS",
    Docking = Docking.Top,
    IsDockedInsideChartArea = false
};
chart.Titles.Add(title1);

// 为Area2添加Titles
Title title2 = new Title("Sales by Shop")
{
    DockedToChartArea = "SS",
    Docking = Docking.Top,
    IsDockedInsideChartArea = false
};
chart.Titles.Add(title2);

// 向每个Area添加对应的Series，并设置不同ChartType
Series s1 = new Series("DS") { ChartArea = "DS", ChartType = SeriesChartType.Line };
Series s2 = new Series("SS") { ChartArea = "SS", ChartType = SeriesChartType.Bar };

chart.Series.Add(s1);
chart.Series.Add(s2);

var orders = db.Orders.ToList();

foreach (var item in orders.GroupBy(a => a.DateTime.ToString("yyyy-MM-dd")).Select(a => Tuple.Create(a.Key,a.Sum(b => b.TotalPrice))).ToList())
{
    s1.Points.AddXY(item.Item1, item.Item2);
}

foreach (var item in orders.GroupBy(a => a.ShopID).Select(b => Tuple.Create(b.First().Shops.Name, b.Sum(c => c.TotalPrice))).ToList())
{
    s2.Points.AddXY(item.Item1, item.Item2);
}
```

![image](assets/image-20250125210721-jn0rlgm.png)​

1. 在一个chart中放置多个chartarea，可以实现自动布局
2. 使用title实现自定义小标题

## RangeBar配置

![image](assets/image-20250910150253-7p0q6iw.png)

上图的效果可以使用如下的代码实现：

```c#
var p = chart.Series.First().Points;
// 设置下标的类型，也可以通过图形化配置页面实现
chart.Series.First().XValueType = ChartValueType.String;
chart.Series.First().YValueType = ChartValueType.DateTime;
// 一一对应，a值 对应 b值，a键 对应 b键
var labels = new string[] { "Spring Tarte Festival", "Summer Pastry Extravaganza" };
var v1 = new DateTime[] { new DateTime(2025, 9, 1), new DateTime(2025, 9, 15) };
var v2 = new DateTime[] { new DateTime(2025, 9, 30), new DateTime(2025, 9, 20) };
p.DataBindXY(labels, v1, v2);
```

需要将图表的类型配置为RangeBar，并且关闭图例

![image](assets/image-20250910150358-kb666ln.png)![image](assets/image-20250910150411-tf2vigf.png)

## Spline配置

![image](assets/image-20250209211928-vdd6g33.png)​

使用如下方式添加数据点：

```c#
var series = new Series()
{
    ChartType = SeriesChartType.Spline
};
DataPoint point = new DataPoint();
point.SetValueXY(index, temperature);
series.Points.Add(point);
```

- index: 从0开始的下标
- temperature: 数值，比如5.00

## 数据的的注记

也就是图中的`6.00℃`这样的注记

```C#
point.Label = temperature.ToString()+"℃";
// 0.00℃
```

## 图片注释

也就是上图的晴天和阴天的图标

```c#
                ImageAnnotation imageAnnotation = new ImageAnnotation
                {
                    Image = "图片文件的路径（比如xxx.jpg）",
                    AxisX = chart.ChartAreas["ChartArea1"].AxisX,
                    AxisY = chart.ChartAreas["ChartArea1"].AxisY,
                    ClipToChartArea = "ChartArea1",
                    AnchorAlignment = ContentAlignment.TopCenter,
                    X = index - 0.125,   
                    Y = 1,
                    Width = 2,
                    Height = 8,
                };
                chart.Annotations.Add(imageAnnotation);
```

由于是步长为1的x轴，所以x轴初始有一定的偏移（0.125）以保证图标的居中

## X轴文字

如果不进行配置，那么默认的文字就是你配置的x轴数据的ToString()。我们需要定制文字就可以这么做：

```c#
area.AxisX.CustomLabels.Add(index-0.5,index+0.5,"你的自定义文字");
```

同样的，由于是步长为1的x轴，那么就需要有0.5的偏移来实现文字居中

## 隐藏Y轴

```c#
area.AxisY.Enabled = AxisEnabled.False;
```

## X轴滚动条

当数据太多的时候我们也许需要X轴可以滚动。下图的配置就是将x轴的默认现实上限为**10**超出之后就开始滚动

![image](assets/image-20250209214558-mu66gum.png)​

## 线段粗细

实例化的时候指定一下BorderWidth就可以了

```c#
var series = new Series()
{
    ChartType = SeriesChartType.Spline,
    BorderWidth = 12
};
```

## 线段渐变

最复杂的部分，需要重写渲染的逻辑也就是需要重写Chart组件的`PostPaint`事件：

```c#
        private void chart_PostPaint(object sender, ChartPaintEventArgs e)
        {
            if (e.ChartElement is ChartArea chartArea && chart.Series.Count > 0)
            {
                Series series = chart.Series[0];
                if (series.Points.Count < 2) return;

                // 将数据点转换为像素坐标
                PointF[] points = series.Points.Select(p =>
                    new PointF(
                        (float)chartArea.AxisX.ValueToPixelPosition(p.XValue),
                        (float)chartArea.AxisY.ValueToPixelPosition(p.YValues[0])
                    )).ToArray();

                using (GraphicsPath path = new GraphicsPath())
                {
                    // 添加Spline曲线到路径（张力参数0.5为默认值）
                    path.AddCurve(points, 0.5f);

                    // 获取Y轴对应的渐变区域（从Y=MAX到Y=MIN,MAX与MIN都是可以配置的）
                    float gradientTop = (float)chartArea.AxisY.ValueToPixelPosition((int)max);
                    float gradientBottom = (float)chartArea.AxisY.ValueToPixelPosition((int)min);

                    // 创建垂直渐变笔刷
                    using (LinearGradientBrush brush = new LinearGradientBrush(
                        new PointF(0, gradientTop),
                        new PointF(0, gradientBottom),
                        Color.Yellow,
                        Color.Blue))
                    {
                        brush.WrapMode = WrapMode.TileFlipXY; // 确保渐变平铺

                        // 使用笔刷绘制路径
                        using (Pen gradientPen = new Pen(brush, series.BorderWidth))
                        {
                            e.ChartGraphics.Graphics.SmoothingMode = SmoothingMode.AntiAlias;
                            e.ChartGraphics.Graphics.DrawPath(gradientPen, path);
                        }
                    }
                }
            }
        }
```

# 多线程

在android kotlin中我们可以使用`lifecycleScope.launch`这样的扩展函数实现多线程，而但我们在winform中有这些需求该如何实现

```c#
            Task.Run(async () =>
            {
				// 这里写你具体的代码
				// ...
				// 切换到视图线程，修改视图的样式
				Invoke((MethodInvoker)(() =>
                {
                    lblRes.Text = $"Result: {context.Request.Url.Query}";
                }));
            });
```

# winfrom打开指定浏览器链接

```c#
Process.Start($"http://127.0.0.1:5500/payment_gateway.html?param={tbContent.Text}");
```

# TreeView

主要的难点就是右键菜单的时候获取到菜单项：

```c#
        List<Tuple<string, List<string>>> items = 
        [
            Tuple.Create("a", new List<string> {"1","1","1","1","1"}),
            Tuple.Create("b", new List<string> {"2","a","1aaaaaaaa"}),
            Tuple.Create("c", new List<string> {"dawdawd"}),
            Tuple.Create("d", new List<string> {"41352352", "dawda5233eq"}),
        ];
        ContextMenuStrip menuParent = new();
        ContextMenuStrip menuChild = new();

        public Form1()
        {
            InitializeComponent();
            refresh();
            tv.NodeMouseClick += (s, e) => tv.SelectedNode = e.Node;
            var add = new ToolStripMenuItem("Add Item");
            add.Click += addItem;
            menuParent.Items.Add(add);
        }

        private void addItem(object sender, EventArgs e)
        {
            var node = tv.SelectedNode;
            node.Nodes.Add(Guid.NewGuid().ToString());
        }

        private void refresh()
        {
            tv.Nodes.Clear();
            foreach (var item in items)
            {
                var node = new TreeNode(item.Item1)
                {
                    ContextMenuStrip = menuParent
                };
                foreach (var inner in item.Item2)
                {
                    node.Nodes.Add(new TreeNode(inner)
                    {
                        ContextMenuStrip = menuChild
                    });
                }
                tv.Nodes.Add(node);
            }
        }
```

- 最主要的就是这行：**tv.NodeMouseClick += (s, e) =&gt; tv.SelectedNode = e.Node;**

  这行的效果是鼠标按下的事件时，绑定select状态，防止之后获取的时候为null

# 开始本地端口监听

有时候会需要别的客户端通过http请求进行沟通，我们可以使用HttpListener来实现

```c#
var listener = new HttpListener();
// 监听地址
listener.Prefixes.Add("http://localhost:18080/");
listener.Start();
listener.Stop();
```

然后我们可以在后台开一个线程来监听是否有请求进入：

```c#
private void FrmMain_Shown(object sender, EventArgs e)
{
    Task.Run(async () =>
    {
        while (true)
        {
            Thread.Sleep(500);
            if (listener == null || !listener.IsListening)
            {
                continue;
            }
            HttpListenerContext context = await listener.GetContextAsync();
            string path = context.Request.Url.AbsolutePath;
            if (path.Equals("/callback"))
            {
                // 解析查询参数
                Invoke((MethodInvoker)(() =>
                {
                    lblRes.Text = $"Result: {context.Request.Url.Query}";
                }));
            }
        }
    });
}
```

# 组件透明度

透明度主要是依据父组件的Background决定的，下面是测试项目的结构：

![image](assets/image-20250317135748-5lrdco7.png)​

给父panel设置一个背景图片（不使用picturebox的原因是picturebox无法嵌套自元素就无法实现透明度）

![image](assets/image-20250317135937-44r224t.png)​

然后修改label的背景色为有一点透明度的黑色，字体为白色：

![image](assets/image-20250317140038-1t7h1o2.png)​

> **透明度为第一个参数（200），也称之为alpha，大于0小于255**

# 窗体图标

有时候会需要修改应用的图标（题目提供了ico的前提下），有两个位置需要修改：

- 项目的Properties中
- FrmTemplate的Properties中

## 项目

![image](assets/image-20250324143729-gm1yr2w.png)

## FrmTemplate

![image](assets/image-20250324143749-rx1mkde.png)​

# <span id="20250324144230-w8qxerh" style="display: none;"></span>DataGridView单元格合并

要实现单元格合并的基本思路：

1. 在单元格数据全部插入完毕之后再进行处理
2. 合并的本质上就是：背景颜色相同，文字挤到中间的单元格，合并区域内没有边框线

    1. 为了去掉边框线，需要再实现CellPainting事件，判断当单元格背景颜色不是默认的颜色时，去掉右边的边框线
3. 需要找到合并区域的坐标（左上角、右下角），指定居中的文字内容，最后也就是指定合并区域的背景颜色
4. 需要使用一行一行插入的形式才可以对插入数据完毕之后的dgv进行格式的修改

## 去除单元格边框

```c#
            dgv.CellPainting += (s, e) =>
            {
                // 不显示单元格边框
                if (e.CellStyle.BackColor != dgv.DefaultCellStyle.BackColor)
                {
                    e.AdvancedBorderStyle.All= DataGridViewAdvancedCellBorderStyle.None;
                }
            };
```

使用`e.CellStyle.BackColor`的方式获取单元格背景颜色，判断是否是默认的颜色

使用`DataGridViewAdvancedCellBorderStyle.None`去除单元格的边框线

## MergeCells函数

```c#
        private void merge_cells(int startX, int startY, int endX, int endY, string centerTxt, Color color)
        {
            var centerX = (startX + endX) / 2;
            var centerY = (startY + endY) / 2;
            for (int x = startX; x <= endX; x++)
            {
                for (int y = startY; y <= endY; y++)
                {
                    var cell = dgv[x, y];
                    if (x == centerX && y == centerY)
                    {
                        // 在中心点填入文字
                        cell.Value = centerTxt;
                    }
                    else
                    {   
                        // 清空无关单元格的值
                        cell.Value = null;
                    }
                    // 设置单元格颜色
                    cell.Style.BackColor = color;
                }
            }
        
```
