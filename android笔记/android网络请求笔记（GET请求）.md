# android网络请求笔记（GET请求）

```kotlin
const val baseUrl = "http://10.0.2.2:4060/exerciseS2(6)/" //获取指定网络请求的基础地址
data class Requstion( // 封装请求结果，用于适配接收不同数据的数据类型
    var data : JSONObject = JSONObject(),
    var list : JSONArray = JSONArray(),
    var str : String = ""
)
suspend fun resuition(url : String) : Requstion = withContext(IO) { //在IO线程执行网络请求，防止主线程堵塞
    (URL("${baseUrl}api/Values/${url}").openConnection() as HttpURLConnection).runCatching {// 打开URL连接并强制转换为HttpURLConnection
        Requstion().apply {
            getInputStream().bufferedReader().use { hander -> //获取服务器返回的数据，包装成bufferedReader（能高效读取字符流）
                when (val value = JSONTokener(hander.readLine()).nextValue()){ //解析返回的数据
                    is JSONObject -> data = value //数据赋值
                    is JSONArray -> list = value
                    else -> str = ""
                }
            }
        }
    }.getOrElse { //异常处理
        Requstion().apply {
            str = it.message ?: "???"
        }
    }
}
```