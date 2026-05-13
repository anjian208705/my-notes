# ASP.NET Core笔记

## 一、部署到IIS上(本机开发可直接Kestrel/IIS Express调试,发布时再部署到 IIS)

### 1.必须安装的前置组件（[ASP.NET](https://ASP.NET) Core 8.0 Hosting Bundle）

下载地址：https://dotnet.microsoft.com/zh-cn/download/dotnet/8.0（版本根据你的.NET版本下载）

### 2.新建应用程序池（.NET CLR 版本：无托管代码， 托管管道模式：集成）

### 3.新建网站

### 4.给文件夹权限（找到网站物理路劲，直接给Everyone权限拉满就行）

### 5.修改Program.cs（默认代码IIS无法访问而且必须手动加上/swagger后缀，修改代码如下）

```c#
// 创建WebApplication构建器（ASP.NET Core固定入口）
var builder = WebApplication.CreateBuilder(args);

// 注册控制器服务（支持API接口访问）
builder.Services.AddControllers();

// 注册Swagger生成文档服务（接口文档必备）
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

// 构建应用程序实例
var app = builder.Build();

// 启用Swagger生成中间件
app.UseSwagger();

// 启用SwaggerUI页面，设置根路径直接访问（最简写法，不报错）
app.UseSwaggerUI(c =>
{
    c.RoutePrefix = string.Empty; // 直接用 localhost:端口 打开Swagger，无需后缀
});

// 注释禁用HTTPS重定向（避免IIS只配置HTTP时报错）
// app.UseHttpsRedirection();

// 启用授权中间件（保留，不影响使用）
app.UseAuthorization();

// 映射API控制器路由（核心：让接口可以被访问）
app.MapControllers();

// 启动API服务
app.Run();
```

### 6.VS 调试配置

![image-20260506192355160](./assets/image-20260506192355160.png)

![image-20260506192423209](./assets/image-20260506192423209.png)

找到APP URL，路径改成http://localhost: + IIS端口, Launch browser勾选上(自动跳转到你的 API 地址)

### 可能遇到的问题和解决方法：

`***IIS 访问 503：没装 Hosting Bundle / 应用程序池设置错误***`

`***Swagger 404：没删除 if (app.Environment.IsDevelopment()) 限制***`

`***HTTP 自动跳 HTTPS 报错：没注释 app.UseHttpsRedirection()***`

`***VS 无法连接 IIS：没以管理员身份运行 VS***`

`***权限不足 500：文件夹没给 Everyone 完全控制权限***`

`***打不开网址就先手动发布在IIS上一次(IIS运行需要有发布文件，具体步骤下面有)***`

## 二、用EF Core连接数据库

### 打开 NuGet 包管理器

![image-20260506103236334](./assets/image-20260506103236334.png)

### 安装Microsoft.EntityFrameworkCore.SqlServer和Microsoft.EntityFrameworkCore.Tools包

注意点：Version 选你创建项目的.NET对应的版本

搜索技巧：直接搜efcore + SqlServer or Tools,跳出来的第一个就是

![image-20260506103919254](./assets/image-20260506103919254-1778035163534-2.png)

### 安装完成之后找到**Tools** → **NuGet Package Manager** → **Package Manager Console**

![image-20260506104054696](./assets/image-20260506104054696.png)

### 底部弹出黑色窗口，开头 **PM>** 就是命令输入位置，有两种写法

#### 1：Windows身份验证：

```c#
Scaffold-DbContext "Server=.;Database=你的库名;Trusted_Connection=True;TrustServerCertificate=True" Microsoft.EntityFrameworkCore.SqlServer -OutputDir Models
```

2：SQL账号验证

```c#
Scaffold-DbContext "Server=.;Database=你的库名;User ID=sa;Password=你的密码;TrustServerCertificate=True" Microsoft.EntityFrameworkCore.SqlServer -OutputDir Models
```

执行成功标志：

**Build succeeded.**

## 三、IIS手动部署发布文件

前提：已配置好 IIS 应用程序池版本和模式正确 && IIS网站文件夹权限给够

1. 右键项目名称，选择Publish(发布)
2. 在弹出的窗口中，选择「Folder（文件夹）」作为目标，点击下一步
3. 选择「Folder」，再次点击下一步
4. Location（位置）」设置为你的 IIS 站点物理路径：如`D:\IIS\MyApi`
5. 点击「Finish（完成）」，然后点击「Publish（发布）」按钮
6. 等待发布完成，此时 `D:\IIS\MyApi` 目录会生成 `wwwroot`、`appsettings.json`、`MyApi.dll` 等文件
7. 访问网站  ***localhost:端口/swagger***

### 可能遇到的问题和解决方法：

| 坑点                            | 现象                                                  | 原因                                                         | 解决方法                                                     |
| ------------------------------- | ----------------------------------------------------- | ------------------------------------------------------------ | ------------------------------------------------------------ |
| 1. 发布后 IIS 报 503 服务不可用 | 访问网站显示 503 错误                                 | ① 未安装 Hosting Bundle；② 应用程序池不是「无托管代码」      | 安装 Hosting Bundle，将应用程序池的 .NET CLR 版本改为「无托管代码」 |
| 2. 发布后访问报 500 权限错误    | 页面显示 500.19 或权限不足                            | IIS 无法读取站点目录文件，文件夹权限未配置                   | 给站点目录添加 `Everyone` 用户并赋予完全控制权限             |
| 3. 发布后 Swagger 404           | 访问 `localhost:8020/swagger` 找不到页面              | 默认代码中 Swagger 被 `if (app.Environment.IsDevelopment())` 限制，发布模式下自动关闭 | 删掉 `if` 判断，直接写 `app.UseSwagger(); app.UseSwaggerUI(c => c.RoutePrefix = "");` |
| 4. 发布后访问自动跳 HTTPS 报错  | 页面显示无法访问，地址栏变成 `https://localhost:8020` | 代码中开启了 `app.UseHttpsRedirection()`，强制跳转 HTTPS，但 IIS 只配置了 HTTP | 注释 / 删除 `app.UseHttpsRedirection();` 这行代码            |
| 5. 发布后 IIS 还是旧代码        | 访问接口还是旧的逻辑，新写的接口看不到                | 发布时选错了路径，文件没有更新到 IIS 目录                    | 重新发布，确认发布路径为 IIS 站点的物理路径                  |
| 6. 手动发布后网站无法启动       | 点击网站「浏览」没反应，或报 404                      | 应用程序池未回收重启，新的发布文件未加载                     | 回收应用程序池 + 重启网站，强制加载新文件                    |