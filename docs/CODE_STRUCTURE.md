# 🗂️ ICPC系统代码结构导航

> **快速定位**: 想修改什么功能，直接看这里就知道去哪个文件的哪一行！

## 📁 文件定位图

```
~/.local/bin/
├── 🔧 icpc_lib.sh          # 📍 核心库 - 所有共享功能
├── 🏗️ build               # 📍 创建题目环境
├── ⚡ make                # 📍 增量编译
├── ▶️ run                 # 📍 测试运行
├── ▶️ run.backup          # 📍 run命令备份
├── ➕ add                 # 📍 添加测试用例  
├── 🧹 clean               # 📍 清理环境
├── 🎲 pai                 # 📍 自动对拍
└── ⚙️ settings            # 📍 配置管理
```

## 🎯 功能定位表

| 想要修改的功能 | 文件位置 | 函数名 | 大概行数 |
|-------------|---------|--------|---------|
| **编译参数** | `icpc_lib.sh` | `DEFAULT_COMPILE_FLAGS` | 第24行 |
| **编译命令** | `make` | `cmd_make()` | 第10-85行 |
| **增量编译逻辑** | `make` | 主编译逻辑 | 第64行 |
| **创建题目** | `build` | `cmd_build()` | 第10-71行 |
| **测试运行** | `run` | `cmd_run()` | 第134-225行 |
| **ICPC输出比较** | `run` | `run_test_case()` | 第51-131行 |
| **输出差异检测** | `icpc_lib.sh` | `find_first_diff()` | 第120-162行 |
| **对拍逻辑** | `pai` | `cmd_pai()` | 第10-130行 |
| **配置管理** | `settings` | `cmd_settings()` | 第10-84行 |
| **错误处理** | `icpc_lib.sh` | `handle_error()` | 第62-65行 |
| **彩色输出** | `icpc_lib.sh` | `success()/error()` 等 | 第53-59行 |
| **默认配置** | `icpc_lib.sh` | `load_config()` | 第27-40行 |
| **临时文件管理** | `icpc_lib.sh` | `generate_temp_file()` | 第203-206行 |
| **内存使用监控** | `run` | `/usr/bin/time -f "%M"` | 第80行 |

## 🔧 核心库详解 (`icpc_lib.sh`)

### 配置相关 (修改默认设置)
```bash
# 📍 第18-25行 - 修改默认配置
DEFAULT_TIMEOUT=2000                          # 🎯 默认超时时间
DEFAULT_PAIRS=10000                           # 🎯 默认对拍组数  
DEFAULT_OUTPUT_LIMIT=2048                     # 🎯 默认输出限制
DEFAULT_COMPILE_FLAGS="-std=c++20 -O2 -Wall" # 🎯 默认编译参数

# 📍 第27-40行 - 配置加载逻辑
load_config() {
    # 🎯 在这里修改配置文件加载逻辑
}
```

### 输出格式 (修改提示信息)
```bash
# 📍 第97-125行 - 输出格式函数
success() {    # 🎯 绿色成功信息 ✅
error() {      # 🎯 红色错误信息 ❌  
warning() {    # 🎯 黄色警告信息 ⚠️
compile_msg() {# 🎯 青色编译信息 🔨
```

### 工具函数 (修改核心逻辑)
```bash
# 📍 第88-95行 - 问题名验证
validate_problem() {  # 🎯 问题名验证规则 (字母数字下划线)

# 📍 第77-85行 - 依赖检查  
check_dependencies() { # 🎯 依赖检查逻辑 (g++, timeout, diff)

# 📍 第62-65行 - 错误处理
handle_error() {      # 🎯 错误处理机制

# 📍 第97-117行 - ICPC标准输出比较
compare_output() {    # 🎯 ICPC标准比较 (忽略行末空格和文件末空行)

# 📍 第120-162行 - 差异检测
find_first_diff() {   # 🎯 精确定位第一个不同字符位置

# 📍 第203-206行 - 临时文件管理
generate_temp_file() { # 🎯 生成唯一临时文件名 (/tmp/prefix_$$_timestamp)
```

## ⚡ make命令详解 (`~/.local/bin/make`)

### 主要修改点
```bash
# 📍 第10-32行 - 帮助信息
if [[ $# -eq 1 && "$1" == "--help" ]]; then
    # 🎯 修改帮助文本内容

# 📍 第47-48行 - 问题名验证
validate_problem "$problem" || return 1
# 🎯 在这里添加额外的验证逻辑

# 📍 第58-77行 - 核心编译逻辑  
if CXXFLAGS="$COMPILE_FLAGS" /usr/bin/make "$exe_file" 2>/tmp/compile_error; then
    # 🎯 修改编译成功后的处理
else  
    # 🎯 修改编译失败后的处理
```

### 性能优化点
```bash
# 📍 第62行 - 调用系统make
/usr/bin/make "$exe_file"  # 🎯 这里是增量编译的关键
```

## ▶️ run命令详解 (`~/.local/bin/run`)

