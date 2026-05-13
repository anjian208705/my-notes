# MVC & WebAPI

在配套安卓客户端使用的时候，无论如何都不要直接使用`new HttpStatusCodeResult(200)`类似的方式返回。必须携带一些消息，如：

```c#
public ActionResult demo()
{
    return new HttpStatusCodeResult(200, "Ok");
}
```

# 注意

要在web.config中加入以下配置才可以实现put和delete请求

```xml
// ...
<system.webServer>
// Web MVC 中
 <modules runAllManagedModulesForAllRequests="true" />
// WebAPI 中
	  <modules>
		  <remove name="WebDAVModule"/>
	  </modules>
</system.webServer>
// ...
```

![image](assets/image-20250427174256-30utxim.png)​

# 项目创建

首先选中`ASP.NET Web Application (.NET Framework)`项目模板创建

![image](assets/image-20240729201925-i1ta33t.png)​

下面的看情况配置

![image](assets/image-20240729202014-xtwlh1c.png)​

最后取消勾选`Configure for HTTPS`并选中`Web API`​

![image](assets/image-20250413110528-vu7cic4.png)​

# 开发

## RouteConfig.cs

```c#
public static void RegisterRoutes(RouteCollection routes)
{
    routes.IgnoreRoute("{resource}.axd/{*pathInfo}");

    routes.MapMvcAttributeRoutes();

    routes.MapRoute(
        name: "Default",
        url: "{action}/{id}",
        defaults: new { controller = "Home", action = "Index", id = UrlParameter.Optional }
    );
}
```

- routes.MapMvcAttributeRoutes(); 用于启用`注解形式指定url`如：

  ```c#
  [Route("get/{id}")]
  public ActionResult get(int id)
  ```
- url: "{action}/{id}" 用于配置自动URL映射

  action: 函数名

  id: 可选参数

## ExampleController.cs

```c#
public class HomeController : Controller
{
    Session1Entities db = new();

    public ActionResult Index()
    {
        return View();
    }

    // http://localhost/项目名称/post
    [HttpPost]
    public ActionResult post(SimpleFormModel model)
    {
        model.File.SaveAs(Server.MapPath($"~/Uploads/{model.File.FileName}"));
        return Json(new { success = true, name = model.Name, age = model.Age });
    }

    // http://localhost/项目名称/first
    public ActionResult first()
    {
        db.Configuration.ProxyCreationEnabled = false;
        var item = db.Items.First();
            
        return Json(new { success = true, item }, JsonRequestBehavior.AllowGet);
    }

    // http://localhost/项目名称/get/{id}
    public ActionResult get(int id)
    {
        var item = db.Items.Single(a => a.ID == id);

        return Json(new
        {
            item.ID,
            item.User.Username,
            Area = item.Area.Name
        }, JsonRequestBehavior.AllowGet);
    }
}

public class SimpleFormModel
{
    public string Name { get; set; }
    public int Age { get; set; }
    public HttpPostedFileBase File { get; set; }
	//public List<HttpPostedFileBase> File { get; set; } 文件列表
}
```

- GET请求需要在返回参数中配置`JsonRequestBehavior.AllowGet`才可以使用HTTP GET请求
- **注意：在当前配置中，如果出现了函数名重复，如：get(int id), get()。会出现**​***ambiguous***​**问题，需要使用Route注解来区分不同的路由**

  ```c#
  [Route("get/{id}")]
  public ActionResult get(int id)
  public ActionResult get()
  ```

  上面的代码就区分开来了：`get/{id}`、`get`这样个接口
- **注意：如果要使用**​`[RoutePrefix("xxx")]`​**这种注解来更进一步的配置的话，需要注意它只会和使用了**​`[Route]`​**注解的接口匹配，比如：**

  ```c#
  [RoutePrefix("demo")]
  public class HomeController : Controller {
  	public ActionResult get1()
  	[Route("get2")]
  	public ActionResult get2()
  }
  ```

  在上面这种情况下会识别出两个接口：

  1. ​`get1`​
  2. ​`demo/get2`​
- SimpleFormModel：自动识别请求参数，填充数据至模型，下面的请求结果是一样的：

  URLParams + FormData

  ![image](assets/image-20250413174539-orucdxr.png)​

  FormData

  ![image](assets/image-20250413174637-6q823uf.png)​

  包括下面的JSON请求体（这个不包括文件）

  ![image](assets/image-20250413174745-hflnimn.png)​

  还有比方说`URLParams + JSON`,`URLParams`这种混合起来效果是一样的，数据都可以正常填入（不考虑文件）
- db.Configuration.ProxyCreationEnabled = false; 防止循环引用
- 文件保存操作

  ```c#
          if (model.File != null)
          {
              var fileName = Path.GetFileName(model.File.FileName);
              var path = Path.Combine(Server.MapPath("~/Uploads"), fileName);
              model.File.SaveAs(path);
          }
  ```

