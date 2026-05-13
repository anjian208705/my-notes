# EXCEL & Calc

# 公式

## <span id="20250320124320-69bxyml" style="display: none;"></span>COUNTA

查询指定区域内非空单元格的数量，在处理一对多关系的时候很关键：[案例：拆分一对多对多复杂表结构](LibreOffice/Calc.md#20250320121949-qwoym3m)

> **COUNTA(A1:A3)**

查询A1到A3区域内，非空单元格的数量

## <span id="20250320124345-vyjjzf6" style="display: none;"></span>VLOOKUP

从指定区域查询某个单元格对应的数据（把单元格的值当key，然后从map中查询value），在处理外键关系的时候很关键：[案例：外键关联](LibreOffice/Calc.md#20250320124231-1240yhp)

> **VLOOKUP(B2,B2:C11,2,FALSE)**

- 在区域 B2:C11 内查找 B2 单元格中的值。
- 参数 2 表示返回查找到行中区域的第 2 列的数据（即 C 列）。
- 参数 FALSE 表示要求精确匹配。

## TEXT

单元格数据格式化

> **TEXT(A1, &quot;0.00&quot;)**

上面的这条公式就可以将A1中（假设数据是浮点类型的小数）转换为两位小数的字符串

3.1415 -> 3.14

# 技巧

去重
