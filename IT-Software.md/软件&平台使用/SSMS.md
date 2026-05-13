# SSMS

# 修改已创建完毕的表结构

进入到顶部菜单连的 Tools -> Options 中。找到 Desingers 下的 Table and Database Desingers。取消勾选红框的内容就可以修改创建好的表结构了

![修改表结构](assets/修改表结构-20250309191453-6zt225r.png)​

# CSV数据导入

> 预处理CSV文件的时候如果需要实现NULL值也就是空值，可以将需要为NULL的单元格中都直接填入NULL字符，像这样：
>
> ![image](assets/image-20250903143649-auv8fe4.png)​

将csv文件中的数据导入至数据库中。首先右键目标数据库，然后选中使用文件作为数据源头

> 注意，你选中的文件路径需要记住，后续通过文件再次执行导入之后就会使用**指定路径文件**做为数据源

![image](assets/image-20250903140136-6pyj2m7.png)![image](assets/image-20250903141431-rlsbrmy.png)

选中目标csv文件之后，进入到`Advanced`标签页，点击suggest types

![image](assets/image-20250903141611-wqpf0i7.png)![image](assets/image-20250903141616-tpl19yx.png)

在弹出的弹框中点击OK之后点击Next下一步。将目标数据目标切换到`Microsoft OLE DB Provider for SQL Server`，继续点击Next

![image](assets/image-20250903141741-v7ec1kf.png)![image](assets/image-20250903141810-ke805xd.png)![image](assets/image-20250903141845-bnzh60w.png)​

选定目标表格后，点击`Edit Mappings`进行数据配置。选中`Enable identity insert`并将数据和源文件的列一一对应，最后点击OK

![image](assets/image-20250903142054-jytiynr.png)![image](assets/image-20250903142131-5ylxb7q.png)

进入到异常处理的配置页面，将全局处理行为配置为`ignore`。然后点击Next，在接下来的页面中勾选`Save SSIS Package`并选中`File system`选项，以便后续使用，最后点击Next

![image](assets/image-20250903143857-wtjrg68.png)![image](assets/image-20250903144016-u9gh8ih.png)

输入文件名，点击Next。最后点击finish之后等待最后的结果就可以了

![image](assets/image-20250903145848-8tvzab6.png)![image](assets/image-20250903145935-bqyhfdo.png)

使用如下命令运行ssms的csv文件导入文件`dtsx`文件：

```shell
dtexec /f customer.dtsx
```

> 最后需要注意几个点
>
> - 再导入数据的时候，对应的csv文件不能是打开状态的
> - 也可以通过复制黏贴的方式进行数据的导入，适合少量数据（不超过400）。要求就是数据一一对应

‍
