# 			winform-chart控件的使用

## 所有图标通用常用属性：

| 属性 / 代码                | 作用                                    |
| -------------------------- | --------------------------------------- |
| `chart.ChartAreas.Clear()` | 清空图表区域，防止旧配置干扰            |
| `chart.Series.Clear()`     | 清空数据系列，避免重复画图              |
| `chart.Titles.Add("标题")` | 添加图表标题                            |
| `chart.Titles[0].Font`     | 设置标题字体大小                        |
| `series.Points.AddXY(x,y)` | 添加数据点（X = 名称 / 分类，Y = 数值） |
| `series.XValueType`        | 设置 X 轴类型（字符串 / 时间）          |
| `series.YValueType`        | 设置 Y 轴类型（整数 / 小数）            |
| `IsValueShownAsLabel`      | 是否显示数据上方的标签                  |
| chartArea.AxisX.Interval   | x轴数据间隔，防止数据太多x轴显示异常    |
| chartArea.AxisY.Minimum    | y轴最小值                               |
| series.IsValueShownAsLabel | 在数据点上方显示数值标签                |

## 柱状图：

| 属性 / 代码                    | 作用                   |
| ------------------------------ | ---------------------- |
| `ChartType = Column`           | 设置为柱状图           |
| `AxisX.Enabled = True`         | 必须开启 X 轴          |
| `AxisY.Enabled = True`         | 必须开启 Y 轴          |
| `AxisX.LabelStyle.Angle = -45` | X 轴文字倾斜，防止重叠 |
| `Label = "#VALY"`              | 柱子顶部显示具体数值   |
| `AxisX.Interval = 1`           | 显示所有 X 轴标签      |
| `AxisY.Minimum = 0`            | Y 轴最小值从 0 开始    |

```c#
// ===================== 1. 图表基础重置（必写，避免配置冲突） =====================
chart.ChartAreas.Clear();    
chart.Series.Clear();       
chart.Titles.Clear();        
chart.Legends.Clear();       

// ===================== 2. 图表区域（ChartArea）配置（控制坐标轴/网格） =====================
ChartArea chartArea = new ChartArea("ColumnChartArea"); // 命名便于后续定位

// ✅ 坐标轴核心
chartArea.AxisX.Enabled = AxisEnabled.True;             // 开启X轴（柱状图必须开启，否则不显示分类）
chartArea.AxisY.Enabled = AxisEnabled.True;             // 开启Y轴（显示数值刻度）
chartArea.AxisX.MajorGrid.Enabled = false;              // 隐藏X轴网格线（美观）
chartArea.AxisY.MajorGrid.Enabled = true;               // 显示Y轴网格线（便于看数值）

// ✅ X轴标签（分类名）优化
chartArea.AxisX.LabelStyle.Angle = -45;                 // 标签倾斜45度（避免文字重叠）
chartArea.AxisX.LabelStyle.Interval = 1;                // 显示所有X轴标签（默认1，0=隐藏，2=隔一个显示）
chartArea.AxisX.LabelStyle.Font = new Font("宋体", 9F);  // 标签字体/大小
chartArea.AxisX.LabelStyle.ForeColor = Color.Black;      // 标签文字颜色

// ✅ 坐标轴标题
chartArea.AxisX.Title = "物料名称";                      // X轴标题（分类维度）
chartArea.AxisY.Title = "库存数量";                      // Y轴标题（数值维度）
chartArea.AxisX.TitleFont = new Font("宋体", 10F, FontStyle.Bold); // 标题字体

// ✅ 坐标轴数值范围（可选，固定刻度）
chartArea.AxisY.Minimum = 0;                            // Y轴最小值（避免负数）
chartArea.AxisY.Maximum = 1000;                         // Y轴最大值（按需设置）
chartArea.AxisY.Interval = 100;                         // Y轴刻度间隔（每100显示一个刻度）

// ===================== 3. 数据系列（Series）配置（控制柱子样式/数值） =====================
Series series = new Series("columnSeries")
{
    // ✅ 核心类型
    ChartType = SeriesChartType.Column,                 // 图表类型：柱状图（Column）/堆叠柱状图（StackedColumn）
    
    // ✅ 数值标签
    IsValueShownAsLabel = true,                         // 显示柱子顶部数值标签
    Label = "#VALY",                                    // 标签内容：#VALY=Y轴数值，#VALX=X轴分类名
    LabelFont = new Font("宋体", 8F),                   // 标签字体
    LabelForeColor = Color.Red,                         // 标签文字颜色
    LabelFormat = "N0",                                 // 数值格式：N0=无小数，N2=2位小数
    
    // ✅ 柱子样式
    Color = Color.LightBlue,                            // 柱子默认颜色（可给单个柱子单独设色）
    BorderWidth = 1,                                    // 柱子边框宽度
    BorderColor = Color.Black,                          // 柱子边框颜色
    ["PointWidth"] = "0.8",                             // 柱子宽度（0-1，1=占满刻度，0.8=留间隙）
    
    // ✅ 数据类型（避免X轴显示数字而非分类名）
    XValueType = ChartValueType.String,                 // X轴为字符串类型（分类名）
    YValueType = ChartValueType.Int32,                  // Y轴为整数类型（数值）
};

// ===================== 4. 标题（Title）配置 =====================
chart.Titles.Add("MaterialTypes Stock");                // 添加图表主标题
chart.Titles[0].Font = new Font("宋体", 18F);           // 标题字体/大小
chart.Titles[0].Alignment = ContentAlignment.TopCenter; // 标题居中显示
chart.Titles[0].ForeColor = Color.DarkBlue;             // 标题文字颜色

// ===================== 5. 最终添加配置 =====================
chart.ChartAreas.Add(chartArea);    // 将图表区域添加到Chart
chart.Series.Add(series);           // 将数据系列添加到Chart
```

