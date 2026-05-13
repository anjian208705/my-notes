# 线性回归 Linear Regression

下面这个例子就是根据温度和销售量的关系，预测数据

```python
import numpy as np

# 数据准备
temperatures = np.array([20, 25, 30, 35]).reshape(-1, 1)
sales = np.array([40, 55, 65, 70])

# 模型使用
model = LinearRegression()
model.fit(temperatures, sales)

# 预测值
predicted_sales = model.predict(np.array([[0]]))
print(predicted_sales[0])
```

- temperatures：**X**参数（二维数组）

  - 可以是多维的数据：`df[['col1', 'col2', 'col3']]`​
- sales：**y**目标数据值

‍
