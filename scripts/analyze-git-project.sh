#!/bin/bash
#
# Git项目深度分析脚本
# 支持多维度分析、并行执行、多种输出格式
#

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 默认配置
PROJECT_PATH=""
OUTPUT_DIR="./analysis-results"
PARALLEL=false
FORMAT="markdown"
DIMENSIONS=""
ALL=false

# 帮助信息
show_help() {
    cat << EOF
Git项目深度分析工具

用法: analyze-git-project [options] <project-path>

选项:
  --all                   执行所有维度分析
  --dimension <name>      执行特定维度分析 (structure|architecture|modules|flow|config)
  --parallel              并行执行分析
  --output <path>         输出目录 (默认: ./analysis-results)
  --format <type>         输出格式 (markdown|json|feishu)
  -h, --help              显示帮助信息

示例:
  # 完整分析（串行）
  analyze-git-project /tmp/my-project --all

  # 完整分析（并行）
  analyze-git-project /tmp/my-project --all --parallel

  # 单维度分析
  analyze-git-project /tmp/my-project --dimension architecture

  # 输出到飞书
  analyze-git-project /tmp/my-project --all --format feishu

EOF
}

# 日志函数
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检查项目路径
check_project() {
    local project_path="$1"

    if [ ! -d "$project_path" ]; then
        log_error "项目路径不存在: $project_path"
        exit 1
    fi

    if [ ! -d "$project_path/.git" ]; then
        log_warn "不是Git仓库，将作为普通目录分析"
    fi

    log_success "项目验证通过: $project_path"
}

# 创建输出目录
create_output_dir() {
    local output_dir="$1"

    if [ ! -d "$output_dir" ]; then
        mkdir -p "$output_dir"
        log_info "创建输出目录: $output_dir"
    fi
}

# 结构分析
analyze_structure() {
    local project_path="$1"
    local output_dir="$2"

    log_info "开始结构分析..."

    local output_file="$output_dir/structure-analysis.md"

    cat > "$output_file" << 'EOF'
# 📁 项目结构分析

## 目录树结构

EOF

    # 生成目录树（深度3层）
    if command -v tree &> /dev/null; then
        tree -L 3 -I 'node_modules|.git|dist|build' "$project_path" >> "$output_file"
    else
        find "$project_path" -maxdepth 3 -not -path '*/node_modules/*' -not -path '*/.git/*' | sed 's|[^/]*/| |g' >> "$output_file"
    fi

    cat >> "$output_file" << 'EOF'

## 文件类型分布

EOF

    # 统计文件类型
    find "$project_path" -type f -not -path '*/node_modules/*' -not -path '*/.git/*' -not -path '*/dist/*' | \
        sed 's/.*\.//' | \
        sort | uniq -c | sort -rn | \
        awk '{print "- " $2 " : " $1 " 个文件"}' >> "$output_file"

    cat >> "$output_file" << 'EOF'

## 代码行数统计

EOF

    # 统计代码行数（如果安装了 cloc）
    if command -v cloc &> /dev/null; then
        cloc "$project_path" --quiet --exclude-dir=node_modules,.git,dist,build >> "$output_file"
    else
        echo "（需要安装 cloc 才能显示详细统计）" >> "$output_file"
    fi

    log_success "结构分析完成: $output_file"
}

# 架构分析
analyze_architecture() {
    local project_path="$1"
    local output_dir="$2"

    log_info "开始架构分析..."

    local output_file="$output_dir/architecture-analysis.md"

    cat > "$output_file" << EOF
# 🏗️ 项目架构分析

## 项目类型识别

EOF

    # 识别项目类型
    if [ -f "$project_path/package.json" ]; then
        echo "- **前端项目** (Node.js/JavaScript)" >> "$output_file"

        # 检查框架
        if grep -q '"react"' "$project_path/package.json" 2>/dev/null; then
            echo "  - 框架: React"
        fi
        if grep -q '"vue"' "$project_path/package.json" 2>/dev/null; then
            echo "  - 框架: Vue"
        fi
        if grep -q '"@angular"' "$project_path/package.json" 2>/dev/null; then
            echo "  - 框架: Angular"
        fi
    fi

    if [ -f "$project_path/pom.xml" ]; then
        echo "- **Java项目** (Maven)" >> "$output_file"
    fi

    if [ -f "$project_path/build.gradle" ]; then
        echo "- **Java项目** (Gradle)" >> "$output_file"
    fi

    if [ -f "$project_path/requirements.txt" ] || [ -f "$project_path/setup.py" ]; then
        echo "- **Python项目**" >> "$output_file"
    fi

    if [ -f "$project_path/go.mod" ]; then
        echo "- **Go项目**" >> "$output_file"
    fi

    if [ -f "$project_path/Cargo.toml" ]; then
        echo "- **Rust项目**" >> "$output_file"
    fi

    cat >> "$output_file" << 'EOF'

## 目录组织模式

EOF

    # 分析目录组织
    if [ -d "$project_path/src" ]; then
        echo "- 标准源码目录结构 (/src)" >> "$output_file"
    fi

    if [ -d "$project_path/app" ]; then
        echo "- 应用目录结构 (/app)" >> "$output_file"
    fi

    if [ -d "$project_path/lib" ]; then
        echo "- 库目录结构 (/lib)" >> "$output_file"
    fi

    if [ -d "$project_path/components" ]; then
        echo "- 组件化结构 (/components)" >> "$output_file"
    fi

    if [ -d "$project_path/modules" ]; then
        echo "- 模块化结构 (/modules)" >> "$output_file"
    fi

    cat >> "$output_file" << 'EOF'

## 架构推断

EOF

    # 推断架构模式
    if [ -d "$project_path/src/main" ] && [ -d "$project_path/src/test" ]; then
        echo "- **Maven标准目录布局**" >> "$output_file"
    fi

    if [ -d "$project_path/model" ] && [ -d "$project_path/view" ] && [ -d "$project_path/controller" ]; then
        echo "- **MVC架构**" >> "$output_file"
    fi

    if find "$project_path" -type d -name "services" -o -name "api" -o -name "handlers" | grep -q .; then
        echo "- **分层架构** (服务层、API层)" >> "$output_file"
    fi

    if find "$project_path" -type d -name "microservices" -o -name "services" | grep -q .; then
        echo "- **微服务架构**" >> "$output_file"
    fi

    log_success "架构分析完成: $output_file"
}

