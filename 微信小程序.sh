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
