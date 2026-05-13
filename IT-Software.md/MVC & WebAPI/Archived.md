# Archived

# 文件上传接口

```c#
        [HttpPost]
		public IHttpActionResult upload()
        {
            var request = HttpContext.Current.Request;
            var filename = request.Headers["FileName"];
            var stream = request.InputStream;
            if (request.Files.Count == 1)
            {
                var file = request.Files[0];
                filename = file.FileName;
                stream = file.InputStream;
            }
            using (var fileStream = new FileStream(HostingEnvironment.MapPath($"~/App_Data/{filename}"), FileMode.Create))
                stream.CopyTo(fileStream);
            return Ok(filename);
        }
```

- 读取请求Header中的FileName值作为文件名
- 将请求体中的文件流读取到指定位置

  - 使用HttpContext.Current.Server.MapPath()获取文件的绝对路径
  - FileMode.Create表示如果制定路径存在相同的名称文件就覆盖，没有就创建一个新的
- 返回文件访问路径`App_Data/{filename}`​
- 上面的`[HttpPost]`可写可不写，默认情况下都是Post请求

> 检查文件目录是否存在的代码：
>
> ```c#
>             string uploadsPath = HostingEnvironment.MapPath("~/App_Data/Uploads");
>             if (!Directory.Exists(uploadsPath))
>             {
>                 Directory.CreateDirectory(uploadsPath);
>             }
> ```

# 文件访问

通过一段在`Web.config`中简单的配置可以实现通过URL直接访问项目目录下所有真实的文件

```xml
	  <security>
		  <requestFiltering>
			  <hiddenSegments>
				  <clear />
			  </hiddenSegments>
		  </requestFiltering>
	  </security>
```

![image](assets/image-20240712105741-cz0a5s5.png)

假设我的访问项目的路径为`http://localhost:6080/MobileAPIS2/`并且项目结构如下：

![image](assets/image-20240712105837-dxxsge5.png)

我们可以通过`http://localhost:6080/MobileAPIS2/VideoCover/1.jpg`直接访问文件

![image](assets/image-20240712105952-d7rz5ka.png)
