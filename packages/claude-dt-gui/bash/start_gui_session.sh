#!/usr/bin/env bash
# 仮想GUIセッションを起動する: Xvfb (:99) + openbox + dbusセッション + gnome-keyring 解錠。
# 事前に setup_vm_gui.sh を実行しておくこと。
#
# dbusのアドレスは /tmp/dbus.addr に保存され、起動スクリプト群がそこから読む。
# keyringのパスワードは環境変数 VM_GUI_KEYRING_PASSWORD で渡す (未設定なら対話入力)。
set -euo pipefail

DISPLAY_NUM=99
export DISPLAY=":${DISPLAY_NUM}"
DBUS_ADDR_FILE=/tmp/dbus.addr

# Xvfb がまだ動いていなければ起動する (1280x800x24)。
start_xvfb() {
    if ! pgrep -f "[X]vfb :${DISPLAY_NUM}" >/dev/null; then
        Xvfb ":${DISPLAY_NUM}" -screen 0 1280x800x24 >/tmp/xvfb.log 2>&1 &
        sleep 1
    fi
}

# ウィンドウマネージャ openbox がまだ動いていなければ起動する。
start_openbox() {
    if ! pgrep -x openbox >/dev/null; then
        openbox >/tmp/openbox.log 2>&1 &
        sleep 1
    fi
}

# dbusセッションが無ければ作り、アドレスをファイルへ保存する。
# 既にファイルがあって生きていればそれを再利用する。
start_dbus_session() {
    if [ -s "$DBUS_ADDR_FILE" ]; then
        local saved
        saved="$(cat "$DBUS_ADDR_FILE")"
        if dbus-send --address="$saved" --dest=org.freedesktop.DBus / org.freedesktop.DBus.ListNames >/dev/null 2>&1; then
            export DBUS_SESSION_BUS_ADDRESS="$saved"
            return
        fi
    fi
    local addr
    addr="$(dbus-daemon --session --fork --print-address)"
    echo "$addr" > "$DBUS_ADDR_FILE"
    export DBUS_SESSION_BUS_ADDRESS="$addr"
}

# gnome-keyring を解錠する (Claude Desktop のサインイン保存に必要)。
unlock_keyring() {
    local pw="${VM_GUI_KEYRING_PASSWORD:-}"
    if [ -z "$pw" ]; then
        read -rsp "keyringのパスワード: " pw
        echo
    fi
    printf '%s' "$pw" | gnome-keyring-daemon --unlock >/dev/null
}

# セッション一式を順に起動し、状態を表示する。
main() {
    start_xvfb
    start_openbox
    start_dbus_session
    unlock_keyring
    echo "GUIセッション起動済み: DISPLAY=$DISPLAY DBUS=$DBUS_SESSION_BUS_ADDRESS"
    echo "スクリーンショット確認: DISPLAY=$DISPLAY scrot /tmp/screen.png"
}

main "$@"
