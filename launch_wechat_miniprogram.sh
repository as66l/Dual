#!/bin/bash

# 微信小程序快捷方式启动脚本
# WeChat Mini Program Shortcut Launcher Script

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 打印带颜色的消息
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 帮助信息
show_help() {
    cat << EOF
微信小程序快捷方式启动器

用法: $0 [选项] [项目路径]

选项:
  -h, --help          显示此帮助信息
  -l, --list          列出当前目录下的所有快捷方式
  -c, --create        创建新的快捷方式
  -d, --dev-tools     直接启动微信开发者工具
  -p, --project       指定项目路径 (默认为当前目录)

示例:
  $0                  # 自动检测并启动快捷方式
  $0 -l              # 列出所有快捷方式
  $0 -p ./my-project # 指定项目路径启动
  $0 -d              # 直接启动微信开发者工具

EOF
}

# 查找微信开发者工具
find_wechat_devtools() {
    local devtools_paths=(
        "/opt/wechat-devtools/bin/wechat-devtools"
        "/usr/local/bin/wechat-devtools"
        "/usr/bin/wechat-devtools"
        "$HOME/.local/bin/wechat-devtools"
        "$HOME/Applications/wechatwebdevtools.app/Contents/MacOS/wechatwebdevtools"
        "/Applications/wechatwebdevtools.app/Contents/MacOS/wechatwebdevtools"
    )
    
    for path in "${devtools_paths[@]}"; do
        if [[ -x "$path" ]]; then
            echo "$path"
            return 0
        fi
    done
    
    # 尝试通过which命令查找
    if command -v wechat-devtools >/dev/null 2>&1; then
        which wechat-devtools
        return 0
    fi
    
    if command -v wechatdevtools >/dev/null 2>&1; then
        which wechatdevtools
        return 0
    fi
    
    return 1
}

# 查找快捷方式文件
find_shortcuts() {
    local current_dir="${1:-.}"
    local shortcuts=()
    
    # 查找各种类型的快捷方式文件
    while IFS= read -r -d '' file; do
        shortcuts+=("$file")
    done < <(find "$current_dir" -maxdepth 2 \( \
        -name "*.desktop" -o \
        -name "*.lnk" -o \
        -name "*微信小程序*" -o \
        -name "*wechat*miniprogram*" -o \
        -name "*miniprogram*.sh" -o \
        -name "*小程序*.sh" \
    \) -print0 2>/dev/null)
    
    # 查找可能的微信小程序项目目录
    if [[ -f "$current_dir/project.config.json" ]]; then
        shortcuts+=("$current_dir/project.config.json")
    fi
    
    if [[ -f "$current_dir/app.json" ]] && [[ -f "$current_dir/app.js" ]]; then
        shortcuts+=("$current_dir")
    fi
    
    printf '%s\n' "${shortcuts[@]}"
}

# 启动微信开发者工具
launch_devtools() {
    local project_path="${1:-.}"
    local devtools_path
    
    devtools_path=$(find_wechat_devtools)
    if [[ $? -ne 0 ]]; then
        print_error "未找到微信开发者工具"
        print_info "请确保已安装微信开发者工具，或提供正确的安装路径"
        print_info "下载地址: https://developers.weixin.qq.com/miniprogram/dev/devtools/download.html"
        return 1
    fi
    
    print_success "找到微信开发者工具: $devtools_path"
    
    if [[ ! -d "$project_path" ]] && [[ ! -f "$project_path" ]]; then
        print_error "项目路径不存在: $project_path"
        return 1
    fi
    
    print_info "启动微信开发者工具，项目路径: $(realpath "$project_path")"
    
    # 启动微信开发者工具
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        open -a "$devtools_path" "$project_path"
    else
        # Linux
        "$devtools_path" "$project_path" &
    fi
    
    print_success "微信开发者工具已启动"
}

# 执行快捷方式
execute_shortcut() {
    local shortcut="$1"
    
    if [[ ! -e "$shortcut" ]]; then
        print_error "快捷方式文件不存在: $shortcut"
        return 1
    fi
    
    print_info "执行快捷方式: $shortcut"
    
    case "$shortcut" in
        *.desktop)
            # 处理 .desktop 文件
            local exec_line
            exec_line=$(grep "^Exec=" "$shortcut" | head -1 | sed 's/^Exec=//')
            if [[ -n "$exec_line" ]]; then
                print_info "执行命令: $exec_line"
                eval "$exec_line"
            else
                print_error "无法从 .desktop 文件中提取执行命令"
                return 1
            fi
            ;;
        *.sh)
            # 处理 shell 脚本
            if [[ -x "$shortcut" ]]; then
                bash "$shortcut"
            else
                print_warning "脚本文件不可执行，尝试使用 bash 运行"
                bash "$shortcut"
            fi
            ;;
        project.config.json)
            # 微信小程序项目配置文件，启动开发者工具
            launch_devtools "$(dirname "$shortcut")"
            ;;
        *)
            if [[ -d "$shortcut" ]]; then
                # 如果是目录，尝试作为项目目录启动
                launch_devtools "$shortcut"
            else
                print_warning "未知的快捷方式类型，尝试直接执行"
                if [[ -x "$shortcut" ]]; then
                    "$shortcut"
                else
                    print_error "无法执行快捷方式: $shortcut"
                    return 1
                fi
            fi
            ;;
    esac
}