## 饼图：

| 属性 / 代码               | 作用                          |
| ------------------------- | ----------------------------- |
| `ChartType = Pie`         | 设置为饼图                    |
| `AxisX.Enabled = False`   | 关闭 X 轴（饼图不需要坐标轴） |
| `AxisY.Enabled = False`   | 关闭 Y 轴                     |
| `Label = "#PERCENT{P2}"`  | 扇区上显示百分比（2 位小数）  |
| `LegendText = "#VALX"`    | 图例显示分类名称              |
| `legend.Docking = Bottom` | 图例放在图表下方              |
| `series.Legend`           | 把系列绑定到图例              |

```c#
// ===================== 1. 图表基础重置（必写，避免配置冲突） =====================
chart.ChartAreas.Clear();    
chart.Series.Clear();        
chart.Legends.Clear();      
chart.Titles.Clear();        

// ===================== 2. 图表区域（ChartArea）配置（饼图专用） =====================
ChartArea chartArea = new ChartArea("PieChartArea"); // 命名便于后续定位

// ✅ 核心：饼图无需坐标轴，必须隐藏
chartArea.AxisX.Enabled = AxisEnabled.False;         // 关闭X轴（饼图不需要坐标轴）
chartArea.AxisY.Enabled = AxisEnabled.False;         // 关闭Y轴（避免显示多余刻度）

// ✅ 饼图3D效果（可选，提升视觉）
chartArea.Area3DStyle.Enable3D = true;               // 开启3D效果
chartArea.Area3DStyle.Inclination = 15;              // 3D倾斜角度（0-90，越小越扁平）
chartArea.Area3DStyle.Rotation = 10;                 // 3D旋转角度（调整饼图朝向）

// ✅ 饼图空白间隙（可选，扇区间留缝）
chartArea.Position.Auto = true;                      // 自动适配图表区域大小
chartArea["PieDrawingStyle"] = "SoftEdge";           // 饼图边缘样式：SoftEdge=柔边，Default=硬边

// ===================== 3. 数据系列（Series）配置（饼图核心） =====================
Series series = new Series("PitSeries")
{
    // ✅ 核心类型
    ChartType = SeriesChartType.Pie,                 // 图表类型：普通饼图（Pie）/环形图（Doughnut）
    
    // ✅ 扇区标签（百分比/分类名）
    IsValueShownAsLabel = true,                      // 显示扇区标签（必开，否则无百分比）
    Label = "#PERCENT{P2}",                          // 标签内容：
                                                     // #PERCENT{P2}=百分比（保留2位小数）
                                                     // #VALX=分类名，#VALY=数值
                                                     // 组合示例："#VALX (#PERCENT{P2})"
    LabelFont = new Font("宋体", 9F),                // 标签字体/大小
    LabelForeColor = Color.Black,                    // 标签文字颜色
    ["PieLabelStyle"] = "Outside",                   // 标签位置：Outside=扇区外侧（推荐），Inside=扇区内
    ["PieLineColor"] = Color.Gray.ToString(),        // 标签与扇区的连接线颜色（外侧标签必配）
    
    // ✅ 图例关联（关键：让图例显示分类名）
    LegendText = "#VALX",                            // 图例显示内容：#VALX=分类名（核心）
    Legend = "legend",                               // 绑定到指定图例（需和下方图例名称一致）
    
    // ✅ 扇区样式
    ["PieExplode"] = "5",                            // 扇区分离距离（数值越大越突出，0=无分离）
    Color = Color.LightGray,                         // 扇区默认颜色（可给单个扇区单独设色）
};

// ===================== 4. 图例（Legend）配置（饼图核心） =====================
Legend legend = new Legend("legend");                // 图例命名（需和series.Legend一致）
legend.Docking = Docking.Bottom;                     // 图例位置：Bottom=饼图下方（常用）、Right=右侧
legend.Alignment = StringAlignment.Center;           // 图例项居中排列（美观）
legend.Font = new Font("宋体", 9F);                  // 图例文字字体/大小
legend.ForeColor = Color.DarkGray;                   // 图例文字颜色
legend.Title = "物料分类";                            // 图例标题（可选，标注图例含义）
legend.TitleFont = new Font("宋体", 10F, FontStyle.Bold); // 图例标题样式
chart.Legends.Add(legend);                           // 将图例添加到Chart

// ===================== 5. 标题（Title）配置 =====================
chart.Titles.Add("MaterialTypes Stock");             // 添加饼图主标题
chart.Titles[0].Font = new Font("宋体", 18F);        // 标题字体/大小
chart.Titles[0].Alignment = ContentAlignment.TopCenter; // 标题居中显示
chart.Titles[0].ForeColor = Color.Black;             // 标题文字颜色

// ===================== 6. 最终添加配置 =====================
chart.ChartAreas.Add(chartArea);    // 将图表区域添加到Chart
chart.Series.Add(series);           // 将数据系列添加到Chart

// ===================== 7. 数据绑定（你的业务逻辑） =====================
MaterialTypes_Count(chart, "PitSeries"); // 填充饼图数据（分类名+数值）
```

