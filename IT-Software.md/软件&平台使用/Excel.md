# Excel

# 注意

## **原地黏贴**

如果遇到了一些不好处理的格式问题，比如将时间和日期结合起来时候，无法直接复制黏贴结合后的文字之后就可以尝试使用原地复制黏贴的方式（**也就是首先复制指定列，然后在原地黏贴为文本，这就可以了**）

# 快捷键

- ​`F12`：快速另存为
- ​`Ctrl+T`：快速创建超级表格

# Power Toy

Excel内置的非常好用的数据清洗工具

# 元素选中

## 使用#

在选区后面加上`#`，就可以实现自动伸缩选取，比如`A3#`表示的就是从A3开始的连续的一段单元格（往下）

![image](assets/image-20250828165925-8ggslf2.png)​

## 使用&

在选区中加上`$`可以实现让选区固定，不会变化

![image](assets/image-20250828170101-tj2cz2r.png)​

# 函数

## FIND+ISNUMBER

使用`FIND+ISNUMBER`就可以实现判断字符串是否包含指定子串，并返回BOOLEA。使用方式`ISNUMBER(FIND("查找值", 查找区域))`​

- FIND：通过查询的数据，返回字符串首次出现的索引
- ISNUMBER：判断指定值是否是数值类型

## FILTER

使用`FILTER`可以实现列表的查询，语法为：`FILTER(搜索区域, 条件, 未查询到后返回的值)`，例子：

```excel
=FILTER(銷售表, ISNUMBER(FIND(M3, 銷售表[產品名稱])),"Not found.")
```

![image](assets/image-20250828210834-njw78hj.png)

# 超链接

可以插入超链接来实现类似于winform表格的效果:

![image](assets/image-20250830142533-9x0w45c.png)​

选中已经有内容的单元格，然后使用快捷键`Ctrl+K`跳出超链接配置窗口

![image](assets/image-20250830142758-8djqhyk.png)​

选中第二个选项`Place in This Document`然后点击`OK`就可以了

![image](assets/image-20250830142836-pnb46xc.png)​

> 注意，当你配置完之后，这个单元格就无论什么内容都会出现超链接的效果了。如果需要的话就得重置一下

‍
