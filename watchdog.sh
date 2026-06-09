#!/bin/bash
# HY2 watchdog 守护进程
# 每 10 秒探测一次代理是否真的能用，断了自动重启 hysteria

cd "$(dirname "$0")"
HY_DIR="$(pwd)"
HY_BIN="$HY_DIR/hysteria"
HY_CFG="$HY_DIR/config.yaml"
HY_LOG="$HY_DIR/hysteria.log"
HY_PID="$HY_DIR/hysteria.pid"

SOCKS_PORT=1082
INTERVAL=10
TIMEOUT=5

# 多目标轮换，避免单目标偶发故障误判
TARGETS=(
    "https://www.cloudflare.com/cdn-cgi/trace"
    "https://www.google.com/generate_204"
    "https://www.microsoft.com/favicon.ico"
)

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') $1"
}

restart_hysteria() {
    log "RESTART: 开始重启 hysteria"
    pkill -f "hysteria.*client" 2>/dev/null
    sleep 1
    nohup "$HY_BIN" client -c "$HY_CFG" >> "$HY_LOG" 2>&1 &
    echo $! > "$HY_PID"
    sleep 3
    log "RESTART: 完成 (新 PID=$(cat $HY_PID))"
}

log "watchdog 启动 (探测间隔 ${INTERVAL}s, 超时 ${TIMEOUT}s)"

LOOP_COUNT=0
while true; do
    LOOP_COUNT=$((LOOP_COUNT + 1))

    # 检查 1: hysteria 进程是否在
    if [ -f "$HY_PID" ] && ! kill -0 $(cat "$HY_PID") 2>/dev/null; then
        log "FAIL: hysteria 进程不在了"
        restart_hysteria
        sleep $INTERVAL
        continue
    fi

    # 检查 2: SOCKS5 端口是否监听
    if ! lsof -nP -iTCP:$SOCKS_PORT -sTCP:LISTEN 2>/dev/null | grep -q LISTEN; then
        log "FAIL: 端口 $SOCKS_PORT 没监听"
        restart_hysteria
        sleep $INTERVAL
        continue
    fi

    # 检查 3: 真发请求测试代理通不通（多目标轮换）
    TARGET="${TARGETS[$((LOOP_COUNT % ${#TARGETS[@]}))]}"
    if ! curl --silent --max-time $TIMEOUT \
        --proxy socks5h://127.0.0.1:$SOCKS_PORT \
        --output /dev/null \
        --head "$TARGET"; then
        log "FAIL: 代理探测失败 ($TARGET)"
        restart_hysteria
        sleep $INTERVAL
        continue
    fi

    # 每 60 次循环（10 分钟）写一次 OK
    if [ $((LOOP_COUNT % 60)) -eq 0 ]; then
        log "OK (loop=$LOOP_COUNT)"
    fi

    sleep $INTERVAL
done