## Web.config

> 21,0000,0000用于指定文件上传大小上限，直接写21亿就够了

```xml
    <system.web>
        <compilation debug="true" targetFramework="4.8" />
        <httpRuntime targetFramework="4.8" maxRequestLength="2100000000"/>
    </system.web>
	<system.webServer>
		<security>
			<requestFiltering>
				<requestLimits maxAllowedContentLength="2100000000"/>
			</requestFiltering>
		</security>
	</system.webServer>
```

## <span id="20250413213945-llvr3cr" style="display: none;"></span>请求体Model

```c#
public class SimpleFormModel
{
    public string Name { get; set; }
    public int Age { get; set; }
    public HttpPostedFileBase File { get; set; }
	//public List<HttpPostedFileBase > File { get; set; } 文件列表
}
```

上面就是一个典型的请求体Model，我们可以这样使用这个Model：

```c#
// http://localhost/FormDataDemoMVC/post
[HttpPost]
public ActionResult post(SimpleFormModel model)
{
    model.File.SaveAs(Server.MapPath($"~/Uploads/{model.File.FileName}"));
    return Json(new { success = true, name = model.Name, age = model.Age });
}
```

这样就会将请求中对应的数据解析成`SimpleFormModel`的数据

> URL Params：`?ke1=value1&key2=value2`​
>
> FormData: `multipart/form-data`​
>
> JSON: `application/json`​

请求体可以是很多类型数据的相互混合

通用：

- FormData + URL Params
- 仅 FormData

不需要上传文件的情况下：

- URL Params + JSON
- 仅 JSON
- 仅 URL Params

# 安卓与Web API通信

