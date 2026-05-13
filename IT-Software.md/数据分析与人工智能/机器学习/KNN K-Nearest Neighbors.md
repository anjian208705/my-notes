# KNN K-Nearest Neighbors

```python
import numpy as np 
import pandas as pd 
import matplotlib.pyplot as plt

df = pd.read_csv('KNNAlgorithmDataset.csv')
df.drop(['Unnamed: 32', 'id'], axis=1, inplace=True)
```

清理过后的columns：

```json
['diagnosis', 'radius_mean', 'texture_mean', 'perimeter_mean',
'area_mean', 'smoothness_mean', 'compactness_mean', 'concavity_mean',
'concave points_mean', 'symmetry_mean', 'fractal_dimension_mean',
'radius_se', 'texture_se', 'perimeter_se', 'area_se', 'smoothness_se',
'compactness_se', 'concavity_se', 'concave points_se', 'symmetry_se',
'fractal_dimension_se', 'radius_worst', 'texture_worst',
'perimeter_worst', 'area_worst', 'smoothness_worst',
'compactness_worst', 'concavity_worst', 'concave points_worst',
'symmetry_worst', 'fractal_dimension_worst']
```

预览数据：

```python
M = df[df['diagnosis'] == 'M']
B = df[df['diagnosis'] == 'B']

plt.scatter(M['radius_mean'], M['texture_mean'], label='M')
plt.scatter(B['radius_mean'], B['texture_mean'], label='B')
plt.xlabel('Radius Mean')
plt.ylabel('Texture Mean')
plt.legend()
```

![image](assets/image-20250616213114-d9rf404.png)​

规范化数据：

```python
# 替换为 0、1 的数字类型，方便KNN处理
y = df['diagnosis'].map({'M': 1, 'B': 0})
# 获取到除了target之外的data特征参数
x_data = df.drop('diagnosis', axis=1)
# 把特征值规范到 0-1 的范围内
# 减去最小值之后获取到的数据 除以 值的范围
(x_data - np.min(x_data))/(np.max(x_data) - np.min(x_data))
```

训练模型并且进行预测以及评分：

```python
from sklearn.model_selection import train_test_split
from sklearn.neighbors import KNeighborsClassifier
from sklearn.metrics import accuracy_score

x_train, x_test, y_train, y_test = train_test_split(x_data, y, test_size=.3, random_state=42)
model = KNeighborsClassifier(n_neighbors=2)
model.fit(x_train, y_train)
y_pred = model.predict(x_test)
accuracy = accuracy_score(y_test, y_pred)
print(accuracy)
```

- accuracy：0-1之间，正确率
- n_neighbors：K值，也就是取到相邻的指定数据进行训练

‍
