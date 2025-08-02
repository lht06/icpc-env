#!/bin/bash

# ICPC竞赛环境卸载脚本

set -euo pipefail

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 输出函数
info() { echo -e "${BLUE}ℹ️  $1${NC}"; }
success() { echo -e "${GREEN}✅ $1${NC}"; }
warning() { echo -e "${YELLOW}⚠️  $1${NC}"; }
error() { echo -e "${RED}❌ $1${NC}" >&2; }

# 确认卸载
confirm_uninstall() {
    echo -e "${YELLOW}⚠️  This will remove ICPC environment from your system.${NC}"
    echo "The following will be removed:"
    echo "  - ~/.local/bin/{build,make,run,add,clean,pai,settings,icpc_lib.sh}"
    echo "  - ~/.icpc_config"
    echo
    read -p "Are you sure you want to continue? (y/N): " -r
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Uninstall cancelled."
        exit 0
    fi
}

# 主卸载函数
main() {
    info "🗑️  ICPC Environment Uninstaller"
    
    confirm_uninstall
    
    # 删除脚本文件
    info "Removing script files..."
    local removed_files=()
    for file in build make run add clean pai settings icpc_lib.sh; do
        if [[ -f ~/.local/bin/$file ]]; then
            rm ~/.local/bin/$file
            removed_files+=("$file")
        fi
    done
    
    if [[ ${#removed_files[@]} -gt 0 ]]; then
        success "Removed: ${removed_files[*]}"
    else
        warning "No script files found to remove"
    fi
    
    # 删除配置文件
    if [[ -f ~/.icpc_config ]]; then
        rm ~/.icpc_config
        success "Removed configuration file"
    else
        info "No configuration file found"
    fi
    
    # 提示PATH清理
    warning "Note: You may want to remove the PATH modification from your shell config:"
    echo "  Remove this line from ~/.bashrc or ~/.zshrc:"
    echo "  export PATH=\"\$HOME/.local/bin:\$PATH\""
    
    success "🎉 ICPC Environment uninstalled successfully!"
}

# 显示帮助
show_help() {
    echo "ICPC Environment Uninstaller"
    echo
    echo "Usage: $0 [OPTIONS]"
    echo
    echo "Options:"
    echo "  --help          Show this help message"
    echo
    echo "This script will remove:"
    echo "  - All ICPC tools from ~/.local/bin/"
    echo "  - Configuration file ~/.icpc_config"
    echo
}

# 参数处理
case "${1:-}" in
    "--help"|"-h")
        show_help
        exit 0
        ;;
    *)
        main "$@"
        ;;
esac