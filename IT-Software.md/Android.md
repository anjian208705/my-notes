# Android

# 注意

android设计稿中的文本字段直接写`<`或者`>`是不行的，需要用`&lt;`和`&gt;`替代

|特殊字符|XML实体引用|如何书写 (示例)|原因及说明|
| ----------| -------------| --------------------------------| --------------------------------------------------------------------------------|
|\<|​`&lt;`​|Value `&lt;` 100|XML标签起始符。必须转义，否则将导致 XML 解析失败。|
|\>|​`&gt;`​|Value `&gt;` 10|XML标签结束符。为确保 XML 格式的严格规范性，强烈建议转义。|
|&|​`&amp;`​|Q`&amp;`A|XML实体引用起始符。必须转义，否则解析器会将其误认为一个实体引用的开始。|
|"|​`&quot;`​|He said `&quot;`Hi!`&quot;`​|属性值引号。当 android:text 属性本身由双引号包裹时，文本内部的双引号必须转义。|
||​`&apos;`​|android:text\='It`&apos;`s a cat'|属性值引号。当 android:text 属性本身由单引号包裹时，文本内部的单引号必须转义。|

# 工具类

```kotlin
// 基础URL
const val baseURL = "http://10.0.2.2/MobileAPI/"
// 线程切换工具
val looper = Handler(Looper.getMainLooper())

// 网络请求
data class Response(
    var list: JSONArray = JSONArray(),
    var obj: JSONObject = JSONObject(),
    var str: String = ""
)
// body: JSONObject = JSONObject(),
fun Context.request(
    url: String,
    params: List<Pair<String, Any>> = listOf(),
    handler: (Response) -> Unit
) = Thread {
    val response = Response()
    val parts = url.split("??")
    val (method, path) = if (parts.size == 2) parts[0] to parts[1] else "GET" to url
    (URL("$BASE_URL/values/$path").openConnection() as HttpURLConnection).runCatching {
        requestMethod = method
        if (requestMethod != "GET") {
            doOutput = true
//            setRequestProperty("content-type", "application/json")
//            outputStream.bufferedWriter().use { it.write(body.toString()) }
            setRequestProperty("content-type", "multipart/form-data;boundary=-")
            val writer = outputStream.bufferedWriter()
            params.forEach { (k, v) ->
                val part = "---\r\ncontent-disposition: form-data; name=\"$k\""
                if (v is Pair<*, *>) {
                    writer.write("$part; filename=\"${v.first}}\"\r\n\r\n")
                    writer.flush()
                    contentResolver.openInputStream(v.second as Uri)?.copyTo(outputStream)
                    writer.write("\r\n")
                } else {
                    writer.write("$part\r\n\r\n$v\r\n")
                }
                writer.write("-----")
                writer.flush()
            }
        }
        if (errorStream != null) error(responseMessage)
        val res = inputStream.bufferedReader().use { it.readText() }
        when (val v=JSONTokener(res).nextValue()) {
            is JSONArray -> response.list = v
            is JSONObject -> response.obj = v
            else -> response.str = v.toString()
        }
    }.getOrElse {
        it.printStackTrace()
        looper.post { Toast.makeText(this, it.message, Toast.LENGTH_SHORT).show() }
    }
    looper.post {
        runCatching {
            handler(response)
        }.getOrElse {
            it.printStackTrace()
            Toast.makeText(this, it.message, Toast.LENGTH_SHORT).show()
        }
    }
}.start()

// 图片加载
fun ImageView.loadURL(url: String) = Thread {
    runCatching {
        val bitmap = BitmapFactory.decodeStream(URL("$BASE_URL/app_data/$url").openStream())
        looper.post { setImageBitmap(bitmap) }
    }.getOrElse {
        it.printStackTrace()
    }
}.start()

// 列表加载
class IAdapter(
    var list: JSONArray,
    var layoutId: Int,
    var handler: View.(JSONObject) -> Unit
) : RecyclerView.Adapter<ViewHolder>() {
    override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): ViewHolder =
        object : ViewHolder(LayoutInflater.from(parent.context).inflate(layoutId, parent, false)) {}
    override fun getItemCount(): Int = list.length()
    override fun onBindViewHolder(holder: ViewHolder, position: Int) = holder.itemView.handler(
        list.getJSONObject(position).put("position", position)
    )
}

// Fragment
open class BaseFragment(layoutId: Int) : Fragment(layoutId) {
    open fun init(view: View) {}

    override fun onViewCreated(view: View, savedInstanceState: Bundle?) {
        super.onViewCreated(view, savedInstanceState)
        bindViews(requireContext(), view)
        init(view)
    }
}

// viewBinding
fun <T:Any> T.bindViews(context: Context, view: View?=null) {
    val fields = this::class.java.declaredFields
    for (field in fields) {
        val id = context.resources.getIdentifier(field.name, "id", context.packageName)
        if (id == 0) continue
        field.set(this, if (view != null) view.findViewById(id) else (this as AppCompatActivity).findViewById(id))
    }
}

// 直接返回adapter
fun Context.requestForAdapter(url: String, layoutId: Int, handler: View.(JSONObject) -> Unit): IAdapter {
    val adapter = IAdapter(JSONArray(), layoutId, handler)
    request(url) {
        adapter.list = it.list
        adapter.notifyDataSetChanged()
    }
    return adapter
}
```

下面是对这个工具的具体说明

# <span id="20240712084933-e64ppnx" style="display: none;"></span>网络请求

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
const val BASE_URL = "后端基础路径"
val looper = Handler(Looper.getMainLooper())

data class Response(
    var list: JSONArray = JSONArray(),
    var obj: JSONObject = JSONObject(),
    var str: String = ""
)

