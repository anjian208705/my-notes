# PCA principal component analysis

```python
import numpy as np
import matplotlib.pyplot as plt
from sklearn.decomposition import PCA
from sklearn.preprocessing import StandardScaler
from sklearn.datasets import load_iris

# --- 1. 加载数据 ---
# 加载 scikit-learn 内置的鸢尾花数据集
iris = load_iris()
X = iris.data  # 特征数据 (4个维度)
y = iris.target # 标签/类别 (3个类别)
target_names = iris.target_names

# 打印原始数据形状
print(f"原始数据形状: {X.shape}")

# --- 2. 数据标准化 ---
# PCA 对数据的尺度非常敏感，因此在应用PCA之前，对特征进行标准化处理是一个好习惯。
# 标准化使得所有特征的均值为0，方差为1。
scaler = StandardScaler()
X_scaled = scaler.fit_transform(X)

# --- 3. 应用 PCA ---
# 创建一个PCA实例，指定我们希望降维到的维度数量 (n_components=2)
# 我们希望将4维数据降至2维以便于可视化
pca = PCA(n_components=2)

# 对标准化后的数据进行拟合和转换
X_pca = pca.fit_transform(X_scaled)

# 打印降维后的数据形状
print(f"降维后数据形状: {X_pca.shape}")

# --- 4. 分析解释方差 ---
# explained_variance_ratio_ 属性显示了每个主成分所解释的方差比例。
# 这是一个非常有用的指标，可以帮助我们了解降维后保留了多少信息。
explained_variance = pca.explained_variance_ratio_
print(f"各主成分解释的方差比例: {explained_variance}")
print(f"总解释方差: {sum(explained_variance):.2f}")

# --- 5. 结果可视化 ---
plt.figure(figsize=(8, 6))
colors = ['navy', 'turquoise', 'darkorange']
lw = 2

# 为每个类别绘制散点图
for color, i, target_name in zip(colors, [0, 1, 2], target_names):
    plt.scatter(X_pca[y == i, 0], X_pca[y == i, 1], color=color, alpha=.8, lw=lw,
                label=target_name)

plt.legend(loc='best', shadow=False, scatterpoints=1)
plt.title('PCA of IRIS dataset')
plt.xlabel('Principal Component 1')
plt.ylabel('Principal Component 2')

plt.grid(True)
plt.show()
```

核心代码：

```python
# --- 1. 数据标准化 ---
# PCA 对数据的尺度非常敏感，因此在应用PCA之前，对特征进行标准化处理是一个好习惯。
# 标准化使得所有特征的均值为0，方差为1。
scaler = StandardScaler()
X_scaled = scaler.fit_transform(X)

# --- 2. 应用 PCA ---
# 创建一个PCA实例，指定我们希望降维到的维度数量 (n_components=2)
# 我们希望将4维数据降至2维以便于可视化
pca = PCA(n_components=2)

# 对标准化后的数据进行拟合和转换
X_pca = pca.fit_transform(X_scaled)
```

X：

![image](assets/image-20250619104204-rx0ufe8.png)​

y：

![image](assets/image-20250619104218-ku9nazf.png)​

降维操作：

![image](assets/image-20250619103755-jvqb7gu.png)​

转换为

![image](assets/image-20250619103803-2h5z6a2.png)​
