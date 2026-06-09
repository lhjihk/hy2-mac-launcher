# 🚀 hy2-mac-launcher

> **One-click Hysteria2 launcher for macOS — especially friendly to Big Sur (Intel)**
> **macOS Hysteria2 一键启动器 — 对 Big Sur (Intel) 特别友好**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)
[![macOS](https://img.shields.io/badge/macOS-Big%20Sur%2B-lightgrey)](https://www.apple.com/macos/)
[![Hysteria2](https://img.shields.io/badge/Hysteria2-v2.6.0-green)](https://github.com/apernet/hysteria)

If this project saves you a few hours of cursing at `dyld: Symbol not found`, please consider giving it a ⭐ — it really helps.
如果这个项目帮你省下几小时跟 `dyld: Symbol not found` 较劲的时间，给个 ⭐ 是对作者最大的鼓励。

---

## 🌏 中文版

### 📌 这是什么

一个**双击即用**的 Hysteria2 macOS 启动器，专门为不想折腾 GUI 客户端的工程师准备：

- ✅ 双击 `hy2-开.command` 一键开启代理（SOCKS5 + HTTP/HTTPS 全配好）
- ✅ 双击 `hy2-关.command` 一键干净退出（杀进程 + 关代理）
- ✅ 内置 **watchdog** 守护进程，断线自动重连
- ✅ 兼容 **macOS Big Sur (Intel)** —— 自动锁定 hysteria v2.6.0（更新版本会触发 `Symbol not found: _SecTrustCopyCertificateChain`）
- ✅ sudo 免密，每次启动不用输系统密码
- ✅ 全 shell 脚本，**0 GUI 依赖，0 后台常驻服务**

### 🎯 为什么需要它

主流的 Hysteria2 macOS 客户端有两个痛点：

1. **GUI 客户端在 Big Sur 上经常崩溃** —— 上游 hysteria 在 v2.7+ 引入了新版 SecTrust API，旧 macOS 系统直接报 dyld 符号缺失
2. **手机热点 + 4G 环境下 UDP 链路容易冻结** —— iPhone 屏幕熄屏后 iOS 省电策略冻结 NAT，普通客户端不会自动重连

这个启动器用 **kepAlivePeriod 5s + watchdog 10s 探测** 双保险解决断线，专治 4G 热点 + Big Sur 老 Mac 的疑难杂症。

### 🔧 使用步骤

#### 1. 下载 hysteria 二进制（v2.6.0，Big Sur 兼容最后版本）

```bash
curl -L -o hysteria https://github.com/apernet/hysteria/releases/download/app/v2.6.0/hysteria-darwin-amd64
chmod +x hysteria
```

> 如果你的 Mac 是 Apple Silicon (M1/M2/M3)，把 `darwin-amd64` 改成 `darwin-arm64`。

#### 2. 复制配置模板并填写你自己的服务器信息

```bash
cp config.yaml.example config.yaml
# 用任意编辑器修改 config.yaml，填入你的服务器地址、端口、密码
```

需要修改的字段：
- `server: YOUR_SERVER_HOST:YOUR_PORT`
- `auth: YOUR_AUTH_PASSWORD`
- `obfs.salamander.password: YOUR_OBFS_PASSWORD`

#### 3. 配置 sudo 免密（一次性，避免每次启动输密码）

```bash
echo "$(whoami) ALL=(ALL) NOPASSWD: /usr/sbin/networksetup" | sudo tee /etc/sudoers.d/networksetup-nopasswd
sudo chmod 440 /etc/sudoers.d/networksetup-nopasswd
```

#### 4. 双击 `hy2-开.command` 启动

第一次会弹"无法验证开发者"，按 **系统偏好设置 → 安全性与隐私 → 仍要打开** 即可。

启动后会看到：
```
🚀 启动 HY2 翻墙（含 watchdog 守护）
→ [1/5] 清理旧进程...
→ [2/5] 后台启动 hysteria 内核...
→ [3/5] 等待 SOCKS5 端口就绪... ✅
→ [4/5] 设置系统代理...
→ [5/5] 启动 watchdog... ✅
🎉 全部就绪，可以开始上网
```

#### 5. 双击 `hy2-关.command` 关闭

会同时杀 watchdog + hysteria + 关 SOCKS5/HTTP/HTTPS 代理，留下干净的网络环境。

### 🛡️ Watchdog 工作机制

`watchdog.sh` 后台每 10 秒做一次健康检查：

1. 用 `curl --socks5 127.0.0.1:1082 --max-time 5` 探测代理可达性
2. 如果连续探测失败 → `pkill hysteria` 后重新启动
3. 全程日志写到 `watchdog.log`

适用场景：iPhone 个人热点 + 4G、酒店 Wi-Fi、公司网络抖动等长连接易掉的环境。

### 📂 文件说明

| 文件 | 用途 |
|------|------|
| `hy2-开.command` | 一键启动脚本（双击运行） |
| `hy2-关.command` | 一键关闭脚本（双击运行） |
| `watchdog.sh` | 守护进程脚本（被 hy2-开.command 自动拉起） |
| `config.yaml.example` | 配置模板，复制为 `config.yaml` 后填入自己的服务器信息 |
| `.gitignore` | 排除 `config.yaml` / 日志 / 二进制（保护隐私） |

### ⚠️ 注意事项

- **端口冲突**：默认 SOCKS5 用 `1082`，HTTP 用 `8002`，如果你已经跑了其他代理客户端，改 `config.yaml` 和 `hy2-开.command` 里的端口
- **网卡名**：脚本默认用 `Wi-Fi`，如果你 Mac 系统偏好里显示的是 `Wi-Fi 2` 或其他名字，改 `hy2-开.command` 里的 `WIFI=` 一行
- **iPhone 热点用户**：建议在 iPhone 设置里打开「**最大化兼容性**」（强制 2.4GHz），UDP 稳定性会大幅提升

### 🐛 常见问题

**Q: 启动后端口 1082 没起来？**
A: 看 `hysteria.log` 最后几行，多半是配置文件写错或服务器不通。

**Q: 双击 .command 没反应？**
A: 终端里 `chmod +x hy2-开.command hy2-关.command watchdog.sh`。

**Q: 关闭后浏览器还是不能上网？**
A: 检查系统偏好 → 网络 → 高级 → 代理，把 SOCKS5/Web/安全 Web 代理全关掉。

### 📜 License

MIT — 随便用，但出问题别找我哭 😄

---

## 🌍 English

### 📌 What is this

A **double-click** Hysteria2 launcher for macOS, built for engineers who don't want to deal with another Electron GUI:

- ✅ Double-click `hy2-开.command` to start (SOCKS5 + HTTP/HTTPS proxies all configured)
- ✅ Double-click `hy2-关.command` for clean shutdown (kills processes + disables proxies)
- ✅ Built-in **watchdog** for auto-reconnect on network drops
- ✅ Compatible with **macOS Big Sur (Intel)** — pinned to hysteria v2.6.0 (newer versions trigger `Symbol not found: _SecTrustCopyCertificateChain` on older macOS)
- ✅ Passwordless sudo, no system password prompt on every start
- ✅ Pure shell scripts, **zero GUI dependencies, zero background services**

### 🎯 Why you might want this

Two pain points with mainstream Hysteria2 macOS clients:

1. **GUI clients crash on Big Sur** — upstream hysteria v2.7+ uses new SecTrust APIs that don't exist on older macOS
2. **UDP links freeze on iPhone hotspot + 4G** — iOS aggressively freezes NAT after screen sleep, causing client hangs

This launcher solves both with `kepAlivePeriod 5s` + a 10s watchdog — battle-tested on a Big Sur Intel Mac tethered to an iPhone hotspot.

### 🔧 Quick Start

#### 1. Download hysteria binary (v2.6.0, last Big Sur compatible version)

```bash
curl -L -o hysteria https://github.com/apernet/hysteria/releases/download/app/v2.6.0/hysteria-darwin-amd64
chmod +x hysteria
```

> Apple Silicon (M1/M2/M3): replace `darwin-amd64` with `darwin-arm64`.

#### 2. Copy and edit the config template

```bash
cp config.yaml.example config.yaml
# Edit config.yaml with your server host/port/passwords
```

Fields to fill in:
- `server: YOUR_SERVER_HOST:YOUR_PORT`
- `auth: YOUR_AUTH_PASSWORD`
- `obfs.salamander.password: YOUR_OBFS_PASSWORD`

#### 3. Set up passwordless sudo (one-time)

```bash
echo "$(whoami) ALL=(ALL) NOPASSWD: /usr/sbin/networksetup" | sudo tee /etc/sudoers.d/networksetup-nopasswd
sudo chmod 440 /etc/sudoers.d/networksetup-nopasswd
```

#### 4. Double-click `hy2-开.command`

First run: macOS will block it with "unidentified developer" — go to **System Preferences → Security & Privacy → Open Anyway**.

#### 5. Double-click `hy2-关.command` to stop

Cleanly kills watchdog + hysteria and disables all three proxy types.

### 🛡️ How the watchdog works

`watchdog.sh` runs in the background and every 10 seconds:

1. Tests the proxy with `curl --socks5 127.0.0.1:1082 --max-time 5`
2. On failures, `pkill hysteria` and restart it
3. All events logged to `watchdog.log`

Ideal for: iPhone Personal Hotspot, hotel Wi-Fi, flaky office networks.

### 📂 Files

| File | Purpose |
|------|---------|
| `hy2-开.command` | One-click start (double-click to run) |
| `hy2-关.command` | One-click stop (double-click to run) |
| `watchdog.sh` | Watchdog daemon (auto-launched by start script) |
| `config.yaml.example` | Config template — copy to `config.yaml` and fill in your server |
| `.gitignore` | Excludes `config.yaml`, logs, binary (privacy) |

### ⚠️ Notes

- **Port conflicts**: Defaults are SOCKS5 `1082`, HTTP `8002`. Change in `config.yaml` and `hy2-开.command` if needed
- **Wi-Fi service name**: Script defaults to `Wi-Fi`. If yours is `Wi-Fi 2` or different, edit the `WIFI=` line in `hy2-开.command`
- **iPhone hotspot users**: Enable "**Maximize Compatibility**" in iPhone Personal Hotspot settings (forces 2.4GHz) — dramatically improves UDP stability

### 🐛 Troubleshooting

**Q: SOCKS5 port 1082 doesn't come up after start**
A: Check `hysteria.log` — usually a config typo or server unreachable.

**Q: Double-clicking the .command does nothing**
A: Run `chmod +x hy2-开.command hy2-关.command watchdog.sh` in Terminal.

**Q: Browser still doesn't work after stop**
A: Check System Preferences → Network → Advanced → Proxies, disable SOCKS/Web/Secure Web manually.

### 📜 License

MIT — use freely, no warranties. 😄

---

## 🙏 Credits

- [apernet/hysteria](https://github.com/apernet/hysteria) — the upstream Hysteria2 protocol implementation
- All the engineers who've cursed at macOS dyld errors before me

If this helped you, please ⭐ — it's the only feedback signal that reaches authors of small open-source tools like this.