// body: JSONObject = JSONObject(),
fun Context.request(
    url: String,
    params: List<Pair<String, Any>> = listOf(),
    handler: (Response) -> Unit
) = Thread {
    val response = Response()
    val parts = url.split("??")
    val (method, path) = if (parts.size == 2) parts[0] to parts[1] else "GET" to url
    (URL("$BASE_URL/values/$path").openConnection() as HttpURLConnection).runCatching {
        requestMethod = method
        if (requestMethod != "GET") {
            doOutput = true
//            setRequestProperty("content-type", "application/json")
//            outputStream.bufferedWriter().use { it.write(body.toString()) }
            setRequestProperty("content-type", "multipart/form-data;boundary=-")
            val writer = outputStream.bufferedWriter()
            params.forEach { (k, v) ->
                val part = "---\r\ncontent-disposition: form-data; name=\"$k\""
                if (v is Pair<*, *>) {
                    writer.write("$part; filename=\"${v.first}}\"\r\n\r\n")
                    writer.flush()
                    contentResolver.openInputStream(v.second as Uri)?.copyTo(outputStream)
                    writer.write("\r\n")
                } else {
                    writer.write("$part\r\n\r\n$v\r\n")
                }
                writer.write("-----")
                writer.flush()
            }
        }
        if (errorStream != null) error(responseMessage)
        val res = inputStream.bufferedReader().use { it.readText() }
        when (val v=JSONTokener(res).nextValue()) {
            is JSONArray -> response.list = v
            is JSONObject -> response.obj = v
            else -> response.str = v.toString()
        }
    }.getOrElse {
        it.printStackTrace()
        looper.post { Toast.makeText(this, it.message, Toast.LENGTH_SHORT).show() }
    }
    looper.post {
        runCatching {
            handler(response)
        }.getOrElse {
            it.printStackTrace()
            Toast.makeText(this, it.message, Toast.LENGTH_SHORT).show()
        }
    }
}.start()
```

使用方式：

```kotlin
private fun req(uri: Uri) {
    val filename = DocumentFile.fromSingleUri(this, uri)?.name
    request("post", "POST", listOf(
        "Name" to "Hello",
        "File" to (filename to uri),
        "Age" to 21,
    )) {
        Toast.makeText(this, it.obj.toString(), Toast.LENGTH_SHORT).show()
    }
}
```

> 其中注释的部分，如果添加到代码中就可以实现`application/json`请求了。当然也需要先把`mutlipart/form-data`请求的相关代码先去掉：
>
> ```kotlin
> fun Context.request(
>     url: String,
>     body: JSONObject = JSONObject(),
>     handler: (Response) -> Unit
> ) = Thread {
>     val response = Response()
>     (URL("$BASE_URL/values/${url.substringAfter("//")}").openConnection() as HttpURLConnection).runCatching {
>         requestMethod = if (url.contains("//")) url.substringBefore("//").uppercase() else "GET"
>         if (requestMethod != "GET") {
>             doOutput = true
>             setRequestProperty("content-type", "application/json")
>             outputStream.bufferedWriter().use { it.write(body.toString()) }
>         }
>         if (errorStream != null) error(responseMessage)
>         val res = inputStream.bufferedReader().use { it.readText() }
>         when (val v=JSONTokener(res).nextValue()) {
>             is JSONArray -> response.list = v
>             is JSONObject -> response.obj = v
>             else -> response.str = v.toString()
>         }
>     }.getOrElse {
>         it.printStackTrace()
>         looper.post { Toast.makeText(this, it.message, Toast.LENGTH_SHORT).show() }
>     }
>     looper.post {
>         runCatching {
>             handler(response)
>         }.getOrElse {
>             it.printStackTrace()
>             Toast.makeText(this, it.message, Toast.LENGTH_SHORT).show()
>         }
>     }
> }.start()
> ```

# ViewBinding视图绑定

在断网环境下，我们无法添加android studio的插件`viewBinding`，如果需要得到类似的使用方式可以使用如下的代码：

```kotlin
// 在 Activity 中使用
fun <T : Any> T.bindViews(context: Context, view: View? = null) {
    val fields = this::class.java.declaredFields
    for (field in fields) {
        if (View::class.java.isAssignableFrom(field.type)) {
            val id = context.resources.getIdentifier(field.name, "id", context.packageName)
            if (id != 0) {
                field.isAccessible = true
                if (view != null) {
                    field.set(this, view.findViewById(id))
                } else {
                    field.set(this, (context as Activity).findViewById(id))
                }
            }
        }
    }
}

// 一般在 Fragment以及不方便获取activity的地方 使用
fun <T : Any> T.bindViews(view: View) {
    bindViews(view.context, view)
}
```

使用方式：

- 先在整个类中定义lateinit的View

  ```kotlin
  class AddOrderActivity : AppCompatActivity() {
      private lateinit var tietPrice: TextInputEditText
      private lateinit var tietDescription: TextInputEditText
      private lateinit var tietDatetime: TextInputEditText
  	// ...
  }
  ```
- 然后再onCreate后面调用此函数并传入当前context

  ```kotlin
      override fun onCreate(savedInstanceState: Bundle?) {
          super.onCreate(savedInstanceState)
          enableEdgeToEdge()
          setContentView(R.layout.activity_add_order)
          ViewCompat.setOnApplyWindowInsetsListener(findViewById(R.id.main)) { v, insets ->
              val systemBars = insets.getInsets(WindowInsetsCompat.Type.systemBars())
              v.setPadding(systemBars.left, systemBars.top, systemBars.right, systemBars.bottom)
              insets
          }

          bindViews(this)
      }
  ```

# 全局异常捕获

> 关于looper的获取，参见：[网络请求](#20240712084933-e64ppnx)

在MainActivity中的OnCreate函数中使用 Thread 配置异常捕获逻辑

```kotlin
        looper.post {
            while (true) {
                try {
                    Looper.loop()
                } catch (e: Exception) {
                    var case = e.cause
                    while (case?.cause != null) case = case.cause
                    e.printStackTrace()
                    Toast.makeText(this, case?.message, Toast.LENGTH_SHORT).show()
                }
            }
        }
```

在工具类的request函数中再次配置异常捕获逻辑

```kotlin
// ...
    looper.post {
        try {
            handler(response)
        } catch (e: Exception) {
            e.printStackTrace()
            looper.post { Toast.makeText(this, "Fetch data fail. try again later.", Toast.LENGTH_SHORT).show() }
        }
    }
// ...
```

# EditText表单验证

```kotlin
inline fun EditText.checkAndPut(
    body: JSONObject,
    key: String,
    beforePut: (String) -> String = { it },
    customCheck: (EditText) -> Unit = { }
) {
    val txt = text.trim().toString()
    if (txt.isEmpty()) {
        error = "Please complete the form"
        return
    }
    customCheck(this)
	// 正常验证完毕，清空错误消息
    error = null
    body.put(key, beforePut(txt))
}
```

默认情况下检查输入的是否为空并且将输入的文本填入JSONObject中，可以定制化两个内容：

- beforePut：在文本放入JSONObject前进行一部分预处理，比如加密操作
- customCheck：在检查文本是否为空之后，再次检查，检查方式自定义

使用方式举例：

```kotlin
        val body = JSONObject()
			// 部分不需要的进行验证的字段，比如CheckBox、Spinner、RadioButton
            .put("SecurityQuestion", findViewById<Spinner>(R.id.spQue).selectedItem)
            .put("SubMail", findViewById<CheckBox>(R.id.cbMail).isChecked)
        findViewById<EditText>(R.id.etFN).checkAndPut(body, "FirstName")
        findViewById<EditText>(R.id.etLN).checkAndPut(body, "LastName")
		// 文本加密预处理（预定义好的encode函数）
        findViewById<EditText>(R.id.etAns).checkAndPut(body, "SecurityAnswer", ::encode)
		// 自定义二次检查的逻辑 
        findViewById<EditText>(R.id.etEmail).checkAndPut(body, "Email") {
            if (!Patterns.EMAIL_ADDRESS.matcher(it.text.trim()).matches()) {
                it.error = "Email format incorrect!"
                return
            }
        }
```

注意：

- 自定义二次检查的逻辑中的`return`是可以指定推出的层级，上面的例子是直接推出当前外层函数

# 数据加密

## 加密SharedPreferences

多种加密方法需要灵活取用

### Base64

这种加密安全性没有那么高，随时解密

```kotlin
fun SharedPreferences.putSecurely(key: String, value: String) {
    val encoded = Base64.encodeToString(value.toByteArray(), Base64.DEFAULT)
    edit().putString(key, encoded).apply()
}

fun SharedPreferences.getSecurely(key: String): String {
    val encoded = getString(key, "") ?: ""
    return String(Base64.decode(encoded, Base64.DEFAULT))
}
```

![image](assets/image-20241226204312-hjbaj05.png)

> 上面的代码还有优化的空间，可以把`val encoded = getString(key, "")`替换为`val encoded = getString(key, "") ?: ""`防止为空

### AES

这种方案安全性较高。可逆向

```kotlin
    val key = SecretKeySpec("1234123412341234".toByteArray(), "AES")
    private fun dec(data: String): String {
        val cipher = Cipher.getInstance("AES")
        cipher.init(Cipher.DECRYPT_MODE, key)
        val base64Decoded = Base64.decode(data, Base64.DEFAULT)
        val dec = cipher.doFinal(base64Decoded)
        return String(dec)
    }

    private fun enc(data: ByteArray): String {
        val cipher = Cipher.getInstance("AES")
        cipher.init(Cipher.ENCRYPT_MODE, key)
        val enc = cipher.doFinal(data)
        return Base64.encodeToString(enc, Base64.DEFAULT)
    }
```

加解密的时候一定要记住Base64相关的处理

下面是整合到sharedpreferences中的例子：

```kotlin
private val secretKey: SecretKey by lazy {
    KeyGenerator.getInstance("AES").apply { init(256) }.generateKey()
}

fun SharedPreferences.putSecurely(key: String, value: String) {
    val cipher = Cipher.getInstance("AES").apply {
        init(Cipher.ENCRYPT_MODE, secretKey)
    }
    val encrypted = Base64.encodeToString(cipher.doFinal(value.toByteArray()), Base64.DEFAULT)
    edit().putString(key, encrypted).apply()
}

fun SharedPreferences.getSecurely(key: String): String {
    val encrypted = getString(key, "") ?: ""
    val cipher = Cipher.getInstance("AES").apply {
        init(Cipher.DECRYPT_MODE, secretKey)
    }
    val decrypted = cipher.doFinal(Base64.decode(encrypted, Base64.DEFAULT))
    return String(decrypted)
}
```

![image](assets/image-20241226204520-r4zqomh.png)

## 不可逆

使用`SHA-256`的一种消息摘要算法

```kotlin
val hashHelper = MessageDigest.getInstance("SHA-256")

fun encode(str: String): String {
    return hashHelper.digest(str.toByteArray()).joinToString("") { "%02x".format(it) }
}
```

这个`encode`函数就是将字符串使用`SHA-256`加密之后的结果

- ​`"%02x".format(it)`：将ASCII码转换为字符

# JSONObject 与 JSONArray 的数据解析

网络请求结束后需要对返回来的数据进行解析，一般情况下JSONArray可以看作是一个JSONObject的列表。

那么JSONObject主要就是使用其中的内置方法像`[]`，`getString()`等获取其中的值（如果键不存在会报错）

## 一次性获取JSONArray中所有的元素的某个字段

假设一个JSONArray中的元素都有`Name`元素，我如何快速获取这个`Name`的数组呢

```kotlin
fun <T> JSONArray.extractValue(key: String) = (0 until length()).map { getJSONObject(it)[key] as T }
```

使用方式

```kotlin
list.extractValue<String>("Name")
```

> 泛型有时候不需要传，kotlin会自动识别

# 媒体

## 使用WebView播放常用媒体

有些常用的媒体格式，比如：mp3、mp4可以直接使用WebView播放。方便快捷：

```xml
    <WebView
        android:id="@+id/wvAudio"
        android:layout_width="match_parent"
        android:layout_height="128dp"/>

    <WebView
        android:id="@+id/wvVideo"
        android:layout_width="match_parent"
        android:layout_height="256dp"/>
```

```kotlin
        findViewById<WebView>(R.id.wvAudio).apply {
            loadUrl("https://freetestdata.com/wp-content/uploads/2021/09/Free_Test_Data_1MB_MP3.mp3")
        }
        findViewById<WebView>(R.id.wvVideo).apply {
            loadUrl("https://freetestdata.com/wp-content/uploads/2022/02/Free_Test_Data_1MB_MP4.mp4")
        }
```

![image](assets/image-20250317135240-ff8nd2m.png)​

包括简单的图片加载，他也是可以实现的，比较万能：

```kotlin
wvMedia = findViewById(R.id.wvMedia)
wvMedia.settings.apply {
    useWideViewPort = true
    loadWithOverviewMode = true
}
wvMedia.loadUrl("http://10.0.2.2/Session2WebAPI/app_data/th.jpg")
```

容易出现上下滚动还是要斟酌一下是否需要，如果是特别长的图片可以考不用

## 图片加载

```kotlin
fun ImageView.loadUrl(url: String, resize: Int=2) {
    GlobalScope.launch(Dispatchers.IO) {
        URL(baseURL+url).openStream().use {
            val bitmap = BitmapFactory.decodeStream(it, Rect(), BitmapFactory.Options().apply {
                inSampleSize = resize
            })
            withContext(Dispatchers.Main) { setImageBitmap(bitmap) }
        }
    }
}
```

- 先在IO协程中获取到数据，然后在主协程中加载数据
- resize：缩放，resize越大就表示图片越模糊，加载性能也就越好
- baseURL：上面接口请求中的baseURL

使用方式很简单，直接将远程图片链接放进去就可以了：

```kotlin
findViewById<ImageView>(R.id.ivLogo).loadUrl("TeamLogo/1.jpg")
```

## 图片详情查看

### 高度溢出可上下拖动，宽度填充屏幕，居中

```xml
    <androidx.core.widget.NestedScrollView
        android:fillViewport="true"
        android:layout_width="match_parent"
        android:layout_height="match_parent">
        <LinearLayout
            android:layout_width="match_parent"
            android:layout_height="match_parent"
            android:orientation="vertical"
            android:gravity="center">
            <ImageView
                android:id="@+id/ivContent"
                android:adjustViewBounds="true"
                android:scaleType="fitCenter"
                android:layout_width="match_parent"
                android:layout_height="wrap_content" />
        </LinearLayout>
    </androidx.core.widget.NestedScrollView>
```

核心配置：

- fillViewport：子元素如果没有占满剩余的视图内容（未溢出），就允许子元素使用`match_parent`占满剩余视图空间。如果溢出则子元素自动适配溢出的大小
- gravity、orientation：居中（center）并且纵向（vertical）排列子元素
- adjustViewBounds：让 ImageView 在保持图片宽高比的情况下根据图片大小自动调整自身边界，避免图片被拉伸或压缩（等比例缩放图片）
- scaleType：

  - fitCenter：让图片在保持宽高比的同时尽量放大或缩小到刚好填充ImageView的高度或宽度，然后居中显示。

## 视频

视频加载相对简单（只要不涉及到视频的停止，继续播放等行为）

```kotlin
	    findViewById<VideoView>(R.id.vv).apply {
                setVideoURI("$baseURL/VideoSrc/1.mp4".toUri())
                start()
            }
```

- baseURL：也是上面接口请求用到的baseURL

## 音频播放

mediaplayer的状态管理非常严格，一个漏掉就容易疯狂报错然后崩掉，要做好try-catch

```kotlin
val mediaPlayer: MediaPlayer = MediaPlayer().apply {
    setAudioStreamType(AudioManager.STREAM_MUSIC)
    setOnCompletionListener {
        // 播放完毕
    }
    setOnPreparedListener {
        // 准备完毕
    }
}

// 使用方式如下，首先是初始化（初始化的过程都必须在IO线程中执行）
mediaPlayer.reset()
mediaPlayer.setDataSource("http://10.0.0.1/1.mp3")
mediaPlayer.prepare()
// 开始
mediaPlayer.start()
// 停止
mediaPlayer.pause()
// 当前播放进度（毫秒）
mediaPlayer.currentPosition
```

# `RecyclerView`​

## 列表加载

> 注意：在视图绑定的时候，不可以更改rootView的任何layoutParams。同时也不允许在绑定的过程中进行动态的视图创建。这两种行为都会导致列表渲染出错出现一系列混乱的问题

列表包括正常的纵向列表和网格列表（LinearLayoutManager和GridLayoutManager），通过更改其中的adapter（​`RecyclerView.Adapter<ViewHolder>`）实现数据加载

下面是一个通用的简单Adapter类

```kotlin
class ViewHolder(view: View) : RecyclerView.ViewHolder(view)

class SimpleRVListAdapter(
    private val data: JSONArray,
    private val id: Int,
    private val loadData: (View, JSONObject) -> Unit,
) : RecyclerView.Adapter<ViewHolder>() {
    override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): ViewHolder = ViewHolder(
        LayoutInflater.from(parent.context).inflate(id, parent, false))

    override fun getItemCount(): Int = data.length()

    override fun onBindViewHolder(holder: ViewHolder, position: Int) {
		val o = list.getJSONObject(position)
		o.put("position", position)
        loadData(holder.itemView, o)
    }
}
```

**RecyclerView内置滚动功能，所以不需要嵌套在NestedScrollView中**，下面是xml：

```xml
	<androidx.recyclerview.widget.RecyclerView
            android:id="@+id/rvList"
			// 这里是写死了列表滚动
            app:layoutManager="androidx.recyclerview.widget.LinearLayoutManager"
            android:layout_width="match_parent"
            android:layout_height="match_parent"/>
