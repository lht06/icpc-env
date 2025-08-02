#!/bin/bash

# ICPC竞赛环境工具库
# 共享函数和配置

set -uo pipefail

# 颜色定义  
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# 配置文件路径
CONFIG_FILE="$HOME/.icpc_config"

# 默认配置
DEFAULT_TIMEOUT=2000
DEFAULT_PAIRS=10000
DEFAULT_OUTPUT_LIMIT=2048
DEFAULT_COMPILE_FLAGS="-std=c++20 -O2 -Wall"

# 加载配置
load_config() {
    if [[ -f "$CONFIG_FILE" ]]; then
        source "$CONFIG_FILE"
    else
        # 创建默认配置
        cat > "$CONFIG_FILE" << EOF
TIMEOUT=$DEFAULT_TIMEOUT
PAIRS=$DEFAULT_PAIRS
OUTPUT_LIMIT=$DEFAULT_OUTPUT_LIMIT
COMPILE_FLAGS="$DEFAULT_COMPILE_FLAGS"
EOF
        source "$CONFIG_FILE"
    fi
}

# 保存配置
save_config() {
    cat > "$CONFIG_FILE" << EOF
TIMEOUT=$TIMEOUT
PAIRS=$PAIRS
OUTPUT_LIMIT=$OUTPUT_LIMIT
COMPILE_FLAGS="$COMPILE_FLAGS"
EOF
}

# 输出函数
info() { echo -e "${BLUE}ℹ️  $1${NC}"; }
success() { echo -e "${GREEN}✅ $1${NC}"; }
warning() { echo -e "${YELLOW}⚠️  $1${NC}"; }
error() { echo -e "${RED}❌ $1${NC}" >&2; }
compile_msg() { echo -e "${CYAN}🔨 $1${NC}"; }
test_pass() { echo -e "${GREEN}📝 $1${NC}"; }
test_fail() { echo -e "${RED}📝 $1${NC}"; }

# 错误处理
handle_error() {
    error "Error on line $1"
    exit 1
}

# 仅在严重错误时启用trap，编译等操作时会临时禁用
enable_error_trap() {
    trap 'handle_error $LINENO' ERR  
}

disable_error_trap() {
    trap - ERR
}

# 检查依赖
check_dependencies() {
    local deps=("g++" "timeout" "diff")
    for dep in "${deps[@]}"; do
        if ! command -v "$dep" &> /dev/null; then
            error "Missing dependency: $dep"
            exit 1
        fi
    done
}

# 验证题目名称
validate_problem() {
    local problem="$1"
    if [[ ! "$problem" =~ ^[A-Za-z0-9_]+$ ]]; then
        error "Invalid problem name: $problem (use letters, numbers, underscore only)"
        return 1
    fi
    return 0
}

# 比较输出（ICPC标准）
compare_output() {
    local expected="$1"
    local actual="$2"
    
    # 使用唯一的临时文件名
    local expected_clean="$EXPECTED_CLEAN_FILE"
    local actual_clean="$ACTUAL_CLEAN_FILE"
    
    # 去除行末空格，去除文件末空行
    sed 's/[[:space:]]*$//' "$expected" | sed '/^$/d' | sed -z '$ s/\n$//' > "$expected_clean"
    sed 's/[[:space:]]*$//' "$actual" | sed '/^$/d' | sed -z '$ s/\n$//' > "$actual_clean"
    
    if cmp -s "$expected_clean" "$actual_clean"; then
        rm -f "$expected_clean" "$actual_clean"
        return 0
    else
        rm -f "$expected_clean" "$actual_clean"
        return 1
    fi
}

# 找到第一个不同字符的位置
find_first_diff() {
    local expected="$1"
    local actual="$2"
    
    # 使用cmp找到第一个不同的字节位置
    local diff_info
    diff_info=$(cmp "$expected" "$actual" 2>/dev/null || true)
    
    if [[ -n "$diff_info" ]]; then
        # 解析cmp输出: "file1 file2 differ: byte X, line Y"
        if [[ "$diff_info" =~ byte\ ([0-9]+),\ line\ ([0-9]+) ]]; then
            local byte_pos="${BASH_REMATCH[1]}"
            local line_num="${BASH_REMATCH[2]}"
            
            # 获取该行内容和字符位置
            local expected_line actual_line
            expected_line=$(sed -n "${line_num}p" "$expected" 2>/dev/null || echo "")
            actual_line=$(sed -n "${line_num}p" "$actual" 2>/dev/null || echo "")
            
            # 计算行内字符位置
            local line_start_byte
            if [[ $line_num -gt 1 ]]; then
                line_start_byte=$(head -n $((line_num-1)) "$expected" | wc -c)
                line_start_byte=$((line_start_byte + 1))  # 加上换行符
            else
                line_start_byte=1
            fi
            local char_pos=$((byte_pos - line_start_byte + 1))
            
            echo -e "${YELLOW}🔍 First difference at line $line_num, character $char_pos:${NC}"
            echo -e "${RED}Your output (line $line_num): ${NC}\"$actual_line\""
            echo -e "${GREEN}Expected (line $line_num):    ${NC}\"$expected_line\""
            
            # 用箭头指示不同位置
            if [[ $char_pos -le ${#actual_line} ]]; then
                local pointer=$(printf "%*s^" $((char_pos + 25)) "")  # 25是前缀长度调整
                echo -e "${YELLOW}$pointer${NC}"
            fi
        else
            echo -e "${YELLOW}🔍 Files differ in structure (different line counts or EOF)${NC}"
        fi
    fi
}

# 截断输出
truncate_output() {
    local file="$1"
    local limit="$2"
    
    if [[ $(wc -c < "$file") -gt $limit ]]; then
        head -c $limit "$file"
        echo -e "\n...(truncated)"
    else
        cat "$file"
    fi
}

# 高亮编译错误关键信息
highlight_compile_errors() {
    local error_file="$1"
    
    if [[ ! -f "$error_file" || ! -s "$error_file" ]]; then
        return
    fi
    
    echo -e "${RED}🚨 Compilation Errors:${NC}"
    
    # 简化版本，避免颜色代码冲突
    while IFS= read -r line; do
        # 只高亮最重要的信息，避免过度处理
        if [[ "$line" =~ error: ]]; then
            echo -e "${RED}$line${NC}"
        elif [[ "$line" =~ warning: ]]; then
            echo -e "${YELLOW}$line${NC}"
        elif [[ "$line" =~ note: ]]; then
            echo -e "${BLUE}$line${NC}"
        else
            echo "$line"
        fi
    done < "$error_file"
}

# 生成唯一临时文件名
generate_temp_file() {
    local prefix="$1"
    echo "/tmp/${prefix}_$$_$(date +%s%N)"
}

# 初始化
init_icpc() {
    check_dependencies
    load_config
    
    # 设置全局唯一临时文件名
    COMPILE_ERROR_FILE=$(generate_temp_file "compile_error")
    MEMORY_USAGE_FILE=$(generate_temp_file "memory_usage")
    EXPECTED_CLEAN_FILE=$(generate_temp_file "expected_clean")
    ACTUAL_CLEAN_FILE=$(generate_temp_file "actual_clean")
}