#!/bin/bash
#
# 飞书文档增量更新脚本
# 将分析结果增量更新到飞书文档
#

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 配置
DOC_TOKEN=""
ANALYSIS_DIR=""
TITLE=""
DOC_TYPE="create"

# 帮助信息
show_help() {
    cat << EOF
飞书文档增量更新工具

用法: update-feishu-doc --doc-token <token> --analysis-dir <dir> [options]

选项:
  --doc-token <token>      飞书文档token (必需)
  --analysis-dir <dir>     分析结果目录 (必需)
  --title <title>          文档标题 (用于创建新文档)
  --type <type>            操作类型: create|append|update (默认: create)
  -h, --help               显示帮助信息

操作类型说明:
  create  - 创建新文档并写入所有内容
  append  - 追加内容到现有文档
  update  - 增量更新文档内容

示例:
  # 创建新文档
  update-feishu-doc \\
    --doc-token "BgYKdVtWIoXOSLxh3s7c8ea5nMe" \\
    --analysis-dir /tmp/analysis \\
    --title "项目分析报告"

  # 追加到现有文档
  update-feishu-doc \\
    --doc-token "BgYKdVtWIoXOSLxh3s7c8ea5nMe" \\
    --analysis-dir /tmp/analysis \\
    --type append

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

# 检查OpenClaw feishu_doc工具
check_feishu_tool() {
    if ! command -v feishu_doc &> /dev/null; then
        log_error "feishu_doc 工具不可用"
        log_info "请确保 OpenClaw 飞书集成已正确配置"
        return 1
    fi
    return 0
}

# 生成Markdown内容
generate_markdown() {
    local analysis_dir="$1"
    
    log_info "生成Markdown内容..."
    
    # 创建临时文件
    local temp_file="/tmp/feishu-content-$$.md"
    
    # 生成内容
    cat > "$temp_file" << 'HEADER'
# 项目深度分析报告

**生成时间:** 
**分析工具:** Git Project Analyzer Skill v1.0

---

HEADER

    # 添加目录分析索引
    if [ -f "$analysis_dir/DIRECTORY_INDEX.md" ]; then
        cat "$analysis_dir/DIRECTORY_INDEX.md" >> "$temp_file"
        echo "" >> "$temp_file"
    fi
    
    # 添加总体分析
    if [ -f "$analysis_dir/ANALYSIS_REPORT.md" ]; then
        echo "---" >> "$temp_file"
        echo "" >> "$temp_file"
        echo "## 总体分析" >> "$temp_file"
        echo "" >> "$temp_file"
        cat "$analysis_dir/ANALYSIS_REPORT.md" >> "$temp_file"
    fi
    
    # 添加各个维度的分析
    for dim in structure architecture modules flow config; do
        local file="$analysis_dir/${dim}-analysis.md"
        if [ -f "$file" ]; then
            echo "" >> "$temp_file"
        fi
    done
    
    # 添加目录详细分析
    log_info "添加目录详细分析..."
    
    # 查找所有目录分析文件
    local dir_analysis_files=$(find "$analysis_dir" -name "*_analysis.md" -type f ! -name "DIRECTORY_INDEX.md" ! -name "ANALYSIS_REPORT.md" | sort)
    
    if [ -n "$dir_analysis_files" ]; then
        echo "---" >> "$temp_file"
        echo "" >> "$temp_file"
        echo "## 目录详细分析" >> "$temp_file"
        echo "" >> "$temp_file"
        
        echo "$dir_analysis_files" | while read -r analysis_file; do
            if [ -f "$analysis_file" ]; then
                echo "" >> "$temp_file"
                cat "$analysis_file" >> "$temp_file"
                echo "" >> "$temp_file"
            fi
        done
    fi
    
    echo "$temp_file"
}

# 使用OpenClaw工具创建文档
create_document() {
    local title="$1"
    local content_file="$2"
    
    log_info "创建飞书文档: $title"
    
    # 这里需要调用OpenClaw的feishu_doc工具
    # 由于我们是在bash脚本中，需要通过某种方式调用
    # 实际使用时，这会被AI调用feishu_doc工具替代
    
    log_info "内容文件: $content_file"
    log_info "文档标题: $title"
    
    # 返回内容供AI使用
    cat "$content_file"
}

# 追加内容到文档
append_to_document() {
    local doc_token="$1"
    local content_file="$2"
    
    log_info "追加内容到文档: $doc_token"
    log_info "内容文件: $content_file"
    
    # 追加内容
    cat "$content_file"
}

# 更新文档内容
update_document() {
    local doc_token="$1"
    local content_file="$2"
    
    log_info "更新文档内容: $doc_token"
    log_info "内容文件: $content_file"
    
    # 返回更新内容
    cat "$content_file"
}

# 主函数
main() {
    # 解析参数
    while [[ $# -gt 0 ]]; do
        case $1 in
            --doc-token)
                DOC_TOKEN="$2"
                shift 2
                ;;
            --analysis-dir)
                ANALYSIS_DIR="$2"
                shift 2
                ;;
            --title)
                TITLE="$2"
                shift 2
                ;;
            --type)
                DOC_TYPE="$2"
                shift 2
                ;;
            -h|--help)
                show_help
                exit 0
                ;;
            *)
                log_error "未知参数: $1"
                show_help
                exit 1
                ;;
        esac
    done
    
    # 验证参数
    if [ -z "$ANALYSIS_DIR" ]; then
        log_error "缺少 --analysis-dir 参数"
        show_help
        exit 1
    fi
    
    if [ ! -d "$ANALYSIS_DIR" ]; then
        log_error "分析目录不存在: $ANALYSIS_DIR"
        exit 1
    fi
    
    # 根据操作类型执行
    case "$DOC_TYPE" in
        create)
            if [ -z "$TITLE" ]; then
                log_error "create模式需要 --title 参数"
                exit 1
            fi
            local content_file=$(generate_markdown "$ANALYSIS_DIR")
            create_document "$TITLE" "$content_file"
            rm -f "$content_file"
            ;;
        append)
            if [ -z "$DOC_TOKEN" ]; then
                log_error "append模式需要 --doc-token 参数"
                exit 1
            fi
            local content_file=$(generate_markdown "$ANALYSIS_DIR")
            append_to_document "$DOC_TOKEN" "$content_file"
            rm -f "$content_file"
            ;;
        update)
            if [ -z "$DOC_TOKEN" ]; then
                log_error "update模式需要 --doc-token 参数"
                exit 1
            fi
            local content_file=$(generate_markdown "$ANALYSIS_DIR")
            update_document "$DOC_TOKEN" "$content_file"
            rm -f "$content_file"
            ;;
        *)
            log_error "未知的操作类型: $DOC_TYPE"
            exit 1
            ;;
    esac
    
    log_success "飞书文档更新完成！"
}

# 运行主函数
main "$@"