```

使用方式

```kotlin
	    findViewById<RecyclerView>(R.id.rvList).adapter =
                SimpleRVListAdapter(list, R.layout.item_match) { v, o ->
		    // 获取数据
                    v.apply {
			// 加载数据到视图
                        val teamA = o["TeamA"] as JSONObject
                        findViewById<TextView>(R.id.tvA).text = teamA["Name"].toString()
                        findViewById<ImageView>(R.id.ivA).loadUrl("TeamLogo/${teamA["Logo"]}")
                        val teamB = o["TeamB"] as JSONObject
                        findViewById<TextView>(R.id.tvB).text = teamB["Name"].toString()
                        findViewById<ImageView>(R.id.ivB).loadUrl("TeamLogo/${teamB["Logo"]}")
                    }
                }
```

- list：数据源JSONArray，一般是网络请求结果`Response.list`​
- R.layout.item_match：布局文件ID

## 列表拖动事件

拖动事件包括：上下移动实现列表顺序的切换、左右滑动实现列表的删除等行为。主要利用到了`ItemTouchHelper`的相关API

```kotlin
val items = mutableListOf("aa", "fawda", "dcadaca", "222", "2kso2")

override fun onCreate(savedInstanceState: Bundle?) {
    // ...

    for (i in 1..200) {
        items.add(i.toString())
    }

    val rvList = findViewById<RecyclerView>(R.id.rvList)
    val adapter = object : RecyclerView.Adapter<ViewHolder>() {
        override fun onCreateViewHolder(parent: ViewGroup, viewType: Int): ViewHolder {
            val view = LayoutInflater.from(parent.context).inflate(R.layout.item_text, parent, false)
            return object : ViewHolder(view) {}
        }
        override fun getItemCount(): Int = items.size
        override fun onBindViewHolder(holder: ViewHolder, position: Int) {
            (holder.itemView as TextView).text = items[position]
        }
    }
    rvList.adapter = adapter

	// 实现拖动的核心代码
    val helper = ItemTouchHelper(object : ItemTouchHelper.Callback() {
        override fun getMovementFlags(recyclerView: RecyclerView, viewHolder: ViewHolder): Int {
			// 配置运行进行的操作以及操作的方向
            return makeFlag(ACTION_STATE_DRAG, UP or DOWN) or makeFlag(ACTION_STATE_SWIPE, START or END)
        }
        override fun onMove(
            recyclerView: RecyclerView,
            viewHolder: ViewHolder,
            target: ViewHolder
        ): Boolean {
            return true
        }
        override fun onMoved(
            recyclerView: RecyclerView,
            viewHolder: ViewHolder,
            fromPos: Int,
            target: ViewHolder,
            toPos: Int,
            x: Int,
            y: Int
        ) {
			// 上下替换item的顺序
			// 切换数据源位置
            val temp = items[fromPos]
            items[fromPos] = items[toPos]
            items[toPos] = temp
			// 通知数据源做出更改
            adapter.notifyItemMoved(fromPos, toPos)
        }
        override fun onSwiped(viewHolder: ViewHolder, direction: Int) {
            if (direction == START) {
				// 左滑：删除数据源中指定文件，通知item删除事件
                items.removeAt(viewHolder.adapterPosition)
                adapter.notifyItemRemoved(viewHolder.adapterPosition)
            } else {
				// 右滑：提示数据内容，恢复数据状态
                Toast.makeText(this@MainActivity, items[viewHolder.adapterPosition], Toast.LENGTH_SHORT).show()
                adapter.notifyItemChanged(viewHolder.adapterPosition)
            }
        }
    })
	// 将 helper 绑定到指定 rv 上
    helper.attachToRecyclerView(rvList)
}
```

​`makeFlag(ACTION_STATE_DRAG, UP or DOWN) or makeFlag(ACTION_STATE_SWIPE, START or END)`​

- ​`ACTION_STATE_DRAG`：拖动 上下
- ​`ACTION_STATE_SWIPE`：滑动 左右

## RecyclerView.Adapter

- 添加：`adapter.notifyItemInserted(datasource.size)`​
- 删除：`adapter.notifyItemRemoved(targetPosition)`​
- 刷新：`adapter.notifyItemChanged(targetPosition)`​
- 替换：`adapter.notifyItemMoved(fromPosition, toPosition)`​

# NestedScrollView

> 注意：需要保证NestedScrollView中只有一个元素，要不然会报错

一个滚动容器，在内容物超出容器的时候会自动配置滚动。可以这么使用：

```xml
<androidx.core.widget.NestedScrollView
    android:id="@+id/nsv"
    android:layout_width="match_parent"
    android:layout_height="match_parent">
    <LinearLayout
        android:id="@+id/llLrc"
        android:orientation="vertical"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"/>
