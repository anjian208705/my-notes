# Torch

# Autograd

```python
import torch

# 1. 定义一个需要梯度的输入张量 x
x = torch.tensor(2.0, requires_grad=True)

# 2. 定义一个关于 x 的函数 y
y = x * x

# 3. 在 y 上调用 backward() 来自动计算梯度
y.backward()

# 4. 梯度值被自动存储在 x.grad 属性中
print(x.grad)
```

上面的代码输出的结果就是`tensor(4.)`。下面是自动求导的过程：

1. 创建x到时候指定了`requires_grad=True`标记了这个变量会被自动求导系统记录
2. 取了x的平方获取到了y，也就是公式 $y=x^2$ 。与此同时`PyTorch`为y记录了："y是由x乘以x得到的" (`y.grad_fn`获取到的就是这个记录)
3. 通过`backward()`函数对y进行了**反向传播**，计算出了x的梯度`grad`。从数学上讲，**反向传播**这个行为就是获取到了`grad_fn`里面存储的公式的**导数**​`4`​

> **backward() 函数需要在结果上调用**

**这一整条链路下来的过程，就可以理解为学习引擎不断地拿几个参数去尝试，通过一次一次地尝试，使得使用参数绘制出来的图形和提供的训练图形基本重合**

# LSTM

基本运作方式

1. 数据预处理：`One-Hot Encoding`、`归一化`、`缩放`​
2. 创建训练数据集：滑动窗口算法

    ```python
    def create_multivariate_sequences(data, seq_length):
        xs, ys = [], []
        for i in range(len(data) - seq_length):
            x = data[i:i+seq_length, :]
            y = data[i+seq_length, 0]
            xs.append(x)
            ys.append(y)
        return np.array(xs), np.array(ys).reshape(-1, 1)
    ```
3. 模型定义

    ```python
    class PollutionLSTM(nn.Module):
        def __init__(self, input_size, hidden_layer_size=100, num_layers=2, output_size=1):
            super().__init__()
            self.lstm = nn.LSTM(
                input_size,
                hidden_layer_size,
                num_layers=num_layers,
                batch_first=True,
                dropout=0.2
            )
            self.linear = nn.Linear(hidden_layer_size, output_size)

        def forward(self, input_seq):
            lstm_out, _ = self.lstm(input_seq)
            predictions = self.linear(lstm_out[:, -1, :])
            return predictions
    ```
4. 训练模型

    ```python
    input_size = X_train.shape[2]
    model = PollutionLSTM(input_size=input_size)

    loss_function = nn.MSELoss()
    optimizer = torch.optim.Adam(model.parameters(), lr=0.001)
    epochs = 100

    train_dataset = TensorDataset(X_train, y_train)
    train_loader = DataLoader(train_dataset, batch_size=32, shuffle=True)

    print(f"\n开始训练模型，输入特征数量: {input_size}...")
    model.train()
    for i in range(epochs):
        for seq, labels in train_loader:
            optimizer.zero_grad()
            y_pred = model(seq)
            single_loss = loss_function(y_pred, labels)
            single_loss.backward()
            optimizer.step()
        if (i + 1) % 10 == 0:
            print(f'Epoch {i+1}/{epochs}, Loss: {single_loss.item():.4f}')
    print("模型训练完成。")
    ```
5. 数据预测

    ```python
    model.eval()
    future_predictions = []
    hours_to_predict = 7 * 24

    last_sequence = torch.from_numpy(scaled_data[-SEQ_LENGTH:]).float().unsqueeze(0)

    print(f"\n开始进行未来 {hours_to_predict} 小时的预测...")
    for _ in range(hours_to_predict):
        with torch.no_grad():
            prediction = model(last_sequence)
            future_predictions.append(prediction.item())

            next_step_features = last_sequence[:, -1, :].clone()
            next_step_features[0, 0] = prediction
    ```

‍
