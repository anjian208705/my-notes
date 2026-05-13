# PYTHON

时间序列绘图，先把序列的时间下标格式转换为datetime类型，这样绘图引擎会自动优化底部索引，使其不会重叠

​`booking = booking.dropna(subset=['BookingID'])`​

​`booking.RefundDate = booking.RefundDate.apply(lambda x: x+pd.to_timedelta(random.randint(3600*9,3600*15), unit='second'))`​

​`pd.to_numeric(item.NumberOfBeds, errors='coerce').apply(abs).fillna(0).astype(int)`​

​`BookingDate.dt.strftime("%Y-%m")`​

sale.groupby("month", as_index=False).agg({  
    'AmountPaid': ['sum','mean'],  
    "ID": "count"  
})

​`sale.merge(detail, left_on="ID", right_on='BookingID').merge(price, left_on="ItemPriceID", right_on="ID")`​

​`pd.cut(user.age, [17,24,34,44,np.inf], labels=['18-24','25-34','35-44','45+'])`​

import seaborn as sns  
plt.figure(figsize=(16,4))  
**sns.barplot(grouped, x="FamilyCount", y="BID", hue="ItemType")**   
plt.ylabel("Count")

```python
class LSTM(torch.nn.Module):
    def __init__(self):
        super().__init__()
        self.lstm = torch.nn.LSTM(feature_size,100,batch_first=True)
        self.linear = torch.nn.Linear(100,feature_size)
    def forward(self, f):
        out, _ = self.lstm(f)
        v = self.linear(out[:,-1,:])
        return torch.nn.functional.relu(v)
```

```python
pred = []
temp = torch.FloatTensor(data[-60:-30]).unsqueeze(0)
for i in range(30):
    pv = model(temp)
    pred.append(pv.squeeze(1).tolist())
    temp = torch.cat([temp[:,1:,:], pv.unsqueeze(1)], dim=1)
actual = scaler.inverse_transform(np.array(pred).reshape(-1,feature_size))[:, 0]
dates = pd.date_range(grouped.BookingDate.iloc[-31],periods=30).shift(1)

MAE = np.mean(abs(actual-grouped.AmountPaid[-30:]))
MEAN = np.mean(grouped.AmountPaid)
```

```python
pred = []
temp = torch.FloatTensor(data[-30:]).unsqueeze(0)
for i in range(30):
    pv = model(temp)
    pred.append(pv.squeeze(1).tolist())
    temp = torch.cat([temp[:,1:,:], pv.unsqueeze(1)], dim=1)
actual = scaler.inverse_transform(np.array(pred).reshape(-1,feature_size))[:, 0]
dates = pd.date_range(grouped.BookingDate.iloc[-1],periods=30).shift(1)
plt.figure(figsize=(16,4))
plt.plot(grouped.BookingDate, grouped.AmountPaid)
plt.plot(dates, actual)
```

df = pd.DataFrame({  
    "user_id": rate.UserID,  
    "cltv": np.round(rate['rate'] * mean['mean'] * 36, 2)  
})