</androidx.core.widget.NestedScrollView>
```

在代码中动态地往LinearLayout中添加元素，溢出的时候就会出现滚动条了

# 内置正则表达式

android中内置了一部分正则表达式（`android.util.Patterns`）来快速进行字符串的格式验证，主要用来验证手机号和电子邮箱地址：

- ​`Patterns.PHONE.matcher("awdawdaw").matches()`：false
- ​`Patterns.PHONE.matcher("110").matches()`：ture

- ​`Patterns.EMAIL_ADDRESS.matcher("dawdawwdaw").matches().toString()`：false
- ​`Patterns.EMAIL_ADDRESS.matcher("123@qq.com").matches().toString()`：false

# `Spinner`数据渲染

Spinner也就是数据下拉框（前端的select），一般都使用`ArrayAdapter`。下面是kotlin扩展封装

```kotlin
fun Spinner.loadData(names: List<String>, defaultSelected: Int = 0, selectedHandler: (Int) -> Unit) {
    onItemSelectedListener = object : AdapterView.OnItemSelectedListener {
        override fun onItemSelected(parent: AdapterView<*>?, view: View?, position: Int, id: Long) {
            selectedHandler(position)
        }
        override fun onNothingSelected(parent: AdapterView<*>?) { }
    }
    adapter = ArrayAdapter(context, R.layout.simple_list_item_1, names)
    setSelection(defaultSelected)
}
```

使用方式

```kotlin
findViewById<Spinner>(R.id.spnName).loadData(names) {
    println("Index: $it")
}
```

# 退出按钮点击事件拦截

如果要实现点击两次退出按钮才可以成功退出的话，就可以使用`onBackPressedDispatcher`实现

- exitCount初始为0

```kotlin
        onBackPressedDispatcher.addCallback {
            if (exitCount == 1) {
                finish()
            } else {
                Toast.makeText(this@MainActivity, "Are you sure to exit?", Toast.LENGTH_SHORT).show()
                exitCount++
            }
        }
```

# 基础Fragment

```kotlin
open class BaseFragment(private val id: Int) : Fragment() {
    lateinit var root: View

    override fun onCreateView(
        inflater: LayoutInflater, container: ViewGroup?,
        savedInstanceState: Bundle?
    ): View {
        root = inflater.inflate(id, container, false)
        init()
        return root
    }

    open fun init() {}
}
```

基于上面的`BaseFragment`可以实现快速的Fragment创建。使用方式：

```kotlin
class VideoInfoFragment : BaseFragment(R.layout.fragment_video_info) {
    override fun init() {
        root.apply {
            findViewById<TextView>(R.id.tvName).text = "Hello"
        }
    }
}
```

最主要的方式就是`override`BaseFragment的init函数实现快速的开发。构造函数传入的`R.layout.fragment_video_info`就是Framgent的布局layout文件

# Fragment路由

路由我们采用`FragmentManager`进行操作

## 底部导航栏路由

在安卓中实现展示不同的页面（网页中的跳转）一般情况下都是用Fragment进行实现。我们这边举一个底部菜单栏的demo

![image](assets/image-20240712142402-lmfj41a.png)​

我们需要理解在安卓中Fragment要展示出来的话，必须有一个容器（比如vue的`router-view`）在这里，我们的容器一般就是`FrameLayout`。布局xml如下：

```xml
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    xmlns:tools="http://schemas.android.com/tools"
    android:id="@+id/main"
    android:orientation="vertical"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    tools:context=".MainActivity">

    <FrameLayout
        android:id="@+id/container"
        android:layout_weight="1"
        android:layout_width="match_parent"
        android:layout_height="0dp"/>

    <com.google.android.material.bottomnavigation.BottomNavigationView
        android:id="@+id/btnMenu"
        app:itemTextColor="@color/selector_color"
        app:itemIconTint="@color/selector_color"
        app:menu="@menu/menu"
        app:labelVisibilityMode="labeled"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"/>

</LinearLayout>
```

- LinearLayout：整体布局容器，方便FrameLayout沾满余下空间
- FrameLayout：Fragment的容器
- BottomNavigationView：底部导航栏，其中绑定了一个menu菜单，配置如下`menu/menu.xml`：

  ```xml
  <?xml version="1.0" encoding="utf-8"?>
  <menu xmlns:android="http://schemas.android.com/apk/res/android">
      <item android:id="@+id/home" android:title="Home"/>
      <item android:id="@+id/team" android:title="Team"/>
      <item android:id="@+id/gallery" android:title="Gallery"/>
      <item android:id="@+id/video" android:title="Video"/>
  </menu>
  ```

  当然还有那个color（选中和未选中的样式）`color/selector_color.xml`：

  ```xml
  <?xml version="1.0" encoding="utf-8"?>
  <selector xmlns:android="http://schemas.android.com/apk/res/android">
      <item android:color="@color/primary" android:state_checked="true"/>
      <item android:color="@color/secondary" android:state_checked="false"/>
  </selector>
  ```

代码实现逻辑

```kotlin
        findViewById<BottomNavigationView>(R.id.btnMenu).setOnItemSelectedListener {
            val target = when (it.itemId) {
                R.id.home -> HomeFragment()
                R.id.team -> TeamFragment()
                R.id.video -> VideoFragment()
                R.id.gallery -> GalleryFragment()
                else -> HomeFragment()
            }
            supportFragmentManager.beginTransaction().replace(R.id.container, target).commit()
            true
        }
	// 首次加载在首页
        supportFragmentManager.beginTransaction().replace(R.id.container, HomeFragment()).commit()