### ICPC比较逻辑
```bash
# 📍 第44-130行 - 测试用例运行
run_test_case() {
    # 🎯 第70-90行: 程序执行逻辑
    # 🎯 第95-120行: ICPC标准输出比较
    # 🎯 第125-130行: 结果展示
}

# 📍 第130-180行 - 主运行逻辑
cmd_run() {
    # 🎯 第153-156行: 单测试用例
    # 🎯 第158-179行: 全部测试用例
}
```

### 修改测试输出格式
```bash
# 📍 第100-120行左右 - 修改测试结果显示
echo -e "${GREEN}📝 Test $test_case: ✅ PASS${NC}"  # 🎯 成功格式
echo -e "${RED}📝 Test $test_case: ❌ FAIL${NC}"    # 🎯 失败格式
```

## 🏗️ build命令详解 (`~/.local/bin/build`)

### 批量创建逻辑
```bash
# 📍 第35-60行 - 单个问题创建
create_problem() {
    # 🎯 第40-45行: .cpp文件创建
    # 🎯 第50-55行: 问题目录创建
}

# 📍 第70-100行 - 批量处理
for problem in "$@"; do
    # 🎯 在这里修改批量创建的逻辑
done
```

## 🎲 pai命令详解 (`~/.local/bin/pai`)

### 对拍核心逻辑
```bash
# 📍 第40-80行 - 程序编译
# 🎯 第45行: 生成器编译
# 🎯 第50行: 标准程序编译  
# 🎯 第55行: 解题程序编译

# 📍 第90-140行 - 对拍循环
for ((i=1; i<=PAIRS; i++)); do
    # 🎯 第95行: 生成测试数据
    # 🎯 第100行: 运行标准程序
    # 🎯 第105行: 运行解题程序
    # 🎯 第110行: 比较输出
done
```

## ⚙️ settings命令详解 (`~/.local/bin/settings`)

### 配置修改逻辑  
```bash
# 📍 第25-80行 - 配置修改函数
case "$1" in
    "timeout")   # 🎯 第30行: 超时设置
    "pairs")     # 🎯 第40行: 对拍组数
    "output")    # 🎯 第50行: 输出限制  
esac
```

## 🚀 快速修改指南

### 想要修改编译参数？
1. 打开 `~/.local/bin/icpc_lib.sh`
2. 找到第24行 `DEFAULT_COMPILE_FLAGS="-std=c++20 -O2 -Wall"`
3. 修改引号内的参数

### 想要修改成功/错误提示？
1. 打开 `~/.local/bin/icpc_lib.sh` 
2. 找到第54行的 `success()` 等输出函数
3. 修改 `echo -e` 后面的文本

### 想要添加新的配置选项？
1. 在 `~/.local/bin/icpc_lib.sh` 第21-24行添加 `DEFAULT_XXX=值`
2. 在 `load_config()` 函数（第27行）中添加对应配置加载
3. 在 `~/.local/bin/settings` 的 case 语句中添加新选项

### 想要修改ICPC比较规则？
1. 打开 `~/.local/bin/icpc_lib.sh`
2. 找到第98行的 `compare_output()` 函数
3. 修改 `sed` 命令或比较条件

### 想要改变编译行为？
1. 打开 `~/.local/bin/make`
2. 找到第64行的 `/usr/bin/make` 调用
3. 修改编译命令或添加额外处理

### 想要修改差异检测？
1. 打开 `~/.local/bin/icpc_lib.sh`
2. 找到第120行的 `find_first_diff()` 函数
3. 修改 `cmp` 命令或差异显示格式

## 🎯 常见修改场景

| 修改需求 | 文件 | 位置 | 说明 |
|---------|------|------|------|
| 改编译器 | `icpc_lib.sh` | 24行 | 修改 `COMPILE_FLAGS` |
| 改超时时间 | `icpc_lib.sh` | 21行 | 修改 `DEFAULT_TIMEOUT` |
| 改提示颜色 | `icpc_lib.sh` | 8-16行 | 修改颜色定义 |
| 改帮助文本 | 各命令文件 | ~15行 | 修改 `--help` 部分 |
| 改文件命名 | `build` | ~45行 | 修改文件创建逻辑 |
| 改测试输出 | `run` | ~110行 | 修改结果显示格式 |
| 添加新命令 | 新文件 | 全部 | 复制现有命令模板 |

## 📝 修改模板

### 添加新命令模板
```bash
#!/bin/bash
# 新命令: ~/.local/bin/新命令名

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/icpc_lib.sh"

init_icpc

cmd_新命令() {
    # 帮助信息
    if [[ $# -eq 1 && "$1" == "--help" ]]; then
        echo "🔧 新命令 - 功能描述"
        echo "用法: 新命令 [参数]"
        return 0
    fi
    
    # 参数验证
    validate_problem "$1" || return 1
    
    # 核心逻辑
    # 成功提示
    success "操作完成"
}

cmd_新命令 "$@"
```

现在你可以快速定位任何想要修改的功能了！🎯