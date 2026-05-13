# API客户端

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

# 网络请求-复杂方案

```c#
        public dynamic Fetch(
            string url,
            HttpMethod method = null,
			// 请求体或者文件名
            string body = null,
			// 文件完整路径
            string file = null)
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
```

上面的api封装结合了

### 文件上传样例

```c#
            var dialog = new OpenFileDialog();
            if (dialog.ShowDialog() == DialogResult.OK)
            {
                var result = Fetch("upload", HttpMethod.Post, dialog.SafeFileName, dialog.FileName);
                MessageBox.Show($"Upload success. {url}");
            }
```

# 网络请求-简单方案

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

# 网络请求-其他方案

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

## 自定义API

```c#
public void request<T>(
    string url, 
    Action<T> handler, 
    string method = "GET",
    object body = null,
    bool isFile = false
) => Task.Run(async () => {
    try
    {
        using var c = new IWebClient(method);
        var finalUrl = $"{BASE_URL}/Values/{url}";
        string json;
        if (body is null)
        {
            json = await c.DownloadStringTaskAsync(finalUrl);
        }
        else
        {
            if (isFile)
            {
                var res = await c.UploadFileTaskAsync(finalUrl, body.ToString());
                json = Encoding.UTF8.GetString(res);
            }
            else
            {
                c.Headers.Add(HttpRequestHeader.ContentType, "application/json");
                json = await c.UploadStringTaskAsync(finalUrl, ser.Serialize(body));
            }
        }
        var obj = ser.Deserialize<T>(json);
        Invoke((MethodInvoker)delegate
        {
            handler(obj);
        });
    }
    catch (WebException we)
    {
        MessageBox.Show(we.Message);
    }
});
```

## 使用方式

```c#
                request<JSONObject>($"Upload?filename={dialog.SafeFileName}", (res) =>
                {
                    MessageBox.Show(ser.Serialize(res));
                }, "POST", dialog.FileName, true);
```

- 上面的`JSONObject`是别名：`global using JSONObject = System.Collections.Generic.Dictionary<string, object>;`​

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
