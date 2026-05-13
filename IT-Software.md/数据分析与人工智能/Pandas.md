# Pandas

# dataframe.str

# dataframe.cat

# dataframe.dt

|属性/方法 (Attribute/Method)|说明|示例 (假设日期是 2025-06-15 22:05:30)|
| ------------------------------| -------------------------------------| ---------------------------------------|
|基础单位|||
|.year|提取年份|2025|
|.month|提取月份|6|
|.day|提取天|15|
|.hour|提取小时 (0-23)|22|
|.minute|提取分钟|5|
|.second|提取秒|30|
|星期相关|||
|.dayofweek|提取星期几 (周一\=0, 周日\=6)|6 (因为2025年6月15日是周日)|
|.day\_name()|提取星期几的名称 (英文)|Sunday'|
|日期相关|||
|.dayofyear|提取这是一年中的第几天 (1-366)|166|
|.quarter|提取季度 (1-4)|2|
|.is\_month\_start|判断是否为月初第一天 (True/False)|FALSE|
|.is\_month\_end|判断是否为月末最后一天 (True/False)|FALSE|
|格式化|||
|.strftime('%Y-%m-%d')|将日期格式化为指定的字符串格式|2025-06-15'|
|.date|仅保留日期部分（去掉时间）|datetime.date(2025, 6, 15) |

# 创建

```python
l = [1,2,3,4,5]
data = pd.DataFrame(l)
data
```

# loc&iloc

**索引查询基本语法：**​ **​`[start:stop:step]`​** ​

或者我习惯称之为：`[start:end:step]`​

|特征|df.iloc[::2]|df.iloc[:, 2]|
| ----------| ----------------------------| -----------------------------|
|逗号|没有|有|
|操作对象|只操作行|同时操作行和列|
|行的选择|::2 (所有偶数行)|: (所有行)|
|列的选择|(未指定，默认所有列)|2 (只选第 3 列)|
|返回结果|多行多列的 DataFrame|单独一列的 Series|
|形象比喻|拿走书架上偶数位置的整本书|撕下书架上每一本书的第 2 页|

‍

**黄金法则：**  在 `.iloc` 的方括号 `[]` 里，逗号 `,` 是用来分隔 **行** 和 **列** 的。语法是 `df.iloc[行的选择, 列的选择]`。

- 如果没有逗号，那整个操作就 **只针对行**。
- 如果有逗号，逗号前面是选行，后面是选列

#### `df.iloc[::2]` (选择偶数行)

- **逗号存在吗？**  不存在。
- **结论：**  这个操作 **只和选择行有关**，跟列没关系。
- **语法**  **​`[::2]`​**  **的含义：**  这是 Python 的切片语法 `[start:stop:step]`。

  - ​`start` 为空 \= 从第 0 行开始
  - ​`stop` 为空 \= 到最后一行结束
  - ​`step` 为 2 \= 每隔 2 行选 1 行
- **结果：**  选取所有**偶数索引的行**，并且返回这些行的 **所有列**。返回的结果是一个新的 DataFrame。

**比喻：**  想象你在图书馆有一排书（行）。`df.iloc[::2]` 的意思是从第一本开始，每隔一本抽出一本（抽出第0本，第2本，第4本...）。你拿走的是**一整本书**，而不是书里的某一页。

#### `df.iloc[:, 2]` (选择第三列)

- **逗号存在吗？**  存在！
- **结论：**  这是一个**行列同时指定**的操作 `[选行, 选列]`。
- **逗号前面的**  **​`:`​**  **的含义：**

  - 它作为**行选择器**，同样是 `start:stop:step` 的缩写。
  - 当只有一个冒号 `:` 时，它表示“选择所有”，即 `start`、`stop`、`step` 都为默认值。
  - 所以，这里表示：选择 **所有的行**。
- **逗号后面的** **​`2`​** **的含义：**

  - 它作为**列选择器**。
  - 数字 `2` 表示：选择索引位置为 2 的那一列（也就是**第三列**，因为索引从0开始）。
