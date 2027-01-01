# Photoshop ICO 插件 3.0.10

这是一个适用于 **Adobe Photoshop 2027 x64** 的 ICO/CUR 文件格式插件。插件支持读取和写入 ICO、CUR 文件，并可从 DLL、OCX 等 PE 文件中提取图标和光标资源。

本仓库只保留一个 64 位插件文件：`_internal\ICO64.8BI`。

> 普通用户只需双击 `一键安装 Photoshop ICO 插件.bat`，不要单独运行 `_internal` 中的 PowerShell 脚本。

## 授权说明

本仓库维护者已取得原作者 **hoodlum1980** 的授权，可以分发此 Photoshop ICO 插件。插件著作权仍归原作者所有。

原作者博客：<https://www.cnblogs.com/hoodlum1980>

## 适用环境

- Adobe Photoshop 2027 x64
- Windows 64 位系统
- 插件版本：ICO Format Plugin 3.0.10
- 当前仓库不再包含 32 位插件 `ICO.8BI`

本仓库中的自动部署脚本针对 Photoshop 2027 x64 的插件目录编写，并已在 Photoshop 2027 中实际测试。

## 插件功能

- 读取和写入 ICO、CUR 文件。
- 支持 PNG 压缩格式的图标和光标。
- 支持多尺寸图标。
- 可从 DLL、OCX 等 PE 文件中提取图标和光标资源。
- 支持常见的 Photoshop 图像模式，包括灰度、CMYK、Lab 和单色位图模式。
- 支持 16 位和 32 位通道。
- 支持透明通道和抗锯齿图像。

由于 Photoshop 不能直接打开 EXE 文件，如果需要从 EXE 中提取图标，请先将文件扩展名从 `.exe` 改为 `.dll`，再通过插件打开。

## 文件信息

| 项目 | 内容 |
| --- | --- |
| 文件名 | `ICO64.8BI` |
| 版本 | 3.0.10 |
| 适用平台 | Photoshop 2027 x64 |
| 文件大小 | 941,056 字节 |
| MD5 | `F36684DD5708A1ED150AA6BF13E5B3F4` |
| SHA-256 | `F9A7ABD4E9AB08860571CDFA9F43CE05038A6D4D608A714B8509A5E329A04640` |

## 自动安装

### 安装前准备

- 使用 Windows 64 位系统，并安装 Adobe Photoshop 2027 x64。
- 安装 [PowerShell 7](https://github.com/PowerShell/PowerShell/releases)，确保系统可以调用 `pwsh.exe`。
- 先完整下载或解压本项目，不要在压缩包预览窗口中直接运行脚本。
- 保持项目原始结构，不要单独移动 BAT、PS1 或 `ICO64.8BI`。
- 建议先关闭 Photoshop，避免插件文件被 Photoshop 占用。

### 运行部署脚本

1. 在项目根目录双击 `一键安装 Photoshop ICO 插件.bat`。
2. BAT 会自动查找 PowerShell 7，并启动 `_internal\Install-Photoshop-ICO.ps1`。
3. PowerShell 脚本会自动使用随包插件 `_internal\ICO64.8BI`，正常情况下不需要手动选择插件位置。
4. 脚本会显示插件来源路径并计算 MD5。只有 MD5 与预期值 `F36684DD5708A1ED150AA6BF13E5B3F4` 一致时才会继续；如果校验失败，脚本会停止，避免安装错误文件。
5. 如果 `_internal\ICO64.8BI` 缺失，脚本才会进入手动查找模式，并显示以下选项：

   ```text
   输入 Y：自动搜索本机所有固定磁盘
   输入盘符 C D E F G H：只搜索对应磁盘（可连续输入，如 CDE）
   输入路径：指定插件文件或所在文件夹
   请输入 Y、磁盘盘符或插件路径:
   ```

   正常情况下随包插件存在，不会出现这一步。需要手动查找时：

   - 如果不知道插件在哪个磁盘，输入 `Y`，让脚本搜索所有固定磁盘。
   - 如果知道插件所在的磁盘，输入盘符。例如插件在 D 盘，输入 `D`；需要同时搜索 C、D、E 盘时，输入 `CDE`。目前支持输入 `C` 到 `H` 范围内的盘符。
   - 如果已知插件文件或所在文件夹的完整路径，可以直接输入路径。例如：

     ```text
     <解压目录>\_internal\ICO64.8BI
     ```

     也可以只输入插件所在文件夹：

     ```text
     <解压目录>
     ```

   如果脚本找到多个 `ICO64.8BI`，会列出每个文件的完整路径并要求输入序号。输入要安装的文件对应的数字后按 Enter；输入 `Q` 可以取消操作。

6. 脚本会自动查找 Photoshop 2027 安装目录。如果检测到多个 Photoshop 安装目录，请输入目标版本对应的序号，也可以直接输入 Photoshop 安装目录；输入 `Q` 可以取消。
7. 脚本会显示插件来源路径和目标路径：

   ```text
   D:\Adobe\Adobe Photoshop 2027\Plug-ins\File Formats\ICO64.8BI
   ```

   实际运行界面示例：

   ![Photoshop ICO 插件安装脚本运行界面](images/installer-powershell.png)

   确认信息无误后输入 `Y` 开始复制；输入 `N` 取消安装。
8. 如果目标目录已经存在 `ICO64.8BI`，脚本会询问是否覆盖：

   - 输入 `Y`：先将现有插件备份为 `ICO64.8BI.bak`，然后复制新插件。如果该备份文件已经存在，脚本会使用带时间戳的备份文件名。
   - 输入 `N`：保留现有插件，不执行覆盖。

9. 复制完成后，脚本会再次校验目标文件的 MD5。校验成功后显示“ICO 插件已成功复制并通过 MD5 校验”；按 Enter 关闭 PowerShell 窗口。
10. 重新启动 Photoshop，打开“帮助”菜单中的“关于增效工具”，确认能够看到 `ICO` 插件。

如果在复制或校验过程中发生错误，脚本会尝试恢复覆盖前的旧插件。请根据 PowerShell 窗口中显示的红色错误信息和目标路径进行排查。

## 手动安装

1. 关闭 Photoshop。
2. 将 `_internal` 目录中的 `ICO64.8BI` 复制到 Photoshop 的文件格式插件目录。

   例如：

   ```text
   D:\Adobe\Adobe Photoshop 2027\Plug-ins\File Formats
   ```

   如果 Photoshop 安装在其他位置，请根据实际安装目录调整路径。

3. 重新启动 Photoshop。
4. 打开“帮助”菜单中的“关于增效工具”，确认能够看到 `ICO` 插件。

## 目录说明

```text
Photoshop-ICO-Plugin-3.0.10-PS2027-x64/
├── README.md
├── 一键安装 Photoshop ICO 插件.bat
├── images/
│   └── installer-powershell.png
└── _internal/
    ├── Install-Photoshop-ICO.ps1
    └── ICO64.8BI
```

- `一键安装 Photoshop ICO 插件.bat`：普通用户唯一需要双击的安装入口。
- `images\installer-powershell.png`：自动安装脚本的实际运行界面示例。
- `_internal\Install-Photoshop-ICO.ps1`：实际执行安装、校验和复制操作的 PowerShell 脚本。
- `_internal\ICO64.8BI`：随包提供并由脚本自动使用的 Photoshop 2027 x64 插件。

## 联系开发者

- 邮箱：[fengquankun@outlook.com](mailto:fengquankun@outlook.com)

本仓库仅用于分发已获原作者授权的 Photoshop ICO 插件。
