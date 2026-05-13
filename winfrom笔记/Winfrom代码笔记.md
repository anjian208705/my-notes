#  Winfrom代码笔记

## 验证码

```c#
 code = "";
 while (!Regex.IsMatch(code, @"^(?=.*[A-Z])(?=.*[0-9])[A-Z0-9]{4}$") || Regex.IsMatch(code, @"[IO]"))
 { //必须包含字母和数字但是不包含I和O
     code = "";
     for (int i = 0; i < 4; i++)
     {
         code += rand.Next(0, 2) == 0 ? (char)rand.Next('A', 'Z' + 1) : (char)rand.Next('0', '9' + 1);
     };
 }
 var bit = new Bitmap(pictureBox2.Width, pictureBox2.Height); //创建一个和pictureBox2一样大小的位图
 var g = Graphics.FromImage(bit); //创建绘图对象
 for (int i = 0; i < 4; i++)
 {
     float ranch = rand.Next(0, 60); // 0~60度随机倾斜
     var randh = rand.Next(Font.Height + 10, pictureBox2.Height - Font.Height);
     g.TranslateTransform(i * 20 + 10, randh); // 把绘图原点移动到指定位置（默认原点在左上角（0，0））
     g.RotateTransform(ranch); // 倾斜坐标轴随机角度
     g.DrawString(code[i].ToString(), Font, Brushes.Black, 0, 0);//因为原点已经被移动到正确的位置所以直接写在（0，0）坐标上就行
     g.ResetTransform(); // 把坐标轴和原点恢复成默认状态
 }
 ;
 for (int i = 0; i < 300; i++)
 {
 	g.DrawEllipse(Pens.Red,
    new RectangleF(
    rand.Next(0, pictureBox2.Width) // 随机x坐标
   	, rand.Next(0 ,pictureBox2.Height), //随机y坐标
    1, 1)); //点的大小高1宽1
 }
 pictureBox2.Image = bit; //把生成好的验证码图片放到pictureBox2上
```

## treeView嵌套多级根节点

```C#
treeView1.Nodes.Clear();
foreach (var i in db.Sport.ToList())
{
    TreeNode treeview = new TreeNode(i.Name.ToString()); //创建节点
    treeview.Name = i.SportID.ToString(); // 设置节点的Name属性，用于存储ID，方便后续获取
    treeView1.Nodes.Add(treeview); //把节点绑定到treeview根节点
    treeview.ContextMenuStrip = contextMenuStrip1;  //绑定右键菜单
    foreach (var j in db.SportItem.Where(a => a.SportID.Equals(i.SportID)))
    {
        TreeNode treenode = new TreeNode(j.Name.ToString());
        treenode.Name = j.ItemID.ToString();
        treeview.Nodes.Add(treenode);
        treenode.ContextMenuStrip = contextMenuStrip2;
    }
}
treeView1.NodeMouseClick += (s, e) => //绑定节点鼠标点击事件
{
    if (e.Button == MouseButtons.Right) //判断是不是右键点击
    {
        treeView1.SelectedNode = e.Node; //把右键点击的节点设置为treeview选中节点
        sport = int.Parse(treeView1.SelectedNode.Name.ToString()); //把选中节点的Name属性赋值给变量
    }
};
```

## 在winfrom里写Chart图（Chart控件）

```C#
 private void InitChartStyle()
 {
     chart1.Series.Clear();
     chart1.ChartAreas.Clear();
     
     ChartArea chartArea = new ChartArea("MainArea"); //创建一个绘图区，Name为MainArea
     chartArea.AxisX.LabelStyle.Interval = 1; //X轴标签间隔为1，保证每一个标签都能正确显示
     chartArea.AxisX.Title = comboBox1.Text;
     chartArea.AxisY.Title = "VolunteerAmount";
     chart1.ChartAreas.Add(chartArea);
     Series series = new Series("VolunteerCount") //创建一个数据序列，Name为VolunteerCount
     {
         ChartType = SeriesChartType.Column, //表示数据序列的图标是柱状图（Column）
         IsValueShownAsLabel = true, //柱状图顶部显示数值
         LabelFormat = "0", //表示无小数显示
         Color = Color.RoyalBlue, //柱子的背景色       
     };
     chart1.Series.Add(series);

     chart1.Titles.Add("Volunteer Statistics"); //全局标题
     chart1.Titles[0].Font = new Font("Microsoft YaHei", 12, FontStyle.Bold); //获取第一个标题，改字体
 }
```

