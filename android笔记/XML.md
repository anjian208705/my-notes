# Android的UI笔记 && 资源文件

## 底部导航功能

```kotlin
<com.google.android.material.bottomnavigation.BottomNavigationView
    android:layout_width="match_parent"
    android:layout_height="wrap_content"
    app:labelVisibilityMode="labeled" //必加，作用是显示menus里面设置的title的文字
    app:menu="@menu/menus" // 关联menu资源文件
    android:id="@+id/btnNav"/>
```

```kotlin
<?xml version="1.0" encoding="utf-8"?>  //menu文件创建在res里
<menu xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:title="Home" android:id="@+id/home"/>
    <item android:title="Team" android:id="@+id/team"/>
    <item android:title="Gallery" android:id="@+id/gallery"/>
    <item android:title="Video" android:id="@+id/video"/>
</menu>
```

##  创建一个新颜色

```kotlin
<?xml version="1.0" encoding="utf-8"?> //colors文件位置 -- res/values/colors.xml
<resources>
    <color name="black">#FF000000</color> //黑色和白色为系统自带颜色
    <color name="white">#FFFFFFFF</color>
    <color name="darkgray">#0F0F0F</color> //定义了一个新颜色深灰
</resources>
```

## 修改当前项目的默认字体

首先在res目录下创建一个font文件夹（若不存在），然后把下载的字体文件（.ttf 格式或者.otf格式）放进font文件夹

```kotlin
<?xml version="1.0" encoding="utf-8"?> //然后创建一个font.xml文件 （如果没有的话）
<font-family xmlns:android="http://schemas.android.com/apk/res/android">
    <font android:font="@font/helvetica"/> //这是你下载的字体
</font-family>
```

然后在打开themes.xml文件，路径：res / values / themes / themes.xml

```kotlin
<resources xmlns:tools="http://schemas.android.com/tools">
    <!-- Base application theme. -->
    <style name="Base.Theme.ExerciseS26" parent="Theme.Material3.DayNight.NoActionBar">
        <!-- Customize your light theme here. -->
        <!-- <item name="colorPrimary">@color/my_light_primary</item> -->
        <item name="android:fontFamily">@font/helvetica</item> //要加的代码只有这一行
    </style>

    <style name="Theme.ExerciseS26" parent="Base.Theme.ExerciseS26" />
</resources>
```

## 轮播图功能实现

### ViewPager2（轮播图视图）

```kotlin
<androidx.viewpager2.widget.ViewPager2
    android:layout_width="match_parent"
    android:layout_height="200dp"
    android:id="@+id/vp2"/>
```

### Tab Layout（标签切换）

```kotlin
    <com.google.android.material.tabs.TabLayout
        android:layout_width="match_parent"
        android:layout_height="8dp"
        android:id="@+id/tab" />
```

## 展示可滚动的数据列表（RecyclerView控件）

```kotlin
<androidx.recyclerview.widget.RecyclerView //RecyclerView取代了ListView控件，更加高效灵活
    android:layout_width="match_parent"
    android:layout_height="wrap_content"
    android:id="@+id/rvhome"
    app:layoutManager="androidx.recyclerview.widget.LinearLayoutManager"/> //必加，这是RecyclerView的布局管理，这行代码表示用线性布局管理（数据自上而下排列）
```

## 侧边框

```kotlin
<?xml version="1.0" encoding="utf-8"?>
<androidx.drawerlayout.widget.DrawerLayout xmlns:android="http://schemas.android.com/apk/res/android" //DrawerLayout就是写侧边框的控件
    xmlns:tools="http://schemas.android.com/tools"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:id="@+id/main"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    tools:context=".MainActivity">
    <LinearLayout // 这里面写侧边框的内容
        android:layout_width="280dp"
        android:layout_height="match_parent"
        android:orientation="vertical"
        android:layout_gravity="start" //注意写侧边框的LinearLayout要加这行代码，android:layout_gravity="start"没有语法提示，要自己手打
        android:background="@color/white">
        <ImageView
            android:layout_width="100dp"
            android:layout_height="200dp"
            android:layout_gravity="center"
            android:src="@drawable/logo"/>
        <TextView
            android:layout_width="200dp"
            android:layout_height="50dp"
            android:textSize="24dp"
            android:text="Competition Item"
            android:id="@+id/CI"
            android:layout_marginTop="30dp"/>
        <TextView
            android:layout_width="200dp"
            android:layout_height="50dp"
            android:textSize="24dp"
            android:text="Medals Ranking"
            android:id="@+id/MR"
            android:layout_marginTop="30dp"/>
        <TextView
            android:layout_width="200dp"
            android:layout_height="50dp"
            android:textSize="24dp"
            android:text="Buy Ticket"
            android:id="@+id/BT"
            android:layout_marginTop="30dp"/>
        <TextView
            android:layout_width="200dp"
            android:layout_height="50dp"
            android:textSize="24dp"
            android:text="Athlete Voting"
            android:id="@+id/AV"
            android:layout_marginTop="30dp"/>
    </LinearLayout>
 	<LinearLayout ...... //这里写主页显示的内容
</androidx.drawerlayout.widget.DrawerLayout>
```