# 模块关系分析
analyze_modules() {
    local project_path="$1"
    local output_dir="$2"

    log_info "开始模块关系分析..."

    local output_file="$output_dir/modules-analysis.md"

    cat > "$output_file" << 'EOF'
# 🔗 模块关系分析

## 顶层模块

EOF

    # 列出顶层目录
    find "$project_path" -maxdepth 1 -type d -not -name '.*' -not -name 'node_modules' -not -name 'dist' -not -name 'build' | \
        while read dir; do
            local basename=$(basename "$dir")
            local file_count=$(find "$dir" -type f | wc -l)
            echo "- **$basename** ($file_count 个文件)"
        done >> "$output_file"

    cat >> "$output_file" << 'EOF'

## 依赖关系

EOF

    # 分析import/require关系（简化版）
    if [ -d "$project_path/src" ]; then
        echo "分析源代码依赖..." >> "$output_file"

        # 对于JavaScript/TypeScript项目
        find "$project_path/src" -type f \( -name "*.js" -o -name "*.ts" -o -name "*.jsx" -o -name "*.tsx" \) -exec grep -h "import.*from" {} \; 2>/dev/null | \
            sed "s/.*from ['\"]\(.*\)['\"].*/\1/" | \
            grep -v "^[\./]" | \
            sort | uniq | head -20 | \
            awk '{print "- " $1}' >> "$output_file" || true
    fi

    log_success "模块关系分析完成: $output_file"
}

# 代码流程分析
analyze_flow() {
    local project_path="$1"
    local output_dir="$2"

    log_info "开始代码流程分析..."

    local output_file="$output_dir/flow-analysis.md"

    cat > "$output_file" << EOF
# 🔄 代码流程分析

## 入口点识别

EOF

    # 查找可能的入口点
    if [ -f "$project_path/index.js" ] || [ -f "$project_path/index.ts" ]; then
        echo "- JavaScript/TypeScript入口: index.js/ts" >> "$output_file"
    fi

    if [ -f "$project_path/main.go" ]; then
        echo "- Go入口: main.go" >> "$output_file"
    fi

    if [ -f "$project_path/main.py" ]; then
        echo "- Python入口: main.py" >> "$output_file"
    fi

    if [ -f "$project_path/Main.java" ]; then
        echo "- Java入口: Main.java" >> "$output_file"
    fi

    cat >> "$output_file" << 'EOF'

## 核心功能流程

*注：详细的代码流程分析需要人工理解项目逻辑。*

### 推荐的分析步骤：

1. **从入口点开始** - 找到程序启动的位置
2. **追踪主流程** - 理解主要的执行路径
3. **识别关键函数** - 找到核心业务逻辑
4. **绘制调用图** - 理解函数间的关系

EOF

    log_success "代码流程分析完成: $output_file"
}

