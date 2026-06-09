#!/bin/bash
# HY2 一键开启 + watchdog 守护
# 使用前请确保 config.yaml 已配置好

cd "$(dirname "$0")"

HY_DIR="$(pwd)"
HY_BIN="$HY_DIR/hysteria"
HY_CFG="$HY_DIR/config.yaml"
HY_LOG="$HY_DIR/hysteria.log"
HY_PID="$HY_DIR/hysteria.pid"
WD_SCRIPT="$HY_DIR/watchdog.sh"
WD_LOG="$HY_DIR/watchdog.log"
WD_PID="$HY_DIR/watchdog.pid"

# Wi-Fi 网卡名 (用 networksetup -listallnetworkservices 查实际名)
# 默认 "Wi-Fi", 如果你的 Mac 显示 "Wi-Fi 2" 改这里
WIFI="Wi-Fi"

SOCKS_PORT=1082
HTTP_PORT=8002

clear
echo "════════════════════════════════════════════"
echo "  🚀 启动 HY2 翻墙（含 watchdog 守护）"
echo "════════════════════════════════════════════"
echo ""

# [1/5] 清理旧进程
echo "→ [1/5] 清理旧 hysteria + watchdog 进程..."
pkill -f "hysteria.*client" 2>/dev/null
pkill -f "watchdog.sh" 2>/dev/null
sleep 1
echo "  ✅ 进程清理完成"
echo ""

# [2/5] 后台启动 hysteria
echo "→ [2/5] 后台启动 hysteria 内核..."
cd "$HY_DIR"
nohup "$HY_BIN" client -c "$HY_CFG" > "$HY_LOG" 2>&1 &
HY_PID_NUM=$!
echo $HY_PID_NUM > "$HY_PID"
echo "  ✅ hysteria 已启动 (PID=$HY_PID_NUM)"
echo ""

# [3/5] 端口轮询验证
echo "→ [3/5] 等待 SOCKS5 端口就绪..."
PORT_OK=0
for i in 1 2 3 4 5 6 7 8 9 10; do
    if lsof -nP -iTCP:$SOCKS_PORT -sTCP:LISTEN 2>/dev/null | grep -q LISTEN; then
        PORT_OK=1
        echo "  ✅ 端口 $SOCKS_PORT 已就绪 (用时 ${i}s)"
        break
    fi
    sleep 1
done

if [ "$PORT_OK" -eq 0 ]; then
    echo "  ❌ 端口 $SOCKS_PORT 10 秒内没起来"
    tail -10 "$HY_LOG"
    echo ""
    read -n 1 -p "按任意键关闭..."
    exit 1
fi
echo ""

# [4/5] 设置系统代理 (sudo 免密, 需提前配 sudoers)
echo "→ [4/5] 设置系统代理..."
sudo -n /usr/sbin/networksetup -setsocksfirewallproxy "$WIFI" 127.0.0.1 $SOCKS_PORT
sudo -n /usr/sbin/networksetup -setsocksfirewallproxystate "$WIFI" on
sudo -n /usr/sbin/networksetup -setwebproxy "$WIFI" 127.0.0.1 $HTTP_PORT
sudo -n /usr/sbin/networksetup -setwebproxystate "$WIFI" on
sudo -n /usr/sbin/networksetup -setsecurewebproxy "$WIFI" 127.0.0.1 $HTTP_PORT
sudo -n /usr/sbin/networksetup -setsecurewebproxystate "$WIFI" on
echo "  ✅ SOCKS5 / HTTP / HTTPS 代理已开启"
echo ""

# [5/5] 启动 watchdog
echo "→ [5/5] 启动 watchdog 守护进程..."
nohup bash "$WD_SCRIPT" > "$WD_LOG" 2>&1 &
WD_PID_NUM=$!
echo $WD_PID_NUM > "$WD_PID"
echo "  ✅ watchdog 已启动 (PID=$WD_PID_NUM, 10 秒探测一次)"
echo ""

echo "════════════════════════════════════════════"
echo "  🎉 全部就绪 — 浏览器可访问外网"
echo "  📊 查看 watchdog 工作日志:"
echo "     tail -f $WD_LOG"
echo "════════════════════════════════════════════"
echo ""
read -n 1 -s -r -p "按任意键关闭窗口（hysteria 在后台继续跑）..."
