# Calc

# <span id="20250320121949-qwoym3m" style="display: none;"></span>案例：拆分一对多对多复杂表结构

本题的特殊之处在于ID的连续自增，如果ID不是连续自增的话，使用这个方法可能不好用

实例数据：[ImportData.xlsx](assets/ImportData-20250320123620-vtmuenl.xlsx)中的**Recipes**表

![image](assets/image-20250320123603-5uuhcge.png)​

首先来分析一下上面的数据，有几个关键的点：

- 每一个Dish（Dish Id）对应一个或多个Process
- 每一个Porcess对应一个或多个Ingredient

> 比如：Dish Id为1的Process有3条，我们看其中的第三条可以发现它又包含了3个Ingredient

我们可以得出一个结论：这张表我们可以分成两张小的表，分别是**DishProcesses**（菜品步骤）、**ProcessIngrdients**（步骤所需的原料）

第一步，先复制这张Sheet，然后取消组合的单元格和单元格格式：

![image](assets/image-20250320125115-vd9exz7.png)​

![image](assets/image-20250320125138-skwetut.png)​

## ProcessIngredients

我们从粒度最细的一张表开始

> 可以理解为这张表不会再延伸出别的关系了。打个比方就是**ProcessIngrdients**（步骤所需原料）不会再有一张**IngredientProviders**（原料供应商）表了

首先在空的一列的第一行输入[COUNTA](软件&平台使用/EXCEL%20&%20Calc.md#20250320124320-69bxyml)公式：`=COUNTA(C2:$C$2)`​

- ​`C2`对应的是Time列的第二行
- ​`$C$2`表示在单元格向下拖动的时候保持这个单元格不变

![image](assets/image-20250320125545-jb4pqbd.png)​

输入完毕后按回车，然后让单元格填充

![image](assets/image-20250320125710-0vphcb2.png)​

我们可以看到，这个新的列就是原料对应的步骤ID（虽然我们还没有填充步骤ID），我们可以把这个列命名为Process Id

然后再起一个新列ProcessIngredient Id，填充自增ID

![image](assets/image-20250320125951-swron2f.png)​

我们可以看到，红框部分就可以作为一张完整的表了

处理完毕后我们将红框部分放到其他的地方（新Sheet），我们开始处理DishProcess表

> 表的移动记得使用仅文本黏贴

## DishProcess

![image](assets/image-20250320130209-0k2vi0y.png)​

首先我们要删除空行。选中所有列，然后使用菜单栏中Data -> Auto Filter功能（Control+Shift+L）。然后选中Time列，筛选空行

![image](assets/image-20250320130450-sl3z6l1.png)​

![image](assets/image-20250320130514-wx1dggt.png)​

然后选中所有空行，右键左侧区域，删除空行：

![image](assets/image-20250320130615-xw9835t.png)​

然后再次点击Data -> Auto Filter功能（Control+Shift+L），关闭筛选，我们就可以看到正常的数据了：

![image](assets/image-20250320130711-8e87841.png)​

然后起一个新列Dish Id（**不要管已经存在的这个Dish Id**），继续使用[COUNTA](软件&平台使用/EXCEL%20&%20Calc.md#20250320124320-69bxyml)进行处理。这里的公式是`=COUNTA(A2,$A$2)`​

![image](assets/image-20250320130851-v351nlq.png)​

然后在起一行新列DishProcess Id，填充自增ID：

![image](assets/image-20250320131049-nf1ml8f.png)​

可以看到红框部分已经变成正常的表了

# <span id="20250320124231-1240yhp" style="display: none;"></span>案例：外键关联

实例数据：[ImportData.xlsx](assets/ImportData-20250320123620-vtmuenl.xlsx)中的**Dishes,Categories**表

本题的需求是将Dishes表中的Category列填充为对应的ID（在Categories表中）

Dishes：

![image](assets/image-20250320131629-ii9hc73.png)​

Categories：

![image](assets/image-20250320131645-wk5u4ly.png)​

## Categories

起一列作为Category Id，Id自增：

![image](assets/image-20250320131744-7rs4a67.png)​

然后复制并以仅文本方式黏贴到Dishes表中，在Dishes表中另起一列，在第一行输入[VLOOKUP](软件&平台使用/EXCEL%20&%20Calc.md#20250320124345-vyjjzf6)公式：`=VLOOKUP(D2,$K$2:$M$11,3,FALSE)`​

如果发现出来的结果有什么美金符号这种，就修改格式为数字

![image](assets/image-20250320132127-cfgl76m.png)​

![image](assets/image-20250320132218-3caboe3.png)​

![image](assets/image-20250320132245-txmnybj.png)​

然后将新列仅文本替换旧列

![image](assets/image-20250320132309-z5t707x.png)​

# 案例：cents、$ 单位转化计算

实例数据：[ImportData.xlsx](assets/ImportData-20250320123620-vtmuenl.xlsx)中的**Ingredients**表

本题的需求是将`Price per Unit`的数据去掉单位后统一：`cents`去掉除100，`$`去掉

![image](assets/image-20250515200239-xy4bo0m.png)​

首先使用`Ctrl+H`对单元格进行替换，将`cents`替换为`/100`，将`$`替换为空

![image](assets/image-20250515200459-gloo4qa.png)​

替换结果：

![image](assets/image-20250515200531-3to3zl6.png)​

然后再在转化后的值前面加上一个等于号，使用字符串拼接公式`CONCAT("=", B2)`拼接

![image](assets/image-20250515200933-8d22kax.png)​

最后选中列的情况下进入到`Data` -> `Text to Column`点击`OK`就可以了

![image](assets/image-20250515201048-tp9h9k9.png)​
