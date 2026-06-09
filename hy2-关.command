#!/bin/bash
# HY2 一键关闭（彻底清理）

cd "$(dirname "$0")"

HY_DIR="$(pwd)"
HY_PID="$HY_DIR/hysteria.pid"
WD_PID="$HY_DIR/watchdog.pid"

WIFI="Wi-Fi"

clear
echo "════════════════════════════════════════════"
echo "  🛑 关闭 HY2 翻墙（彻底清理）"
echo "════════════════════════════════════════════"
echo ""

# [1/3] 关闭 watchdog
echo "→ [1/3] 关闭 watchdog 守护进程..."
if [ -f "$WD_PID" ]; then
    kill $(cat "$WD_PID") 2>/dev/null
    rm -f "$WD_PID"
fi
pkill -f "watchdog.sh" 2>/dev/null
echo "  ✅ watchdog 已关闭"
echo ""

# [2/3] 关闭 hysteria
echo "→ [2/3] 关闭 hysteria 内核..."
if [ -f "$HY_PID" ]; then
    kill $(cat "$HY_PID") 2>/dev/null
    rm -f "$HY_PID"
fi
pkill -f "hysteria.*client" 2>/dev/null
echo "  ✅ hysteria 已关闭"
echo ""

# [3/3] 关闭三种系统代理
echo "→ [3/3] 关闭系统代理 (SOCKS / HTTP / HTTPS)..."
sudo -n /usr/sbin/networksetup -setsocksfirewallproxystate "$WIFI" off
sudo -n /usr/sbin/networksetup -setwebproxystate "$WIFI" off
sudo -n /usr/sbin/networksetup -setsecurewebproxystate "$WIFI" off
echo "  ✅ 系统代理已关闭，恢复直连"
echo ""

echo "════════════════════════════════════════════"
echo "  ✅ 已彻底关闭，对其他网络软件零残留"
echo "════════════════════════════════════════════"
echo ""
read -n 1 -s -r -p "按任意键关闭窗口..."
