# Winfrom全局字体、样式、函数、变量的设置

## 字体：

### 在项目文件里面创建一个font文件夹，放入字体文件，创建一个窗口Tools，代码如下：

```kotlin
public partial class Tools : Form
{
    public S1Entities db = new S1Entities();
    public Tools()
    {
        InitializeComponent();
        this.Font = new Font("verdana", 9F); //字体写你要修改的字体
    }
```

### 当你的windows系统没有安装该字体时，右键字体文件安装

![image-20260407074602909](./assets/image-20260407074602909.png)

### 打开字体文件，查看字体家族名（就是你要写道代码里面的名字）

![image-20260407075143909](./assets/image-20260407075143909.png)

## 样式：

### 在Tools窗口里放了一个图片，在继承Tools的窗口里面也会在左上角有这个图片，注意在Tools放置的控件要锁定起来，属性名为Locked

![image-20251209093728111](./assets/image-20251209093728111-1766627245570-20-1774846068088-2.png)

## 全局函数：

### 1.窗口跳转（跳转窗口为父窗口）

```kotlin
    public void GO(Form to)
    {
        to.Owner = this;
        to.Show();
        Hide();
    }
```

### 2返回到父窗口

```kotlin
FormClosed += (s, e) => //窗口关闭后执行的操作
{
    Owner?.Show();
};
```

