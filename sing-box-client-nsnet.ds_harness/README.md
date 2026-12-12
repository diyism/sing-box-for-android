# DSH netns TUN (sing-box)

DeepSeek Harness sidebar 浏览器经 sing-box rootless network namespace TUN 转发到手机 work 空间 192.168.2.15:1080 (SOCKS5 + UDP-over-TCP v2), 实现 Chromium QUIC/HTTP3。2026-12-13 实证: sidebar YouTube 1080p, Connection Speed 15288 Kbps。

## 文件与安装位置

- sing-box.json -> ~/.config/dsh-netns/sing-box.json (TUN 172.19.0.1/30 auto_route, dns-in hijack 127.0.0.1:53, ip_is_private direct, 其余 proxy-out 192.168.2.15:1080 UoT v2, DNS DoH 1.1.1.1 detour proxy-out ipv4_only)
- sing-box.json.bak -> 加 dns-in 之前的备份
- dsh-netns.service -> ~/.config/systemd/user/dsh-netns.service (sing-box run, Restart=on-failure; systemctl --user enable --now dsh-netns.service)
- dsh-netns-launch -> ~/.local/bin/dsh-netns-launch (chmod +x; start service, 等 holder.pid, nsenter -U --preserve-credentials -n 进 netns 启动 DSH)
- deepseek-harness.desktop -> ~/.local/share/applications/deepseek-harness.desktop (Exec=dsh-netns-launch %U, 覆盖系统文件)
- deepseek-harness.desktop.bak-graftcp -> 旧 graftcp 版备份, 回滚用

## 要点

- holder pid 在 ~/.local/state/dsh-netns/holder.pid, 每次 service 重启会变, 不要写死。
- netns 内 resolv.conf 是 nameserver 127.0.0.1; 新 netns ip_unprivileged_port_start=1024, uid1000 不能 bind 53, 所以 sing-box 自己在 netns 内开 direct inbound dns-in 127.0.0.1:53 + hijack-dns。
- netns 里 127.0.0.1 是 DSH 自己的 lo, 连主机 localhost 服务连不到, 用主机 LAN IP (如 192.168.2.103)。
- 不要用 graftcp 启动 DSH 再测 netns: graftcp ptrace 拦截子进程, 公网 connect 被重定向到死 relay 端口即时 refused, 会误判 netns 坏了。
- 主机 sing-box 1.15.0-alpha.17 (/usr/bin/sing-box); stack 选项 1.15 已 deprecated。

## 测试:

- 在deepseek harness的侧边栏浏览器里访问 https://cloudflare-quic.com/cdn-cgi/trace  能看到http=http/3 就说明sing-box代理链路抱住了udp通道, youbute的带宽能保持在10000Kbps上下