### 怎么把数据显示到chart图里面 （ChartAreas是绘图的框架，Series是显示数据的核心）

```c#
    foreach (var i in sql)
    {
        int Count = comboBox1.Text.Trim() switch
        {
            "Country" => alllist.Count(a => a.Country.CountryName.Equals(i)),
            "Gender" => alllist.Count(a => a.Gender.Equals(i)),
            "Sport" => alllist.Count(a => a.Sport.Name.Equals(i)),
            "Education" => alllist.Count(a => a.Education.Equals(i)),
            _ => 0
        };
        dataGridView1.Rows.Add(i, Count);
        chart1.Series["VolunteerCount"].Points.AddXY(i.ToString(), Count); //在序列中加入x、y坐标值
    }
    chart1.ChartAreas["MainArea"].AxisX.Title = comboBox1.Text; //写入绘图区x轴标签
}
```

## 导入csv文件并处理导入的数据（完整流程）

### 配置一个仅显示csv文件地选择对话框，获取文件路径

```C#
OpenFileDialog openFileDialog = new OpenFileDialog()  // 声明并实例化Windows窗体的文件打开对话框控件，命名为openFileDialog
{
    Filter = "CSV文件(*.csv)|*.csv",  // 设置文件筛选器，仅显示CSV格式文件，格式为“显示文本|文件扩展名”
    Title = "选择要导入的运动员CSV文件",  // 设置文件选择对话框的标题栏文本，明确对话框用途
    Multiselect = true,  //是否允许选择多个文件
    RestoreDirectory = true  // 设置对话框关闭后恢复到打开前的原工作目录
};
if (openFileDialog.ShowDialog() == DialogResult.OK)  // 弹出模态文件选择对话框，判断用户是否点击“确定”按钮
{
    _csvFilePath = openFileDialog.FileName;  // 将选中文件的路径赋值给私有字段_csvFilePath（仅获取第一个选中文件）
    textBox1.Text = _csvFilePath;  
    MessageBox.Show($"已选择CSV文件{_csvFilePath}", "提示", MessageBoxButtons.OK, MessageBoxIcon.Information);  // 弹出信息提示框，告知用户已选中的CSV文件路径，提示框含“确定”按钮和信息图标
}
```

### 处理导入地csv文件的数据

```C#
public List<string[]> ReadCsv(string filePath)  //接收上面获取到的路径
{
    List<string[]> data = new List<string[]>();  //用来存储处理后的数据
    StreamReader streamReader = new StreamReader(filePath);  // 实例化流读取器，传入文件路径以读取CSV内容
    streamReader.ReadLine();  // 读取并跳过CSV第一行（表头行），无赋值操作仅移动读取指针
    string line; //暂存一个csv字段
    while ((line = streamReader.ReadLine()) != null)  // 循环读取每行文本：赋值给line并判断是否到文件末尾（null表示末尾）
    {
        if (!string.IsNullOrWhiteSpace(line))  // 过滤空行/仅含空白字符的行，仅处理非空有效行
        {
            data.Add(ParseCsv(line));  // 调用ParseCsv解析当前行，将返回的字段数组添加到data集合
        }
    }
    return data;  // 返回解析后的所有有效行数据集合
}	
private string[] ParseCsv(string line)  // 定义私有辅助方法，接收单行CSV文本，返回解析后的字段数组
{
    List<string> fileds = new List<string>();  // 初始化空集合，存储当前行解析出的所有字段
    bool isQuotes = false;  // 标记是否处于双引号包裹区域，用于区分字段内/外的逗号
    string field = "";  // 暂存当前正在解析的单个字段内容
    foreach (var i in line)  // 逐字符遍历当前行文本，解析每个字符
    {
        if (i == '"')  // 若当前字符是双引号，切换是否在引号内的标记状态
        {
            isQuotes = !isQuotes;
        } else if(i == ',' && !isQuotes) {  // 若当前字符是逗号且不在引号内，说明是字段分隔符
            fileds.Add(field);  // 将拼接完成的当前字段添加到集合
            field = "";  // 清空字段暂存变量，准备解析下一个字段
        } else  // 其他情况（非双引号、或引号内的逗号），将字符拼接到当前字段
        {
            field += i;
        }
    }
    fileds.Add(field);  // 遍历完行字符后，添加最后一个未通过逗号分隔的字段
    return fileds.ToArray();  // 将字段集合转换为数组并返回
}
```

