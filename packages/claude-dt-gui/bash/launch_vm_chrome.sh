#!/usr/bin/env bash
# VM内Chromeを、HTTPSが通る構成で起動する (2026-12-05 実証済みのレシピ)。
#
# ポイントは2つ:
#   1. egressプロキシ (198.19.0.1:3128) へ Chrome から直接は繋がらないため、
#      python/proxy_relay.py で localhost (127.0.0.1:18080) に中継を立てる。
#   2. 既存の ~/.pki/nssdb は読み取り専用で使えないため、専用HOME
#      (/home/hatch/chrome-home) を用意し、egress CA をそこの nssdb へ入れる。
# 事前に start_gui_session.sh でセッションを起動しておくこと。
set -euo pipefail

export DISPLAY=:99
CHROME_HOME=/home/hatch/chrome-home
EGRESS_CA=/usr/local/share/ca-certificates/hatch-egress-ca.crt
RELAY_PORT=18080

# このスクリプトの隣 (../python/) から proxy_relay.py を探す。
find_relay_script() {
    local here
    here="$(cd "$(dirname "$0")" && pwd)"
    if [ -f "$here/../python/proxy_relay.py" ]; then
        echo "$here/../python/proxy_relay.py"
    else
        echo "$HOME/workspace/muse-scripts/packages/claude-dt-gui/python/proxy_relay.py"
    fi
}

# 中継プロキシがまだ動いていなければ起動する。
ensure_relay() {
    if ! python3 -c "import socket; s=socket.create_connection(('127.0.0.1', $RELAY_PORT), 2); s.close()" 2>/dev/null; then
        local relay
        relay="$(find_relay_script)"
        nohup python3 "$relay" >/tmp/proxy-relay.log 2>&1 &
        sleep 1
    fi
}

# 専用HOMEの nssdb を用意し、egress CA を信頼済みとして取り込む。
prepare_chrome_home() {
    mkdir -p "$CHROME_HOME/.pki"
    if [ ! -f "$CHROME_HOME/.pki/nssdb/cert9.db" ]; then
        HOME="$CHROME_HOME" certutil -N -d "sql:$CHROME_HOME/.pki/nssdb" --empty-password
    fi
    if ! HOME="$CHROME_HOME" certutil -L -d "sql:$CHROME_HOME/.pki/nssdb" 2>/dev/null | grep -q hatch-egress; then
        HOME="$CHROME_HOME" certutil -A -d "sql:$CHROME_HOME/.pki/nssdb" \
            -n hatch-egress -t C,, -i "$EGRESS_CA"
    fi
}

# dbusアドレスがあれば読み込む (無くてもChromeは起動する)。
load_dbus_address() {
    if [ -s /tmp/dbus.addr ]; then
        export DBUS_SESSION_BUS_ADDRESS="$(cat /tmp/dbus.addr)"
    fi
}

# Chrome を中継プロキシ経由で起動する。
main() {
    ensure_relay
    prepare_chrome_home
    load_dbus_address
    HOME="$CHROME_HOME" nohup google-chrome \
        --proxy-server="http://127.0.0.1:${RELAY_PORT}" \
        --disable-dev-shm-usage about:blank >/tmp/vm-chrome.log 2>&1 &
    echo "VM内Chromeを起動しました (ログ: /tmp/vm-chrome.log)"
    echo "表示確認: DISPLAY=:99 scrot /tmp/screen.png"
}

main "$@"
