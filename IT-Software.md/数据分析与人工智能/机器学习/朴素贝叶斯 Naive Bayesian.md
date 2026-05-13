# 朴素贝叶斯 Naive Bayesian

|模型名称|主要适用特征类型|核心思想|典型应用场景|
| ---------------| ---------------------------------| ----------------------| ---------------------------|
|GaussianNB|连续数值型 (如 1.75, 89.6)|假设特征服从高斯分布|测量数据分类 (如鸢尾花)|
|MultinomialNB|离散计数值 (如 0, 1, 2, ...)|特征是事件发生次数|文本分类 (统计词频)|
|BernoulliNB|二元/布尔型 (0 或 1)|特征是事件是否发生|文本分类 (统计词是否出现)|
|ComplementNB|离散计数值 (同MultinomialNB)|为不平衡数据优化|类别数量悬殊的文本分类|
|CategoricalNB|多分类离散型 (如"晴","阴","雨")|特征是固定的分类|具有明确分类的特征数据|

```python
from sklearn.naive_bayes import GaussianNB
from sklearn.metrics import accuracy_score
from sklearn.model_selection import train_test_split

X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=.3, random_state=42)

model = GaussianNB()
model.fit(X_train, y_train)
y_pred = model.predict(X_test)
accuracy_score(y_test, y_pred)
```

X：

![image](assets/image-20250618204646-mmr7gn5.png)​

y：

![image](assets/image-20250618204708-h4o2qlg.png)​