## 折线图：

| 属性 / 代码        | 作用                      |
| ------------------ | ------------------------- |
| `ChartType = Line` | 设置为折线图              |
| `MarkerStyle`      | 数据点样式（圆点 / 方块） |
| `MarkerSize`       | 数据点大小                |
| `BorderWidth`      | 折线粗细                  |
| `BorderDashStyle`  | 折线样式（实线 / 虚线）   |
| `Label = "#VALY"`  | 折线上显示数值            |

```c#
// ===================== 1. 图表基础重置（必写，避免配置冲突） =====================
chart.ChartAreas.Clear();   
chart.Series.Clear();        
chart.Titles.Clear();       
chart.Legends.Clear();      

// ===================== 2. 图表区域（ChartArea）配置（折线图专用） =====================
ChartArea chartArea = new ChartArea("LineChartArea"); // 命名便于后续定位

// ✅ 核心：折线图必须开启坐标轴（核心区别于饼图）
chartArea.AxisX.Enabled = AxisEnabled.True;           // 开启X轴（时间/分类维度）
chartArea.AxisY.Enabled = AxisEnabled.True;           // 开启Y轴（数值维度）

// ✅ 网格线配置（提升可读性）
chartArea.AxisX.MajorGrid.Enabled = false;            // 隐藏X轴网格线（避免视觉杂乱）
chartArea.AxisY.MajorGrid.Enabled = true;             // 显示Y轴网格线（便于看数值）
chartArea.AxisY.MajorGrid.LineColor = Color.LightGray;// 网格线颜色（浅灰更美观）
chartArea.AxisY.MajorGrid.LineStyle = ChartDashStyle.Dash; // 网格线样式：虚线

// ✅ 坐标轴自适应（避免数据超出刻度）
chartArea.AxisX.IsMarginVisible = true;               // X轴留边（避免第一个/最后一个点贴边）
chartArea.AxisY.IsAutoRange = true;                   // Y轴自动适配数值范围
chartArea.AxisY.Minimum = 0;                          // Y轴最小值（固定为0，避免负数）

// ===================== 3. 数据系列（Series）配置（折线图核心） =====================
Series series = new Series("LineSeries")
{
    // ✅ 核心类型
    ChartType = SeriesChartType.Line,                 // 图表类型：
                                                     // Line=纯折线，Spline=平滑折线，StepLine=阶梯线
                                                     // LineMarkers=带数据点标记的折线（推荐）
    
    // ✅ 折线样式
    Color = Color.Blue,                               // 折线颜色
    BorderWidth = 2,                                  // 折线宽度（数值越大越粗）
    BorderDashStyle = ChartDashStyle.Solid,           // 折线样式：Solid=实线，Dash=虚线
    
    // ✅ 数据点标记（核心，提升辨识度）
    MarkerStyle = MarkerStyle.Circle,                 // 标记形状：Circle=圆形，Square=方形，Triangle=三角形
    MarkerSize = 6,                                   // 标记大小（数值越大越明显）
    MarkerColor = Color.Red,                          // 标记填充色
    MarkerBorderColor = Color.Black,                  // 标记边框色
    MarkerBorderWidth = 1,                            // 标记边框宽度
    
    // ✅ 数值标签（可选，显示数据点数值）
    IsValueShownAsLabel = true,                       // 显示数据点标签
    Label = "#VALY",                                  // 标签内容：#VALY=Y轴数值，#VALX=X轴维度值
    LabelFont = new Font("宋体", 8F),                 // 标签字体/大小
    LabelForeColor = Color.DarkRed,                   // 标签文字颜色
    
    // ✅ 数据类型（关键，避免X轴显示异常）
    XValueType = ChartValueType.String,               // X轴类型：String=分类，DateTime=时间（趋势图用）
    YValueType = ChartValueType.Int32,                // Y轴类型：Int32=整数，Double=小数
};

// ===================== 4. X轴精细化配置（时间/分类维度专用） =====================
// 场景1：X轴为分类（如物料名称）
chartArea.AxisX.LabelStyle.Angle = -45;               // 标签倾斜45度（避免分类名重叠）
chartArea.AxisX.LabelStyle.Font = new Font("宋体", 9F);// 标签字体
chartArea.AxisX.Interval = 1;                        // 显示所有X轴标签（0=隐藏，2=隔一个显示）

// 场景2：X轴为时间（如日期，趋势图）
// chartArea.AxisX.LabelStyle.Format = "yyyy-MM-dd";   // 时间格式
// chartArea.AxisX.IntervalType = DateTimeIntervalType.Days; // 时间间隔：天
// chartArea.AxisX.Interval = 1;                      // 每天显示一个标签

// ===================== 5. 坐标轴标题配置 =====================
chartArea.AxisX.Title = "物料名称/时间";               // X轴标题（按业务场景改）
chartArea.AxisY.Title = "库存数量";                    // Y轴标题
chartArea.AxisX.TitleFont = new Font("宋体", 10F, FontStyle.Bold); // 标题字体
chartArea.AxisY.TitleFont = new Font("宋体", 10F, FontStyle.Bold);

// ===================== 6. 标题（Title）配置 =====================
chart.Titles.Add("物料库存趋势图");                    // 折线图主标题
chart.Titles[0].Font = new Font("宋体", 18F);         // 标题字体/大小
chart.Titles[0].Alignment = ContentAlignment.TopCenter; // 标题居中
chart.Titles[0].ForeColor = Color.DarkBlue;           // 标题颜色

// ===================== 7. 图例配置（多系列折线图用） =====================
// Legend legend = new Legend("LineLegend");
// legend.Docking = Docking.Right;                    // 图例位置：右侧（多系列时清晰）
// legend.LegendStyle = LegendStyle.Column;           // 图例排列：竖排
// chart.Legends.Add(legend);
// series.Legend = "LineLegend";                      // 绑定图例
// series.LegendText = "库存数量";                     // 图例显示名称

// ===================== 8. 最终添加配置 =====================
chart.ChartAreas.Add(chartArea);    // 将图表区域添加到Chart
chart.Series.Add(series);           // 将数据系列添加到Chart

// ===================== 9. 数据绑定示例（业务逻辑） =====================
// 示例：添加数据点（X=分类/时间，Y=数值）
// series.Points.AddXY("2026-03-01", 100);
// series.Points.AddXY("2026-03-02", 150);
// series.Points.AddXY("2026-03-03", 120);
// MaterialTrend_Count(chart, "LineSeries"); // 你的业务数据绑定方法
```

