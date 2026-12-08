<div align="center">

<img src="assets/icon-512.png" width="128" alt="dong桌宠">

# dong桌宠 · macOS 版

一只待在桌面上的青苹果小宠物。透明无边框、始终置顶、按住就能拖着走。

[⬇️ 下载安装包](https://github.com/doudou-5/dong-pet-mac/releases/latest) · [🐛 反馈问题](https://github.com/doudou-5/dong-pet-mac/issues)

<sub>目前只发布 **Apple 芯片（M1 ~ M4）** 版本 · 需要 macOS 11+</sub>

</div>

---

## 它能做什么

- **待在桌面上** —— 透明背景、无边框、默认始终置顶，按住可以拖到任意位置
- **会说话** —— 单击角色，轮流触发跳跃、压扁回弹、左右抖动，并冒出中文对话气泡
- **右键有菜单** —— 陪我聊聊天 · 摸摸头 · 喂吃的 · 让她走路 · 让她睡觉 · 跟随鼠标 · 调整大小 · 置顶开关 · 退出
- **滚轮调大小** —— 放大缩小都行
- **跟着你跑** —— 拖动时她会小跑着跟过来

> 这是 macOS 版，不含 Windows 版里的「设备电量面板」。

<p align="center"><img src="assets/icon-1024.png" width="320" alt="dong桌宠"></p>

---

## 安装

### 方式一：一条命令（推荐，1~2 分钟）

打开「终端」（启动台搜 `终端`，或在聚焦搜索里输入 `Terminal`），粘贴下面整行回车：

```bash
bash -c "$(curl -fsSL https://cdn.jsdelivr.net/gh/doudou-5/dong-pet-mac@main/install-mac.sh)"
```

脚本会自动完成这些事，全程不用你操作：

1. 识别你的 Mac 是 Apple 芯片还是 Intel（Intel 会直接告诉你没有对应的包，不会硬装）
2. 从 Releases 下载 arm64 安装包
3. 装进「应用程序」
4. 清除苹果的隔离标记、临时签名（没买开发者证书，这步必做）
5. 启动，并自检进程是否存活

> 用的是 jsDelivr 镜像而不是 `raw.githubusercontent.com`，因为在部分网络环境下后者会超时。

### 方式二：手动下载

1. **先确认芯片**：左上角苹果菜单 → 关于本机 → 看「芯片」一行，需要是 `Apple M1 / M2 / M3 / M4`
2. 打开 [Releases](https://github.com/doudou-5/dong-pet-mac/releases/latest)，下载 `dongpet-mac-arm64.dmg`
3. 双击 dmg，把里面的 **dong桌宠** 拖进「应用程序」文件夹
4. 从「应用程序」里 **右键 → 打开** → 弹窗里再点一次「打开」
5. 如果提示「已损坏，无法打开，应该移到废纸篓」，打开终端执行一次后重试：

```bash
xattr -dr com.apple.quarantine "/Applications/dong桌宠.app"
```

---

## 兼容性

| 你的 Mac | 能不能用 | 说明 |
|---|---|---|
| Apple 芯片（M1 / M2 / M3 / M4） | ✅ 直接装 | Release 里发布的就是 arm64 原生包 |
| Intel 芯片 | ❌ 没有预编译包 | Release 只放 arm64 版；脚本会明确拒绝而不是装坏。确实要在 Intel 上跑，按「从源码构建」自己打一个 x64 |

怎么看自己是什么芯片：左上角苹果菜单 → 关于本机 →「芯片」那一行。

---

## 第一次打开会被拦（这是正常现象，不是病毒）

这个应用**没有苹果开发者签名**（一年 99 美元的证书），所以首次启动一定会被 Gatekeeper 拦一次。两种提示对应两种处理：

**提示「无法打开，因为无法验证开发者」**

在「应用程序」里 **右键点 dong桌宠 → 打开 → 弹窗里再点「打开」**。之后就能正常双击启动了。

**提示「已损坏，无法打开，应该移到废纸篓」**

这不是文件真的坏了，是隔离属性闹的。终端里执行：

```bash
xattr -dr com.apple.quarantine "/Applications/dong桌宠.app"
```

然后再右键 → 打开。

**权限**：右键菜单里的「陪我聊聊天」依赖键盘监听，首次可能要求「辅助功能 / 输入监控」权限，允许后功能才完整。不给也能拖动和点击。

---

## 从源码构建

### 用 GitHub Actions（不需要 Mac）

1. Fork 或使用本仓库
2. 顶部 **Actions** → 左侧 **build-mac** → 右侧 **Run workflow**
3. 等任务跑完（首次约 10~15 分钟，要下载 Electron），在运行详情页底部 **Artifacts** 下载
   - `dong-pet-mac-arm64` → Apple 芯片（和 Release 里发布的是同一个）
   - `dong-pet-mac-x64` → Intel（仅在 Actions 里生成，不发布到 Release，自用够了）

   > Artifacts 下载需要登录 GitHub，且 90 天后过期。

### 在本机 Mac 上构建

需要 Node.js 20+：

```bash
git clone https://github.com/doudou-5/dong-pet-mac.git
cd dong-pet-mac
bash build-mac.sh
```

产物在 `dist/`，`.dmg` 和 `.zip` 各一份。

---

## 目录结构

```
dong-pet-mac/
├─ install-mac.sh                # 别人 Mac 上的一键安装脚本
├─ build-mac.sh                  # Mac 本机一键打包脚本
├─ forge.config.mac.js           # macOS 打包配置（图标、dmg/zip 产物）
├─ .github/workflows/build-mac.yml  # GitHub Actions 云端打包
├─ src/                          # 桌宠源码（主进程 / 渲染层 / 状态机）
├─ assets/                       # 图标等打包素材
├─ src/assets/pet/               # 桌宠动作帧（idle / blink / walk / sleep ...）
├─ pet-spec.json                 # 行为与菜单配置
└─ package.json / package-lock.json
```

想改行为（换菜单项、改气泡文案、调动作时长），改 `pet-spec.json` 或 `src/renderer` 下对应文件，再跑一次打包即可。

---

## 常见问题

| 现象 | 原因与处理 |
|---|---|
| 双击图标没反应 / 一闪就消失 | Gatekeeper 拦截。按上面「第一次打开会被拦」处理，或跑 `xattr` + 右键打开 |
| 提示「已损坏」 | 同上，`xattr -dr com.apple.quarantine` 清隔离属性 |
| Intel Mac 能装吗 | 不能直接装：Release 只有 arm64 包，脚本会在校验架构时报「这个包是 arm64，你这台是 x64」并停止。要跑就自己构建 x64 版 |
| 右键菜单「陪我聊聊天」没反应 | 系统设置 → 隐私与安全性 → 辅助功能 / 输入监控，勾上 dong桌宠 |
| 一键脚本说没装 Node.js | 说明 Releases 里没有现成包，走了源码编译分支。装 [Node.js LTS](https://nodejs.org) 后重跑脚本 |
| 脚本下载很慢或失败 | 换个网络试试；或直接手动下载 dmg |

---

## 卸载

```bash
rm -rf "/Applications/dong桌宠.app" "$HOME/Library/Application Support/dong桌宠"
```

---

## 说明

- 项目用了 Electron 37 + electron-forge + webpack，全部 TypeScript
- 应用未做 Apple 公证（notarization），仅做 ad-hoc 签名，因此必须经过上面的一次性手动放行
- 素材与图标由手绘青苹果加工而来
