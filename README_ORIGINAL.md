# DockAnchor

一款 macOS 应用，用于防止多显示器环境中 Dock 在不同屏幕之间移动。

![DockAnchor](images/main_ui.png)

## 问题

在 macOS 多显示器环境中，当鼠标靠近某块屏幕的底部边缘时，Dock 会自动移动到那块屏幕上。这个行为很容易打断工作流，尤其是你希望 Dock 始终停留在主显示器上时。

## 解决方案

DockAnchor 会拦截鼠标移动事件，并阻止 Dock 移动到副显示器。与通过杀死并重启 Dock 的脚本不同，DockAnchor 在系统事件层面阻止移动，因此不会造成闪烁、动画或 Dock 重启延迟。

## 功能

![DockAnchor](images/monitor_and_block.png)

- **登录时启动**：登录 macOS 后自动启动 DockAnchor
- **后台运行**：即使关闭主窗口，也持续保持保护状态
- **Dock 图标**：在 macOS Dock 中显示应用状态图标
- **菜单栏图标**：在菜单栏中显示应用图标，便于快速访问
- **语言切换**：可在中文和英文界面之间切换
- **显示器选择**：选择 Dock 应该固定在哪一块显示器上
- **实时显示器检测**：检测显示器连接或断开
- **自动回退**：所选锚点显示器移除后，自动回退到主显示器
- **友好的显示器名称**：自动检测并显示易读的显示器名称
- **检查更新**：自动检查新版本和更新
- **显示 DockAnchor**：提供访问应用主窗口的快捷入口
- **锚点显示器**：选择 Dock 应保持所在的显示器
- **状态监控**：实时反馈保护状态
- **主显示器识别**：在设置中标识主显示器

### 设置

![DockAnchor](images/settings_ui.png)

### 菜单栏菜单

![DockAnchor](images/menu_bar.png)

## 安装

### 从源码构建

1. 克隆此仓库
2. 用 Xcode 打开 `DockAnchor.xcodeproj`
3. 构建并运行项目
4. **按提示授予辅助功能权限**（功能必需）
5. 可选：在设置中启用“登录时启动”

### 下载预构建应用

- 从 Releases 页面下载最新版本

## 必需权限

### 辅助功能权限（必需）

DockAnchor 需要辅助功能权限才能正常工作。该权限允许应用：

- 监控所有显示器上的鼠标移动事件
- 拦截副显示器上的 Dock 触发事件
- 平滑地阻止 Dock 在屏幕之间移动

**授权步骤：**

1. 首次启动时，DockAnchor 会请求辅助功能访问权限
2. 前往**系统设置 → 隐私与安全性 → 辅助功能**
3. 根据系统提示解锁并允许更改
4. 将 DockAnchor 添加到列表并勾选启用
5. 如有需要，重新启动 DockAnchor

**注意：** 如果没有辅助功能权限，DockAnchor 无法阻止 Dock 在显示器之间移动。

## 使用

### 首次启动

1. 启动 DockAnchor
2. 点击“启动保护”开始监控
3. **按提示授予辅助功能权限**（见上文）
4. Dock 现在会固定在你选择的显示器上

### 菜单栏图标

- 显示保护状态（绿色 = 已启动，红色 = 未启动）
- 右键点击可快速访问控制项
- 左键点击可打开主窗口
- 显示当前锚点显示器和保护状态

### 设置

#### 启动与后台运行

- **登录时启动**：登录 macOS 后自动启动 DockAnchor
- **后台运行**：窗口关闭后仍保持保护状态

#### 界面

- **显示菜单栏图标**：在菜单栏显示状态图标
- **从 Dock 隐藏**：运行时从 Dock 隐藏应用，只通过菜单栏访问
- **语言**：在中文和英文界面之间切换

#### 显示器选择

- **锚点显示器**：选择 Dock 应该停留在哪一块显示器上
- **显示器检测**：自动检测所有已连接显示器，并显示易读名称
- **主显示器支持**：针对主显示器标识进行特殊处理

## 工作原理

DockAnchor 的工作方式：

1. **事件监控**：创建底层事件监听，用于监控鼠标移动
2. **区域检测**：计算副显示器上的 Dock 触发区域
3. **事件拦截**：鼠标进入触发区域时，阻止事件传递给 Dock
4. **状态追踪**：实时反馈保护状态
5. **显示器管理**：使用系统 API 获取实际显示器名称和位置

这种方式优于重启 Dock 的脚本，因为：

- 没有视觉闪烁或动画干扰
- 不会中断正在运行的应用
- 没有 Dock 重启延迟
- 用户体验更平滑

## 技术细节

### 系统要求

- macOS 10.15（Catalina）或更高版本
- **辅助功能权限（必需）**
- 多显示器环境（此功能在多屏环境下最有价值）

### 所需权限

- **辅助功能**：用于监控鼠标事件并控制系统行为
- **Apple Events**：必要时用于强制 Dock 定位

### 架构

- **SwiftUI**：现代声明式 UI 框架
- **Core Data**：设置和偏好存储
- **Accessibility APIs**：系统级事件监控
- **菜单栏集成**：支持后台运行
- **显示器检测**：通过系统信息集成获取显示器名称

## 隐私与安全

DockAnchor：

- 只监控鼠标移动事件
- 不收集或传输任何个人数据
- 完全在本机运行
- 源代码开放，可审计
- **核心功能需要辅助功能权限**

## 开发

### 从源码构建

```bash
git clone https://github.com/yourusername/DockAnchor.git
cd DockAnchor
open DockAnchor.xcodeproj
```

### 贡献

1. Fork 此仓库
2. 创建功能分支
3. 完成修改
4. 在多显示器环境中充分测试
5. **确保辅助功能权限流程正常**
6. 提交 Pull Request

## 许可证

MIT License，详见 `LICENSE` 文件。

## 支持

如需反馈问题、请求功能或提出疑问：

- 在 GitHub 上提交 issue
- 提供系统信息（macOS 版本、显示器配置）
- **包含辅助功能权限状态**
- 附上复现问题的步骤
- 先查看上方的故障排查相关说明

如果你觉得这个项目有帮助，可以考虑支持原作者：

<a href="https://www.buymeacoffee.com/bwya77" style="margin-right: 10px;">
    <img src="https://img.shields.io/badge/Buy%20Me%20a%20Coffee-ffdd00?style=for-the-badge&logo=buy-me-a-coffee&logoColor=black" />
</a>
<a href="https://github.com/sponsors/bwya77">
    <img src="https://img.shields.io/badge/sponsor-30363D?style=for-the-badge&logo=GitHub-Sponsors&logoColor=#EA4AAA" />
</a>
