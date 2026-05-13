# 			Matplotlib笔记（对照chart）

## 核心结论（写在笔记最上面）

- **整个 `matplotlib.pyplot`（简写 `plt`） ≈ 一个 WinForm `Chart` 控件**
- 用法逻辑几乎一样：**创建画布 → 加数据 → 设置样式 → 保存 / 显示**
- 只是**函数名 / 参数名不同**，思维完全通用

## 核心对象对照（必记）

| 概念            | WinForm              | Matplotlib                           |
| :-------------- | :------------------- | :----------------------------------- |
| 图表控件本身    | `Chart`              | `matplotlib.pyplot` / `plt`          |
| 绘图区域 / 画布 | `ChartArea`          | `plt.figure()`                       |
| 数据系列        | `Series`             | `plt.plot()` / `bar()` / `boxplot()` |
| 数据源          | `Points.DataBindY()` | 列表 / `df["列名"]`                  |
| 图表标题        | `chart.Titles`       | `plt.title()`                        |
| X 轴标题        | `AxisX.Title`        | `plt.xlabel()`                       |
| Y 轴标题        | `AxisY.Title`        | `plt.ylabel()`                       |
| 保存图片        | `SaveImage()`        | `plt.savefig()`                      |

**核心：plt ≈ Chart 控件**

1. **创建画布**
   - Chart：`new ChartArea()`
   - plt：`plt.figure(figsize=(12,6))`
2. **添加数据系列**
   - Chart：`Series` + `ChartType`
   - plt：`plt.plot()` / `bar()` / `boxplot()`
3. **绑定数据**
   - Chart：`Points.DataBindY(列表)`
   - plt：直接传列表 / `df["列名"]`
4. **标题 & 坐标轴**
   - 标题：`plt.title()`
   - X 轴：`plt.xlabel()`
   - Y 轴：`plt.ylabel()`
5. **保存图片**
   - Chart：`SaveImage()`
   - plt：`plt.savefig(路径, dpi=300)`

## 常用图表类型 + 完整参数

### 折线图 plt.plot ()

```python
plt.plot(
    x,                  # X 轴数据
    y,                  # Y 轴数据
    color='blue',       # 线条颜色
    linestyle='-',      # 线型：'-', '--', '-.', ':'
    linewidth=2,        # 线宽
    marker='o',         # 点样式：o, s, *, ^, D, +
    markersize=6,       # 点大小
    markerfacecolor='white',  # 点填充色
    markeredgecolor='black',  # 点边框色
    label='折线',       # 图例名称
    alpha=0.8           # 透明度
)
```

###  垂直柱状图 `plt.bar()`

```python
plt.bar(
    x,                  # X轴位置/类别
    height,             # 柱子高度（Y值）
    width=0.6,          # 柱子宽度（0~1）
    color='skyblue',    # 填充色
    edgecolor='black',  # 边框色
    linewidth=1,        # 边框宽度
    label='垂直柱状图',
    alpha=0.9,
    align='center'      # 对齐方式：center/edge
)
```

### 水平柱状图 plt.barh ()

```python
plt.barh(
    y,                  # Y轴位置/类别
    width,              # 条形长度（X值）
    height=0.6,         # 条形高度
    color='lightgreen',
    edgecolor='black',
    label='水平柱状图',
    alpha=0.9
)
```

### 箱线图 plt.boxplot ()

```python
plt.boxplot(
    x,                  # 数据集：[[组1数据], [组2数据], ...]
    labels=['1月','2月','3月'],  # 每组标签
    patch_artist=True,  # 必须开启才能填充箱体颜色
    medianprops={'color':'orange', 'linewidth':2},  # 中位数线样式
    boxprops={'facecolor':'lightblue'},  # 箱体填充色
    whiskerprops={'color':'black'},      # 须线样式
    capprops={'color':'black'},          # 须线两端横线样式
    showmeans=False,     # 是否显示均值点
    meanprops={'marker':'o','markerfacecolor':'red'}  # 均值点样式
    vert=True,         # 垂直/水平箱线：True垂直，False水平
)
```

### 散点图 plt.scatter ()

