# LSTM时间预测

此模型的关键参数：

- window_size：窗口大小，也就是每个训练数据的大小
- **hidden_size**：lstm模型输出特征向量数量，数据越简单越小，大不一定就是好
- lr：训练步长，一般为0.01
- **训练100次**：训练次数，十分关键，过大容易过拟合，过小不准确
- 预测未来30天：关联window_size，一般不超过window_size

> 上面的**训练次数**以及**hidden_size**最关键对模型效果变化最明显

# 1. 数据预处理

将需要的数据进行预处理，比如日期格式转换之类的：

```python
df = pd.read_csv('NVDA.csv', parse_dates=["Date"])
plt.figure(figsize=(24, 4))
plt.plot(df.Date, df.Close)
```

![image](assets/image-20250909100648-ywzauxz.png)

# 2. 归一化处理

为了方便LSTM处理，需要对数据进行归一化处理，也就是江跨度无论多大的数据列表都转换为0-1之间的值

```python
from sklearn.preprocessing import MinMaxScaler

scaler = MinMaxScaler()
scaled_data = scaler.fit_transform(df.Close.values.reshape(-1, 1))
```

**df.Close.values.reshape(-1, 1)** 是将数据转换为一个n行1列的数据，方便归一化处理

# 3. 创建训练数据

使用滑动窗口算法进行训练数据的预测（前30天的数据-当天的数据）

```python
X,y = [],[]
window_size = 30
for i in range(len(scaled_data) - window_size):
    X.append(scaled_data[i:i+window_size])
    y.append(scaled_data[i+window_size])
X = torch.FloatTensor(X)
y = torch.FloatTensor(y)
```

# 4. 定义模型准备训练

定义训练模型需要的模型、误差函数、优化函数

```python
class LSTMModel(torch.nn.Module):
    def __init__(self):
        super().__init__()
        self.lstm = torch.nn.LSTM(input_size=1, hidden_size=50, batch_first=True)
        self.linear = torch.nn.Linear(50, 1)
    def forward(self, f):
        out, _ = self.lstm(f)
        v = self.linear(out[:,-1,:])
        return torch.nn.functional.relu(v)
model = LSTMModel()
loss_fun = torch.nn.MSELoss()
optimizer = torch.optim.Adam(model.parameters(), lr=0.01)
```

定义的模型init函数中，有两个属性：`lstm`、`linear`。

- lstm

  - input_size制定了输入参数的特征数量，这里就是1
  - hidden_size可以理解为输出的特征数量
  - batch_first一般都指定True
- linear

  - 第一个参数是输入数据的特征数量，根据hidden_size来
  - 第二个参数是输出数据的特征数量，一般为1
- forward

  - out取得到的模型所有输出数据
  - out[:, -1, :]指的是输出数据的最后一个数据（也就是预测的数据）

- model：模型
- loss_fun：损失函数
- optimizer：优化函数

  - lr指训练步长、一般为0.01

# 5. 训练模型

训练100次模型，并输出每次的误差

```python
for i in range(100):
    loss = loss_fun(model(X), y)
    optimizer.zero_grad()
    loss.backward()
    optimizer.step()
    print(f'times: {i}, loss: {loss.item():.4f}'
```

# 6. 预测数据

预测数据集未来30天的数据

```python
pred = []
temp = torch.FloatTensor(scaled_data[-30:]).unsqueeze(0)
for _ in range(30):
    next_pred = model(temp)
    pred.append(next_pred.item())
    temp = torch.cat([temp[:,1:,:],next_pred.unsqueeze(1)], dim=1)
actual = scaler.inverse_transform(np.array(pred).reshape(-1,1))
dates = pd.date_range(df.Date.iloc[-1], periods=30).shift(1)
```

-  **[temp[:,1:,:],next_pred.unsqueeze(1)]** 表示将预测所需数据加入刚刚预测出来的数据，减去一个最老的数据
- **np.array(pred).reshape(-1,1)** 表示转换为n行1列的数据，方便**逆向归一化**处理
- **pd.date_range(df.Date.iloc[-1], periods=30).shift(1)** 取得未来30天的日期下标

# 7. 绘制预测数据

```python
plt.figure(figsize=(24, 4))
plt.plot(df.Date[-60:], df.Close[-60:])
plt.plot(dates, actual)
```

![image](assets/image-20250909102041-xup5ayu.png)

# EX. 多维度特征训练

多特征主要注意以下几点：

- 多训练，1000次以上loss会比较乐观
- lr配置的小一点，比如0.001
- hidden根据特征数量也弄多一点
- 注意特征数量，弄个变量存储比较方便

首先变化的就是归一化处理部分，需要将多个特征传进去并保存特征数量：

```python
scaler = MinMaxScaler()
data = scaler.fit_transform(df[["SALES",'IS_WEEKEND','IS_HOLIDAY','IS_FESTIVE_DATE','IS_PRE_FESTIVE_DATE','IS_AFTER_FESTIVE_DATE','IS_PEOPLE_WEEK_PAYMENT','IS_LOW_SEASON','AMOUNT_OTHER_OPENED_RESTAURANTS','WEATHER_PRECIPITATION','WEATHER_TEMPERATURE','WEATHER_HUMIDITY']])
feature_size = data.shape[1]
```

- feature_size 就是保存的特征

然后使用滑动窗口创建训练数据这一块不用改，模型创建的地方改一下：

```python
class LSTM(torch.nn.Module):
    def __init__(self):
        super().__init__()
        self.lstm = torch.nn.LSTM(feature_size,200,batch_first=True)
        self.linear = torch.nn.Linear(200,feature_size)

    def forward(self, f):
        out, _ = self.lstm(f)
        v = self.linear(out[:,-1,:])
        return torch.nn.functional.relu(v)
model = LSTM()
lf = torch.nn.MSELoss()
optimizer = torch.optim.Adam(model.parameters(), 0.001)
```

- hidden_size 设置了200，比较大
- lr 设置了0.001，比较小

训练的部分，增加次数：

```python
for i in range(1000):
    loss = lf(model(x), y)
    optimizer.zero_grad()
    loss.backward()
    optimizer.step()
    print(f"counts: {i}, loss: {loss.item():.5f}")
```

预测部分，比较重要。修改了反归一化以及数据加载的部分

```python
pred = []
temp = torch.FloatTensor(data[-30:]).unsqueeze(0)
for i in range(30):
    v = model(temp)
    pred.append(v.squeeze(0).tolist())
    temp = torch.cat([temp[:, 1:, :], v.unsqueeze(0)], dim=1)

actual = scaler.inverse_transform(np.array(pred).reshape(-1, feature_size))
dates = pd.date_range(df.DATE.iloc[-1], periods=30).shift(1)
```

最后的绘图部分，获取actual中的一列（其他列都是非主要的特征），作为数据：

```python
plt.figure(figsize=(24, 4))
plt.plot(df.DATE, df.SALES)
plt.plot(dates, actual[:, 0])
```

![image](assets/image-20250914230955-qv1nmrk.png)

‍
