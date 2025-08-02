# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## ICPC Competition Environment

This repository contains a complete ICPC (International Collegiate Programming Contest) development environment with globally installed command-line tools designed for competitive programming.

## Architecture Overview

The system consists of 7 global shell commands installed in `~/.local/bin/` that provide a complete C++ competitive programming workflow:

- **build**: Creates problem environments with template copying
- **make**: Incremental compilation using system make with C++20 standards
- **run**: Intelligent test runner with ICPC-standard output comparison
- **add**: Test case management 
- **clean**: Complete problem cleanup
- **pai**: Automated program comparison (对拍)
- **settings**: Configuration management

All commands share a common library (`icpc_lib.sh`) that provides:
- ICPC-standard output comparison (ignores trailing spaces and newlines)
- Colored emoji output for status indication
- Robust error handling and input validation
- Configurable timeouts and limits
- Unique temporary file generation for safety

## Common Commands

### Development Workflow
```bash
# Create problem environment (copies from temp.cpp if exists)
build A B C

# Compile with incremental build support
make A

# Run all test cases with automatic compilation
run A

# Run specific test case
run A A1

# Add additional test cases
add A A2 A3

# Clean up problem completely
clean A
```

### Testing and Validation
```bash
# Automated comparison testing (requires gen.cpp, std.cpp, solution.cpp)
pai gen std solution

# Configure system settings
settings timeout 3000
settings pairs 5000
settings output 4096
```

## Key Technical Details

**Compilation**: Uses system `make` with `CXXFLAGS="-std=c++20 -O2 -Wall"` for incremental compilation. Unchanged files compile in ~2-3ms vs ~400-450ms for modified files.

**Output Comparison**: Implements ICPC judging standards using `compare_output()` function - ignores trailing whitespace and empty lines at file end, preserves internal spacing. Includes detailed diff reporting with first difference location.

**File Structure**: Each problem creates:
- `{problem}.cpp` - source code
- `Problem{problem}/` directory with `{problem}1.in`, `{problem}1.ans`, `{problem}1.out` files

**Configuration**: Stored in `~/.icpc_config` with settings for:
- `TIMEOUT` (default 2000ms, current: 3000ms)
- `PAIRS` (default 10000, current: 5)
- `OUTPUT_LIMIT` (default 2048 bytes, current: 4096 bytes)
- `COMPILE_FLAGS="-std=c++20 -O2 -Wall"`

**Error Handling**: All commands use shared error handling through `icpc_lib.sh`:
- `validate_problem()` - validates problem names (alphanumeric + underscore only)
- `handle_error()` - unified error handler with line reporting
- Colorized output with emojis for status indication
- Proper trap management for compilation operations

**Memory Tracking**: Uses `/usr/bin/time -f "%M"` to track memory usage in KB for each test case.

**Unique Temporary Files**: All temporary files use process ID and timestamp to avoid conflicts:
- `generate_temp_file()` creates `/tmp/{prefix}_$$_$(date +%s%N)` format files

## Installation Status

The system is fully installed and configured:
- All commands are in `~/.local/bin/` and added to PATH
- Configuration file at `~/.icpc_config`
- Complete manual at `ICPC_MANUAL.md`
- Development docs at `ICPC_DEVELOPMENT.md` and `CODE_STRUCTURE.md`

If commands are not found, run `source ~/.bashrc` to reload PATH configuration.

## Script Implementation Details

**File Locations**: 
- Main scripts: `~/.local/bin/{build,make,run,add,clean,pai,settings}`
- Core library: `~/.local/bin/icpc_lib.sh`
- Backup: `~/.local/bin/run.backup`

**Shared Functions**:
- All scripts source `icpc_lib.sh` and call `init_icpc()` for initialization
- Consistent `--help` parameter handling across all commands
- Error handling with `set -uo pipefail` and trap mechanisms
- Colorized output functions: `success()`, `error()`, `warning()`, `compile_msg()`, `test_pass()`, `test_fail()`

**Performance Optimizations**:
- System make integration for true incremental compilation
- Compilation time tracking with millisecond precision
- Memory usage monitoring for each test case
- Efficient ICPC-standard output comparison with temporary file cleanup