### 校验数据的合法性，通过之后把数据写进数据库

```C#
if (string.IsNullOrEmpty(_csvFilePath))  // 判断CSV文件路径字段是否为空/空字符串，无路径则终止逻辑
{
    MessageBox.Show("? ? ?");  // 弹出提示框，提示无文件路径（占位提示语）
    return;  // 终止当前方法执行
}
var csvData = ReadCsv(_csvFilePath);  // 调用ReadCsv方法解析CSV文件，获取每行字段数组的集合
if (csvData.Count == 0) { return; }  // 若解析后无数据，直接终止方法
int success = 0;  // 初始化成功导入的记录数计数器，默认值0
_errorRecords.Clear();  // 清空错误记录集合（_errorRecords应为存储错误信息的集合）
foreach (var i in csvData)  // 遍历CSV解析后的每一行数据（i为当前行的字段数组）
{	
    if (i.Length != 11)  // 校验当前行字段数量是否为11列，不符合则标记错误
    {
        _errorRecords.Add($"列数错{string.Join(",", i)}");  // 记录错误：列数错误，拼接当前行所有字段
        continue;  // 跳过当前行后续校验，处理下一行
    }
    string firstName = i[0].Trim();  // 提取第1列（名）并去除首尾空白字符
    string lastName = i[1].Trim();  // 提取第2列（姓）并去除首尾空白字符
    string gender = i[2].Trim();  // 提取第3列（性别）并去除首尾空白字符
    string photo = i[3].Trim();  // 提取第4列（注：变量名错误，实际应为Phone/电话）并去除首尾空白字符
    string email = i[4].Trim();  // 提取第5列（邮箱）并去除首尾空白字符
    string country = i[5].Trim();  // 提取第6列（国家代码）并去除首尾空白字符
    string passport = i[6].Trim();  // 提取第7列（护照号）并去除首尾空白字符
    string sportid = i[7].Trim();  // 提取第8列（运动项目ID）并去除首尾空白字符
    string birthDate = i[8].Trim();  // 提取第9列（出生日期）并去除首尾空白字符
    string height = i[9].Trim();  // 提取第10列（身高）并去除首尾空白字符
    string weight = i[10].Trim();  // 提取第11列（体重）并去除首尾空白字符
    int sportId = int.Parse(sportid);  // 将运动项目ID字符串转换为整型（无异常处理，格式错误会崩溃）
    if (string.IsNullOrEmpty(firstName) && string.IsNullOrEmpty(lastName))  // 校验姓名是否全为空
    {
        _errorRecords.Add($"空值:{string.Join(",", i)}");  // 记录错误：姓名空值，拼接当前行字段
        continue;  // 跳过后续逻辑
    }
    if (!Regex.IsMatch(passport, @"^\d{7,9}$"))  // 校验护照号：是否为7-9位纯数字
    {
        _errorRecords.Add($"格式错误:{string.Join("", i)}");  // 记录错误：护照号格式错误
        continue;
    }
    if (!Regex.IsMatch(gender, @"^[FM]$"))  // 校验性别：是否为F（女）或M（男）单个字符
    {
        _errorRecords.Add($"你是人类吗?:{string.Join("", i)}");  // 记录错误：性别格式错误（占位提示语）
        continue;
    }
    if (!Regex.IsMatch(photo, @"^[0-9]{3}-[0-9]{3}-[0-9]{4}$"))  // 校验photo字段（实际应为电话）：是否为XXX-XXX-XXXX格式
    {
        _errorRecords.Add($"格式错误?:{string.Join("", i)}");  // 记录错误：电话格式错误
        continue;
    }
    if (!Regex.IsMatch(email, @"^[\w-]+(\.[\w-]+)*@([\w-]+\.)+[a-zA-Z]{2,7}$"))  // 校验邮箱格式：符合标准邮箱正则规则
    {
        _errorRecords.Add($"格式错误?:{string.Join("", i)}");  // 记录错误：邮箱格式错误
        continue;
    }
    if (!db.Country.Any(a => a.CountryCode.Equals(country)))  // 校验国家代码：数据库Country表中是否存在该CountryCode
    {
        _errorRecords.Add($"你来地球地目的是什么?:{string.Join("", i)}");  // 记录错误：国家代码不存在（占位提示语）
        continue;
    }
    if (!db.Sport.Any(a => a.SportID.Equals(sportId)))  // 校验运动项目ID：数据库Sport表中是否存在该SportID
    {
        _errorRecords.Add($"没有Id?:{string.Join("", i)}");  // 记录错误：运动项目ID不存在
        continue;
    }
    if (!Regex.IsMatch(birthDate, @"^\d{4}-[0-9]{1,2}-[0-9]{1,2}$"))  // 校验出生日期：是否为YYYY-M-D/YYYY-MM-DD格式
    {
        _errorRecords.Add($"格式错误:{string.Join("", i)}");  // 记录错误：出生日期格式错误
        continue;
    }
    if (!(decimal.TryParse(height, out decimal heights)) || heights <= 0 || !(decimal.TryParse(weight, out decimal weights) || weights <= 0))  // 校验身高/体重：是否可转为decimal且数值大于0
    {
        _errorRecords.Add($"数据错误:{string.Join("", i)}");  // 记录错误：身高/体重数值非法
        continue;
    }
    decimal h = decimal.Parse(height), w = decimal.Parse(weight);  // 将身高/体重字符串转为decimal类型（已校验，无异常）
    DateTime tDate = DateTime.Parse(birthDate);  // 将出生日期字符串转为DateTime类型（已校验格式，无异常）
    db.Athlete.Add(new Athlete  // 向数据库Athlete表添加新运动员记录
    {
        FirstName = firstName,  // 赋值：名
        LastName = lastName,    // 赋值：姓
        Gender = gender,        // 赋值：性别
        Phone = photo,          // 赋值：电话（注：变量名photo命名错误）
        Email = email,          // 赋值：邮箱
        CountryCode = country,  // 赋值：国家代码
        Passport = passport,    // 赋值：护照号
        SportID = sportId,      // 赋值：运动项目ID
        Height = h,             // 赋值：身高
        Weight = w,             // 赋值：体重
        // 注：出生日期tDate未赋值到实体，可能遗漏字段
    });
    success++;  // 成功导入计数+1
}
db.SaveChanges();  // 提交所有新增的运动员记录到数据库
label3.Text = $"Imported records: [{success}]";  // 在label3显示成功导入的记录数
label4.Text = $"Discarded records: [{_errorRecords.Count}]";  // 补充完整：在label4显示丢弃（错误）的记录数
```

