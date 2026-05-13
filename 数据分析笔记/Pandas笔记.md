# 					Pandas笔记

## 文件读取

### 1.读取CSV

```python
df = pd.read_csv("文件路径.csv")
```

### 2.读取Excel

```python
df = pd.read_excel("文件路径.xlsx")
```

## 查看数据（调试万能）

```python
df.head()        # 前5行
df.head(10)      # 前10行
df.columns       # 查看所有列名（最常用）
df.info()        # 查看字段类型
df.shape         # (行数, 列数)
df.dtypes        # 查看每一列类型
```

## 取列 / 筛选数据

### 取一列

```python
df["列名"]
```

### 取多列

```python
df[["列1", "列2", "列3"]]
```

### 条件筛选

```python
df[df["列名"] == 值]
df[df["列名"] > 100]
df[(df["A"] > 10) & (df["B"] < 20)]
```

## 增加 / 修改列

### 新增列

```python
df["新列名"] = 数据
```

### 计算列

```python
df["总价"] = df["单价"] * df["数量"]
```

## 时间日期处理（所有时间题目通用）

### 字符串 → 时间

```python
df["时间列"] = pd.to_datetime(df["原始时间列"])
```

### 时间戳 → 时间（秒 / 毫秒）

```python
df["时间"] = pd.to_datetime(df["时间戳"], unit="s")  # s=秒，ms=毫秒
```

### 时区转换（UTC → 北京时间）

```python
df["时间"] = df["时间"].dt.tz_localize("UTC")
df["时间"] = df["时间"].dt.tz_convert("Asia/Shanghai")
```

###  提取 年 / 月 / 日 / 时 / 分 / 秒（万能）

```python
df["年"]   = df["时间"].dt.year
df["月"]   = df["时间"].dt.month
df["日"]   = df["时间"].dt.day
df["时"]   = df["时间"].dt.hour
df["日期"] = df["时间"].dt.date  # 2025-01-01
```

## 分组统计（所有图表都用这个）

###  按单列统计数量

```python
df.groupby("列名").size()
```

### 按多列统计

```python
df.groupby(["列1", "列2"]).size()
```

### 统计后转成正常表（最常用）

```python
结果 = df.groupby(["列1","列2"]).size().reset_index(name="计数")
```

### 求和 / 平均值 / 最大 / 最小

```python
df.groupby("列名")["数值列"].sum()
df.groupby("列名")["数值列"].mean()
df.groupby("列名")["数值列"].max()
df.groupby("列名")["数值列"].min()
```

## 数据排序

```python
df.sort_values(by="列名", ascending=True)   # 升序
df.sort_values(by="列名", ascending=False)  # 降序
```

## 去重

```python
df.drop_duplicates(subset=["列名"])
```

## 空值处理

```python
df.dropna()           # 删除空行
df.fillna(0)          # 空值填0
```

## 把数据转成列表（给 Matplotlib 画图用）

```python
x = df["列名"].tolist()
y = df["列名"].tolist()
```

