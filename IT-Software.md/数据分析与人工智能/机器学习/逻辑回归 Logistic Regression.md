# 逻辑回归 Logistic Regression

```python
import numpy as np
import matplotlib.pyplot as plt
from sklearn.model_selection import train_test_split
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score, classification_report
from sklearn.datasets import make_blobs

# 生成数据，划分训练数据、测试数据
np.random.seed(1)
X, y = make_blobs(n_samples=100, centers=2, n_features=2, random_state=1)
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=.2, random_state=42)

# 训练模型
model = LogisticRegression()
model.fit(X_train, y_train)

# 预测并计算准确率
y_pred = model.predict(X_test)
acc = accuracy_score(y_test, y_pred)

# 
print(classification_report(y_test, y_pred))

# 创建一个新数据点
new_sample = np.array([[0, 0]])
# 预测该点的类别
prediction = model.predict(new_sample)
prediction_proba = model.predict_proba(new_sample)

print(f"\n新数据点 [0, 0] 的预测类别是: {prediction[0]}")
print(f"属于类别0的概率: {prediction_proba[0][0]:.3f}")
print(f"属于类别1的概率: {prediction_proba[0][1]:.3f}")
```

X：

![image](assets/image-20250616190459-0uui92y.png)

y:

![image](assets/image-20250616190505-25klvv4.png)