### 导出csv模板

```C#
var sfd = new SaveFileDialog  // 声明并实例化保存文件对话框对象，简化写法
 {
     FileName = "Import_athlete_template.csv",  // 设置对话框默认的保存文件名（导入模板CSV）
     Filter = "CSV 文件|*.csv",  // 设置文件筛选器，仅显示CSV格式文件
     Title = "save Template"  // 设置保存对话框的标题栏文本
 };
 if (sfd.ShowDialog() != DialogResult.OK) return;  // 弹出保存对话框，若用户未点击“确定”则终止当前方法
 var asm = Assembly.GetExecutingAssembly();  // 获取当前正在执行的程序集对象，用于读取嵌入的资源文件
 using (var stream = asm.GetManifestResourceStream("SeissiionS1.Import_athlete_template.csv"))  // 读取程序集中嵌入的模板CSV文件流，这个csv模板要复制到项目里面，SeissiionS1是项目名
 using (var fs = File.Create(sfd.FileName))  // 创建用户指定路径的文件流，using自动释放资源
 {
     stream.CopyTo(fs);  // 将嵌入资源的CSV流复制到新建的文件流中，完成模板文件的保存
 }
 MessageBox.Show("ok", "", MessageBoxButtons.OK);  // 弹出提示框，告知用户模板文件保存成功
```