```

我们通过setOnItemSelectedListener进行菜单项的监听，监听点击的ID是否是对应的id进行Fragment的选取

选取完Fragment之后我们需要使用`FragmentManager`进行路由的实现，采用`replace`进行替换视图，斌且最后通过`commit`提交更改

- supportFragmentManager：Activity内置的manager

## Fragment中跳转到别的页面

```kotlin
parentFragmentManager.beginTransaction().add(R.id.container, TargetFragment()).commit()
```

- 注意：`TargetFragment`绑定的layout要是有背景颜色的，要不然两个页面就会重叠
- 通过`add`的方式可以让我们更方便地进行路由管理
- parentFragmentManager：Fragment内置的管理器

## Fragment中返回上一页

在我们之前使用了`add`实现路由跳转之后，我们可以使用`remove`进行路由的返回也就是返回上一页

```kotlin
parentFragmentManager.beginTransaction().remove(this@TargetFragment).commit()
```

- this@TargetFragment：本Framgnet的对象（返回上一页就是将本Fragment移除，那么之前的Fragment就展示出来了）

# Activity路由

在多个Activity中实现灵活的跳转也是非常重要的，其中主要的难点可能就是数据传递

## 跳转到新页面

这边我们需要使用到`Intent`和`startActivity`实现路由的跳转

```kotlin
        val intent = Intent(applicationContext, <TargetActivity>::class.java)
        startActivity(intent)
```

- TargetActivity：替换成你需要的目标Activity
- 数据传输：可以直接将数据放在kotlin file中，全局都可以随时访问

## 返回上一页（关闭应用）

使用`finish()`函数退出当前Activity

## 返回到指定页面并清空栈

```kotlin
val intent = Intent(this, TargetActivity::class.java)
intent.addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)
startActivity(intent)
```

一般在一堆流程走完之后（启动了多次新的Activity之后）返回首页 之类的操作

## 跳转到其他app的指定activity

```kotlin
        val pkgName = "com.example.another"
        val intent = Intent()
        intent.setClassName(pkgName, "$pkgName.MainActivity")
        startActivity(intent)
```

上面的代码就是跳转到包名为`com.example.another`的app的`MainActivity`​

# 日期选择

使用`DatePickerDialog`实现日期的选择弹框

```kotlin
DatePickerDialog(this).apply {
    setOnDateSetListener { _, year, month, day ->
        startDate = "$year/${month + 1}/$day"
    }
    show()
}
```

- this：应用程序的context，例子是在activity中使用的所以直接this就可以
- setOnDateSetListener：设置选中日期并确定之后触发的函数
- show()：展示弹框

# 网络请求Debug

有时候遇到一些网络上面诡异的问题，不知道怎么排查，可以使用Android Studio内置的监视器进行debug：

![image](assets/image-20240718151018-vp8cw2c.png)

选中`App Inspection`（如果没有就从上面的三个点的菜单中找）-> 选中app进程 -> 切换到`Network Inspector`Tab栏

# 本地持久化储存

## SharedPreferences

一般简单的本地存储就只要使用SharedPreferences就足够了，Fragment中获取`SharedPreferences`对象的方式如下（Activity中就不需要加`activity?.`了）：

```kotlin
val shared = activity?.getSharedPreferences("名称", Activity.MODE_PRIVATE)
```

> 这里的名称是为了将多个存储区域划分开来做隔离的，取一个唯一的名称就可以了

读取就直接`getXXX`然后传入一个默认值就可以了，比如：

```kotlin
shared.getInt("变量名称",0)
```

上面的默认值就是0。修改或者添加数据就需要用到`edit()`和`apply()`，比如：

```kotlin
										shared.edit()
                                            .putBoolean("布尔变量名", true)
                                            .apply()
```

# ActionBar顶部栏

ActionBar就是每个APP顶部的一个菜单栏，有标题，小图标按钮这种元素：

![actionbar18](assets/actionbar18-20240807160308-sndtkhe.png)​

需要注意的是，如果`themes.xml`中配置了样式为`NoActionBar`就不会展示顶部栏，下面的代码就是配置了无`ActionBar`的全局样式：

```xml
<resources xmlns:tools="http://schemas.android.com/tools">
    <!-- Base application theme. 注意下面的`NoActionBar`-->
    <style name="Base.Theme.OlympicPublic" parent="Theme.Material3.DayNight.NoActionBar">
        <!-- Customize your light theme here. -->
        <!-- <item name="colorPrimary">@color/my_light_primary</item> -->
        <item name="colorPrimary">@color/primary</item>
        <item name="colorSecondary">@color/secondary</item>
    </style>

    <style name="Theme.OlympicPublic" parent="Base.Theme.OlympicPublic" />
</resources>
```

## Title标题

最简单的一部分，就是`ActionBar`展示的标题，直接修改就可以

```kotlin
title = "新的标题"
```

## Back Navigation Icon返回按钮

这个按钮出现的其中一个条件就是在使用了startActivity打开新Activity之后，新Activity的ActionBar就会有可能有这个返回按钮

还有一个条件是新打开的Activity中的`onCreate`中配置了`setDisplayHomeAsUpEnabled`为`true`：

```kotlin
        supportActionBar?.apply {
            setDisplayHomeAsUpEnabled(true)
        }
```

返回按钮展示出来了，但是点击它并不会发生任何事情，我们需要绑定事件，下面是固定写法：

```kotlin
    override fun onOptionsItemSelected(item: MenuItem): Boolean {
        if (item.itemId == android.R.id.home) {
            finish()
            return true
        }
        return super.onOptionsItemSelected(item)
    }
```

如果选项的id为`android.R.id.home`就说明点击到了返回按钮，这时我们使用`finish()`关闭activity后再返回true就可以了

## Action Button按钮

Action Button一般用作点击打开侧边栏之类的行为。

首先需要定义好按钮的样式和其他配置，创建menu.xml：

```xml
<?xml version="1.0" encoding="utf-8"?>
<menu xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto">
    <item
        android:id="@+id/openMenu"
        android:icon="@drawable/menu"
        app:showAsAction="always"
        android:title="Menu"/>
</menu>
```

上面就是一个图标（默认在按钮未溢出的情况下都不会显示文字也就是title）配置完毕后的menu

然后需要重写Activity中的`onCreateOptionsMenu`函数，绑定定义好的menu：

```kotlin
    override fun onCreateOptionsMenu(menu: Menu?): Boolean {
        menuInflater.inflate(R.menu.menu, menu)
        return super.onCreateOptionsMenu(menu)
    }
```

最后是事件的触发，需要重写`onOptionsItemSelected`函数，根据传入的item判断点击事件：

```kotlin
    override fun onOptionsItemSelected(item: MenuItem): Boolean {
        if (item.itemId == R.id.openMenu) {
            // 点击了id为openMenu的按钮
        }
        return super.onOptionsItemSelected(item);
    }
```

# 侧边栏

## 🔼animate顶部

animate实现视图组件的动画（从顶部移入、移出），xml布局如下：

- 需要有背景颜色，要不然默认背景是透明的
- translationY设置为负的组件高度（-256）是因为初始状态下，组件是并不显示的

```xml
        <LinearLayout
            android:id="@+id/llTop"
            android:layout_width="match_parent"
            android:layout_height="256dp"
            android:translationY="-256dp"
            android:background="#333"
            android:orientation="horizontal">
            <TextView
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:text="Top drawer" />
            <Button
                android:id="@+id/btnClose"
                android:layout_width="wrap_content"
                android:layout_height="wrap_content"
                android:layout_gravity="end"
                android:text="Close" />
        </LinearLayout>
```

打开顶部栏就可以使用animate实现：

```kotlin
llTop.animate().translationY(0f).setDuration(300).start()
```

- translationY：回到正常的位置也就是0点
- setDuration：动画时间300毫秒
- start：开始动画

然后是关闭顶部栏的实现：

```kotlin
llTop.animate().translationY(-llTop.height.toFloat()).setDuration(300).start()
```

- llTop.height.toFloat()是获取到了组件高度

当我们还需要实现 在顶栏出现的时候可以点击页面的其他区域（非顶栏区域）来关闭顶栏。就需要通过`OnTouch`事件（绑定到整个根视图）

```kotlin
        findViewById<RelativeLayout>(R.id.rlRoot).setOnTouchListener { _, event ->
			// 按下的事件
            if (event.action == MotionEvent.ACTION_DOWN) {
                val rect = Rect()
				// 取得组件当前所在的区域
                llTop.getGlobalVisibleRect(rect)
				// 判断点击位置是否 不在 组件显示的区域
                if (!rect.contains(event.rawX.toInt(), event.rawY.toInt())) {
					// 调用关闭顶栏的函数
                    closeTopDrawer()
                }
            }
            true
        }
