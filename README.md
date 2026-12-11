android pixel手机main/personal空间的google帐号因为长期使用cloudflare warp(出口是加拿大机房但cloudflare公司在ip whois里写的上海)被google标记为了china(https://policies.google.com/terms),
导致main空间里的VPN by Google(Settings > Network & internet > VPN > VPN by Google)启动时被google公司直接拒绝(VPN by Google isn't supported in your location),
尝试 1.杀死并清空VPN by Google应用的存储, 2.拔掉中国手机卡换美国esim, 3.使用Fake GPS(Settings > System > Developer options > Select mock location app) 都无效

只好采用work空间的google帐号来运行VPN by Google(pixel里另外两个空间, private空间和clone空间 帐号没问题的话也可独立启动VPN by google),
需要先用shelter app(或insular app)把VPN by Google应用从main空间clone到work空间,
需要在美国esim流量下 或 内网wifi路由或电脑里搞cloudflare warp美国代理(pixel手机先指向搞好warp的路由或电脑, 链上VPN by google后再切回默认路由, 因为cloudflare warp很慢),
然后就可以启动VPN by Google了, 启动后VPN by Google有无缝漫游特性, 切换中国4g卡或中国wifi都能保持着美国google代理连接

而main空间想要借用work空间的VPN by Google网络非常麻烦,
不是简单在work空间启动Every Proxy app的socks5 server再在main空间启动Every Proxy app的socks5 client就能搞定,
因为pixel最新的android 17系统彻底隔离了main空间和work空间之间的loop设备(包括127.0.0.1和192.168.0.xxx),
据AI说目前只有exclave app(https://github.com/ExclaveNetwork/Exclave) 及 Insular(或TestDPC) 支持了INTERACT_ACROSS_USERS 权限,
我用的shelter而不是Insular, 尝试了shelter里的"Allow Cross-Profile Interaction"无效,
最后只好借助android linux terminal子系统里的socat来在work空间和main空间 两者之间 转发流量,
实测Every Proxy的性能不行, 而sing-box-for-android的性能则非常好, work空间youtube带宽14000Kbps,
经 work space sing-box server -> android linux socat -> main space sing-box client转发三次仍能达到10000Kbps:

    1.work space连接上VPN by Google, 安装google play上的sing-box app, 导入配置文件:https://github.com/diyism/sing-box-for-android/blob/dev/sing-box-server.json
    2.android linux terminal子系统运行: nohup socat -T 300 -b 262144 TCP-LISTEN:1081,bind=$(ip route | grep default | awk '{print $9}'),reuseaddr,fork,max-children=64,tcp-nodelay,sndbuf=262144,rcvbuf=262144 TCP:192.168.0.15:1080,tcp-nodelay,sndbuf=262144,rcvbuf=262144 >/dev/null 2>&1 &
    3.main space安装sing-box app, 导入配置文件:https://github.com/diyism/sing-box-for-android/blob/dev/sing-box-client.android_linux_terminal.json

注意 sing-box-client.json里的10.123.182.166 要换成android linux实际ip,
android linux里socat命令  中的192.168.0.15 要换成手机wifi实际ip

用android linux子系统里socat只能转发tcp, 看youtube带宽一直上不去, 可能是因为youtube依赖http3/udp, 要达到work空间youtube一样的带宽(14000Kbps到25000Kbps), 改为automate app里建一个flow来启动第3个sing-box转发tcp+udp更简单高效(需要shizuku rish才能连接work空间的socks5 server端口):
https://github.com/diyism/sing-box-for-android/tree/dev/sing-box-relay.automate


========================================================

# SFA

Experimental Android client for sing-box, the universal proxy platform.

## Documentation

https://sing-box.sagernet.org/installation/clients/sfa/

## License

```
Copyright (C) 2022 by nekohasekai <contact-sagernet@sekai.icu>

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with this program. If not, see <http://www.gnu.org/licenses/>.

In addition, no derivative work may use the name or imply association
with this application without prior consent.
```

Under the license, that forks of the app are not allowed to be listed on F-Droid or other app stores
under the original name.
