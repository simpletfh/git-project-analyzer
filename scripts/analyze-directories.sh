#!/bin/bash
#
# 目录级深度分析脚本
# 对项目中的每个重要目录进行详细分析
#

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 配置
PROJECT_PATH=""
OUTPUT_DIR=""
PARALLEL=false
MAX_JOBS=4
REVIEW_DOCUMENT=false
REVIEW_STRICT=false
REVIEW_AUTO_FIX=false

# 帮助信息
show_help() {
    cat << EOF
目录级深度分析工具

用法: analyze-directories <project-path> --output <output-dir> [options]

参数:
  project-path          项目路径

选项:
  --output <path>       输出目录 (必需)
  --parallel            并行分析目录
  --max-jobs <n>        最大并行任务数 (默认: 4)
  --review              启用文档审核校验
  --review-strict       严格审核模式（警告视为失败）
  --review-auto-fix     自动修复可修复的问题
  -h, --help            显示帮助信息

示例:
  # 分析所有目录
  analyze-directories /tmp/my-project --output /tmp/analysis

  # 并行分析
  analyze-directories /tmp/my-project --output /tmp/analysis --parallel

EOF
}

# 日志函数
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 分析单个目录
analyze_single_directory() {
    local project_path="$1"
    local dir_name="$2"
    local output_dir="$3"

    log_info "分析目录: $dir_name"

    local dir_path="$project_path/$dir_name"
    local analysis_file="$output_dir/${dir_name//\//-}_analysis.md"

    # 跳过不存在的目录
    if [ ! -d "$dir_path" ]; then
        log_error "目录不存在: $dir_path"
        return 1
    fi

    # 创建目录分析文件
    cat > "$analysis_file" << EOF
# 📂 目录分析: $dir_name

## 目录信息

**路径:** \`$dir_name\`
**类型:** $(get_directory_type "$dir_path")
**文件数:** $(find "$dir_path" -type f | wc -l)
**子目录数:** $(find "$dir_path" -type d | wc -l)

---

## 目录结构

\`\`\`
$(find "$dir_path" -maxdepth 2 -type f -o -type d | head -30 | sed "s|$dir_path||" | sed 's|^|/|' | sort)
\`\`\`

$(if [ $(find "$dir_path" -type f | wc -l) -gt 30 ]; then
echo ""
echo "*（仅显示前30个文件，完整列表见附录）*"
fi)

---

## 文件类型统计

| 扩展名 | 数量 | 说明 |
|--------|------|------|
$(find "$dir_path" -type f -name "*.*" | sed 's/.*\.//' | sort | uniq -c | sort -rn | head -10 | awk '{printf "| \`%s\` | %d | 文件 |\n", $2, $1}')

---

## 代码行数统计

\`\`\`
$(if command -v cloc &> /dev/null; then
    cloc "$dir_path" --quiet 2>/dev/null || echo "cloc统计失败"
else
    echo "（需要安装 cloc 才能显示详细统计）"
fi)
\`\`\`

---

$(analyze_directory_content "$dir_path" "$dir_name")

---

EOF

    log_success "目录分析完成: $dir_name"
}

# 获取目录类型
get_directory_type() {
    local dir_path="$1"

    # 检查是否有特定文件
    if [ -f "$dir_path/package.json" ]; then
        echo "Node.js项目"
    elif [ -f "$dir_path/pom.xml" ]; then
        echo "Maven项目"
    elif [ -f "$dir_path/build.gradle" ]; then
        echo "Gradle项目"
    elif [ -f "$dir_path/requirements.txt" ] || [ -f "$dir_path/setup.py" ]; then
        echo "Python项目"
    elif [ -f "$dir_path/go.mod" ]; then
        echo "Go项目"
    elif [ -f "$dir_path/Cargo.toml" ]; then
        echo "Rust项目"
    elif ls "$dir_path"/*.md 1> /dev/null 2>&1; then
        echo "文档目录"
    elif ls "$dir_path"/*.ts "$dir_path"/*.js 1> /dev/null 2>&1; then
        echo "代码目录"
    else
        echo "通用目录"
    fi
}

# 分析目录内容
analyze_directory_content() {
    local dir_path="$1"
    local dir_name="$2"

    # 根据目录名判断分析策略
    case "$dir_name" in
        *skill*|*Skill*)
            analyze_skill_directory "$dir_path"
            ;;
        *agent*|*Agent*)
            analyze_agent_directory "$dir_path"
            ;;
        *rule*|*Rule*)
            analyze_rule_directory "$dir_path"
            ;;
        *script*|*Script*)
            analyze_script_directory "$dir_path"
            ;;
        *test*|*Test*)
            analyze_test_directory "$dir_path"
            ;;
        *doc*|*Doc*)
            analyze_doc_directory "$dir_path"
            ;;
        *)
            analyze_generic_directory "$dir_path"
            ;;
    esac
}

# 分析Skill目录
analyze_skill_directory() {
    local dir_path="$1"

    echo "## 🎯 Skill详细分析"

    # 查找SKILL.md
    local skill_file=$(find "$dir_path" -maxdepth 1 -name "SKILL.md" -type f)
    if [ -n "$skill_file" ]; then
        echo ""
        echo "### Skill定义文件"
        echo ""
        echo "**文件:** \`SKILL.md\`"
        echo ""

        # 提取frontmatter
        if grep -q "^name:" "$skill_file"; then
            echo "**名称:** \$(grep '^name:' \"$skill_file\" | sed 's/name: //')"
        fi

        if grep -q "^description:" "$skill_file"; then
            echo ""
            echo "**描述:**"
            echo ""
            echo "\$(grep '^description:' \"$skill_file\" | sed 's/description: //' | head -1)"
        fi

        echo ""
        echo "### Skill内容预览"
        echo ""
        echo "\`\`\`markdown"
        head -50 "$skill_file"
        echo "..."
        echo "\`\`\`"
    fi

    # 查找其他资源
    local resource_count=$(find "$dir_path" -type f \( -name "*.md" -o -name "*.sh" -o -name "*.py" -o -name "*.js" \) | wc -l)
    echo ""
    echo "### 附加资源"
    echo ""
    echo "- **资源文件数:** $resource_count"
    echo "- **子目录数:** $(find "$dir_path" -mindepth 1 -type d | wc -l)"
}

# 分析Agent目录
analyze_agent_directory() {
    local dir_path="$1"

    echo "## 🤖 Agent详细分析"

    # 查找agent定义文件
    local agent_file=$(find "$dir_path" -maxdepth 1 -name "*.md" -type f | head -1)
    if [ -n "$agent_file" ]; then
        echo ""
        echo "### Agent定义"
        echo ""
        echo "**文件:** \`$(basename "$agent_file")\`"
        echo ""

        # 提取frontmatter
        echo "\`\`\`yaml"
        sed -n '/^---$/,/^---$/p' "$agent_file" | head -20
        echo "\`\`\`"
    fi
}

# 分析Rule目录
analyze_rule_directory() {
    local dir_path="$1"

    echo "## 📏 Rule详细分析"

    # 列出所有规则文件
    local rule_files=$(find "$dir_path" -maxdepth 1 -name "*.md" -type f)
    if [ -n "$rule_files" ]; then
        echo ""
        echo "### 规则文件列表"
        echo ""
        echo "$rule_files" | while read -r rule_file; do
            local basename=$(basename "$rule_file")
            local line_count=$(wc -l < "$rule_file")
            echo "- \`$basename\` ($line_count 行)"
        done
    fi
}

# 分析Script目录
analyze_script_directory() {
    local dir_path="$1"

    echo "## 🔧 Script详细分析"

    # 统计脚本类型
    echo ""
    echo "### 脚本统计"
    echo ""

    local bash_count=$(find "$dir_path" -name "*.sh" | wc -l)
    local js_count=$(find "$dir_path" -name "*.js" | wc -l)
    local py_count=$(find "$dir_path" -name "*.py" | wc -l)

    echo "| 类型 | 数量 |"
    echo "|------|------|"
    echo "| Bash (.sh) | $bash_count |"
    echo "| JavaScript (.js) | $js_count |"
    echo "| Python (.py) | $py_count |"
}

# 分析Test目录
analyze_test_directory() {
    local dir_path="$1"

    echo "## 🧪 Test详细分析"

    # 查找测试文件
    echo ""
    echo "### 测试文件"
    echo ""

    find "$dir_path" -type f \( -name "*.test.js" -o -name "*.test.ts" -o -name "*_test.py" -o -name "test_*.py" \) | head -20 | while read -r test_file; do
        local basename=$(basename "$test_file")
        local line_count=$(wc -l < "$test_file")
        echo "- \`$basename\` ($line_count 行)"
    done
}

# 分析Doc目录
analyze_doc_directory() {
    local dir_path="$1"

    echo "## 📚 Doc详细分析"

    # 列出文档文件
    echo ""
    echo "### 文档列表"
    echo ""

    find "$dir_path" -type f -name "*.md" | head -20 | while read -r doc_file; do
        local basename=$(basename "$doc_file")
        local line_count=$(wc -l < "$doc_file")
        echo "- \`$basename\` ($line_count 行)"
    done
}

# 分析通用目录
analyze_generic_directory() {
    local dir_path="$1"

    echo "## 📂 通用目录分析"

    # 显示主要文件
    echo ""
    echo "### 主要文件"
    echo ""

    find "$dir_path" -maxdepth 1 -type f | head -20 | while read -r file; do
        local basename=$(basename "$file")
        local size=$(du -h "$file" | cut -f1)
        echo "- \`$basename\` ($size)"
    done
}

# 主函数
main() {
    # 解析参数
    while [[ $# -gt 0 ]]; do
        case $1 in
            --output)
                OUTPUT_DIR="$2"
                shift 2
                ;;
            --parallel)
                PARALLEL=true
                shift
                ;;
            --max-jobs)
                MAX_JOBS="$2"
                shift 2
                ;;
            --review)
                REVIEW_DOCUMENT=true
                shift
                ;;
            --review-strict)
                REVIEW_DOCUMENT=true
                REVIEW_STRICT=true
                shift
                ;;
            --review-auto-fix)
                REVIEW_DOCUMENT=true
                REVIEW_AUTO_FIX=true
                shift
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

    if [ -z "$OUTPUT_DIR" ]; then
        log_error "缺少 --output 参数"
        show_help
        exit 1
    fi

    if [ ! -d "$PROJECT_PATH" ]; then
        log_error "项目路径不存在: $PROJECT_PATH"
        exit 1
    fi

    # 创建输出目录
    mkdir -p "$OUTPUT_DIR"

    log_info "开始目录级深度分析"
    log_info "项目路径: $PROJECT_PATH"
    log_info "输出目录: $OUTPUT_DIR"
    log_info "并行模式: $PARALLEL"

    # 获取顶层目录列表
    local top_dirs=$(find "$PROJECT_PATH" -maxdepth 1 -mindepth 1 -type d ! -name ".*" ! -name "node_modules" ! -name "dist" ! -name "build" | sort)

    local dir_count=$(echo "$top_dirs" | wc -l)
    log_info "发现 $dir_count 个顶层目录"

    # 分析每个目录
    if [ "$PARALLEL" = true ]; then
        # 并行分析
        local job_count=0
        echo "$top_dirs" | while read -r dir; do
            if [ -n "$dir" ]; then
                dir_name=$(basename "$dir")
                analyze_single_directory "$PROJECT_PATH" "$dir_name" "$OUTPUT_DIR" &

                # 控制并发数
                job_count=$((job_count + 1))
                if [ $job_count -ge $MAX_JOBS ]; then
                    wait
                    job_count=0
                fi
            fi
        done
        wait
    else
        # 串行分析
        echo "$top_dirs" | while read -r dir; do
            if [ -n "$dir" ]; then
                dir_name=$(basename "$dir")
                analyze_single_directory "$PROJECT_PATH" "$dir_name" "$OUTPUT_DIR"
            fi
        done
    fi

    # 生成总索引
    log_info "生成目录分析索引..."
    cat > "$OUTPUT_DIR/DIRECTORY_INDEX.md" << EOF
# 📂 目录分析索引

**项目路径:** $PROJECT_PATH
**分析时间:** $(date '+%Y-%m-%d %H:%M:%S')
**目录总数:** $dir_count

---

## 目录列表

$(echo "$top_dirs" | while read -r dir; do
    if [ -n "$dir" ]; then
        dir_name=$(basename "$dir")
        analysis_file="${dir_name//\//-}_analysis.md"
        echo "- [$dir_name]($analysis_file) - $(get_directory_type "$dir")"
    fi
done)

---

## 快速导航

EOF

    log_success "目录级分析完成！"
    echo ""
    echo "分析结果位置: $OUTPUT_DIR"
    echo "索引文件: $OUTPUT_DIR/DIRECTORY_INDEX.md"

    # 文档审核校验
    if [ "$REVIEW_DOCUMENT" = true ]; then
        echo ""
        log_info "开始文档审核校验..."

        local script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
        local reviewer_script="$script_dir/document-reviewer.sh"

        if [ ! -f "$reviewer_script" ]; then
            log_error "审核脚本不存在: $reviewer_script"
            exit 1
        fi

        local review_opts=""
        if [ "$REVIEW_STRICT" = true ]; then
            review_opts="$review_opts --strict"
        fi
        if [ "$REVIEW_AUTO_FIX" = true ]; then
            review_opts="$review_opts --auto-fix"
        fi
        review_opts="$review_opts --output $OUTPUT_DIR/REVIEW_REPORT.md"

        # 审核索引文件
        log_info "审核索引文件..."
        if bash "$reviewer_script" "$OUTPUT_DIR/DIRECTORY_INDEX.md" $review_opts; then
            log_success "索引文件审核通过"
        else
            log_error "索引文件审核失败"
            echo ""
            echo "查看审核报告: $OUTPUT_DIR/REVIEW_REPORT.md"
            exit 1
        fi

        # 审核所有分析文件
        local review_failed=0
        find "$OUTPUT_DIR" -name "*_analysis.md" | while read -r analysis_file; do
            log_info "审核: $(basename "$analysis_file")"
            if ! bash "$reviewer_script" "$analysis_file" $review_opts; then
                log_error "审核失败: $(basename "$analysis_file")"
                review_failed=1
            fi
        done

        if [ $review_failed -ne 0 ]; then
            log_error "部分文档审核未通过"
            echo ""
            echo "查看审核报告: $OUTPUT_DIR/REVIEW_REPORT.md"
            exit 1
        fi

        log_success "所有文档审核通过"
        echo ""
        echo "审核报告: $OUTPUT_DIR/REVIEW_REPORT.md"
    fi
}

# 运行主函数
main "$@"