## 实现类似winfrom中dateTimePickerkon

用EditText控件和ImageView组合实现，样式如下：

![image-20251211161445020](./assets/image-20251211161445020-1774846103740-2.png)

```kotlin
<EditText
    android:layout_width="0dp"
    android:layout_height="match_parent"
    android:layout_weight="2"
    android:id="@+id/edit"
    android:focusable="false" //禁用掉
    android:text="2024-08-13"/>
<ImageView
    android:layout_width="50dp"
    android:layout_height="50dp"
    android:src="@drawable/baseline_calendar_month_24" //这个是android自带的图片
    android:id="@+id/menus"/>
```

## 使用android自带的图片

位置 ： res / drawble / New / Vector Asset,打开后如下图，选择你要的图片点Finish就行

![image-20251212073407010](./assets/image-20251212073407010-1766627187219-17-1774846109389-5.png)

## 滑块功能

```kotlin
<SeekBar
    android:id="@+id/sliderSeekBar"
    android:layout_width="match_parent"
    android:layout_height="wrap_content"
    android:max="100"  
    android:progress="0" //初始位置
    android:thumb="@drawable/custom_thumb_square" //这是自定义的滑块样式，下面同理，替换了系统默认的圆形滑块
    android:progressDrawable="@drawable/custom_seekbar_track" //替换了默认的进度条轨道
    />
```

## 分割线

```kotlin
<com.google.android.material.divider.MaterialDivider
    android:layout_width="match_parent"
    android:layout_height="wrap_content"
    app:dividerColor="@color/grey_ef"    // 自定义分割线颜色
    app:dividerThickness="1dp"           // 分割线厚度
    app:dividerInsetStart="16dp"         // 左侧内边距（避免贴边）
    app:dividerInsetEnd="16dp"/>          // 右侧内边距（避免贴边）
```

## 切换横屏竖屏显示不同的ui（不推荐，冗余代码过多）

首先在res文件夹里面创建一个layout-land文件夹

![image-20260104151320262](./assets/image-20260104151320262-1767510807739-1-1767510812295-3-1774846117056-8.png)

我这里已经创建过了，创建之后layout-land文件夹不会显示在res文件夹下面

然后去文件资源管理器找到项目路径D:\AndroidFile\项目名\app\src\main\res\layout

![image-20260104151858556](./assets/image-20260104151858556-1767511146103-5-1767511148254-7-1774846121854-11.png)

复制到layout-land文件夹，这时回到android studio，layout文件夹下就会出现一个新的文件夹

![image-20260104152239337](./assets/image-20260104152239337-1767511361454-9-1767511362801-11-1774846126996-14.png)

里面有两个xml文件，上面的是竖屏展示的，下面是横屏展示的

## 一个activity完成横屏竖屏的功能（不推荐，冗余代码过多）

```kotlin
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android" // 竖屏的ui部分
    xmlns:tools="http://schemas.android.com/tools"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:id="@+id/main"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    tools:context=".MainActivity"
    android:orientation="vertical"
    android:fitsSystemWindows="true">
	...... (竖屏的ui代码)
</LinearLayout>
```

要在一个activity里面完成两个不同的ui的功能，正常写是会报错的，横屏和竖屏的控件和控件名都是不一样的，所以写横屏的ui部分要服用竖屏的ui部分，然后把所有的竖屏的控件全部隐藏

```kotlin
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android" //竖屏ui部分
    xmlns:tools="http://schemas.android.com/tools"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:id="@+id/main"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    tools:context=".MainActivity"
    android:orientation="vertical"
    android:fitsSystemWindows="true"
    android:visibility="gone" // 把竖屏的ui全部隐藏
    >
	...... (竖屏ui代码)
</LinearLayout>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android" //横屏ui部分
    xmlns:tools="http://schemas.android.com/tools"
    xmlns:app="http://schemas.android.com/apk/res-auto"
    android:id="@+id/main"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    tools:context=".MainActivity"
    android:orientation="vertical"
    android:fitsSystemWindows="true"
    >
	...... (竖屏ui代码)
</LinearLayout>
```
