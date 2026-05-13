#    			winfrom全局方法（常用）

## 窗体跳转(最稳定不容易出问题的跳转方法)：

```c#
public void OpenForm(Form to)
{
    to.Show();
    Hide();
}
```

## 父窗体的某一个控件在其中一个子窗体中不显示出来

```C#
 if (this is Frm_Login) //当当前窗口是Login窗口时，panel控件隐藏
 {
     panel1.Visible = false;
 }
```

## 父窗体的控件锁定到窗体的方位

![image-20260324191328782](C:/%E7%AC%94%E8%AE%B0/winfrom%E7%AC%94%E8%AE%B0/winfrom%E5%85%A8%E5%B1%80%E6%96%B9%E6%B3%95%EF%BC%88%E5%B8%B8%E7%94%A8%EF%BC%89.assets/image-20260324191328782.png)

修改Anchor属性到对应的方位就行了

## 全局异常处理

```C#
Application.ThreadException += (s, e) => MessageBox.Show(e.Exception.Message);
Application.SetUnhandledExceptionMode(UnhandledExceptionMode.CatchException);
AppDomain.CurrentDomain.UnhandledException += (s, e) => MessageBox.Show((e.ExceptionObject as Exception)?.Message);
```