```

## 🔽BottomSheetDialog底部

结合`BottomSheetDialog`实现的底部弹框：

```kotlin
        // 获取到底栏的视图
		val view = layoutInflater.inflate(R.layout.bottom_sheet, null)
        val bottomSheetDialog = BottomSheetDialog(this)
        bottomSheetDialog.setContentView(view)
        view.findViewById<Button>(R.id.btnClose).setOnClickListener {
            // 给关闭按钮绑定关闭底栏行为
			bottomSheetDialog.dismiss()
        }
```

在需要的地方调用`show`函数打开底部栏：

```kotlin
bottomSheetDialog.show()
```

​`bottom_sheet.xml`如下：

```xml
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:orientation="vertical"
    android:padding="16dp"
    android:layout_width="match_parent"
    android:layout_height="wrap_content">

    <Button
        android:id="@+id/btnClose"
        android:layout_gravity="end"
        android:text="Close"
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"/>

</LinearLayout>
```

## ◀▶DrawerLayout左右

> 注意，必须保证内容视图（也就是下面的content）在子元素的第一个，后面的才是放drawer的item

侧边栏需要用DrawerLayout实现，并且需要定义多个layout，比较繁琐

首先是最外层DrawerLayout的写法，我这里将整个Activity的根元素配置为了DrawerLayout：

```xml
<?xml version="1.0" encoding="utf-8"?>
<androidx.drawerlayout.widget.DrawerLayout xmlns:android="http://schemas.android.com/apk/res/android"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    xmlns:tools="http://schemas.android.com/tools"
    android:id="@+id/main"
    android:orientation="vertical"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    tools:context=".MainActivity">
    <RelativeLayout
        android:id="@+id/content"
        android:layout_width="match_parent"
        android:layout_height="match_parent"/>
    <LinearLayout
        android:id="@+id/drawer_menu"
        android:layout_height="match_parent"
        android:layout_gravity="start"
        android:layout_width="200dp"/>
</androidx.drawerlayout.widget.DrawerLayout>
```

- layout_gravity：需要注意没有语法提示，要手打。可选常量有start与end，分别表示左右栏
- RelativeLayout：正常显示的视图内容
- LinearLayout：侧边栏的布局

编程式地打开，关闭侧边栏的代码如下：

```kotlin
val drawer = findViewById<DrawerLayout>(R.id.main)
// 关闭所有侧边栏
drawer.closeDrawers()
// 打开所有侧边栏
drawer.open()
// 打开左侧侧边栏
drawer.openDrawer(GravityCompat.START)
```

- GravityCompat：包含START与END常量，表示是左边（START）侧边栏还是右边（END）侧边栏

# ViewPager+TabLayout切换

使用`FragmentPagerAdapter`实现顶部切换栏

```xml
    <com.google.android.material.tabs.TabLayout
        android:id="@+id/tab"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"/>
    <androidx.viewpager.widget.ViewPager
        android:id="@+id/pager"
        android:layout_width="match_parent"
        android:layout_height="match_parent"/>
```

```kotlin
val fragments = listOf(CountryRankFragment(), IndRankFragment())
val titles = listOf("Country", "Individual")

val pager = findViewById<ViewPager>(R.id.pager).apply {
    adapter =
        object : FragmentPagerAdapter(parentFragmentManager) {
            override fun getCount(): Int = 2

            override fun getItem(position: Int): Fragment = fragments[position]

            override fun getPageTitle(position: Int): CharSequence = titles[position]
        }
}
findViewById<TabLayout>(R.id.tab).setupWithViewPager(pager)
```

# <span id="20241129102020-nvdmun8" style="display: none;"></span>文件选择（Uri）

这里使用一个选择图片的demo作为演示：

```kotlin
    private lateinit var imgChooser: ActivityResultLauncher<String>
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        setContentView(R.layout.activity_profile)
        ViewCompat.setOnApplyWindowInsetsListener(findViewById(R.id.main)) { v, insets ->
            val systemBars = insets.getInsets(WindowInsetsCompat.Type.systemBars())
            v.setPadding(systemBars.left, systemBars.top, systemBars.right, systemBars.bottom)
            insets
        }
		// 加载选择器，使用GetContent()作为“契约”
        imgChooser = registerForActivityResult(ActivityResultContracts.GetContent()) { uri -> uri?.let { upload(uri) } }
	}

	// 在其他位置唤起图片选择器
    fun handleIUploadClick(view: View) {
        imgChooser.launch("image/*")
    }
