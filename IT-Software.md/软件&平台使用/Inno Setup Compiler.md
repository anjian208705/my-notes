# Inno Setup Compiler

# 编译exe安装包

[Inno Setup编译器巨详细使用教程_inno setup详细教程-CSDN博客](https://blog.csdn.net/xks18232047575/article/details/143177143)

特殊情况下，如[winform exe 调起与通信](Winform/特殊需求.md#20250112154740-flvmqaa)。或者说需要特殊的功能，如指定应用程序exe安装位置。我们就可以使用InnoSetup

首先在欢迎页面选中New file下的Create a new script file using the Script Wizard，并点击OK开始

![image](assets/image-20250112182712-bs7m4sh.png)​

Next

![image](assets/image-20250112182737-j0bvc5y.png)​

可以自定义一些基本信息，Next

![image](assets/image-20250112182829-0zl1994.png)​

Next

![image](assets/image-20250112182844-hcglr4b.png)​

选中使用visual studio build出来的exe文件，并同时在下方使用Add xxx添加依赖文件，Next

![image](assets/image-20250112182941-73jmx3g.png)​

上面添加文件的过程中，也可以直接使用拖动的方式指定额外文件

这边一般取消勾选，Next

![image](assets/image-20250112183002-63l3rmx.png)​

Next

![image](assets/image-20250112183015-ee3ofqe.png)​

Next

![image](assets/image-20250112183028-9rwuq1d.png)​

Next

![image](assets/image-20250112183042-l1napj1.png)​

Next

![image](assets/image-20250112183057-eilj99q.png)​

Next

![image](assets/image-20250112183109-p4o2tu1.png)​

自定义打包文件的输出目录，Next

![image](assets/image-20250112183153-qcszkwx.png)​

Next

‍

![image](assets/image-20250112183206-06964cr.png)​

Finish

![image](assets/image-20250112183217-05od6py.png)​

如果需要直接开始打包的话就选是

![image](assets/image-20250112183230-ki8efqs.png)​

## 注意

如果需要涵盖一些文件夹，包括文件夹之中的文件，就需要修改它创建的模板：

![image](assets/image-20250522104208-jzurcw2.png)​

需要在Files中的DestDir处指定文件夹名字
