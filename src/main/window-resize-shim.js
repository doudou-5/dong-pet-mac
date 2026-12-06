/**
 * Windows 透明窗口缩放修复（在 main 进程 bundle 中最先执行）。
 *
 * 问题：Electron/Chromium 在 Windows 上创建 transparent: true 的窗口后，一旦用
 * win.setSize() 把窗口放大，窗口就会被记住为“最小尺寸 = 当前尺寸”，之后再想变小
 * 一律被系统忽略（放大正常、缩小无效）。桌宠窗口必须是透明窗口，所以「小屋」里的
 * 大小四档会出现“只能由小到大、不能由大到小”。
 *
 * 处理：包装 BrowserWindow.prototype.setSize，在需要缩小时先把窗口的最小/最大尺寸
 * 复位成自由值，再调用原始 setSize。只在缩小时复位，不影响正常运行路径。
 */
const { BrowserWindow } = require('electron');

const originalSetSize = BrowserWindow.prototype.setSize;

if (!originalSetSize.__petResizeShim) {
  function setSizeWithConstraintReset(width, height, animate) {
    try {
      if (!this.isDestroyed()) {
        const current = this.getBounds();
        if (width < current.width || height < current.height) {
          this.setMinimumSize(1, 1);
          this.setMaximumSize(10000, 10000);
        }
      }
    } catch {
      /* 尺寸约束复位失败时仍然尝试原始 setSize */
    }
    return originalSetSize.call(this, width, height, animate);
  }
  setSizeWithConstraintReset.__petResizeShim = true;
  BrowserWindow.prototype.setSize = setSizeWithConstraintReset;
}
