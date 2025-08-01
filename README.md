# 微信小程序快捷启动器

这是一个用于调用当前目录下微信小程序快捷方式的命令行脚本集合。

## 文件说明

- `launch_wechat_miniprogram.sh` - 主要的启动脚本，功能完整
- `wxmp` - 简化的别名脚本，方便快速调用

## 功能特性

- 🔍 自动检测当前目录下的微信小程序快捷方式
- 🚀 支持多种快捷方式格式（.desktop、.sh、项目配置文件等）
- 🛠️ 自动查找系统中的微信开发者工具
- 📁 支持微信小程序项目目录检测
- 🎨 彩色输出，提供清晰的状态反馈
- ⚙️ 多种启动模式（自动、列表、创建、直接启动）

## 使用方法

### 基本用法

```bash
# 自动检测并启动快捷方式
./launch_wechat_miniprogram.sh

# 或使用简化命令
./wxmp
```

### 高级用法

```bash
# 显示帮助信息
./launch_wechat_miniprogram.sh -h

# 列出当前目录下的所有快捷方式
./launch_wechat_miniprogram.sh -l

# 创建新的快捷方式
./launch_wechat_miniprogram.sh -c

# 直接启动微信开发者工具
./launch_wechat_miniprogram.sh -d

# 指定项目路径启动
./launch_wechat_miniprogram.sh -p ./my-project

# 为指定路径的项目启动
./launch_wechat_miniprogram.sh ./path/to/project
```

## 支持的快捷方式类型

1. **Linux Desktop 文件** (`.desktop`)
2. **Shell 脚本** (`.sh`)
3. **微信小程序项目目录** (包含 `project.config.json` 和 `app.json`)
4. **自定义快捷方式文件** (文件名包含"微信小程序"、"wechat"、"miniprogram"等关键词)

## 微信开发者工具支持

脚本会自动在以下路径查找微信开发者工具：

- `/opt/wechat-devtools/bin/wechat-devtools`
- `/usr/local/bin/wechat-devtools`
- `/usr/bin/wechat-devtools`
- `$HOME/.local/bin/wechat-devtools`
- macOS 应用程序路径

如果未找到，会提示用户安装或配置正确的路径。

## 安装和设置

1. 克隆或下载这些脚本到你的项目目录
2. 给脚本添加执行权限：
   ```bash
   chmod +x launch_wechat_miniprogram.sh wxmp
   ```
3. （可选）将脚本路径添加到 PATH 环境变量中，以便全局使用

## 示例场景

### 场景1：新项目，创建快捷方式
```bash
./wxmp -c
# 这会在当前目录创建一个名为 "微信小程序.sh" 的快捷方式
```

### 场景2：已有快捷方式，自动启动
```bash
./wxmp
# 自动检测并执行找到的快捷方式
```

### 场景3：多个快捷方式，选择启动
```bash
./wxmp
# 会显示列表让你选择要启动的快捷方式
```

### 场景4：直接启动开发者工具
```bash
./wxmp -d
# 跳过快捷方式检测，直接启动微信开发者工具
```

## 注意事项

- 确保已安装微信开发者工具
- 脚本支持 Linux 和 macOS 系统
- 对于 Windows 用户，建议在 WSL 环境中使用

## 下载微信开发者工具

如果尚未安装微信开发者工具，请访问：
https://developers.weixin.qq.com/miniprogram/dev/devtools/download.html

## 错误排查

如果遇到问题：

1. 检查微信开发者工具是否正确安装
2. 确认脚本有执行权限
3. 检查项目路径是否正确
4. 使用 `-h` 参数查看帮助信息