要实现与安卓客户端的通信需要首先将项目的IIS配置好，能够在网段中公开访问，参考[调试](#20240712103502-iimtosy)。安卓客户端代码参考[网络请求](Android.md#20240712084933-e64ppnx)，Winform客户端参考[网络请求-简单方案](Winform.md#20241227194321-cvm97re)

# 部署与调试

![image](assets/image-20240712103012-j206l8j.png)

## <span id="20240712103502-iimtosy" style="display: none;"></span>调试

> 开发阶段（写代码阶段）要做的事情

需要确保部署后与安卓应用程序可以正常通信，部署方式选用本地IIS

1. 使用管理员身份运行VS
2. 上方的运行下拉框中选中`你的项目名称 Debug Properties`进入到调试配置页面

    ![image](assets/image-20240712090737-y9mniap.png)
3. 进入到配置页：

    ![image](assets/image-20250413111450-8jg0s7t.png)

    1. 首先将`IIS Express`修改为`Local IIS`​
    2. 修改`Project Url`为正确的格式（保证是80端口）
    3. 最后点击`Create Virtual Directory`创建虚拟路径就可以了
4. 配置完毕后使用快捷键`Ctrl+F5`发现可以通过配置的链接访问了，安卓虚拟机也可以通过`10.0.2.2`访问

## 发布

部署前面的步骤（创建IIS网站和调试的方式一样，改一些配置就可以了）

**这里我的配置是：名称****​`Publish`​**​ **，路径****​`D:\code\IT-Software\Publish`​**，**端口 ** **​`8070`​**​

首先是在VS中配置发布方式

1. 首先通过**Build -&gt; Publish 项目名称**进入配置页面

    ![image](assets/image-20240712103759-f08z7y0.png)
2. 选中 Folder 点击 Next 再点击 Finish 

    ![image](assets/image-20240712104034-qb8ssjt.png)![image](assets/image-20240712104145-4msxgad.png)
3. 然后就是发布了，点击Publish等待发布完毕最后点击那个`bin\app.publish\`跳转到文件资源管理器，里面的内容就是发布物了

    ![image](assets/image-20240712104413-19d5lj5.png)

## 部署

> 部署只有在开发完毕之后，最后执行的操作
>
> 需要注意的是：
>
> 1. 需要注意打包出来的结果物文件结构是否和开发的类似

发布完毕之后我们需要进行部署，默认情况下iis的部署目录在：`C:\inetpub\wwwroot`​

我们需要做的就是用发不出来的的内容放在这个wwwroot目录下就可以了（把原先的东西可以删掉），然后修改权限为everyone可以完全控制

右键创建的目录属性 配置权限。

1. 取消勾选只读
2. 在安全 -> 编辑 -> 添加中添加`Everyone`账户（输入eve点击检查可以快速补全）（如果已有Everyone就可以不用创建）

    ![image](assets/image-20240712105019-ybrgk0i.png)
3. 开启Everyone的完全访问权限

    ![image](assets/image-20240712105107-6a37uqv.png)
4. 最后点击确定

最后我们就可以通过`http://机器的ip`来直接访问我们的后端了

1. 在IIS中创建的路径中，创建目录（看情况要部署多个的话还是创建目录），目录名为**项目名称**

    ![image](assets/image-20240712104711-cgxunku.png)
2. 进入目录，将发布物放入目录

    ![image](assets/image-20240712104734-ma0y65e.png)
3. <span id="20240712104737-36ga47f" style="display: none;"></span>右键创建的目录（MobileAPIS2）属性 配置权限。

    1. 取消勾选只读
    2. 在安全 -> 编辑 -> 添加中添加`Everyone`账户（输入eve点击检查可以快速补全）（如果已有Everyone就可以不用创建）

        ![image](assets/image-20240712105019-ybrgk0i.png)
    3. 开启Everyone的完全访问权限

        ![image](assets/image-20240712105107-6a37uqv.png)
    4. 最后点击确定

最后访问`http://机器的ip`测试

![image](assets/image-20240712105545-923qmz9.png)​

‍

# 大量文件的情况下文件访问

有时候项目会提供特别多的资源（像是1G以上），如果复制到项目中，第一次配置的时候就会很卡。我们需要使用IIS的virtual dictory实现优化

1. 在后端部署完毕之后，创建虚拟目录：

    ![image](assets/image-20250325100528-plznn3d.png)​
2. 将虚拟目录指向我们的资源目录：

    ![image](assets/image-20250325100650-oka71xa.png)​

    - Alias：访问文件资源时使用的路径
    - Physical path：文件夹所在的物理路径

    打个比方，就是比如我要访问的文件所在电脑中的目录是：`C:\photos\img.png`。在我访问的时候希望通过`<BASE_URL>/resources`路径进行访问

    那么我需要使用如下配置：

    - Alias：`resources`​
    - Physical path：`C:\photos`​

    然后我就可以使用`<BASE_URL>/resources/img.png`进行目标文件的访问

    > **注意：需要注意权限问题**​**[右键创建的目录（MobileAPIS2）属性 配置权限。](#20240712104737-36ga47f)**
    >

# 动态路由

## 暴力动态（自定义空间少）

每次编写接口的时候都需要手动指定URL很麻烦，我们其实可以实现通用参数（如URL路径参数Id）与路径的封装从而不需要写`[Route("PATH")]`浪费时间

一段在`App_Start/WebApiConfig.cs`中的配置：

```c#
            config.Routes.MapHttpRoute(
                name: "DefaultApi",
                routeTemplate: "{controller}/{action}/{Id}",
                defaults: new { Id = RouteParameter.Optional }
            );
```

![image](assets/image-20240712110320-lv0y3b8.png)​

1. routeTemplate：配置的动态生成路由的模板其中包含了

    - {controller}：控制器名称，必须存在
    - {action}：行为名称（也就是函数名称）
    - {Id}：可选的路径参数（至于为什么是可选，下面会提到）
2. defaults：默认配置

    - Id：参数`Id`，配置为`Optional`也就是可选项

最终实现的效果如下，首先是代码：

![image](assets/image-20240712110723-e1kvxg9.png)​

可以看到，没有任何的`[Route("Path")]`配置，最后是效果

![image](assets/image-20240712110828-j8aqwae.png)	

## 灵活动态

上面暴力的方式如果遇到的比较麻烦的题目直接给你定死了接口的路径比如：`/api/login`,`/api/register`等等。我们需要换一种方式实现动态的路由，这种方式不需要对`WebApiConfig`​

进行修改，方式如下：

```c#
    [Route("api/{action}")]
    public class ValuesController : ApiController
	{
		// ...
	}
```

如上，直接在整个接口类上面添加了[Route]的注解，并且要求了路径根据函数名动态变化(`{action}`)

然后我们可以这样声明函数来满足上面的需求：

```c#
// POST /api/login
public IHttpActionResult login([FromBody] dynamic content)

// POST /api/register
public IHttpActionResult register([FromBody] dynamic content)

// GET /api/products
[HttpGet]
public IHttpActionResult products()

// POST /api/forget-password
[Route("api/forget-password")]
public IHttpActionResult forget([FromBody] dynamic content)
```

方便了很多，但是如果遇到有特殊符号的接口（比如最后一个定义的`-`）还是需要手动使用`Route`注解进行指定的

# 错误请求返回

有时候我们可能会遇到有些接口会出现特别多的一些状况比如内容找不到、请求参数格式错误之类的，如果需要在请求中携带一个全局的errorCode参数来让客户端判断是否发生了错误以及发生了什么错误会比较麻烦，我们可以使用http内置的请求状态码更方便地让客户端了解到请求的错误以及错误类型

具体用的比较多的几个返回方式如下：

```c#
// 200
return new HttpStatusCodeResult(200);

// 400
return new HttpStatusCodeResult(404);

// 404
return new HttpStatusCodeResult(404);
```

其他的当然也有，但不太常用这边就不列举了

‍
