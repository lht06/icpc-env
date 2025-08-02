# 🏆 ICPC竞赛环境 (ICPC Environment)

> 专为ICPC竞赛设计的高效C++开发环境，支持增量编译、智能测试、自动对拍

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Platform](https://img.shields.io/badge/Platform-Linux%20%7C%20macOS-blue.svg)](https://github.com/callmeplayxcpc/icpc-env)

## ✨ 特色功能

- ⚡ **极速增量编译**: 未修改文件2-3ms，修改文件~400ms（使用系统make）
- 🎯 **ICPC标准**: 严格按照ICPC规则比较输出，忽略行末空格和文件末空行
- 🎨 **可视化界面**: 彩色输出，清晰的✅/❌状态指示，实时编译时间显示
- 💾 **内存监控**: 每个测试用例显示内存使用量（KB）
- 🔍 **智能差异检测**: 精确定位输出差异的行号和字符位置
- 📁 **零依赖**: 无需Makefile文件，利用make内置规则，支持C++20标准
- 🔄 **完全兼容**: 支持跨目录工作，配置持久化，错误自动恢复

## 🚀 快速安装

### 一键安装
```bash
git clone https://github.com/your-username/icpc-env.git
cd icpc-env
./install.sh
```

### 手动安装
```bash
git clone https://github.com/your-username/icpc-env.git
cd icpc-env
cp bin/* ~/.local/bin/
chmod +x ~/.local/bin/{build,make,run,add,clean,pai,settings}
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

安装完成后重启终端或运行 `source ~/.bashrc`

## 📖 快速开始

```bash
# 创建题目环境 (自动复制模板)
build A B C

# 编译代码 (增量编译)
make A

# 运行测试 (自动编译+测试)
run A

# 添加测试用例
add A A2 A3

# 自动对拍
pai gen std solution

# 查看配置
settings
```

## 🛠️ 核心命令

| 命令 | 功能 | 示例 |
|------|------|------|
| `build` | 创建题目环境 | `build A B C` |
| `make` | 增量编译 | `make A` |
| `run` | 智能测试运行 | `run A` 或 `run A A1` |
| `add` | 添加测试用例 | `add A A2 A3` |
| `clean` | 清理环境 | `clean A` |
| `pai` | 自动对拍 | `pai gen std solution` |
| `settings` | 配置管理 | `settings timeout 3000` |

## 📊 性能指标

- **增量编译**: 未修改文件2-3ms，修改文件~400ms
- **批量操作**: 支持26题同时创建，零失败率
- **内存监控**: 实时显示每个测试用例的内存使用
- **差异检测**: 精确定位到字符级别的输出差异
- **ICPC兼容**: 100%遵循ICPC输出比较标准

## 🔧 系统要求

- **操作系统**: Linux, macOS
- **编译器**: g++ (支持C++20)
- **依赖**: make, diff, timeout

## 📁 项目结构

```
icpc-env/
├── bin/                    # 核心脚本
│   ├── build              # 题目创建
│   ├── make               # 增量编译
│   ├── run                # 测试运行
│   ├── add                # 测试用例管理
│   ├── clean              # 环境清理
│   ├── pai                # 自动对拍
│   ├── settings           # 配置管理
│   └── icpc_lib.sh        # 核心库
├── docs/                   # 详细文档
│   ├── CLAUDE.md          # 技术架构文档
│   ├── ICPC_MANUAL.md     # 用户手册
│   ├── ICPC_DEVELOPMENT.md # 开发文档
│   └── CODE_STRUCTURE.md   # 代码结构导航
├── install.sh             # 自动安装脚本
└── README.md              # 项目说明
```

## 📚 完整文档

- [📖 用户手册](docs/ICPC_MANUAL.md) - 详细使用说明和示例
- [🏗️ 技术架构](docs/CLAUDE.md) - 系统架构和技术细节  
- [👨‍💻 开发文档](docs/ICPC_DEVELOPMENT.md) - 开发和维护指南
- [🗺️ 代码导航](docs/CODE_STRUCTURE.md) - 快速定位代码位置

## 🎯 使用场景

### 竞赛场景
```bash
# 比赛开始前
echo '#include <bits/stdc++.h>' > temp.cpp
build A B C D E F

# 做题流程
run A A1         # 验证样例
add A A2 A3      # 添加更多测试
run A            # 全量测试

# 复杂题目对拍
pai gen std solution
```

### 练习场景
```bash
# 刷题练习
build practice
make practice    # 快速编译验证
run practice     # 测试所有用例
```

## ⚙️ 配置选项

```bash
settings                    # 查看所有配置
settings timeout 3000       # 设置超时时间(ms)
settings pairs 5000         # 设置对拍组数
settings output 4096        # 设置输出截断字节数
```

**默认配置:**
- 超时: 2000ms
- 对拍: 10000组
- 输出截断: 2048字节
- 编译参数: `-std=c++20 -O2 -Wall`

## 🐛 故障排除

### 命令找不到
```bash
# 检查PATH
echo $PATH | grep ~/.local/bin

# 重新设置PATH
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

### 编译失败
```bash
# 检查编译器
g++ --version
which g++

# 检查依赖
sudo apt-get install g++ make diffutils  # Ubuntu
brew install gcc make diffutils          # macOS
```

## 🤝 贡献

欢迎提交Issue和Pull Request！

1. Fork 这个仓库
2. 创建功能分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 打开Pull Request

## 📄 许可证

本项目采用 MIT 许可证 - 查看 [LICENSE](LICENSE) 文件了解详情

## 🙏 致谢

- 感谢所有ICPC竞赛选手的反馈和建议
- 感谢开源社区的工具和库支持

---

⭐ 如果这个项目对你有帮助，请给个星标支持！