```python
plt.scatter(
    x, y,
    s=30,           # 点大小
    c='red',        # 点颜色
    marker='o',     # 点形状
    alpha=0.7,      # 透明度
    edgecolors='black',  # 点边框色
    linewidths=1,   # 边框宽度
    label='散点图'
)
```

### 饼图 / 双层环形饼图 `plt.pie()`

#### 基础饼图

```python
plt.pie(
    x,                  # 数值列表
    labels=['类别A','类别B','类别C'],  # 类别标签
    autopct='%.1f%%',   # 百分比显示格式
    colors=['#ff9999','#66b3ff','#99ff99'],  # 颜色列表
    startangle=90,      # 起始角度（默认0°在x轴正方向）
    explode=(0.05,0,0), # 突出某一块（元组，长度同x）
    shadow=True,        # 阴影效果
    textprops={'fontsize':12}  # 文字样式
    labeldistance = 0.8  #→ 定位（把标签拉进环里）
	rotatelabels = True  #→ 旋转（让文字顺着环显示）
)
```

#### 双层环形饼图（嵌套饼图）

```python
# 内层数据
inner = [30, 40, 30]
# 外层数据
outer = [15,15,20,20,15,15]

# 画内层饼图（半径小）
plt.pie(inner, radius=1, wedgeprops=dict(width=0.3, edgecolor='w'))
# 画外层饼图（半径大）
plt.pie(outer, radius=1.3, wedgeprops=dict(width=0.3, edgecolor='w'))
plt.axis('equal')  # 保证圆形
```

### 直方图 plt.hist ()

```python
plt.hist(
    x,                  # 原始数据
    bins=20,            # 柱子数量/区间
    color='purple',     # 填充色
    alpha=0.6,          # 透明度
    edgecolor='black',  # 边框色
    linewidth=1,        # 边框宽度
    label='直方图',     # 图例
    density=False       # 是否转为概率密度
)
```

### 面积图 plt.fill_between ()

```python
plt.fill_between(
    x,                  # X轴数据序列
    y,                  # Y轴数据序列（填充到y=0）
    y2=0,               # 填充的下限（默认0，可改为其他数组）
    where=None,         # 条件填充，满足条件才填充
    color='pink',       # 填充区域颜色
    alpha=0.4,          # 透明度
    label='面积图'      # 图例名称
)
```

###  误差棒图 `plt.errorbar()`

```python
plt.errorbar(
    x,                  # X轴数据
    y,                  # Y轴数据
    yerr=None,          # Y轴误差值（上下误差）
    xerr=None,          # X轴误差值（左右误差）
    fmt='o',            # 数据点样式（如o, ^, -, --）
    capsize=4,          # 误差线两端短横线长度
    color='blue',       # 数据点与连线颜色
    ecolor='black',     # 误差线本身颜色
    elinewidth=1,       # 误差线宽度
    capthick=1,         # 误差线端点横线粗细
    label='误差棒图'    # 图例名称
)
```

### 哑铃图（横向对比）

```python
import matplotlib.pyplot as plt
import numpy as np

y = np.arange(5)                # 类别在Y轴上的位置
x1 = [10, 15, 12, 18, 9]        # 每个类别左端点数值
x2 = [25, 22, 30, 20, 28]       # 每个类别右端点数值

# 画类别之间的水平连接线
plt.hlines(
    y=y,                # 水平线Y轴位置
    xmin=x1,            # 线段起点X值
    xmax=x2,            # 线段终点X值
    color='gray',       # 连接线颜色
    linewidth=2         # 连接线宽度
)
# 画左端点（起点）
plt.scatter(
    x1,                 # 起点X坐标
    y,                  # 起点Y坐标
    color='blue',       # 点颜色
    s=50,               # 点大小
    label='起点'        # 图例
)
# 画右端点（终点）
plt.scatter(
    x2,                 # 终点X坐标
    y,                  # 终点Y坐标
    color='red',        # 点颜色
    s=50,               # 点大小
    label='终点'        # 图例
)
plt.yticks(y, ['类别1','类别2','类别3','类别4','类别5'])  # Y轴刻度替换为类别名称
plt.xlabel('数值')                                  # X轴标签
plt.legend()                                        # 显示图例
```

