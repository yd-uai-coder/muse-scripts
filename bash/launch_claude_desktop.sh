#!/usr/bin/env bash
# Claude Desktop を仮想ディスプレイ :99 で起動する。
# 事前に start_gui_session.sh でセッションを起動しておくこと。
#
# このVMでは root で動かすため --no-sandbox が必須 (公式ドキュメント:
# rootで --no-sandbox なしの起動はサポート外)。
# 起動後のサインインは人間確認の壁で完了できないことが分かっている。
set -euo pipefail

export DISPLAY=:99

# start_gui_session.sh が保存した dbus アドレスを読み込む。
load_dbus_address() {
    if [ -s /tmp/dbus.addr ]; then
        export DBUS_SESSION_BUS_ADDRESS="$(cat /tmp/dbus.addr)"
    fi
}

# Claude Desktop をバックグラウンドで起動する。
main() {
    load_dbus_address
    nohup claude-desktop --no-sandbox --disable-gpu --disable-dev-shm-usage \
        >/tmp/claude-desktop.log 2>&1 &
    echo "Claude Desktop を起動しました (ログ: /tmp/claude-desktop.log)"
    echo "表示確認: DISPLAY=:99 scrot /tmp/screen.png"
}

main "$@"
