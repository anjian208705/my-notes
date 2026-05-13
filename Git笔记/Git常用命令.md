# Git常用命令

## 一、第一次把本地项目上传到GitHub

```bash
# 1. 进入项目根目录，初始化 Git 仓库
git init

# 2. 将所有文件添加到暂存区
git add .

# 3. 提交到本地仓库，添加描述信息
git commit -m "项目初始化提交"

# 4. 关联远程 Git 仓库（GitHub/Gitee 地址）
git remote add origin 远程仓库地址

# 5. 将本地代码推送到远程主分支
git push -u origin main #main是远程仓库主分支名，改成自己创建的分支名字也可以
```

## 二、后续修改项目 -> 上传更新

```bash
# 1. 添加所有修改的文件到暂存区
git add .

# 2. 提交修改并备注（必须写清楚修改内容）
git commit -m "完成XX功能/修复XX问题"

# 3. 推送到远程仓库
git push
```

## 三、copy远程仓库到本地（包含所有代码 + 历史记录）

```bash
git clone 远程仓库地址
```

## 四、同步远程仓库最新的代码

```bash
# 拉取远程最新更新，合并到本地
git pull
```

## 五、Git常用命令汇总

| 命令                                     | 作用说明                                    |
| ---------------------------------------- | ------------------------------------------- |
| **基础配置**                             |                                             |
| `git config --global user.name "用户名"` | 配置全局用户名（GitHub 账号名）             |
| `git config --global user.email "邮箱"`  | 配置全局邮箱（GitHub 注册邮箱）             |
| **仓库初始化**                           |                                             |
| `git init`                               | 把当前文件夹初始化为 Git 本地仓库           |
| `git clone 仓库地址`                     | 克隆远程仓库到本地（下载项目）              |
| **文件暂存 & 提交**                      |                                             |
| `git add 文件名`                         | 把指定文件加入暂存区                        |
| `git add .`                              | 把**所有修改文件**加入暂存区                |
| `git commit -m "备注信息"`               | 提交暂存区内容到本地仓库                    |
| **远程仓库操作**                         |                                             |
| `git remote -v`                          | 查看已关联的远程仓库地址                    |
| `git remote add origin 仓库地址`         | 关联远程仓库（origin 为远程别名）           |
| `git remote remove origin`               | 解绑远程仓库                                |
| `git push -u origin main`                | 首次推送本地 main 分支到远程（-u 建立追踪） |
| `git push`                               | 日常推送更新到远程                          |
| `git pull`                               | 拉取远程最新代码到本地                      |
| **查看信息**                             |                                             |
| `git status`                             | 查看文件修改状态（哪些文件改动、未提交）    |
| `git log`                                | 查看所有提交历史记录                        |
| `git branch`                             | 查看本地所有分支                            |
| **分支基础操作**                         |                                             |
| `git branch 分支名`                      | 新建分支                                    |
| `git checkout 分支名`                    | 切换到指定分支                              |
| `git checkout -b 分支名`                 | 新建并直接切换到该分支                      |
| `git merge 分支名`                       | 合并指定分支到当前分支                      |
| **撤销 / 回滚（高频）**                  |                                             |
| `git checkout -- 文件名`                 | 丢弃工作区修改，恢复文件到上次提交状态      |
| `git reset HEAD 文件名`                  | 把暂存区文件撤回工作区                      |
| `git reset --hard 版本号`                | 回退到指定提交版本（谨慎使用）              |
| **实战：修复 bug 完整流程**              |                                             |
| `git checkout -b fix-bug`                | 新建并切换到 bug 修复分支                   |
| `git add .`                              | 提交修改                                    |
| `git commit -m "修复XXbug"`              | 备注提交                                    |
| `git checkout main`                      | 切回主分支                                  |
| `git merge fix-bug`                      | 把修复分支合并到主分支                      |
| `git push`                               | 推送到远程 GitHub                           |