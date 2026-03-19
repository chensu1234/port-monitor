#!/bin/bash
#
# port-monitor - 端口监控工具
# 作者: Chen Su
# 许可证: MIT
#

set -euo pipefail

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 默认配置
CONFIG_FILE="${CONFIG_FILE:-./config/ports.conf}"
LOG_FILE="${LOG_FILE:-./log/port-monitor.log}"
INTERVAL="${INTERVAL:-60}"
TIMEOUT="${TIMEOUT:-5}"
NOTIFY_WEBHOOK="${NOTIFY_WEBHOOK:-}"

# 帮助信息
show_help() {
    cat << EOF
port-monitor - 端口监控工具

用法: $(basename "$0") [选项]

选项:
    -c, --config FILE    配置文件路径 (默认: ./config/ports.conf)
    -i, --interval SEC   检测间隔秒数 (默认: 60)
    -t, --timeout SEC    连接超时秒数 (默认: 5)
    -w, --webhook URL    告警Webhook URL
    -h, --help           显示帮助信息

示例:
    $(basename "$0") -c /etc/port-monitor.conf -i 30
    $(basename "$0") -w https://hooks.slack.com/xxx

EOF
}

# 日志函数
log() {
    local level="$1"
    shift
    local msg="[$(date '+%Y-%m-%d %H:%M:%S')] [$level] $*"
    echo -e "$msg" | tee -a "$LOG_FILE"
}

# 解析配置文件
parse_config() {
    if [[ ! -f "$CONFIG_FILE" ]]; then
        log "ERROR" "配置文件不存在: $CONFIG_FILE"
        exit 1
    fi
    
    local ports=()
    while IFS= read -r line; do
        # 跳过注释和空行
        [[ "$line" =~ ^[[:space:]]*# ]] && continue
        [[ -z "$line" ]] && continue
        
        # 解析 host:port 格式
        if [[ "$line" =~ ^([^:]+):([0-9]+) ]]; then
            ports+=("${BASH_REMATCH[1]}:${BASH_REMATCH[2]}")
        fi
    done < "$CONFIG_FILE"
    
    echo "${ports[@]}"
}

# 检测端口
check_port() {
    local host="$1"
    local port="$2"
    
    # 使用 nc 检测端口
    if timeout "$TIMEOUT" bash -c "echo >/dev/tcp/$host/$port" 2>/dev/null; then
        return 0  # 端口开放
    else
        return 1  # 端口关闭
    fi
}

# 发送通知
send_notification() {
    local host="$1"
    local port="$2"
    local status="$3"
    
    local message="端口告警: $host:$port 状态变为 $status"
    
    log "WARN" "$message"
    
    # Slack Webhook 通知
    if [[ -n "$NOTIFY_WEBHOOK" ]]; then
        curl -s -X POST "$NOTIFY_WEBHOOK" \
            -H 'Content-Type: application/json' \
            -d "{\"text\":\"$message\"}" \
            > /dev/null 2>&1 || true
    fi
}

# 主监控循环
main() {
    # 解析参数
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -c|--config)
                CONFIG_FILE="$2"
                shift 2
                ;;
            -i|--interval)
                INTERVAL="$2"
                shift 2
                ;;
            -t|--timeout)
                TIMEOUT="$2"
                shift 2
                ;;
            -w|--webhook)
                NOTIFY_WEBHOOK="$2"
                shift 2
                ;;
            -h|--help)
                show_help
                exit 0
                ;;
            *)
                echo "未知选项: $1"
                show_help
                exit 1
                ;;
        esac
    done
    
    # 确保目录存在
    mkdir -p "$(dirname "$LOG_FILE")"
    mkdir -p "$(dirname "$CONFIG_FILE")"
    
    log "INFO" "========== 端口监控启动 =========="
    log "INFO" "配置文件: $CONFIG_FILE"
    log "INFO" "检测间隔: ${INTERVAL}秒"
    log "INFO" "超时时间: ${TIMEOUT}秒"
    
    # 端口状态缓存
    declare -A port_status
    
    while true; do
        # 解析端口列表
        IFS=' ' read -ra PORTS <<< "$(parse_config)"
        
        for item in "${PORTS[@]}"; do
            [[ -z "$item" ]] && continue
            
            host="${item%:*}"
            port="${item#*:}"
            
            # 检测端口
            if check_port "$host" "$port"; then
                current_status="OPEN"
            else
                current_status="CLOSED"
            fi
            
            # 检查状态变化
            prev_status="${port_status[$item]:-UNKNOWN}"
            
            if [[ "$current_status" != "$prev_status" ]]; then
                if [[ "$prev_status" != "UNKNOWN" ]]; then
                    send_notification "$host" "$port" "$current_status"
                fi
                port_status[$item]="$current_status"
            fi
        done
        
        sleep "$INTERVAL"
    done
}

main "$@"
