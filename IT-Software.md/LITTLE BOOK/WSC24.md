# WSC24

# Session5

生成数据

**string.Join**

```C#
var rand = new Random();
var items = db.Customers.ToList().Select(a => new LoyaltyProgram
{
    CustomerId = a.CustomerId,
    Points = 0,
    MembershipTier = "Basic"
}).ToList();
foreach (var item in items.OrderBy(a => Guid.NewGuid()).Take(250))
{
    item.Points = rand.Next(50, 1500);
}
db.LoyaltyPrograms.AddRange(items);

var ps = new List<Promotion>();
for (int i = 0; i < 10; i++)
{
    var r = (int)(rand.NextDouble() * 100000);
    var start = DateTime.Now.AddDays(r % 2);
    var promotion = new Promotion
    {
        PromotionName = $"Promotion {i}",
        DiscountType = r % 2 == 1 ? "FixedAmount" : "Percentage",
        DiscountValue = r % 90,
        StartDate = start,
        EndDate = start.AddDays(r % 4 + 3),
        Priority = r % 5,
        ApplicableProducts = string.Join(",", db.Products.OrderBy(a => Guid.NewGuid()).Select(a => a.ProductId).Take(r % 5 + 1))
    };
    ps.Add(promotion);
}
db.Promotions.AddRange(ps);
db.SaveChanges();
```

## 促销活动多窗体交互，复杂流程设计

一般使用Tablayout实现，方便数据共享

![image](assets/image-20250910150711-gixg1gi.png)![image](assets/image-20250910150716-suydhk9.png)​

在最外层列表就开始使用TransactionScope

![image](assets/image-20250910151607-hovoyrh.png)​

添加/修改页面注意如下位置：

![image](assets/image-20250910151716-dx18zi3.png)​

冲突处理部分：

![image](assets/image-20250910151757-7ag6sl3.png)![image](assets/image-20250910152022-oco7jl1.png)![image](assets/image-20250910152038-rpkfefd.png)

‍
