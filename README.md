# EM06 Signal Monitor (移远 Quectel EM06-E LTE 信号与流量监控 KDE Widget)

一个专为 Linux KDE Plasma 桌面环境打造的高度可定制化 Widget (Plasmoid)，用于实时监控 Quectel EM06-E 4G/LTE 模块的信号质量、网络上下行速度以及累计流量。

> 🤖 **声明**：代码由 **Gemini 3.6 Flash** 辅助设计与编写。

---

## 🖼️ 界面截图 (Screenshots)

### 任务栏效果 (Taskbar View)
![Taskbar View](./taskbar.png)

### 桌面挂件 & 详细弹窗 (Main Window View)
![Main View](./main.png)

---

## 📸 功能特性 (Features)

### 1. 任务栏 (Panel / Compact View)
* **5 柱信号强度显示**：基于 RSRP 实时换算 5 级信号柱，支持自定义信号柱颜色（良好/一般/较弱/未激活）。
* **实时网速与累计流量**：
  * 支持**单行 (Single Line)** / **双行 (Double Line)** 垂直或水平排列。
  * 支持自定义 **multiload 风格占位符**（例如：`▲ $(tx)  ▼ $(rx)`、`今日 ▲ $(today_tx) ▼ $(today_rx)` 等）。
  * 流量统计支持切换查看**今日流量**、**本月流量**或**本次会话流量**。
* **防跳动固定宽度与文本对齐**：
  * 支持开启**模块固定宽度**（可分别指定网速与流量模块的像素宽度），彻底避免数值变化时文字晃动。
  * 支持网速与流量文本在固定宽度内的**左对齐**、**居中对齐**、**右对齐**。
* **布局自适应与尺寸兜底**：
  * 完美适配**顶部/底部横向任务栏**与**左侧/右侧垂直任务栏**。
  * 精确计算像素尺寸并绑定 `Layout.minimumWidth` / `Layout.minimumHeight`，防止相邻托盘图标与文字遮挡重叠。
  * 支持自定义任务栏最小宽度/高度作为兜底设置。
* **丰富的色彩与可视化调色盘**：
  * 配置页面所有预览色块均支持**点击弹窗调色盘 (ColorPicker)** 交互取色。
  * 支持自定义 `▲` 上行 (TX) 与 `▼` 下行 (RX) 箭头颜色。
  * 字体颜色支持**随系统主题自动响应**或使用自定义颜色。

### 2. 桌面挂件 & 弹窗 (Desktop / Full View)
* **硬件与信号指标**：显示频段 (Band)、PLMN、网络制式 (FDD LTE 等) 及串口 AT 指令采集到的 **RSRP**、**RSRQ**、**SINR**、**RSSI** 详细指标与质量评估。
* **实时网速历史折线图**：展示近 60 秒上行与下行网速走势图。
* **多维度流量汇总**：独立展示本次会话、今日及本月的累计上下行流量。
* **桌面挂件外观定制**：
  * **深色 (Dark) / 浅色 (Light)** 双风格主题随心切换。
  * **背景不透明度**：支持 `0%`（完全透明融入桌面壁纸）~ `100%`（不透明）自由微调。
  * **外框与边框控制**：自动去除 Plasma 系统默认边框，支持一键开启/隐藏精致 1px 主题边框与卡片分割线。

---

## 🛠️ 环境依赖 (Dependencies)

### 1. 系统与桌面环境
* **Linux 操作系统**
* **KDE Plasma 5** (推荐 Plasma 5.27+)
* 必须包含 `plasma-desktop` 和 `kpackagetool5` 工具。

### 2. 运行时依赖
* **Python 3** 及 `python3-serial` 库（用于通过串口发送 AT 指令获取 EM06 模组信号）：
  ```bash
  sudo apt update && sudo apt install python3-serial
  ```
* **用户串口权限**（访问 `/dev/ttyUSB2` 等 AT 串口需要将当前用户加入 `dialout` 组）：
  ```bash
  sudo usermod -aG dialout $USER
  ```
  *(修改后需要注销并重新登录生效)*

---

## 🚀 安装与更新 (Installation & Update)

### 1. 快速更新 / 一键安装 (推荐)
仓库根目录下已内置自动化脚本 `update.sh`，可自动完成包升级、清理 QML 缓存及重启 Plasmashell：

```bash
cd kde-widget-em06
chmod +x update.sh
./update.sh
```

### 2. 手动安装 / 更新命令
* **首次安装**：
  ```bash
  kpackagetool5 -t Plasma/Applet -i package
  ```
* **手动更新包**：
  ```bash
  kpackagetool5 -t Plasma/Applet -u package
  ```
* **清理 Plasma 缓存并刷新**：
  ```bash
  rm -rf ~/.cache/qmlcache/* ~/.cache/plasma*
  killall plasmashell && kstart5 plasmashell &
  ```

### 3. 卸载组件 (Uninstall)
如果需要卸载该组件：
```bash
kpackagetool5 -t Plasma/Applet -r org.kde.em06signalmonitor
```

---

## ⚙️ 配置说明 (Configuration Guide)

右键任务栏图标或桌面挂件，选择 **设置“EM06 信号监控”** (Configure EM06 Signal Monitor)：

1. **常规设置 (General Settings)**：
   * **网络接口名**：输入您的 4G 模组网口名称（例如 `enx7685b23ef5f6` 或 `wwan0`）。
   * **AT 串口**：输入模组 AT 指令串口路径（默认 `/dev/ttyUSB2`）。
   * **信号刷新间隔**：设置 AT 指令查询间隔时间（默认 `5000ms`）。
   * **每月流量重置日**：指定每月重置月流量统计的日期（1~28日）。

2. **任务栏设置 (Panel Settings)**：
   * **显示项目**：勾选是否在任务栏显示【信号强度】、【实时网速】、【累计流量】。
   * **排列、间距与固定宽度对齐**：
     * 主排列方向（自动 / 水平 / 垂直）。
     * 各模块像素间距。
     * 网速与流量文本排列方式（单行 / 双行）及对齐方式（左对齐 / 居中 / 右对齐）。
     * 模块固定宽度值（推荐开启，防止网速变化时文字左右跳动）。
   * **文本格式与颜色配置**：
     * 自定义 multiload 占位符字符串。
     * 字体颜色模式（随系统 / 自定义）。
     * ▲ 上行与 ▼ 下行箭头颜色（支持点击色块调色盘取色）。
   * **信号强度颜色**：自定义 4 级信号柱颜色（支持调色盘取色）。

3. **显示与字体 (Display & Fonts)**：
   * **桌面 / 弹窗主题风格与背景外观**：
     * 整体主题风格（深色风格 / 浅色风格）。
     * 背景不透明度（0%~100%）。
     * 显示背景外框与卡片边框开关。
   * **尺寸微调**：自由调整任务栏字体/信号柱尺寸，以及弹窗标题、正文、大数字网速与历史图表高度。

---

## 📄 许可证 (License)

GPL-2.0+ License
