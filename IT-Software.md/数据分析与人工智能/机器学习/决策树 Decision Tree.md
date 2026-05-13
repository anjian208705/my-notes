# 决策树 Decision Tree

```python
# 1. 导入所需的库
import matplotlib.pyplot as plt
import pandas as pd
from sklearn.datasets import load_iris
from sklearn.model_selection import train_test_split
from sklearn.tree import DecisionTreeClassifier, plot_tree
from sklearn.metrics import accuracy_score

# 2. 加载数据集
# scikit-learn 内置了鸢尾花数据集
iris = load_iris()
X = iris.data  # 特征数据 (花萼长度、宽度，花瓣长度、宽度)
y = iris.target # 标签数据 (鸢尾花种类)

# 3. 划分数据集
# 将数据划分为训练集和测试集，通常按 80/20 的比例
# random_state 是为了保证每次划分结果都一样，便于复现
X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2, random_state=42)

print(f"训练集样本数量: {X_train.shape[0]}")
print(f"测试集样本数量: {X_test.shape[0]}")
print("-" * 20)

# 4. 创建并训练决策树模型
# 创建一个决策树分类器实例
# max_depth=3 限制树的最大深度为3，防止过拟合，让图形更清晰
clf = DecisionTreeClassifier(max_depth=3, random_state=42)

# 使用训练数据来训练模型
clf.fit(X_train, y_train)
print("决策树模型训练完成！")
print("-" * 20)

# 5. 进行预测
# 使用训练好的模型对测试集进行预测
y_pred = clf.predict(X_test)

# 6. 评估模型性能
# 计算预测的准确率
accuracy = accuracy_score(y_test, y_pred)
print(f"模型在测试集上的准确率: {accuracy:.2f}")
print("-" * 20)

# 7. 可视化决策树
print("正在生成决策树可视化图形...")
plt.figure(figsize=(15, 10))
plot_tree(clf,
          filled=True, # 用颜色填充节点
          rounded=True, # 节点边框使用圆角
          class_names=iris.target_names, # 显示类别名称
          feature_names=iris.feature_names) # 显示特征名称
plt.title("Decision Tree for Iris Classification (max_depth=3)")
plt.show()
```

源数据：  
​![image](assets/image-20250617200136-otgurg4.png)​

x数据结构要求样例：

![image](assets/image-20250617200039-bq5sxa3.png)​

y数据结构要求样例：

![image](assets/image-20250617200105-k9exm7q.png)​

# 核心思想：像流程图一样做判断

假设你想决定今天**是否要去打篮球**。你可能会在脑中形成一个这样的决策流程：

1. **第一个问题（根节点）** ：今天下雨吗？

    - **是** 🌧️ -\> **不去**（得出结论）。
    - **否** ☀️ -\> **问下一个问题**。
2. **第二个问题（决策节点）** ：朋友们有空吗？

    - **是** 😊 -\> **去**（得出结论）。
    - **否** 😞 -\> **不去**（得出结论）。

这个简单的流程就是一个决策树。它把一个复杂的问题（是否去打球）分解成了一系列更小的、更容易回答的问题。

# 决策树的几个关键部分

- **根节点 (Root Node)** ：整个决策树的起点，代表要问的**第一个、最重要的问题**。比如上面例子中的“今天下雨吗？”。
- **决策节点 (Decision Node)** ：树中间的节点，代表一个**判断或问题**。每个节点都会引出至少两个分支。比如“朋友们有空吗？”。
- **叶节点 (Leaf Node)** ：树的末梢，代表**最终的决策或结论**。比如“去”或“不去”。
- **分支 (Branch)** ：连接各个节点的线，代表一个**问题的可能答案**。比如“是”或“否”。

‍
