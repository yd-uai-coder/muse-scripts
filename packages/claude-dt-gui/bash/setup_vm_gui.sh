#!/usr/bin/env bash
# museのVMに仮想GUI環境を構築するセットアップ (2026-12-05 実証済みの手順)。
#
# 入れるもの:
#   - Xvfb + openbox + 最小Xユーティリティ (仮想ディスプレイ :99)
#   - Claude Desktop (Anthropic公式aptリポジトリ、署名鍵の指紋を検証してから)
#   - gnome-keyring (Desktopのサインイン保存に必要)
#   - Google Chrome (公式.deb)
#
# 注意:
#   - aptリポジトリ登録やパッケージは /etc・システム領域に入るため、VMが
#     入れ替わると消える。その場合はこのスクリプトを再実行すれば復旧できる。
#   - /dev/kvm が無い環境では Cowork は使えない (GUIを入れても不可)。
#   - Claude へのサインインは人間確認 (ブラウザ検証) の壁があり、このVM内
#     では完了できないことが分かっている。GUIとアプリの起動までが対象。
set -euo pipefail

CLAUDE_KEY_URL="https://downloads.claude.ai/claude-desktop/key.asc"
CLAUDE_KEYRING="/usr/share/keyrings/claude-desktop-archive-keyring.asc"
CLAUDE_KEY_FPR="31DDDE24DDFAB679F42D7BD2BAA929FF1A7ECACE"
CHROME_DEB_URL="https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb"

# 仮想ディスプレイと操作に必要な基本パッケージを入れる。
install_base_packages() {
    apt-get update
    apt-get install -y x11-apps x11-utils scrot openbox xterm xdotool \
        gnome-keyring libnss3-tools curl gnupg ca-certificates
}

# Anthropic公式aptリポジトリを登録する。署名鍵は指紋を公式ドキュメントの
# 値と照合してから使う (不一致なら中断)。
add_claude_apt_repo() {
    curl -fsSLo "$CLAUDE_KEYRING" "$CLAUDE_KEY_URL"
    # apt のサンドボックスユーザー (_apt) が読めるよう公開鍵は 644 にする。
    # root の umask が厳しいと 660 になり、apt が鍵を読めず "not signed" で落ちる。
    chmod 644 "$CLAUDE_KEYRING"
    local fpr
    fpr="$(gpg --show-keys --with-colons "$CLAUDE_KEYRING" | awk -F: '/^fpr:/{print $10; exit}')"
    if [ "$fpr" != "$CLAUDE_KEY_FPR" ]; then
        echo "ERROR: Claude署名鍵の指紋が一致しません: $fpr" >&2
        exit 1
    fi
    echo "deb [arch=amd64,arm64 signed-by=$CLAUDE_KEYRING] https://downloads.claude.ai/claude-desktop/apt/stable stable main" \
        > /etc/apt/sources.list.d/claude-desktop.list
    apt-get update
}

# Claude Desktop を入れる。推奨パッケージ (QEMU等) は Cowork が使えない
# 環境では不要なので --no-install-recommends で軽くし、keyringだけ足す。
install_claude_desktop() {
    apt-get install -y --no-install-recommends claude-desktop gnome-keyring
}

# Google Chrome を公式.debから入れる。
install_google_chrome() {
    local deb=/tmp/google-chrome-stable_current_amd64.deb
    curl -fsSLo "$deb" "$CHROME_DEB_URL"
    apt-get install -y "$deb"
    rm -f "$deb"
}

# セットアップ本体: 基本パッケージ -> リポジトリ登録 -> 本体2つの順に実行。
main() {
    install_base_packages
    add_claude_apt_repo
    install_claude_desktop
    install_google_chrome
    echo "セットアップ完了。次は start_gui_session.sh で画面を起動してください。"
}

main "$@"
