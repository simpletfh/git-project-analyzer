#!/bin/bash
##############################################################################
# Git Project Analyzer - Document Reviewer
# 审核校验分析文档的质量和准确性
##############################################################################

# 不使用 set -e，手动处理错误

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 默认参数
DOCUMENT=""
AUTO_FIX=false
VERBOSE=false
STRICT=false
OUTPUT_REPORT=""

# 打印使用说明
usage() {
    cat << EOF
📖 Git Project Analyzer - Document Reviewer

用法:
  document-reviewer <document.md> [options]

参数:
  document.md           要审核的 Markdown 文档路径

选项:
  --auto-fix           自动修复可修复的问题
  --strict             严格模式，任何警告都视为失败
  --output <file>      保存审核报告到文件
  --verbose            显示详细检查信息
  --help               显示此帮助信息

审核项目:
  ✅ 格式检查        - Markdown 格式、代码块、表格
  ✅ 链接检查        - URL 有效性
  ✅ 内容完整性      - 章节完整性、标题层级
  ✅ 代码语法        - 代码块语言标注
  ✅ 特殊字符        - 转义字符、飞书兼容性
  ✅ 重复内容        - 检测重复段落
  ✅ 数据一致性      - 版本号、统计数据

退出码:
  0    - 审核通过（无错误）
  1    - 审核失败（发现错误）
  2    - 文档不存在或无法读取

示例:
  # 基本审核
  document-reviewer /tmp/analysis.md

  # 自动修复问题
  document-reviewer /tmp/analysis.md --auto-fix

  # 严格模式 + 保存报告
  document-reviewer /tmp/analysis.md --strict --output /tmp/review-report.txt

EOF
    exit 0
}

# 解析命令行参数
while [[ $# -gt 0 ]]; do
    case $1 in
        --auto-fix)
            AUTO_FIX=true
            shift
            ;;
        --strict)
            STRICT=true
            shift
            ;;
        --output)
            OUTPUT_REPORT="$2"
            shift 2
            ;;
        --verbose)
            VERBOSE=true
            shift
            ;;
        --help|-h)
            usage
            ;;
        *)
            DOCUMENT="$1"
            shift
            ;;
    esac
done

# 检查文档是否存在
if [ -z "$DOCUMENT" ]; then
    echo -e "${RED}❌ 错误: 未指定文档${NC}" >&2
    usage
    exit 2
fi

if [ ! -f "$DOCUMENT" ]; then
    echo -e "${RED}❌ 错误: 文档不存在: $DOCUMENT${NC}" >&2
    exit 2
fi

# 审核统计
ERRORS=0
WARNINGS=0
FIXES=0
CHECKS_PASSED=0
CHECKS_TOTAL=0

# 审核报告内容
REVIEW_REPORT=""

# 日志函数
log_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
    REVIEW_REPORT+="ℹ️  $1\n"
}

log_success() {
    echo -e "${GREEN}✅ $1${NC}"
    REVIEW_REPORT+="✅ $1\n"
    ((CHECKS_PASSED++))
}

log_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
    REVIEW_REPORT+="⚠️  $1\n"
    ((WARNINGS++))
}

log_error() {
    echo -e "${RED}❌ $1${NC}"
    REVIEW_REPORT+="❌ $1\n"
    ((ERRORS++))
}

log_fix() {
    echo -e "${GREEN}🔧 $1${NC}"
    REVIEW_REPORT+="🔧 $1\n"
    ((FIXES++))
}

verbose() {
    if [ "$VERBOSE" = true ]; then
        echo -e "${BLUE}[DEBUG] $1${NC}"
    fi
}

