# 支持向量机 Support Vector Machine

```python
# Support Vector Classification
from sklearn.svm import SVC
from sklearn.metrics import accuracy_score, classification_report
from sklearn.model_selection import train_test_split

# 获取数据
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=.3, random_state=42)

# 训练
model = SVC()
model.fit(X_train_sc, y_train)
y_pred = model.predict(X_test_sc)

# 预测
accuracy_score(y_test, y_pred)
print(classification_report(y_test, y_pred))
```

X：

![image](assets/image-20250618194257-gfl83df.png)​

y：

![image](assets/image-20250618194317-phaefr9.png)​
