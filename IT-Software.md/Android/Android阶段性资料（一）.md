# Android阶段性资料（一）

# 网络请求

申请网络权限，在`manifests/AndroidManifest.xml`中添加配置：

```xml
    <uses-permission android:name="android.permission.INTERNET"/>
    <application
        ...
        android:usesCleartextTraffic="true"
		...
```

![image](assets/image-20241126143409-3xo0l1f.png)​

接口请求封装：

```kotlin
const val baseURL = "http://10.0.2.2:6080/MobileAPIS2/"

suspend fun request(
    url: String,
    method: String = "GET",
    body: Any? = null,
    file: InputStream? = null,
): Response = withContext(Dispatchers.IO) {
    Response().apply {
        runCatching {
            (URL("${baseURL}api/$url").openConnection() as HttpURLConnection).apply {
                requestMethod = method
                doOutput = file != null || body != null
				// 文件上传和普通请求二选一
                if (file != null) {
					// 在文件上传的情况下，将body作为文件名请求
                    setRequestProperty("FileName", body.toString())
                    file.copyTo(outputStream)
                } else if (body != null) {
					// json请求
                    setRequestProperty("content-type", "application/json")
                    outputStream.bufferedWriter().use { it.write(body.toString()) }
                }
                code = responseCode
                success = code in 200..299
                inputStream.bufferedReader().use {
                    val data = it.readText()
					// 返回非空
                    if (data.isNotEmpty()) {
                        when (val value = JSONTokener(data).nextValue()) {
                            is JSONObject -> obj = value
                            is JSONArray -> list = value
                            else -> str = value.toString()
                        }
                    }
                }
            }
        }.getOrElse {
            it.printStackTrace()
            str = it.message ?: ""
        }
    }
}

data class Response(
    var code: Int = 0,
    var data: JSONObject = JSONObject(),
    var list: JSONArray = JSONArray(),
    var str: String = "",
    var success: Boolean = false
)
```

- withContext(Dispatchers.IO)：切换到IO协程（网络请求需要在IO协程中执行）

使用方式：

- 在安卓Fragment和Activity中：

  ```kotlin
  lifecycleScope.launch {
  	val res = request("Events")
  }
  ```

  res直接就是Response
- 其他地方：

  ```kotlin
  GlobalScope.launch {
  	val res = request("Events")
  }
  ```

  其实就是把lifecycleScope换成了GlobalScope
- 携带JSON请求体：

  ```kotlin
          lifecycleScope.launch {
              val res = request("login", "POST", 
                  JSONObject()
                      .put("name", "your_name")
                      .put("pwd", "your_pwd")
              )
              if (res.success) {
                  Toast.makeText(this@MainActivity, "Login success", Toast.LENGTH_SHORT).show()
              } else {
                  Toast.makeText(this@MainActivity, "Login fail", Toast.LENGTH_SHORT).show()
              }
          }
  ```
- 文件上传：

  ```kotlin
  val res = request("upload", "POST", filename, contentResolver.openInputStream(uri))
  ```

  这边使用`contentResolver.openInputStream`的方式通过`Uri`读取文件，具体使用可见：[文件选择（Uri）](.md#20241129102020-nvdmun8)、[使用Uri进行文件上传](.md#20241129104232-7zt17xr)

文件上传对应的ASP.NET接口写法：((20241128084409-vkqu9pr '文件上传接口'))

## 请求体为Form而不是JSON

接口写法参见：((20250102203924-ysw64od '使用Form的形式的接口'))

```kotlin
suspend fun request(
    url: String,
    method: String = "GET",
    body: Any? = null,
	// ...
) : Response = withContext(Dispatchers.IO) {
	// ...
            if (body != null) {
				// 这里不用配置 content-type 了
                outputStream.bufferedWriter().use { it.write(body.toString()) }
            }
	// ...
}
```

调用方式：

> 注意：需要使用`URLEncoder.encode`对数据中的特殊字符进行转码处理

```kotlin
			request(
                "/api/login", "POST",
                "Id=${id}&Password=${URLEncoder.encode(pwd.toString())}"
            )
```

‍