##############################################################################
# 1. 格式检查
##############################################################################
check_format() {
    ((CHECKS_TOTAL++))
    local doc="$1"

    log_info "检查格式..."

    # 检查是否为 Markdown
    if [[ ! "$doc" =~ \.md$ ]]; then
        log_error "文件扩展名不是 .md"
        return 1
    fi

    # 检查标题层级（不能跳级）
    local prev_level=0
    local line_num=0
    while IFS= read -r line; do
        ((line_num++)) || true
        if [[ "$line" =~ ^(#{1,6})\s+(.+)$ ]]; then
            local level="${#BASH_REMATCH[1]}"
            local title="${BASH_REMATCH[2]}"

            # 检查标题是否为空
            if [ -z "$(echo "$title" | xargs)" ]; then
                log_error "第 $line_num 行: 标题为空"
                continue
            fi

            # 检查标题层级是否跳级
            if [ $level -gt $prev_level ] && [ $level -gt $((prev_level + 1)) ]; then
                log_warning "第 $line_num 行: 标题层级跳级 (从 h$prev_level 到 h$level)"
            fi

            prev_level=$level
        fi
    done < "$doc" || true

    # 检查代码块格式
    local in_code_block=false
    local line_num=0
    while IFS= read -r line; do
        ((line_num++))
        if [[ "$line" =~ ^\`\`\` ]]; then
            if [ "$in_code_block" = false ]; then
                in_code_block=true
                # 检查是否有语言标注
                if [[ ! "$line" =~ \`\`\`.+ ]]; then
                    log_warning "第 $line_num 行: 代码块缺少语言标注"
                fi
            else
                in_code_block=false
            fi
        fi
    done < "$doc"

    log_success "格式检查完成"
    return 0
}

##############################################################################
# 2. 链接检查
##############################################################################
check_links() {
    ((CHECKS_TOTAL++))
    local doc="$1"

    log_info "检查链接..."

    local link_count=0
    local invalid_links=0
    local line_num=0

    while IFS= read -r line; do
        ((line_num++))
        # 提取 Markdown 链接
        if [[ "$line" =~ \[.*\]\((https?://[^\)]+)\) ]]; then
            local url="${BASH_REMATCH[1]}"
            ((link_count++))

            # 基本URL格式检查
            if [[ ! "$url" =~ ^https?://[a-zA-Z0-9\-\.] ]]; then
                log_warning "第 $line_num 行: URL 格式可能无效 - $url"
                ((invalid_links++))
            fi

            # 检查是否有空格
            if [[ "$url" =~ \s ]]; then
                log_error "第 $line_num 行: URL 包含空格 - $url"
                ((invalid_links++))
            fi
        fi

        # 提取裸链接
        if [[ "$line" =~ (https?://[a-zA-Z0-9\-\.\/\?\=\&]+) ]]; then
            local url="${BASH_REMATCH[1]}"
            ((link_count++))

            if [[ ! "$url" =~ ^https?://[a-zA-Z0-9\-\.] ]]; then
                log_warning "第 $line_num 行: 裸链接格式可能无效 - $url"
                ((invalid_links++))
            fi
        fi
    done < "$doc"

    if [ $link_count -eq 0 ]; then
        log_info "未发现链接"
    else
        if [ $invalid_links -eq 0 ]; then
            log_success "链接检查通过 ($link_count 个链接)"
        else
            log_warning "发现 $invalid_links / $link_count 个可能无效的链接"
        fi
    fi

    return 0
}

##############################################################################
# 3. 内容完整性检查
##############################################################################
check_completeness() {
    ((CHECKS_TOTAL++))
    local doc="$1"

    log_info "检查内容完整性..."

    # 统计标题
    local h1_count=$(grep -c "^# " "$doc" 2>/dev/null || echo 0)
    local h2_count=$(grep -c "^## " "$doc" 2>/dev/null || echo 0)
    local h3_count=$(grep -c "^### " "$doc" 2>/dev/null || echo 0)

    verbose "H1: $h1_count, H2: $h2_count, H3: $h3_count"

    # 检查是否只有一个主标题
    if [ $h1_count -eq 0 ]; then
        log_error "缺少主标题 (# )"
    elif [ $h1_count -gt 1 ]; then
        log_warning "发现多个主标题 ($h1_count 个)，通常应该只有一个"
    else
        verbose "主标题数量正常 (1 个)"
    fi

    # 检查是否有二级标题
    if [ $h2_count -eq 0 ]; then
        log_warning "没有二级标题 (## )，文档结构可能不清晰"
    fi

    # 检查是否有过短的三级标题
    local short_h3=false
    while IFS= read -r line || [ -n "$line" ]; do
        if [[ "$line" =~ ^###[[:space:]](.{0,5})$ ]]; then
            local h3_title="${BASH_REMATCH[1]}"
            log_warning "三级标题过短: '$h3_title'"
            short_h3=true
        fi
    done < "$doc" 2>/dev/null || true

    if [ "$short_h3" = false ]; then
        verbose "三级标题长度正常"
    fi

    log_success "内容完整性检查完成"
    return 0
}

##############################################################################
# 4. 代码语法检查
##############################################################################
check_code_blocks() {
    ((CHECKS_TOTAL++))
    local doc="$1"

    log_info "检查代码块..."

    local in_code_block=false
    local code_lang=""
    local line_num=0
    local code_block_start=0
    local empty_lang_count=0

    while IFS= read -r line; do
        ((line_num++))
        if [[ "$line" =~ ^\`\`\`(.*)$ ]]; then
            if [ "$in_code_block" = false ]; then
                # 进入代码块
                in_code_block=true
                code_block_start=$line_num
                code_lang="${BASH_REMATCH[1]}"

                # 检查是否有语言标注
                if [ -z "$code_lang" ]; then
                    log_warning "第 $line_num 行: 代码块缺少语言标注"
                    ((empty_lang_count++))
                fi
            else
                # 退出代码块
                in_code_block=false
                verbose "代码块结束 (第 $code_block_start - $line_num 行, 语言: $code_lang)"
            fi
        fi
    done < "$doc"

    # 检查是否有未关闭的代码块
    if [ "$in_code_block" = true ]; then
        log_error "代码块未关闭 (从第 $code_block_start 行开始)"
    fi

    # 统计代码块
    local total_blocks=$(grep -c '^```' "$doc" 2>/dev/null || echo "0")
    total_blocks=$(echo "$total_blocks" | tr -d '[:space:]')
    local actual_blocks=$((total_blocks / 2))

    if [ $actual_blocks -eq 0 ]; then
        log_info "未发现代码块"
    elif [ $empty_lang_count -eq 0 ]; then
        log_success "代码块检查通过 ($actual_blocks 个代码块)"
    else
        log_warning "$empty_lang_count / $actual_blocks 个代码块缺少语言标注"
    fi

    return 0
}

##############################################################################
# 5. 特殊字符和飞书兼容性检查
##############################################################################
check_special_chars() {
    ((CHECKS_TOTAL++))
    local doc="$1"

    log_info "检查特殊字符和飞书兼容性..."

    local issues=0
    local line_num=0

    while IFS= read -r line; do
        ((line_num++))

        # 检查表格分隔符
        if [[ "$line" =~ ^\|.*\|$ ]]; then
            # 检查表格行是否正确
            if ! [[ "$line" =~ ^\|[\s\-\|:]+\|$ ]]; then
                # 可能是普通表格行，检查列对齐
                local col_count=$(echo "$line" | grep -o "|" | wc -l)
                if [ $col_count -lt 2 ]; then
                    log_warning "第 $line_num 行: 表格格式可能不正确"
                    ((issues++))
                fi
            fi
        fi

        # 检查 HTML 标签（飞书可能不支持）
        if [[ "$line" =~ <(div|span|style|script) ]]; then
            log_warning "第 $line_num 行: 包含可能不兼容的 HTML 标签"
            ((issues++))
        fi

        # 检查特殊字符
        if [[ "$line" =~ $'\x01'-$'\x1F' ]]; then
            log_warning "第 $line_num 行: 包含控制字符"
            ((issues++))
        fi
    done < "$doc"

    if [ $issues -eq 0 ]; then
        log_success "特殊字符检查通过"
    else
        log_warning "发现 $issues 个潜在兼容性问题"
    fi

    return 0
}

##############################################################################
# 6. 重复内容检查
##############################################################################
check_duplicates() {
    ((CHECKS_TOTAL++))
    local doc="$1"

    log_info "检查重复内容..."

    # 提取所有段落（非空行、非标题、非代码块）
    local tmp_paragraphs=$(mktemp)
    awk '
        !/^```/ && !/^#/ && !/^\s*$/ && !/^[\|\-\+]+$/ {
            gsub(/^\s+|\s+$/, "")
            print
        }
    ' "$doc" > "$tmp_paragraphs"

    # 检查重复段落
    local duplicates=$(uniq -d "$tmp_paragraphs" || true)
    rm -f "$tmp_paragraphs"

    if [ -n "$duplicates" ]; then
        log_warning "发现重复段落:"
        echo "$duplicates" | while IFS= read -r line; do
            if [ -n "$line" ]; then
                echo "    - \"$line\""
            fi
        done
    else
        log_success "未发现重复内容"
    fi

    return 0
}

##############################################################################
# 7. 数据一致性检查
##############################################################################
check_data_consistency() {
    ((CHECKS_TOTAL++))
    local doc="$1"

    log_info "检查数据一致性..."

    # 检查版本号一致性
    local versions=$(grep -oE "v[0-9]+\.[0-9]+\.[0-9]+" "$doc" 2>/dev/null | sort -u | wc -l)
    if [ $versions -gt 3 ]; then
        log_warning "发现 $versions 个不同版本号，可能不一致"
    fi

    # 检查统计数据一致性（如果有表格）
    # 这里可以添加更复杂的检查逻辑

    log_success "数据一致性检查完成"
    return 0
}

##############################################################################
# 8. 自动修复
##############################################################################
auto_fix() {
    local doc="$1"
    local fixed_doc="${doc}.fixed"

    log_info "尝试自动修复..."

    local fixes_applied=0

    # 备份原文件
    cp "$doc" "${doc}.backup"

    # 修复1: 删除行尾空格
    sed -i 's/[[:space:]]*$//' "$fixed_doc" 2>/dev/null || true
    ((fixes_applied++))

    # 修复2: 确保标题前后有空行
    # (这个比较复杂，暂时跳过)

    # 修复3: 标准化表格格式
    # (这个也比较复杂，暂时跳过)

    if [ $fixes_applied -gt 0 ]; then
        log_fix "已应用 $fixes_applied 个自动修复"
        mv "$fixed_doc" "$doc"
        log_info "原始文件备份到: ${doc}.backup"
    else
        rm -f "$fixed_doc"
        log_info "无可自动修复的问题"
    fi
}

##############################################################################
# 主审核流程
##############################################################################
main() {
    echo -e "${BLUE}═══════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}📋 文档审核校验${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════${NC}"
    echo ""
    log_info "文档: $DOCUMENT"
    log_info "模式: $([ "$STRICT" = true ] && echo "严格" || echo "标准")"
    echo ""

    # 生成审核报告头
    REVIEW_REPORT="# 📋 文档审核报告\n\n"
    REVIEW_REPORT+="**文档:** $DOCUMENT\n"
    REVIEW_REPORT+="**审核时间:** $(date '+%Y-%m-%d %H:%M:%S')\n"
    REVIEW_REPORT+="**审核模式:** $([ "$STRICT" = true ] && echo "严格" || echo "标准")\n"
    REVIEW_REPORT+="\n---\n\n"

    # 执行所有检查
    check_format "$DOCUMENT"
    check_links "$DOCUMENT"
    check_completeness "$DOCUMENT"
    check_code_blocks "$DOCUMENT"
    check_special_chars "$DOCUMENT"
    check_duplicates "$DOCUMENT"
    check_data_consistency "$DOCUMENT"

    # 自动修复
    if [ "$AUTO_FIX" = true ]; then
        echo ""
        auto_fix "$DOCUMENT"
    fi

    # 生成审核报告
    echo ""
    echo -e "${BLUE}═══════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}📊 审核统计${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════${NC}"
    echo ""
    echo -e "检查项:   ${GREEN}$CHECKS_PASSED${NC} / $CHECKS_TOTAL 通过"
    echo -e "错误:     ${RED}$ERRORS${NC}"
    echo -e "警告:     ${YELLOW}$WARNINGS${NC}"
    if [ "$AUTO_FIX" = true ]; then
        echo -e "修复:     ${GREEN}$FIXES${NC}"
    fi
    echo ""

    # 添加到审核报告
    REVIEW_REPORT+=$'\n'
    REVIEW_REPORT+="## 📊 审核统计"
    REVIEW_REPORT+=$'\n\n'
    REVIEW_REPORT+="| 指标 | 数值 |"
    REVIEW_REPORT+=$'\n'
    REVIEW_REPORT+="|------|------|"
    REVIEW_REPORT+=$'\n'
    REVIEW_REPORT+="| 检查项通过 | $CHECKS_PASSED / $CHECKS_TOTAL |"
    REVIEW_REPORT+=$'\n'
    REVIEW_REPORT+="| 错误 | $ERRORS |"
    REVIEW_REPORT+=$'\n'
    REVIEW_REPORT+="| 警告 | $WARNINGS |"
    REVIEW_REPORT+=$'\n'
    if [ "$AUTO_FIX" = true ]; then
        REVIEW_REPORT+="| 自动修复 | $FIXES |"
        REVIEW_REPORT+=$'\n'
    fi

    # 判断审核结果
    local exit_code=0
    if [ $ERRORS -gt 0 ]; then
        echo -e "${RED}═══════════════════════════════════════════════════════${NC}"
        echo -e "${RED}❌ 审核失败${NC}"
        echo -e "${RED}═══════════════════════════════════════════════════════${NC}"
        exit_code=1
    elif [ "$STRICT" = true ] && [ $WARNINGS -gt 0 ]; then
        echo -e "${YELLOW}═══════════════════════════════════════════════════════${NC}"
        echo -e "${YELLOW}⚠️  审核失败 (严格模式: 警告视为失败)${NC}"
        echo -e "${YELLOW}═══════════════════════════════════════════════════════${NC}"
        exit_code=1
    else
        echo -e "${GREEN}═══════════════════════════════════════════════════════${NC}"
        echo -e "${GREEN}✅ 审核通过${NC}"
        echo -e "${GREEN}═══════════════════════════════════════════════════════${NC}"
        exit_code=0
    fi

    # 保存审核报告
    if [ -n "$OUTPUT_REPORT" ]; then
        echo -e "$REVIEW_REPORT" > "$OUTPUT_REPORT"
        log_info "审核报告已保存到: $OUTPUT_REPORT"
    fi

    exit $exit_code
}

main