```

- 指定`mime-type`为`image/*`，表示要开始选择图片
- 调用的`upload`函数为拥有一个非空Uri参数的函数，作为后续处理（文件上传之类的）

核心就主要是一个`imgChooser`​

```kotlin
// 初始化文件选择器，利用activity内置的registerForActivityResult函数
var imgChooser: ActivityResultLauncher<String> = registerForActivityResult(ActivityResultContracts.GetContent()) { uri -> uri?.let { 
	// uri: 图片文件
} }
// 调起文件选择窗口
imgChooser.launch("image/*")
```

# <span id="20241129104232-7zt17xr" style="display: none;"></span>使用Uri进行文件上传

接口写法见：((20241128084409-vkqu9pr '文件上传接口'))

将上一节中的`upload`函数作为演示：

```kotlin
    private fun doUpload(uri: Uri) {
		// 获取文件名，比较繁琐
        val filename = contentResolver.query(uri, null, null, null, null)?.use {
            it.moveToFirst()
            return@use it.getString(it.getColumnIndexOrThrow("_display_name"))
        } ?: UUID.randomUUID().toString()
        lifecycleScope.launch {
			// 上传文件
            val res = request("upload", "POST", filename, contentResolver.openInputStream(uri))
            if (res.success) {
                Toast.makeText(this@ProfileActivity, "upload success", Toast.LENGTH_SHORT).show()
            } else {
                Toast.makeText(this@ProfileActivity, "upload fail", Toast.LENGTH_SHORT)
                    .show()
            }
        }
    }
```

# 弹框AlertDialo

## 单选弹框

弹出一个窗口，其中包含一个列表，点击列表项之后关闭弹框，从而实现单选弹框

```kotlin
    	val items = arrayOf("item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item","item") 
        AlertDialog.Builder(this)
            .setTitle("Please choose a item")
            .setItems(items) { _, which ->
                println("Selected item: ${items[which]}")
            }
            .setCancelable(false)
            .create()
            .show()
```

![Screenshot_20241204_094707_com.example.myapplication](assets/Screenshot_20241204_094707_com.example.myapplication-20241204094740-xiekc8y.jpg)

## 多选弹框

有了单选，相对应的肯定要有多选。逻辑差不多

```kotlin
        val selectedItems = mutableListOf<Int>()
        AlertDialog.Builder(this)
            .setTitle("Please choose a item")
            .setMultiChoiceItems(items, null) { _, which, isChecked ->
                if (isChecked) selectedItems.add(which) else selectedItems.remove(which)
            }
            .setPositiveButton("Done") { _, _ ->
                println("Selected index: $selectedItems")
            }
            .create()
            .show()
```

![Screenshot_20241204_095512_com.example.myapplication](assets/Screenshot_20241204_095512_com.example.myapplication-20241204095524-mnm0f5s.jpg)

## 加载弹框

弹出一个拥有加载动画的弹框，并且在延迟3秒之后关闭

```kotlin
        val dialog = ProgressDialog(this)
        dialog.setTitle("Loading")
        dialog.setMessage("Please wait...")
		// 选择性地是否允许关闭
        dialog.setCancelable(false)
        dialog.show()

        Thread {
			// 等待3秒
            Thread.sleep(3000)
            dialog.dismiss()
        }.start()
```

![Screenshot_20241204_095409_com.example.myapplication](assets/Screenshot_20241204_095409_com.example.myapplication-20241204095432-6v3ae4l.jpg)

## 不自动关闭

正常情况下，当使用`setPositiveButton`指定了弹框的确认按钮以及其基本逻辑之后，点击这个确认按钮就会直接关闭整个弹框，和默认情况下点击空白区域是一样的。这种情况下就无法实现比如：弹框内表单验证失败了，需要提示用户错误信息并且让用户检查输入内容。

不过还是有办法让我们手动人为地控制点击确认按钮之后是否需要关闭弹框的：

```kotlin
       	val selectedItems = mutableListOf<Int>()
        val dialog = AlertDialog.Builder(this)
            .setTitle("Custom Confirm")
			// 这里传入null
            .setPositiveButton("Confirm", null)
            .setNegativeButton("Cancel") { _, _ -> }
            .setMultiChoiceItems(items, null) { _, i, b ->
                if (b) selectedItems.add(i) else selectedItems.remove(i)
            }
            .create()
		// 一定要先show止后再进行后面的操作
        dialog.show()
		// 设置是否需要关闭弹框的逻辑
        dialog.getButton(AlertDialog.BUTTON_POSITIVE).setOnClickListener {
            if (selectedItems.size < 2) {
                Toast.makeText(this, "Please select at lease 2 items.", Toast.LENGTH_SHORT).show()
            } else {
                dialog.dismiss()
            }
        }
```

![Screenshot_20241204_095200_com.example.myapplication](assets/Screenshot_20241204_095200_com.example.myapplication-20241204095229-gbrpy45.jpg)

## 全屏适配

全屏适配需要重写`onResume()`方法

```kotlin
    override fun onResume() {
        super.onResume()
        dialog?.window?.setLayout(MATCH_PARENT, MATCH_PARENT)
        dialog?.window?.setBackgroundDrawable(ColorDrawable(BLACK))
    }
```

# 弹框FragmentDialog

一般用作有一些复杂布局与逻辑的弹框，使用流程

1. 继承`DialogFragment`创建自定义Dialog

    ```kotlin
    class CustomDialogFragment : DialogFragment() {

        override fun onCreateView(
            inflater: LayoutInflater, container: ViewGroup?,
            savedInstanceState: Bundle?
        ): View? {
            val view = inflater.inflate(R.layout.fragment_image_dialog, container, false)

            return view
        }

    }
    ```

    ‍
2. 实例化自定义的Dialog并调用`show()`展示

    ```kotlin
        private fun showCustomContentDialog() {
            val dialog = CustomDialogFragment()
            dialog.show(supportFragmentManager, "CustomDialogFragment")
        }
    ```
3. 使用`dismiss()`隐藏

# 动态TabLayout

动态TabLayout要做到的就是动态地创建Tab标签，核心代码如下：

```kotlin
val tab = tlTabs.newTab().setText("Tab标题")
// tlTabs: TableLayout
tlTabs.addTab(tab)
```

如果要触发切换Tab页的事件，就可以这么写：

```kotlin
        tlTabs.addOnTabSelectedListener(object : TabLayout.OnTabSelectedListener {
            override fun onTabSelected(tab: TabLayout.Tab?) {
				// 事件逻辑
            }
            override fun onTabUnselected(tab: TabLayout.Tab?) {}
            override fun onTabReselected(tab: TabLayout.Tab?) {}
        })
```

# 密码切换显示

主要涉及到了`InputType`的使用：

- InputType.TYPE_TEXT_VARIATION_VISIBLE_PASSWORD or InputType.TYPE_CLASS_TEXT：显示密码
- InputType.TYPE_TEXT_VARIATION_PASSWORD or InputType.TYPE_CLASS_TEXT：隐藏密码

```kotlin
   private var showStatus = false

    fun handleShowClick(view: View) {
        showStatus = !showStatus
        val etPwd = findViewById<EditText>(R.id.etPwd)
        if (showStatus) {
            etPwd.inputType = InputType.TYPE_TEXT_VARIATION_VISIBLE_PASSWORD or InputType.TYPE_CLASS_TEXT
        } else {
            etPwd.inputType = InputType.TYPE_TEXT_VARIATION_PASSWORD or InputType.TYPE_CLASS_TEXT
        }
    }
```

# 编程式创建组件

```kotlin
        for (i in 0..<options.length()) {
            val et = EditText(context).apply {
                hint = "Demo"
                imeOptions = EditorInfo.IME_ACTION_DONE
                inputType = InputType.TYPE_CLASS_TEXT
                id = View.generateViewId()
            }
            ll.addView(et)
        }
```

- 使用`View.generateViewId()`生成id
- 使用apply简化配置

# JSONObject数据的本地保存

可以直接放在项目最外层的XXX.kt文件内，这样就全局可用了

# RenderScript

## blur模糊效果

通过原始的bitmap获取到模糊后的版本

```kotlin
private fun fastBlur(bitmap: Bitmap): Bitmap {
    val scaledBitmap = Bitmap.createScaledBitmap(
        bitmap,
        bitmap.width / 4,
        bitmap.height / 4,
        false
    )
    val rs = RenderScript.create(this)
    val input = Allocation.createFromBitmap(rs, scaledBitmap)
    val output = Allocation.createTyped(rs, input.type)
    val blur = ScriptIntrinsicBlur.create(rs, Element.U8_4(rs))
    blur.setRadius(25f)
    blur.setInput(input)
    blur.forEach(output)
    output.copyTo(scaledBitmap)
    return Bitmap.createScaledBitmap(scaledBitmap, bitmap.width, bitmap.height, true)
}
```

# SeekBar进度条

进度条的主要时间就是监听它的变化

```kotlin
seekBar.setOnSeekBarChangeListener(object : SeekBar.OnSeekBarChangeListener {
    override fun onProgressChanged(seekBar: SeekBar?, progress: Int, fromUser: Boolean) {
        // 变化过程中
    }
    override fun onStartTrackingTouch(seekBar: SeekBar?) {
		// 开始拖动
	}
    override fun onStopTrackingTouch(seekBar: SeekBar?) {
        // 结束拖动
    }
})
```

# 组件border

要实现组件的border，可以使用shape.xml。我们首先创建border.xml文件 (drawable下)：

```xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android">
    <stroke android:color="@color/primary" android:width="2dp"/>
</shape>
```

- 上图的stroke就是border的具体配置

然后可以把这个border配置到组件上，使用background属性：

```xml
android:background="@drawable/border"
```

# <span id="20250318213832-4pxj2z7" style="display: none;"></span>获取文件大小

## 本地

Uri的获取方式见：[文件选择（Uri）](#20241129102020-nvdmun8)

chooser.launch("* */** ")就可以获取所有类型的文件

```kotlin
    private fun getFileSize(uri: Uri): Long {
        val fd = DocumentFile.fromSingleUri(this, uri) ?: return 0
        return fd.length()
    }
```

## 远程

有时候会需要获取到远程的文件大小，可以使用HTTPURLConnection实现：

```kotlin
    // 获取文件大小
    private fun getFileSize(url: String): Long {
        (URL(url).openConnection() as HttpURLConnection).runCatching {
            requestMethod = "GET"
            return getHeaderFieldLong("content-length", 0L)
        }.getOrElse {
            return 0L
        }
    }
```

# <span id="20250319114528-jv0vkgi" style="display: none;"></span>获取文件流

## 本地

一般用于文件上传操作

```kotlin
    private fun getInputStream(uri: Uri): InputStream {
        val stream = contentResolver.openInputStream(uri) ?: throw Exception("Uri not found.")
        return stream
    }
	
    private fun getOutputStream(url: String): OutputStream {
        return (URL(url).openConnection() as HttpURLConnection).outputStream
    }
```

