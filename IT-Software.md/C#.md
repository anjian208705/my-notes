# C#

# 离线使用高版本语法

通过以下步骤就可以在项目中实现最新语法糖的使用了（其实最重要的也就是一个record关键字）

1. 首先卸载项目

![image](assets/image-20250214202614-ymdcyz9.png)

2. 在最顶上的`PropertyGroup`中配置要使用的C#版本，这里写`10.0`​

![image](assets/image-20250214202640-h8g38c8.png)

3. 然后重新加载项目

![image](assets/image-20250214202712-dkinr6b.png)

4. 先尝试写一下record关键字，发现关键字没保存，但是后面的参数报错了。这时候就需要手动创建这些缺少的类

![image](assets/image-20250214202753-fs7mepg.png)

5. 手动创建这个类，里面什么都不用写。然后就发现代码可以正常运行了

![image](assets/image-20250214202820-aauszax.png)

除xml配置文件的全部代码如下：

```c#
namespace VersionFixDemo
{
    public partial class Form1 : Form
    {
        string? value1 = null;

        public Form1()
        {
            InitializeComponent();
        }

        private void button1_Click(object sender, EventArgs e)
        {
            var demo = new Demo(12, 33);
            MessageBox.Show($"{demo.a} {demo.b}");
        }

        private void button2_Click(object sender, EventArgs e)
        {
            List<Demo> list = [new Demo(1, 2), new Demo(3, 4), new Demo(5, 6)];
            MessageBox.Show($"{list.First().a} {list.Last().b}");
        }

        private void button3_Click(object sender, EventArgs e)
        {
            if (value1 is not null) 
            {
                MessageBox.Show($"""
                    The value is not null:
                        1. value1: {value1} 
                    """);
                value1 = null;
            } 
            else if (value1 is null)
            {
                MessageBox.Show("The value is null");
                value1 = "not null";
            }
        }

        private void button4_Click(object sender, EventArgs e)
        {
        }
    }

    record class Demo(int a, int b);
}

namespace System.Runtime.CompilerServices { class IsExternalInit { } }
```

# 字符串格式化

```c#
int number = 12345;
double price = 123.45;

// 标准数字格式字符串
string currency = price.ToString("C");    // ¥123.45 (货币格式)
string decimal = number.ToString("D8");   // 00012345 (定长整数)
string scientific = number.ToString("E"); // 1.234500E+004 (科学计数法)
string fixed = price.ToString("F2");      // 123.45 (定点格式)
string general = number.ToString("G");    // 12345 (通用格式)
string number = price.ToString("N");      // 123.45 (数字格式)
string percent = 0.25.ToString("P");      // 25.00% (百分比)
string hex = number.ToString("X");        // 3039 (十六进制)

// 自定义数字格式字符串
string custom = number.ToString("000,000"); // 012,345
string phone = 1234567890L.ToString("(000) 000-0000"); // (123) 456-7890
```

[String.Format 方法 (System) | Microsoft Learn](https://learn.microsoft.com/zh-cn/dotnet/api/system.string.format?view=netframework-4.8.1)

|字符|说明|示例|输出|
| ------| ------------------| ------------------------------------| ------------|
|C|货币|string.Format("{0:C3}", 2)|＄2.000|
|D|十进制|string.Format("{0:D3}", 2)|002|
|E|科学计数法|1.20E+001|1.20E+001|
|G|常规|string.Format("{0:G}", 2)|2|
|N|用分号隔开的数字|string.Format("{0:N}", 250000)|250,000.00|
|X|十六进制|string.Format("{0:X000}", 12)|C|
|||string.Format("{0:000.000}", 12.2)|012.200|

```C#
string.Format("{0:D2}/{1:D2}/{2:D4}", 1, 1, 1)
```

上述代码的输出结果为：

```C#
01/01/0001
```

# 数据加密（不可逆）

```c#
        public string encrypt(string str)
        {
            using var sha = new SHA1CryptoServiceProvider();
            var org = Encoding.Default.GetBytes(str);
            var enc = sha.ComputeHash(org);
            var res = Encoding.Default.GetString(enc).Replace('-', '\0');
            return res;
        }
```

# 集合操作

- Intersect：交集

  ![image](assets/image-20250910150031-bbvex60.png)
- Except：差集

  ![image](assets/image-20250910150015-oz2sayo.png)

# Cast转换列表

​`public static IEnumerable<TResult> Cast<TResult>(this IEnumerable source)`​

可以转换一些无法使用LINQ的列表对象：

```c#
var ids = dgv.Rows.Cast<DataGridViewRow>()
    .Select(a => a.Cells[0].Value.ToString())
    .ToList();
```

快速获取一列的数据

‍
