#!/system/bin/sh
# sing-box relay setup for main profile (run as shell uid via rish).
# Expects the tarball at /sdcard/Download/sing-box-android-arm64.tar.gz
# (put there by the Automate HTTP request block).
# Installs to /data/local/tmp/sb-relay, writes relay.json, (re)starts the
# SOCKS relay on 127.0.0.1:1082 -> work sing-box 192.168.2.15:1080.
set -e
DIR=/data/local/tmp/sb-relay
TARBALL=/sdcard/Download/sing-box-android-arm64.tar.gz
mkdir -p "$DIR"
if [ ! -f "$TARBALL" ]; then echo "MISSING_TARBALL $TARBALL"; exit 1; fi
tar -xzf "$TARBALL" -C "$DIR"
mv -f "$DIR"/sing-box-*-android-arm64/sing-box "$DIR/sing-box"
rm -rf "$DIR"/sing-box-*-android-arm64
chmod 755 "$DIR/sing-box"
cat > "$DIR/relay.json" <<'EOF'
{"dns":{"final":"cf","servers":[{"detour":"proxy-out","server":"1.1.1.1","tag":"cf","type":"https"}],"strategy":"ipv4_only"},"inbounds":[{"listen":"127.0.0.1","listen_port":1082,"tag":"socks-in","type":"socks"}],"log":{"level":"info"},"outbounds":[{"server":"192.168.2.15","server_port":1080,"tag":"proxy-out","type":"socks","udp_over_tcp":true,"version":"5"},{"tag":"direct","type":"direct"}],"route":{"final":"proxy-out"}}
EOF
"$DIR/sing-box" check -c "$DIR/relay.json" || { echo CHECK_FAIL; exit 1; }
pkill -f "sing-box run" 2>/dev/null || true
sleep 1
if [ "$1" = "prep" ]; then echo PREP_OK; exit 0; fi
setsid "$DIR/sing-box" run -c "$DIR/relay.json" > "$DIR/sing-box.log" 2>&1 < /dev/null &
sleep 3
if nc -w 3 127.0.0.1 1082 < /dev/null; then echo RELAY_OK; else echo RELAY_FAIL; cat "$DIR/sing-box.log"; fi