- **结果：**  选取了**所有行**的**第三列**数据。返回的结果通常是一个 Series (可以理解为一维的列)。

**比喻：**  再次想象一排书（行）。`df.iloc[:, 2]` 的意思是，对于**每一本书**，你都翻到第 2 页（列），然后把**那一页撕下来**。最后你得到的是一叠来自所有书的第 2 页。

# loc

使用**行、列标签**对Dataframe进行筛选的函数（字符）

```python
data.loc[1,2]
data.loc[:,2]
data.loc[:,[1,2]]
```

# iloc

使用**行、列索引**对Dataframe进行筛选的函数（数字）

```python
data.iloc['col1','col2']
data.iloc[:,'col2']

usecols = ['positionId','test','positionName', 'test1','salary']
data.iloc[:,data.columns.isin(usecols)]
```

# filter

用于筛选行头以及列头（使用`axis`参数来控制）

- items: 一个列表，如果指定就筛选包括在列表中的项
- like: 筛选包含指定关键字的项
- regex: 筛选匹配指定正则表达式的项
- axis: 0 或 1，0表示筛选行（索引），1表示筛选列

```python
df.filter(items=['col name'], like=['col'], regex=['^c'], axis=1)
```

# read_csv

### 指定分隔符

​`data = pd.read_csv('Titanic.txt', sep='\t')`​

### 指定字符集

​`data = pd.read_csv('TOP250.txt', encoding='GBK')`​

### 迭代器分块读取

​`data = pd.read_csv('某招聘网站数据.csv', iterator=True)`​

### 空值处理

​`keep_default_na` 和 `na_filter` 的主要区别在于它们的**作用层次**和**目标**：

- ​`keep_default_na`：**控制是否使用“默认的”缺失值字符串列表**。它更像一个内容过滤器。
- ​`na_filter`：**控制是否“开启”整个缺失值解析引擎**。它更像一个总开关，主要目标是提升性能。

下面我们用一个表格和详细的解释来区分它们。

|特性|na\_filter\=False|keep\_default\_na\=False|
| ---------------| --------------------------------| ----------------------------------------------|
|主要目标|性能优化|灵活控制|
|作用|完全关闭缺失值解析功能|仅禁用 pandas 内置的默认NaN字符串列表|
|能否自定义NaN|不能。na\_values 参数会失效|可以。可以和na\_values配合，定义自己的NaN|
|对性能的影响|显著提升（尤其在大文件时）|影响较小|
|控制粒度|粗粒度（全开或全关）|细粒度（可以禁用默认，再指定新的）|

```python
data = pd.read_csv('某招聘网站数据.csv', na_filter=False)
data = pd.read_csv('某招聘网站数据.csv', keep_default_na=False)

# 将字符串 '[]' 判定为空
data = pd.read_csv('某招聘网站数据.csv', na_values='[]')
```

### 数据类型转换

在 `pandas` 中使用 `read_csv` 时指定数据类型是一个非常重要且常见的操作，这不仅能确保数据被正确读取，还能极大地优化内存使用和提升后续处理效率。

主要通过 `dtype` 参数来实现。下面我们从基础到高级，详细讲解如何使用它。

**核心方法：使用** **​`dtype`​**​ **参数**

​`dtype` 参数接收一个字典，格式为 `{列名: 类型}`，你可以为指定的列精确地设置数据类型。

```python
data = pd.read_csv('某招聘网站数据.csv', dtype={
    'positionId': str,
    'companyId': str,
})
data
```

# all

## read&save

- ​`read_csv`​

  - ​`skiprows`​
  - ​`index_col`​
  - ​`header`​
  - ​`usecols`​
  - ​`names`​
  - ​`keep_default_na`​
  - ​`na_values`​
  - ​`na_filter`​
  - ​`dtype`​
  - ​`iterator`​
  - ​`sep`​
  - ​`encoding`​
  - ​`nrows`​
- ​`read_json`​
- ​`read_clipboard`​
- ​`Dataframe`​

  - ​`data`​
  - ​`columns`​
  - ​`index`​
