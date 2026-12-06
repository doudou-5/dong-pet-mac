module.exports = {
  // window-resize-shim 必须先于 main.ts 执行：修复 Windows 透明窗口只能放大、不能缩小的问题
  // macOS 版不含电量面板（pet-custom 未纳入）
  entry: ['./src/main/window-resize-shim.js', './src/main.ts'],
  target: 'electron-main',
  devtool: 'source-map',
  module: {
    rules: [
      { test: /\.tsx?$/, exclude: /node_modules/, use: [{ loader: 'ts-loader' }] },
      { test: /\.png$/i, type: 'asset/resource' },
      { test: /\.ico$/i, type: 'asset/resource' },
      { test: /\.zip$/i, type: 'asset/resource' },
    ],
  },
  resolve: { extensions: ['.ts', '.tsx', '.js', '.json'] },
  externals: { 'uiohook-napi': 'commonjs2 uiohook-napi' },
};