# 配置分析
analyze_config() {
    local project_path="$1"
    local output_dir="$2"

    log_info "开始配置分析..."

    local output_file="$output_file/config-analysis.md"

    cat > "$output_file" << 'EOF'
# ⚙️ 配置分析

## 配置文件

EOF

    # 列出所有配置文件
    local config_files=(
        "package.json"
        "tsconfig.json"
        ".eslintrc*"
        ".prettierrc*"
        "pom.xml"
        "build.gradle"
        "requirements.txt"
        "setup.py"
        "go.mod"
        "Cargo.toml"
        ".env*"
        "docker-compose.yml"
        "Dockerfile"
        "Makefile"
        ".gitignore"
    )

    for pattern in "${config_files[@]}"; do
        find "$project_path" -maxdepth 2 -name "$pattern" -type f -exec echo "- {}" \; >> "$output_file" 2>/dev/null || true
    done

    cat >> "$output_file" << 'EOF'

## 构建系统

EOF

    # 识别构建系统
    if [ -f "$project_path/package.json" ]; then
        echo "- **npm/yarn** (Node.js)" >> "$output_file"
        if grep -q '"build"' "$project_path/package.json"; then
            echo "  - 构建命令: npm run build" >> "$output_file"
        fi
    fi

    if [ -f "$project_path/pom.xml" ]; then
        echo "- **Maven** (Java)" >> "$output_file"
    fi

    if [ -f "$project_path/build.gradle" ]; then
        echo "- **Gradle** (Java/Groovy)" >> "$output_file"
    fi

    if [ -f "$project_path/Makefile" ]; then
        echo "- **Make**" >> "$output_file"
    fi

    if [ -f "$project_path/CMakeLists.txt" ]; then
        echo "- **CMake**" >> "$output_file"
    fi

    cat >> "$output_file" << 'EOF'

## 依赖管理

EOF

    # 列出主要依赖（如果有package.json）
    if [ -f "$project_path/package.json" ]; then
        echo "### npm dependencies" >> "$output_file"
        echo "" >> "$output_file"
        cat "$project_path/package.json" | grep -A 100 '"dependencies"' | grep -B 100 '"' | sed 's/^\s*//' | sed 's/"\(.*\)": "\(.*\)".*/- \1: \2/' | grep "^- " | head -20 >> "$output_file" || true
    fi

    log_success "配置分析完成: $output_file"
}

# 生成总报告
generate_report() {
    local output_dir="$1"
    local format="$2"

    log_info "生成总报告..."

    local report_file="$output_dir/ANALYSIS_REPORT.md"

    cat > "$report_file" << EOF
# Git项目深度分析报告

**生成时间:** $(date '+%Y-%m-%d %H:%M:%S')
**项目路径:** $PROJECT_PATH

---

EOF

    # 合并所有分析结果
    for dim_file in "$output_dir"/*-analysis.md; do
        if [ -f "$dim_file" ]; then
            cat "$dim_file" >> "$report_file"
            echo "" >> "$report_file"
        fi
    done

    log_success "总报告生成完成: $report_file"

    # 如果是飞书格式，触发发布
    if [ "$format" = "feishu" ]; then
        log_info "准备发布到飞书..."
        # 飞书发布逻辑需要在外部处理
    fi
}

# 主函数
main() {
    # 解析参数
    while [[ $# -gt 0 ]]; do
        case $1 in
            --all)
                ALL=true
                shift
                ;;
            --dimension)
                DIMENSIONS="$DIMENSIONS $2"
                shift 2
                ;;
            --parallel)
                PARALLEL=true
                shift
                ;;
            --output)
                OUTPUT_DIR="$2"
                shift 2
                ;;
            --format)
                FORMAT="$2"
                shift 2
                ;;
            -h|--help)
                show_help
                exit 0
                ;;
            *)
                PROJECT_PATH="$1"
                shift
                ;;
        esac
    done

    # 验证参数
    if [ -z "$PROJECT_PATH" ]; then
        log_error "缺少项目路径参数"
        show_help
        exit 1
    fi

    # 检查项目
    check_project "$PROJECT_PATH"

    # 创建输出目录
    create_output_dir "$OUTPUT_DIR"

    # 确定分析维度
    if [ "$ALL" = true ]; then
        DIMENSIONS="structure architecture modules flow config"
    fi

    if [ -z "$DIMENSIONS" ]; then
        log_error "请指定分析维度或使用 --all"
        exit 1
    fi

    # 执行分析
    log_info "开始分析项目: $PROJECT_PATH"
    log_info "分析维度: $DIMENSIONS"
    log_info "输出目录: $OUTPUT_DIR"
    log_info "并行模式: $PARALLEL"

    if [ "$PARALLEL" = true ]; then
        # 并行执行
        for dim in $DIMENSIONS; do
            analyze_$dim "$PROJECT_PATH" "$OUTPUT_DIR" &
        done
        wait
    else
        # 串行执行
        for dim in $DIMENSIONS; do
            analyze_$dim "$PROJECT_PATH" "$OUTPUT_DIR"
        done
    fi

    # 生成总报告
    generate_report "$OUTPUT_DIR" "$FORMAT"

    log_success "分析完成！"
    echo ""
    echo "报告位置: $OUTPUT_DIR/ANALYSIS_REPORT.md"
}

# 运行主函数
main "$@"