# 列出快捷方式
list_shortcuts() {
    local current_dir="${1:-.}"
    local shortcuts
    
    print_info "在目录 $current_dir 中查找微信小程序快捷方式..."
    mapfile -t shortcuts < <(find_shortcuts "$current_dir")
    
    if [[ ${#shortcuts[@]} -eq 0 ]]; then
        print_warning "在 $current_dir 中未找到微信小程序快捷方式"
        print_info "你可以使用 -c 选项创建新的快捷方式"
        return 1
    fi
    
    print_success "找到 ${#shortcuts[@]} 个快捷方式:"
    for i in "${!shortcuts[@]}"; do
        echo "  $((i+1)). ${shortcuts[i]}"
    done
}

# 创建快捷方式
create_shortcut() {
    local project_path="${1:-.}"
    local shortcut_name="微信小程序.sh"
    
    print_info "为项目创建快捷方式: $project_path"
    
    cat > "$shortcut_name" << 'EOF'
#!/bin/bash
# 微信小程序快捷启动脚本

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_PATH="${SCRIPT_DIR}"

# 查找微信开发者工具
find_devtools() {
    local paths=(
        "/opt/wechat-devtools/bin/wechat-devtools"
        "/usr/local/bin/wechat-devtools"
        "$HOME/.local/bin/wechat-devtools"
    )
    
    for path in "${paths[@]}"; do
        if [[ -x "$path" ]]; then
            echo "$path"
            return 0
        fi
    done
    
    if command -v wechat-devtools >/dev/null 2>&1; then
        which wechat-devtools
        return 0
    fi
    
    return 1
}

devtools=$(find_devtools)
if [[ $? -eq 0 ]]; then
    echo "启动微信开发者工具: $PROJECT_PATH"
    "$devtools" "$PROJECT_PATH" &
else
    echo "错误: 未找到微信开发者工具"
    exit 1
fi
EOF
    
    chmod +x "$shortcut_name"
    print_success "快捷方式已创建: $shortcut_name"
}

# 主函数
main() {
    local list_mode=false
    local create_mode=false
    local devtools_mode=false
    local project_path="."
    
    # 解析命令行参数
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_help
                exit 0
                ;;
            -l|--list)
                list_mode=true
                shift
                ;;
            -c|--create)
                create_mode=true
                shift
                ;;
            -d|--dev-tools)
                devtools_mode=true
                shift
                ;;
            -p|--project)
                project_path="$2"
                shift 2
                ;;
            *)
                if [[ -z "$project_path" || "$project_path" == "." ]]; then
                    project_path="$1"
                fi
                shift
                ;;
        esac
    done
    
    # 执行相应的操作
    if [[ "$list_mode" == true ]]; then
        list_shortcuts "$project_path"
    elif [[ "$create_mode" == true ]]; then
        create_shortcut "$project_path"
    elif [[ "$devtools_mode" == true ]]; then
        launch_devtools "$project_path"
    else
        # 自动模式：查找并执行快捷方式
        local shortcuts
        print_info "在目录 $project_path 中查找微信小程序快捷方式..."
        mapfile -t shortcuts < <(find_shortcuts "$project_path")
        
        if [[ ${#shortcuts[@]} -eq 0 ]]; then
            print_warning "未找到快捷方式，尝试直接启动微信开发者工具"
            launch_devtools "$project_path"
        elif [[ ${#shortcuts[@]} -eq 1 ]]; then
            print_info "找到1个快捷方式，自动执行"
            execute_shortcut "${shortcuts[0]}"
        else
            print_info "找到多个快捷方式，请选择:"
            for i in "${!shortcuts[@]}"; do
                echo "  $((i+1)). ${shortcuts[i]}"
            done
            echo -n "请输入序号 (1-${#shortcuts[@]}): "
            read -r choice
            
            if [[ "$choice" =~ ^[0-9]+$ ]] && [[ "$choice" -ge 1 ]] && [[ "$choice" -le ${#shortcuts[@]} ]]; then
                execute_shortcut "${shortcuts[$((choice-1))]}"
            else
                print_error "无效的选择"
                exit 1
            fi
        fi
    fi
}

# 检查是否在交互式终端中运行
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi