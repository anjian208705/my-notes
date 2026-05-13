# Android代码笔记

## 把Fragment的数据传到另一个Fragment里面

```kotlin
parentFragmentManager.beginTransaction().replace(R.id.isfrom,AcyTeamFragment(eid, position)).commit()
//AcyTeamFragment()接收eid和position
```

## 将数据传到Activity里并跳转过去

```kotlin
val intent = Intent(this@MainActivity, HomeActivity::class.java) //指定跳转的位置
intent.putExtra("Id", res.getJSONObject(0).getString("StaffId")) //需要传的数据
startActivity(intent) //跳转并把数据转过去
```

## 点击ImageView弹出下拉列表

```kotlin
private fun Switch() {
        lifecycleScope.launch {
            root.apply {
                var res = get("Events").list
                var Ids = mutableListOf<Int>()
                var Names = mutableListOf<String>()
                for (i in 0 until res.length()){
                    var events = res.getJSONObject(i)
                    Ids.add(events.getInt("Id"))
                    Names.add(events.getString("Name"))
                }
                ListPopupWindow(context).apply { //给下拉列表设置适配器
                    setAdapter(
                        ArrayAdapter(
                            context,
                            android.R.layout.simple_list_item_activated_1,//单行文本 + 选中后高亮
                            Names
                        )
                    )
                    anchorView =findViewById<ImageView>(R.id.eventname) //下拉列表出现的位置，这里表示出现在点击的ImageView的下面
                    width = ListPopupWindow.MATCH_PARENT //下拉列表的宽， 这里表示占满屏幕
                    isModal = true // 下拉列表打开后是否能点击其他的东西， true表示不能
                    setOnItemClickListener { parent, view, position, id ->
                        eid = Ids[position]
                        findViewById<TextView>(R.id.eventname).text = Names[position]
                        Search() //接收eid的方法
                        this.dismiss() //收起下拉列表
                    }
                    findViewById<TextView>(R.id.eventname).text =Names[0]
                    Search()
                    findViewById<ImageView>(R.id.eventswitch).setOnClickListener {
                        this.show()//打开下拉列表
                    }
                }
            }
        }
```

## 点击Fragment里的图标，返回上一个Fragment

```kotlin
root.findViewById<ImageView>(R.id.back).setOnClickListener {
    activity?.supportFragmentManager?.beginTransaction()?.replace(R.id.isfrom, TeamFragment())?.commit()// "?"为必加
}
```

## 轮播图切换的跟随效果

```kotlin
val tab = root.findViewById<TabLayout>(R.id.tab)
TabLayoutMediator(tab, this) { tab, _ ->
    tab.icon = resources.getDrawable(R.drawable.ic_launcher_background)
}.attach()
```

## 轮播图显示图片  + 每隔5秒自动切换一次图片

### 轮播图显示图片 

```kotlin
findViewById<ViewPager2>(R.id.vp2).apply {
    //    这里创建了一个匿名内部类的RecyclerView.Adapter（因为ViewPager2底层基于RecyclerView）
    adapter = object : RecyclerView.Adapter<RecyclerView.ViewHolder>() {
        //    重写onCreateViewHolder方法：这个方法的作用是「创建单个页面的布局，并封装成ViewHolder返回」
        //    简单说就是：给轮播图的每一页，加载对应的布局文件
        override fun onCreateViewHolder(
            parent: ViewGroup, 
            viewType: Int      
        ): RecyclerView.ViewHolder { 
            return ViewH(LayoutInflater.from(parent.context).inflate(R.layout.item_img, parent, false))
        }
        // 6. 重写onBindViewHolder方法：这个方法的作用是「给单个页面绑定数据，把数据显示到布局上」
        //    简单说就是：把图片数据设置到对应的ImageView上，让用户能看到图片
        override fun onBindViewHolder(
            holder: RecyclerView.ViewHolder, 
            position: Int                  
        ) {
            //    lists[position]：根据当前页面索引，获取lists集合中对应的图片资源id（如R.drawable.banner1）
            //    setImageResource：给ImageView设置本地drawable资源，显示图片
            (holder.itemView as ImageView).setImageResource(lists[position])
        }

        // 9. 重写getItemCount方法：这个方法的作用是「返回数据的总条数，告诉ViewPager2有多少个页面」
        override fun getItemCount(): Int = 
            lists.count()
    }
}
```

###  每隔5秒自动切换一次图片

```kotlin
private fun swap(){
    root.findViewById<ViewPager2>(R.id.vp2).apply {
        //    currentItem：ViewPager2的当前显示页面索引（从0开始计数）
        currentItem = (currentItem + 1) % 5
        root.postDelayed(5000) {swap()}
    }
    // 	  postDelayed方法，实现「延迟执行」逻辑
}
```

## 长按图片下载

```kotlin
setOnLongClickListener {
        val fileName = "${UUID.randomUUID()}_${g.getString("Src")}"  //生成唯一文件名
        val imageFile = File(  //创建存储图片的文件对象
            context.getExternalFilesDir(Environment.DIRECTORY_PICTURES),//获取图片目录
            fileName
        )
        FileOutputStream(imageFile).use { outputStream ->
            (drawable as BitmapDrawable).bitmap.compress( // 从可绘制资源转成图片资源
                Bitmap.CompressFormat.JPEG,  // 保存成JPEG格式
                100,  //压缩质量，100表示无压缩
                outputStream  //把压缩过的数据写进这个流
            )
            outputStream.flush() //刷新输出流，避免保存的数据不完整
        }
        Toast.makeText(context, "${imageFile.absoluteFile}", Toast.LENGTH_SHORT).show()
        println(imageFile.absoluteFile)
        true //必加，表示消费了这个长按事件，避免和其他事件有冲突，如点击事件等
    }
```

