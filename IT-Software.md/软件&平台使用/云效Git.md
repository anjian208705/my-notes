# 云效Git

# Git安装

### 1. 下载Git安装程序

访问 [Git官网](https://git-scm.com/) 下载适用于Windows的安装程序。

### 2. 运行安装程序

双击下载的安装文件（如 `Git-2.33.0.2-64-bit.exe`）启动安装向导。

### 3. 配置安装选项

按照向导提示进行配置：

- **许可协议**：阅读并接受协议。
- **安装路径**：选择默认路径或自定义路径。
- **组件选择**：默认选项通常足够，可根据需要调整。
- **开始菜单文件夹**：默认即可，点击“Next”。
- **默认编辑器**：选择Git使用的文本编辑器，如Vim或Notepad++。
- **PATH环境**：建议选择“Git from the command line and also from 3rd-party software”。
- **HTTPS传输**：使用OpenSSL库。
- **行尾转换**：推荐“Checkout Windows-style, commit Unix-style line endings”。
- **终端模拟器**：建议使用MinTTY。
- **额外选项**：启用文件系统缓存和Git凭据管理器。

### 4. 完成安装

点击“Install”开始安装，完成后点击“Finish”退出向导。

### 5. 验证安装

打开命令提示符或Git Bash，输入以下命令验证安装：

```powershell
git --version
```

如果显示Git版本号，说明安装成功。

# 云效果使用

克隆账户配置：https://blog.csdn.net/weixin_43715601/article/details/136085214

**创建仓库**

![image](assets/image-20250323213847-dchocc9.png)​

**从仓库界面复制克隆链接**

![image](assets/image-20250323213710-ye1jicz.png)​

**克隆仓库斌进入仓库所在的目录**

![image](assets/image-20250323213641-zqfryek.png)​

**在仓库目录中进行修改之后（创建、修改、删除文件），添加修改的文件（也可以直接使用**​**​`git add .`​** ​**添加所有有更改的文件）**

- 使用`status`查看状态

![image](assets/image-20250323213622-rt61m3h.png)​

** 使用`git commit`提交更改 **

- 消息要尽量详细

![image](assets/image-20250323213544-epis3r3.png)​

**使用**​**​`git push`​**​**推送更改到远程仓库**

![image](assets/image-20250323213531-zfuymbq.png)​

‍
