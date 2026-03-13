#!/bin/bash
#
# 保存当前会话上下文到压缩文件
# 用于在分析前保存聊天历史，避免丢失
#

set -e

# 配置
OUTPUT_FILE=""
COMPRESS=false

# 帮助信息
show_help() {
    cat << EOF
保存当前会话上下文

用法: save-chat-context <output-file> [--compress]

参数:
  output-file      输出文件路径 (.jsonl)
  --compress       压缩和优化上下文（移除冗余信息）

示例:
  save-chat-context my-project-context.jsonl
  save-chat-context my-project-context.jsonl --compress

EOF
}

# 检查OpenClaw会话
check_session() {
    if [ -z "$OPENCLAW_SESSION_ID" ]; then
        echo "错误: 无法获取当前会话ID"
        echo "请确保在OpenClaw环境中运行此脚本"
        exit 1
    fi
}

# 查找会话文件
find_session_file() {
    local session_id="$OPENCLAW_SESSION_ID"
    local session_path=""

    # 尝试多个可能的路径
    local possible_paths=(
        "/root/.openclaw/agents/main/sessions/${session_id}.jsonl"
        "/root/.openclaw/sessions/${session_id}.jsonl"
        "$HOME/.openclaw/sessions/${session_id}.jsonl"
    )

    for path in "${possible_paths[@]}"; do
        if [ -f "$path" ]; then
            session_path="$path"
            break
        fi
    done

    if [ -z "$session_path" ]; then
        echo "错误: 无法找到会话文件: $session_id"
        exit 1
    fi

    echo "$session_path"
}

# 保存原始上下文
save_raw_context() {
    local session_file="$1"
    local output_file="$2"

    cp "$session_file" "$output_file"
    echo "✅ 上下文已保存到: $output_file"
}

# 压缩和优化上下文
compress_context() {
    local input_file="$1"
    local output_file="$2"

    echo "🔧 压缩和优化上下文..."

    # 使用jq处理JSON（如果可用）
    if command -v jq &> /dev/null; then
        # 保留关键字段，移除冗余信息
        jq 'map({
            timestamp: .timestamp,
            role: .role,
            content: .content,
            tool_calls: .tool_calls // []
        })' "$input_file" > "$output_file"

        echo "✅ 压缩后的上下文已保存到: $output_file"

        # 显示压缩比
        local original_size=$(wc -c < "$input_file")
        local compressed_size=$(wc -c < "$output_file")
        local ratio=$(echo "scale=1; 100 - ($compressed_size * 100 / $original_size)" | bc)

        echo "📊 压缩率: ${ratio}% ($original_size → $compressed_size bytes)"
    else
        echo "⚠️  jq未安装，使用简单复制"
        cp "$input_file" "$output_file"
        echo "✅ 上下文已保存到: $output_file"
    fi
}

# 主函数
main() {
    # 解析参数
    if [ $# -lt 1 ]; then
        show_help
        exit 1
    fi

    OUTPUT_FILE="$1"
    shift

    while [[ $# -gt 0 ]]; do
        case $1 in
            --compress)
                COMPRESS=true
                shift
                ;;
            -h|--help)
                show_help
                exit 0
                ;;
            *)
                echo "未知参数: $1"
                show_help
                exit 1
                ;;
        esac
    done

    # 检查会话
    check_session

    # 查找会话文件
    SESSION_FILE=$(find_session_file)
    echo "📂 找到会话文件: $SESSION_FILE"

    # 保存上下文
    if [ "$COMPRESS" = true ]; then
        compress_context "$SESSION_FILE" "$OUTPUT_FILE"
    else
        save_raw_context "$SESSION_FILE" "$OUTPUT_FILE"
    fi

    # 显示统计信息
    local total_messages=$(wc -l < "$OUTPUT_FILE")
    echo "📊 总消息数: $total_messages"
}

# 运行主函数
main "$@"
