# 用 GitHub 免费 macOS 机器打包（零基础版 · 修正版）

> 这份对应你现在这个仓库：`doubao-5/dong-pet-mac`。第 3 步已经改成新版界面能点到的位置。

## 第 1 步：注册 / 登录

浏览器打开 https://github.com ，已登录就跳过。

## 第 2 步：仓库

你已经建好了 `doubao-5/dong-pet-mac`（Public），直接用它即可。

## 第 3 步：把工程传上去（本次重点）

新版 GitHub 空仓库首页没有 "choose your files" 按钮了，改成下面这样操作：

1. 在浏览器地址栏**直接打开这个链接**（换成你自己账号就是这一条）：

   ```
   https://github.com/doubao-5/dong-pet-mac/upload/main
   ```

   或者：在仓库首页那段蓝字 "Get started by creating a new file or **uploading an existing file**" 里，点**最后那个蓝色链接** `uploading an existing file`。

2. 打开后会看到一个大框，写着 "Drag files here to add them to your repository"。

3. 电脑上解压 `dong桌宠-mac版-GitHub上传用.zip`，打开解压出来的文件夹；
   资源管理器点 **查看 → 显示 → 隐藏的项目**，保证 `.github`、`.gitignore` 可见。

4. 在该文件夹里按 **Ctrl+A** 全选所有内容（一共 **92 个文件**，GitHub 单次上传上限是 100 个，所以能一次传完），
   直接拖进浏览器那个大框里。

5. 页面会显示 "Uploading X files"，等进度跑完（大约 1~3 分钟）。
   然后在页面底部 "Commit changes" 区域，直接点绿色 **Commit changes**（描述留空也行）。

6. 传完自动回到 Code 页，确认能看到 `src`、`assets`、`.github`、`build-mac.sh`、`package.json`、`package-lock.json`。
   如果只看到一个 `dongpet-mac` 文件夹，说明多套了一层，删掉重传（要传的是文件夹**里面**的内容）。

## 第 4 步：启动云端打包

1. 顶部点 **Actions**。
2. 首次进来若提示启用，点 **I understand my workflows, go ahead and enable them**。
3. 左侧列表点 **build-mac**。
4. 右侧点 **Run workflow** 下拉 → 再点绿色 **Run workflow**。
5. 刷新页面，出现一条运行记录。点进去能看到两个任务：
   - `build (macos-14, arm64)` —— Apple 芯片（M1/M2/M3/M4）
   - `build (macos-13, x64)` —— Intel 芯片
6. 等 8~15 分钟，两个都变成绿色对勾。

## 第 5 步：下载成品

1. 运行详情页滚到最底部 **Artifacts**。
2. 下载 `dong-pet-mac-arm64` 和/或 `dong-pet-mac-x64`。
3. 解压后里面是 `.dmg` 和 `.zip`（约 100~150 MB），这才是发给朋友的文件。

## 第 6 步：发给朋友

微信/QQ 发 `.dmg` 或 `.zip`，并告诉她：**第一次打开要在「应用程序」里右键 → 打开**。
压缩包里那份《给朋友安装说明.txt》可以直接转发。

## 常见问题

| 现象 | 原因 / 处理 |
| --- | --- |
| 上传时提示超过 100 个文件 | 本包已精简为 92 个，正常不会超；若超了说明多选了外层文件夹 |
| `npm ci` 失败 | 多半是漏传 `package-lock.json` |
| 找不到 `package.json` | 多套了一层文件夹，重新按第 3 步传 |
| Actions 页面空白 | 仓库 Actions 被禁用，点启用按钮 |
| 任务红叉 | 点进去看红色报错，把文字发我 |