## ViewPager2（轮播图）页面切换事件

```kotlin
registerOnPageChangeCallback(object : ViewPager2.OnPageChangeCallback(){
    override fun onPageSelected(position: Int) {  //重写页面被选中时的回调方法，当ViewPager2切换到某个页面并稳定后，会触发这个方法
        val o = res.getJSONObject(position) //获取对应页面的数据
        root.findViewById<TextView>(R.id.photodescription).text = 
            "${position + 1}/${res.length()} ${o.getString("Description")}"
    }
})
postDelayed( {setCurrentItem(tid)}, 100 ) //不加的话页面切换和初始化会有冲突，延迟调用setCurrentItem，保证初始化可以完成
```

## 点击图片跳出DatePickerDialog控件，实现选择时间

```kotlin
findViewById<ImageView>(R.id.menus).setOnClickListener {
    val cal = Calendar.getInstance() //当前的日期
    DatePickerDialog( //显示日期选择对话框
        context,
        { _, year, month, day -> //选中日期后回调，格式化显示到EditText
            findViewById<EditText>(R.id.edit).setText(String.format("%d-%02d-%02d", year, month + 1, day)) //注意month是从0开始
        },
        cal[Calendar.YEAR], //默认年份
        cal[Calendar.MARCH], 
        cal[Calendar.DAY_OF_MONTH]
    ).show()
}
```

## 根据列表给下拉框加下拉列表的项

```kotlin
findViewById<Spinner>(R.id.SpMatch).apply {
    adapter = ArrayAdapter( //设置适配器
        context, 
        android.R.layout.simple_spinner_item, //系统默认样式
        matchList //下拉框的数据源 （）这个是我自己创的列表
    ).apply {
        setDropDownViewResource(android.R.layout.simple_spinner_item) //设置下拉列表的选项样式
    }
    onItemSelectedListener = object : AdapterView.OnItemSelectedListener { //下拉框选中事件监听
        override fun onItemSelected( //选中下拉项时触发
            parent: AdapterView<*>?,
            view: View?,
            position: Int,
            id: Long
        ) {
            match = matchList[position] //获取选中的项赋值给变量
        }
        override fun onNothingSelected(parent: AdapterView<*>?) {} //未选中任何项时触发
    }
}
```

## 滑块验证

```kotlin
findViewById<RelativeLayout>(R.id.realtive).visibility = View.GONE //初始状态下不显示滑块
findViewById<SeekBar>(R.id.sliderSeekBar).setOnSeekBarChangeListener(object : SeekBar.OnSeekBarChangeListener{ //设置状态变化监听器
    override fun onProgressChanged( //滑块进度发生变化时回调
        seekBar: SeekBar?, 
        progress: Int, //进度值
        fromUser: Boolean //是否是手动导致的进度变化
    ) {}
    
    override fun onStartTrackingTouch(seekBar: SeekBar?) {} //开始触摸滑块时的回调
    
    override fun onStopTrackingTouch(seekBar: SeekBar?) { //停止触摸滑块（松开手指）时的回调
        if (seekBar?.progress == seekBar?.max) {
            // 验证通过逻辑
            findViewById<Button>(R.id.btnSearch).isEnabled = true
            findViewById<RelativeLayout>(R.id.realtive).visibility = View.GONE
            Toast.makeText(this@MainActivity, "验证通过", Toast.LENGTH_SHORT).show()
            seekBar?.progress = 0
        } else {
            // 验证失败，重置滑块
            seekBar?.progress = 0
        }
    }
})
```

## 切换横屏 | 竖屏跳转Activity

```kotlin
override fun onConfigurationChanged(newConfig: Configuration) { //监听设备屏幕配置变化
    super.onConfigurationChanged(newConfig) //调用父类
    if (newConfig.orientation == Configuration.ORIENTATION_LANDSCAPE){
        //newConfig.orientation指当前屏幕方向状态
        //Configuration.ORIENTATION_LANDSCAPE指横屏状态
        //Configuration.ORIENTATION_PORTRAIT指竖屏状态
        val intent = Intent(this@MainActivity, LandMainActivity::class.java)
        startActivity(intent)
    }
}
```

在AndroidManifest.xml里要加配置代码

```kotlin
<activity
    android:name=".LandMainActivity" //横屏的Activity
    android:exported="true"
    // 屏幕方向配置：sensor 表示「跟随设备传感器自动切换横竖屏
    android:screenOrientation="sensor" //默认值就是sensor，所以可以不写
   	//屏幕配置变化监听：配置这几个参数，是为了让Activity感知到屏幕相关的变化
   	//通俗点说：当屏幕横竖屏切换、屏幕尺寸变化时，不会销毁重建Activity，而是触发 onConfigurationChanged 方法
   	//      1. orientation：屏幕横竖屏方向变化，必加，否侧无法执行onConfigurationChanged方法
   	//      2. screenSize：屏幕尺寸变化，必加
    //     	3. smallestScreenSize：屏幕最小尺寸变化（适配平板等设备），看情况加              
 	//    	4. screenLayout：屏幕布局变化，看情况加
    android:configChanges="orientation|screenSize|smallestScreenSize|screenLayout"/> 
<activity
    android:name=".MainActivity" //竖屏的Activity
    android:exported="true"
    android:configChanges="orientation|screenSize|smallestScreenSize|screenLayout">
    <intent-filter>
        <action android:name="android.intent.action.MAIN" />
        <category android:name="android.intent.category.LAUNCHER" />
    </intent-filter>
</activity>
```

