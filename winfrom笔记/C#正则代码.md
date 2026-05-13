# 					C#正则代码

## 正则判断日期是否合理（不加正则也能实现判断）：

```c#
if (!Regex.IsMatch(birthdate, @"^(19\d{2}|20\d{2})-(0[1-9]|1[0-2])-(0[1-9]|[12]\d|3[01])$") 
        || !DateTime.TryParseExact(birthdate, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out _))
    //TryParseExact：按照固定规则解析字符串
    //第一个参数：要校验的字符串
    //第二个参数：强制要求的日期格式模板
    //第三个参数：解析规则格式，CultureInfo.InvariantCulture为国际通用规则
    //第四个参数：规定解析的严格程度，DateTimeStyles.None表示严格匹配
    //第五个参数：out要求方法执行之后必须给这个参数赋值(这里赋值的是解析后的DateTime对象),_表示丢弃这个变量
    //完整意思：检查传入的 birthdate 字符串，是否无法按照 yyyy-MM-dd 的固定格式、通用的国际规则、严格无特殊处理的方式解析成合法的日期。
    {
        MessageBox.Show("Invalid birthdate! Please enter yyyy-MM-dd (e.g. 1990-02-28)", "Warning");
    }
```