- ​`head`​
- ​`iloc`​
- ​`loc`​
- ​`[start:stop:step, start:stop:step]`​
- ​`columns`​
- ​`read_sql_query`​
- ​`to_csv`​

  - ​`columns`​
  - ​`index`​
  - ​`na_rep`​
  - ​`compression`​
- ​`to_json`​
- ​`to_html`​
- ​`dtypes`​

# cut

使用`pd.cut`可以实现数据的分割，比如我需要实现一些比方说按年龄分割的需求：

```python
df_customers['age_group'] = pd.cut(x=df_customers['age'], bins=[17,24,34,44,np.inf], labels=["18-24","25-34","35-44","45+"])
```

# transform(lambda x: x.ffill().bfill())

在有些时候我们会需要把指定的空数据填充为同一组内的正常数据，如以下的数据：

![image](assets/image-20250906153128-nduiiph.png)​

我们可以先对其使用id分组，然后使用transform函数进行优化

- ​`x.ffill()`: ​**前向填充**，用前一个有效值填充 `NaN`。
- ​`x.bfill()`: ​**后向填充**，用后一个有效值填充 `NaN`。
- 将两者连用，可以确保只要组内存在任何一个有效值，所有的 `NaN` 都会被成功填充。

```python
# 对 '产品名字' 和 '产品类别' 列同时进行操作
cols_to_fill = ['产品名字', '产品类别']

# 使用 transform 在每个分组内进行前向和后向填充
df[cols_to_fill] = df.groupby('产品id')[cols_to_fill].transform(lambda x: x.ffill().bfill())

print("\n使用 transform 填充后的DataFrame:")
print(df)
```

# set_index

有些时候会遇到需要将df的索引重置为df中指定列的数据，就可以用这个函数

```python
# 创建 产品id -> 产品名字 的映射
name_map = map_df.set_index('产品id')['产品名字']
# 创建 产品id -> 产品类别 的映射
category_map = map_df.set_index('产品id')['产品类别']
```

# transform

|方法|返回结果|主要用途|
| -------------| ------------------------------------------------------------------| ------------------------------------------------------------------------------------------|
|agg()|缩减的结果：每个分组返回一行（或多行，取决于函数）。|数据汇总：计算每个分组的总和、均值、数量等统计量。|
|transform()|与原数据等长的结果：返回的Series/DataFrame与原对象索引完全相同。|特征工程与数据更新：在原数据上添加/更新列，如组内标准化、组内填充、计算组内占比等。|
|apply()|最灵活：可以返回任何形状的结果，取决于你传入的函数。|复杂操作：当 agg 和 transform 无法满足需求时，使用它进行自定义的复杂计算。通常速度最慢。|

类似于kotlin中的：

```kotlin
// data class Student(val name: String, val className: String, val score: Double)
val students = listOf(...) // 原始学生列表

// 1. & 2. 分组并计算每组的平均分
val averageScoresByClass = students
    .groupBy { it.className }
    .mapValues { entry -> entry.value.map { it.score }.average() }

// 3. 遍历原始列表，使用上面计算出的平均分进行转换
val scoreDifferences = students.map { student ->
    val classAverage = averageScoresByClass[student.className] ?: 0.0
    student.score - classAverage
}
```

# agg

使用agg可以快速将groupby之后的数据转换为dataframe：

```python
amount = df_tran.groupby(['store_id', 'yearmonth'], as_index=False).agg({
    'quantity': 'sum',
    'amount': 'sum'
})
amount
```

![image](assets/image-20250906163334-orlxyjv.png)​

# value_counts

可以快速计算类别占比（数量）：

```python
# 假设您的 DataFrame 是 df_tran
# 直接对 'category' 列使用 value_counts 并设置 normalize=True
category_percentage = df_tran['category'].value_counts(normalize=True)

# 结果是一个 Series，索引是类别，值是它们的占比
print(category_percentage)

# 如果想让结果更美观，比如显示为百分比形式
print((category_percentage * 100).round(2).astype(str) + '%')
```

![image](assets/image-20250906163856-j4sh30o.png)​

‍
