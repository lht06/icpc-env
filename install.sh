#!/bin/bash

# ICPC竞赛环境自动安装脚本
# 支持Ubuntu/Debian/CentOS/macOS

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

# 检查操作系统
detect_os() {
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        if command -v apt-get &> /dev/null; then
            OS="ubuntu"
        elif command -v yum &> /dev/null; then
            OS="centos"
        else
            OS="linux"
        fi
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        OS="macos"
    else
        OS="unknown"
    fi
}

# 安装依赖
install_dependencies() {
    info "Installing dependencies..."
    
    case $OS in
        "ubuntu")
            sudo apt-get update
            sudo apt-get install -y g++ make diffutils coreutils
            ;;
        "centos")
            sudo yum install -y gcc-c++ make diffutils coreutils
            ;;
        "macos")
            if ! command -v brew &> /dev/null; then
                error "Homebrew not found. Please install Homebrew first."
                exit 1
            fi
            brew install gcc make diffutils coreutils
            ;;
        *)
            warning "Unknown OS. Please ensure g++, make, diff, and timeout are installed."
            ;;
    esac
    
    success "Dependencies installed"
}

# 获取脚本所在目录
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

main() {
    info "🚀 Starting ICPC Environment Installation..."
    
    # 检测操作系统
    detect_os
    info "Detected OS: $OS"
    
    # 安装依赖
    if [[ "$1" != "--skip-deps" ]]; then
        install_dependencies
    fi
    
    # 创建目录
    info "Creating directories..."
    mkdir -p ~/.local/bin
    
    # 复制脚本文件
    info "Copying script files..."
    cp "$SCRIPT_DIR/bin/"* ~/.local/bin/
    
    # 设置执行权限
    info "Setting permissions..."
    chmod +x ~/.local/bin/{build,make,run,add,clean,pai,settings}
    
    # 更新PATH
    info "Updating PATH..."
    SHELL_RC=""
    if [[ -n "${ZSH_VERSION:-}" ]]; then
        SHELL_RC="$HOME/.zshrc"
    elif [[ -n "${BASH_VERSION:-}" ]]; then
        SHELL_RC="$HOME/.bashrc"
    else
        SHELL_RC="$HOME/.profile"
    fi
    
    # 检查PATH是否已经包含~/.local/bin
    if ! grep -q 'export PATH="$HOME/.local/bin:$PATH"' "$SHELL_RC" 2>/dev/null; then
        echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$SHELL_RC"
        success "Added ~/.local/bin to PATH in $SHELL_RC"
    else
        info "PATH already configured"
    fi
    
    # 初始化配置
    info "Initializing configuration..."
    export PATH="$HOME/.local/bin:$PATH"
    ~/.local/bin/settings > /dev/null 2>&1 || true
    
    # 验证安装
    info "Verifying installation..."
    local all_good=true
    for cmd in build make run add clean pai settings; do
        if command -v $cmd > /dev/null 2>&1; then
            success "$cmd installed successfully"
        else
            error "$cmd installation failed"
            all_good=false
        fi
    done
    
    if $all_good; then
        success "🎉 ICPC Environment installed successfully!"
        echo
        info "Please restart your terminal or run: source $SHELL_RC"
        echo
        info "Quick start:"
        echo "  build A              # Create problem A"
        echo "  make A               # Compile problem A" 
        echo "  run A                # Test problem A"
        echo "  settings             # View configuration"
        echo
        info "Documentation: docs/ directory"
    else
        error "Installation completed with errors"
        exit 1
    fi
}

# 显示帮助
show_help() {
    echo "ICPC Environment Installer"
    echo
    echo "Usage: $0 [OPTIONS]"
    echo
    echo "Options:"
    echo "  --skip-deps     Skip dependency installation"
    echo "  --help          Show this help message"
    echo
    echo "This script will:"
    echo "  1. Install required dependencies (g++, make, diff, timeout)"
    echo "  2. Copy ICPC tools to ~/.local/bin/"
    echo "  3. Set up PATH configuration"
    echo "  4. Initialize default configuration"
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