- url：上传文件的接口，见：((20241128084409-vkqu9pr '文件上传接口'))
- uri：的获取方式见：[文件选择（Uri）](#20241129102020-nvdmun8)

## 远程

一般用于文件下载操作

```kotlin
    private fun getInputStream(url: String): InputStream {
        return URL(url).openStream()
    }

    private fun getOutputStream(fileUrl: String): OutputStream {
        val file = File(fileUrl)
        return FileOutputStream(file)
    }
```

- url：远程文件的地址，比如：`https://freetestdata.com/wp-content/uploads/2022/02/Free_Test_Data_15MB_MP4.mp4`​
- fileUrl：本地文件的完整路径，比如：`getExternalFilesDir(Environment.DIRECTORY_DOWNLOADS)?.absolutePath.toString()`+`/`+`filename.ext`​

# 文件大小单位格式转换

将以Byte为单位的大小，转换为更大的KB、MB、GB等单位：

```kotlin
    private val units = arrayOf("B", "KB", "MB", "GB", "TB")
	private fun Long.toFileSizeString(): String {
        var doubleSize = this.toDouble()
        var index = 0
        while (doubleSize > 1024 && index < units.size - 1) {
            doubleSize /= 1024
            index++
        }

        return "%.2f %s".format(doubleSize, units[index])
    }
```

# 文件下载/上传进度

下面的代码中，**处理**就是代表着**下载或者说上传**

```kotlin
val fileSize = getFileSize()				// 文件大小，Long类型
val buffer = ByteArray(32768)				// 缓存区域大小，会影响性能和处理速度
var bufferSent = 0L							// 已处理的文件大小

var lastTime = System.currentTimeMillis()	// 系统时间，用于计算速度
var lastBufferSent = 0L						// 上一次计算速度时已处理的数据量（总）
getInputStream().use { ins ->				// 输入流
    getOutputStream().use { out ->			// 输出流
		// 使用队列的形式依次读取数据（一次读取最大量是buffer的长度）
        generateSequence { ins.read(buffer).takeIf { it > 0 } }.forEach { dataLength ->
			// 将缓存中的数据写入到输出流中
            out.write(buffer, 0, dataLength)
			// 记录已处理的数据
            bufferSent += dataLength

			// 读取本次处理的事件
            val time = System.currentTimeMillis()
			// 计算距离上次处理是否已经过了1秒 并且 新处理的数据量不为0
            if (time - lastTime > 1000 && bufferSent != lastBufferSent) {
				// 下载中... (开始计算相关数据)
				// 瞬时处理的速度
            	var speed = bufferSent - lastBufferSent
				// 下载进度（0到1的小数）
                val percent = bufferSent.toDouble() / fileSize
				// 百分比字符串：12.34 %
				val percentStr = ".2f".format(percent*100.0) + " %"
				// 速度字符串：1.08 MB/s
                val speedStr = speed.toFileSizeString() + "/s"

				// 记录最后一次速度计算的时间
                lastTime = time
				// 记录最后一次速度计算时已处理的数据量
                lastBufferSent = bufferSent
            }
        }
    }
}

// 下载完毕
```

无注释版：

```kotlin
val fileSize = getFileSize()
val buffer = ByteArray(32768)
var bufferSent = 0L
var lastTime = System.currentTimeMillis()
var lastBufferSent = 0L
getInputStream().use { ins ->
    getOutputStream().use { out ->
        generateSequence { ins.read(buffer).takeIf { it > 0 } }.forEach { dataLength ->
            out.write(buffer, 0, dataLength)
            bufferSent += dataLength
            val time = System.currentTimeMillis()
            if (time - lastTime > 1000 && bufferSent != lastBufferSent) {
            	var speed = bufferSent - lastBufferSent
                val percent = bufferSent.toDouble() / fileSize
				val percentStr = ".2f".format(percent*100.0) + " %"
                val speedStr = speed.toFileSizeString() + "/s"
                lastTime = time
                lastBufferSent = bufferSent
            }
        }
    }
}
```

综上，可以得出有三个关键参数需要提供：

- getFileSize()：文件的大小
- getInputStream()：数据输入流
- getOutputStream()：数据输出流

获取方式可以参考：[获取文件流](#20250319114528-jv0vkgi)、[获取文件大小](#20250318213832-4pxj2z7)

## generateSequence

> 这部分的功能可以简单理解为：**从inputStream中读取一次数据（数据量最大为buffer的大小），交给forEach去处理。forEach处理完毕之后，继续读取下一次数据**

在 Kotlin 中，`generateSequence` 生成的序列是 **惰性** 的（lazy），这意味着它不会一次性生成所有元素，而是按需生成。因此，`generateSequence` 和 `forEach` 的结合是 **逐次处理** 的，而不是等待整个序列生成完毕后再处理。

### 具体行为：

1. **惰性生成**：

    - ​`generateSequence` 会按需调用传入的 lambda 表达式（`{ ins.read(buffer).takeIf { it > 0 } }`），每次调用生成一个元素。
    - 只有在需要下一个元素时（例如在 `forEach` 中处理时），**才**会调用 lambda 表达式生成下一个元素。
2. **逐次处理**：

    - ​`forEach` 会逐个消费序列中的元素。
    - 每次 `generateSequence` 生成一个元素（例如 `ins.read(buffer)` 返回的字节数），`forEach` 会立即处理这个元素。
    - 处理完当前元素后，`forEach` 会继续请求下一个元素，`generateSequence` 再次调用 lambda 表达式生成下一个元素。

### 示例流程：

假设 `buffer` 的大小为 1024 字节，输入流中有 3000 字节的数据。代码的执行流程如下：

1. **第一次读取**：

    - ​`generateSequence` 调用 lambda 表达式：`ins.read(buffer)` 返回 1024。
    - ​`takeIf { it > 0 }` 返回 1024。
    - ​`forEach` 处理 `data = 1024`，执行 `{ data -> }` 中的逻辑（例如写入输出流或处理数据）。
2. **第二次读取**：

    - ​`forEach` 请求下一个元素。
    - ​`generateSequence` 再次调用 lambda 表达式：`ins.read(buffer)` 返回 1024。
    - ​`takeIf { it > 0 }` 返回 1024。
    - ​`forEach` 处理 `data = 1024`，执行 `{ data -> }` 中的逻辑。
3. **第三次读取**：

    - ​`forEach` 请求下一个元素。
    - ​`generateSequence` 再次调用 lambda 表达式：`ins.read(buffer)` 返回 952。
    - ​`takeIf { it > 0 }` 返回 952。
    - ​`forEach` 处理 `data = 952`，执行 `{ data -> }` 中的逻辑。
4. **第四次读取**：

    - ​`forEach` 请求下一个元素。
    - ​`generateSequence` 再次调用 lambda 表达式：`ins.read(buffer)` 返回 -1（流结束）。
    - ​`takeIf { it > 0 }` 返回 `null`。
    - ​`generateSequence` 终止，`forEach` 结束。

### 关键点：

- **逐次处理**：`generateSequence` 和 `forEach` 是逐次处理的，每次读取一个数据块后立即处理，而不是等待所有数据读取完毕。
- **惰性求值**：`generateSequence` 是惰性的，只有在需要时才会生成下一个元素。
- **流式处理**：这种方式非常适合处理流式数据（例如文件、网络流），因为它不会一次性加载所有数据到内存中，而是按需读取和处理。

### 总结：

​`generateSequence` 不会等待整个流读取完毕后再生成序列，而是每次读取一个数据块后立即生成一个元素，`forEach` 也会立即处理这个元素。这种逐次处理的方式非常高效，尤其适合处理大文件或网络流。

# 行内编辑

基本思路：

1. 点击事件触发
2. 获取原始元素与原始的值（EditText的文本内容，CheckBox的选中状态等）
3. 将原始元素替换成包含元素元素、按钮的LinearLayout
4. 根据用户的选择（cancel或者save）做出不同的操作

    cancel：恢复旧值

    save：保存新值
5. 使用更新后原始元素替换整个LinearLayout

> 一般情况下需要传入至少两个匿名函数，分别是：before、cancel
>
> - before：保存旧的值的逻辑
> - cancel：恢复旧值的逻辑
>
> 个别情况下还需要实现save函数作为保存新值之后的处理

# 屏幕旋转

## 编程式旋转屏幕

```kotlin
fun handleRotationClick(view: View) {
    val isLand = requestedOrientation == ActivityInfo.SCREEN_ORIENTATION_LANDSCAPE
    requestedOrientation = if (isLand) ActivityInfo.SCREEN_ORIENTATION_PORTRAIT
        else ActivityInfo.SCREEN_ORIENTATION_LANDSCAPE
}
```

每次调用上面的这个函数都会切换屏幕的旋转状态与方向

## 屏幕旋转事件监听

有时候会需要监听屏幕的旋转事件，然后根据不同的旋转方向，执行不同的逻辑（包括切换视图结构之类的）

首先需要修改`AndroidManifest.xml`文件，指定哪个activity可以进行旋转

```xml
<activity
	<!-- ... -->
    android:configChanges="orientation|screenSize"
	<!-- ... -->
</activity>
```

然后再activity中监听（fragment中也是一样的）：

```kotlin
override fun onConfigurationChanged(newConfig: Configuration) {
    super.onConfigurationChanged(newConfig)

    if (newConfig.orientation == Configuration.ORIENTATION_LANDSCAPE) {
        // land
        Toast.makeText(this, "横屏", Toast.LENGTH_SHORT).show()
        // 可选：使用不同的布局文件
        // setContentView(R.layout.activity_main_land)
    } else {
        // prot
        Toast.makeText(this, "竖屏", Toast.LENGTH_SHORT).show()
        // 可选：使用不同的布局文件
        // setContentView(R.layout.activity_main_prot)
    }
}
```

‍