## 导出csv文件（数据根据dataGridView）

```C#
SaveFileDialog saveFileDialog = new SaveFileDialog()
{
    Filter = "csv file | *.csv",  
    RestoreDirectory = true,     // 记住上次保存的路径
    Title = "选择导出的csv路径"
};
if (saveFileDialog.ShowDialog() != DialogResult.OK) { return; }
try
{
    // 3. 用using包裹StreamWriter（自动释放文件资源，避免文件被占用删不了）
    // 参数说明：文件名=用户选的路径，false=覆盖已有文件，UTF8=防止中文乱码
    using (StreamWriter streamWriter = new StreamWriter(saveFileDialog.FileName, false, Encoding.UTF8))
    {
        // 4. 拼接CSV的列头
        StringBuilder header = new StringBuilder();
        foreach (DataGridViewColumn i in dataGridView1.Columns)
        {
            if (i.Visible)  // 只导出表格中显示的列，隐藏的列不导
            {
                header.Append($"{i.HeaderText},");  // 列名之间用逗号分隔（CSV格式要求）
            }
        }
        // 删掉最后一个多余的逗号（比如列头是"Name,Employeeld," → 改成"Name,Employeeld"）
        if (header.Length > 0) { header.Remove(header.Length - 1, 1); }
        streamWriter.WriteLine(header.ToString());  // 把列头写入CSV文件
        // 5. 遍历表格的每一行，把数据写入CSV
        foreach (DataGridViewRow i in dataGridView1.Rows)
        {
            if (i.IsNewRow) continue;  // 跳过表格最后一行的空行（新增行）
            // 拼接当前行的所有数据
            StringBuilder rowData = new StringBuilder();
            foreach (DataGridViewColumn j in dataGridView1.Columns)
            {
                if (j.Visible)  // 只处理显示的列
                {
                    string cellValue = i.Cells[j.Index].Value.ToString();
                    rowData.Append($"{cellValue},");  // 单元格数据用逗号分隔
                }
            }
            // 删掉当前行最后一个多余的逗号
            if (rowData.Length > 0) { rowData.Remove(rowData.Length - 1, 1); }
            streamWriter.WriteLine(rowData.ToString());  // 把这一行数据写入CSV
        }
        MessageBox.Show("ok");
    }
}
catch 
{ 
    MessageBox.Show("error"); 
}
```

## 保存图片写进数据库 && 使用数据库图片

### 使用：

```c#
Image.FromStream(new MemoryStream(i.Image)) //把图片转成内存流，在还原为Image对象
```

### 存入：

```C#
// 1. 创建文件对话框实例
OpenFileDialog openFileDialog = new OpenFileDialog()
{
    Title = "选择要上传的图片",
    Filter = "图片文件 | *.bmp;*.jdp;*.png;*.gif",
    Multiselect = false //只允许选择一张图片
};
if (openFileDialog.ShowDialog() == DialogResult.OK)
{
    // FileMode.Open：以“打开”模式读取文件；FileAccess.Read：仅读取权限
    using (FileStream fs = new FileStream(openFileDialog.FileName, FileMode.Open, FileAccess.Read))
    {
        // 4. 将选中的图片通过文件流加载到pictureBox2控件中预览
        pictureBox2.Image = Image.FromStream(fs);
        // File.ReadAllBytes()：读取图片文件的所有字节，转为byte[]
        db.Runner.Single(a => a.Email.Equals(runners.Email)).Photo = File.ReadAllBytes(openFileDialog.FileName);
        db.SaveChanges();
    }
}
```