### 3D 体素热力图 `voxels`（3D 可视化）

```python
from mpl_toolkits.mplot3d import Axes3D
import numpy as np

# 生成3D布尔数据（True表示显示体素，False不显示）
voxels = np.zeros((10,10,10), dtype=bool)
voxels[2:8,2:8,2:8] = True  # 中间区域设为显示

# 为每个体素指定颜色
colors = np.empty(voxels.shape, dtype=object)
colors[voxels] = 'lightblue'  # 显示的体素设为浅蓝色

fig = plt.figure()                        # 创建画布
ax = fig.add_subplot(projection='3d')     # 添加3D子图
ax.voxels(
    voxels,                 # 3D体素数据（布尔矩阵）
    facecolors=colors,      # 体素表面颜色
    edgecolor='k'           # 体素边框颜色（k=black）
)
ax.set_title('3D体素热力图')  # 子图标题
```

### 象限图（四象限分析图）

```python
# 绘制水平中线（Y=0）
plt.axhline(
    y=0,                # 水平线位置
    color='gray',       # 线条颜色
    linestyle='--'      # 线型（虚线）
)
# 绘制垂直中线（X=0）
plt.axvline(
    x=0,                # 垂直线位置
    color='gray',       # 线条颜色
    linestyle='--'      # 线型（虚线）
)

# 散点数据
x = [1, -2, 3, -1, 2]
y = [2, -1, -3, 4, -2]
plt.scatter(
    x, y,               # 散点坐标
    c='blue',           # 点颜色
    s=60                # 点大小
)

# 在对应位置添加象限文字标注
plt.text(3, 3, '第一象限', fontsize=12)
plt.text(-3, 3, '第二象限', fontsize=12)
plt.text(-3, -3, '第三象限', fontsize=12)
plt.text(3, -3, '第四象限', fontsize=12)

plt.xlabel('维度1')     # X轴标签
plt.ylabel('维度2')     # Y轴标签
plt.title('象限图')     # 图表标题
```

### 堆叠柱状图

```python
x = [1,2,3,4,5]                 # X轴位置
data1 = [10, 15, 12, 18, 9]     # 第一层柱子高度
data2 = [5, 8, 6, 10, 7]        # 第二层柱子高度

# 绘制下层柱状图
plt.bar(
    x,                  # X轴位置
    data1,              # 柱子高度
    color='red',        # 颜色
    label='系列1'       # 图例
)
# 绘制上层柱状图（bottom=data1 表示堆叠在data1上方）
plt.bar(
    x,                  # X轴位置
    data2,              # 柱子高度
    bottom=data1,       # 堆叠基准（下层数据）
    color='blue',       # 颜色
    label='系列2'       # 图例
)
plt.legend()            # 显示图例
```

## 通用样式设置（所有图表通用）

```python
# ====================== 【完整版】通用样式设置（无遗漏）======================
plt.title("图表标题", fontsize=16, fontweight="bold", pad=20, loc="center")  # 标题：大小、加粗、间距、居中/左/右
plt.xlabel("X轴名称", fontsize=12, fontweight="bold", labelpad=8)            # X轴标签：大小、加粗、与轴线间距
plt.ylabel("Y轴名称", fontsize=12, fontweight="bold", labelpad=8)            # Y轴标签：大小、加粗、与轴线间距

plt.xticks(fontsize=10, rotation=45)         # X轴刻度文字大小 + 旋转（防重叠）
plt.yticks(fontsize=10)                     # Y轴刻度文字大小

plt.xlim(x_min, x_max)                      # X轴数值范围（自动则注释此行）
plt.ylim(y_min, y_max)                      # Y轴数值范围（自动则注释此行）

plt.grid(True, linestyle="--", alpha=0.5, axis="both")  # 网格：虚线、透明度、axis=x/y/both

plt.legend(loc="best", frameon=True, shadow=False, fontsize=10)  # 图例：自动最佳位置、边框、阴影、大小

plt.tight_layout()                          # 自动紧凑布局（防止标签被截断）
plt.savefig("图表.png", bbox_inches="tight", dpi=300)  # 高清300dpi保存，裁剪多余白边
plt.close()                                 # 关闭画布，释放内存
```

