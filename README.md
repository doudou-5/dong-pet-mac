# dong桌宠 · macOS 版（无电量面板）构建包

这是「不含设备电量面板」那版桌宠的 macOS 构建工程。功能和 Windows 版一致：

- 透明无边框、始终置顶，可以鼠标拖动
- 单击角色轮流触发跳跃 / 压扁回弹 / 左右抖动，并冒中文对话气泡
- 右键菜单：陪我聊聊天、摸摸头、喂吃的、让她走路、让她睡觉、跟随鼠标、调整大小、置顶开关、退出程序
- 滚轮调整大小（双向都能调）
- 图标是那只手绘青苹果（`assets/icon-mac.icns` 已内置）

**注意：电量面板、三击开面板、快捷方式图标修复这些 Windows 专属扩展，这个包里都去掉了。**

---

## 为什么这里没有直接给你一个 .app

我这台机器是 Windows。macOS 的 `.app` 必须由 macOS 的打包工具链生成（Electron 的 Framework 里有大量符号链接和可执行权限位，Windows 上压缩/解压会破坏它们，跨平台硬拼出来的包在 Mac 上基本是打不开的，而且没法签名）。

所以正确做法是"在 macOS 上打一次包"。你有两条路，**A 完全不需要 Mac**。

---

## 方案 A：用 GitHub 免费的 macOS 机器打包（推荐，全程不需要 Mac）

准备：一个 GitHub 账号（没有就注册一个，免费）。

1. 新建仓库：GitHub 首页 → New repository → 名字随意（例如 `dong-pet-mac`）→ 选 **Private** 或 Public 都行 → Create repository。
2. 上传工程：在新建好的仓库页面点 **uploading an existing file**，把 `dongpet-mac` 文件夹**里面的所有内容**拖进去（包括 `.github` 文件夹，拖之前先在文件管理器里打开"显示隐藏项目"），点 Commit changes。
3. 跑打包：仓库顶部 **Actions** → 左侧选 **build-mac** → 右边 **Run workflow** → 绿色按钮 Run workflow。
4. 等 8~15 分钟（第一次要下载 Electron，慢一点）。两个任务都变绿后，点进去，页面底部 **Artifacts** 里下载：
   - `dong-pet-mac-arm64`：给 Apple 芯片的 Mac（2020 年后的 M1/M2/M3/M4）
   - `dong-pet-mac-x64`：给 Intel 芯片的 Mac
5. 下载下来是 zip，里面就是 `dong桌宠.app` 和 `.dmg`。**这个 zip 直接发给朋友就行**（GitHub 的 artifact 需要登录才能下，所以要先下到自己电脑再转发，或者用网盘/微信传）。

> Actions 对私有仓库也有免费额度（macOS 机器按 10 倍计费，一般账户每月 2000 分钟，跑一次这个大约消耗 200~300 分钟额度，够用两三次）。

---

## 方案 B：手上有 Mac（朋友的、公司的、借的都行）

1. 装 Node.js：https://nodejs.org 下载 LTS，一路下一步。
2. 把 `dongpet-mac` 整个文件夹拷到 Mac 上。
3. 打开"终端"，执行：

```bash
cd ~/Desktop/dongpet-mac        # 换成你实际放的路径
bash build-mac.sh
```

4. 跑完产物在 `dongpet-mac/dist/`：`.dmg`（拖进应用程序那种）和 `.zip`（直接解压就是 app）。

---

## 怎么发给朋友 & 她怎么装

发送：微信/QQ 直接发 `.zip` 或 `.dmg` 都可以（体积大约 100~150 MB，超过微信单文件限制就用网盘或 AirDrop）。**不要**发整个工程文件夹。

朋友收到后（第一次打开会被系统拦，因为没做苹果开发者签名）：

1. 双击 `.dmg`，把 `dong桌宠` 拖进「应用程序」文件夹（zip 就解压后同样拖进去）。
2. **不要直接双击图标**，先在「应用程序」里**右键 → 打开**，弹窗里再点一次「打开」。之后就能正常双击启动了。
3. 如果提示"已损坏，无法打开，应该移到废纸篓"，打开"终端"执行下面这行，然后再右键打开：

```bash
xattr -dr com.apple.quarantine /Applications/dong桌宠.app
```

4. 首次启动如果系统问"是否允许接收键盘输入/辅助功能"，允许之后右键菜单里的"陪我聊聊天"等交互才完整。

---

## 目录说明

```
dongpet-mac/
├─ build-mac.sh                  # Mac 上一键打包脚本
├─ forge.config.mac.js           # macOS 专用打包配置（图标、dmg/zip 产物）
├─ .github/workflows/build-mac.yml  # GitHub Actions 云端打包
├─ src/                          # 桌宠源码（已去掉电量面板）
├─ assets/                       # 素材 + icon-mac.icns
├─ pet-spec.json                 # 桌宠行为/菜单配置
└─ package.json / package-lock.json
```

改行为（比如换个右键菜单项、改气泡文案）改 `pet-spec.json` 或 `src/renderer` 下对应文件，然后重新跑一次打包即可。
