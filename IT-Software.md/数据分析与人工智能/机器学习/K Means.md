# K Means

```python
import pandas as pd
from sklearn.cluster import KMeans
import matplotlib.pyplot as plt

df = pd.read_csv('Country-data.csv')
kmeans = KMeans(n_clusters=3)
df['cluster'] = kmeans.fit_predict(df[['child_mort','health']])
plt.scatter(df['child_mort'], df['health'], c=df['cluster']) 
```

**df[['child_mort','health']]**  -> **df['child_mort'], df['health']**

![image](assets/image-20250909134535-8qg1so2.png)​

# 其他写法

```python
import pandas as pd
from sklearn.cluster import KMeans

df = pd.read_csv('cluster_data.csv')

# 预览数据源
plt.scatter(df.iloc[:, 0], df.iloc[:, 1])

# 训练
kmeans = KMeans(n_clusters=3, n_init='auto', random_state=0)
kmeans.fit(df)

# 数据结果
y_kmeans = kmeans.labels_
y_centers = kmeans.cluster_centers_

# 结果图
plt.scatter(df.iloc[:, 0], df.iloc[:, 1])
plt.scatter(y_centers[:, 0], y_centers[:, 1])
```

- y\_kmeans：K-Means所归类出来的结果（0,1,2,...）
- y_centers：数据点，质点

结果图：

![image](assets/image-20250619140558-9l3en5o.png)​

数据源：

![image](assets/image-20250619140639-8z8swf1.png)​

# 多维度聚类

`sklearn` 的 `KMeans` 也完全支持将多个 `DataFrame` 列作为特征进行聚类。你可以直接从 `pandas.DataFrame` 中选择多列作为输入特征，然后传递给 `KMeans` 进行聚类。

以下是一个具体的例子：

### 示例代码

```python
import pandas as pd
from sklearn.cluster import KMeans
from sklearn.preprocessing import StandardScaler

# 创建一个示例 DataFrame
data = {
    "脂肪含量": [10, 12, 15, 30, 35, 40],
    "膳食纤维含量": [5, 6, 7, 2, 3, 1],
    "糖含量": [20, 22, 25, 50, 55, 60]
}
df = pd.DataFrame(data)

# 选择需要聚类的特征列
features = df[["脂肪含量", "膳食纤维含量", "糖含量"]]

# 数据标准化（推荐，因为不同特征的量纲可能不同）
scaler = StandardScaler()
scaled_features = scaler.fit_transform(features)

# 使用 KMeans 进行聚类
kmeans = KMeans(n_clusters=2, random_state=42)
kmeans.fit(scaled_features)

# 将聚类结果添加到原始 DataFrame
df["聚类标签"] = kmeans.labels_

print(df)
```

### 输出示例

```plaintext
   脂肪含量  膳食纤维含量  糖含量  聚类标签
0    10       5    20     0
1    12       6    22     0
2    15       7    25     0
3    30       2    50     1
4    35       3    55     1
5    40       1    60     1
```

### 说明

1. **多列作为特征**：通过 `df[["列名1", "列名2", ...]]` 选择多列作为特征输入。
2. **数据标准化**：由于不同列的量纲可能差异较大（如脂肪含量和糖含量的数值范围不同），建议在聚类前对数据进行标准化处理，这里使用了 `StandardScaler`。
3. **聚类结果**：`KMeans` 会根据输入特征进行聚类，聚类标签会存储在 `kmeans.labels_` 中，可以将其添加回原始 `DataFrame`。

### 注意事项

- 如果数据中有缺失值，需先进行填充或删除处理。
- 聚类数 `n_clusters` 是一个超参数，需要根据具体需求或通过方法（如肘部法则）来选择合适的值。
