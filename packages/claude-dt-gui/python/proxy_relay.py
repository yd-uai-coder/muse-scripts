#!/usr/bin/env python3
"""ローカル中継プロキシ: 127.0.0.1:18080 -> 198.19.0.1:3128 (egress proxy).

アレクサンダーのVMでは、Chromeのネットワークサービスが egress プロキシの
ゲートウェイ (198.19.0.1:3128) へ直接接続できない (ERR_CONNECTION_REFUSED)。
curl は同じプロキシへ接続できるため、localhost で受けて転送する小さな中継を
挟むと Chrome からも HTTPS が通る (2026-12-05 実証済み)。
使い方: python3 proxy_relay.py  (Chrome 側は --proxy-server=http://127.0.0.1:18080)
"""
import socket
import threading

LISTEN_HOST = "127.0.0.1"   # 待ち受けアドレス (VM内localhostのみ)
LISTEN_PORT = 18080         # 待ち受けポート
TARGET_HOST = "198.19.0.1"  # egressプロキシのゲートウェイ
TARGET_PORT = 3128          # egressプロキシのポート


# src から dst へデータを流し続ける。片側が閉じたら両側を閉じて終了する。
def pump(src, dst):
    try:
        while True:
            data = src.recv(65536)
            if not data:
                break
            dst.sendall(data)
    except OSError:
        pass
    finally:
        for s in (src, dst):
            try:
                s.shutdown(socket.SHUT_RDWR)
            except OSError:
                pass
            s.close()


# 1接続分の処理: ターゲットへ接続し、双方向の転送スレッドを起動する。
def handle_client(client):
    try:
        upstream = socket.create_connection((TARGET_HOST, TARGET_PORT), timeout=30)
    except OSError:
        client.close()
        return
    threading.Thread(target=pump, args=(client, upstream), daemon=True).start()
    threading.Thread(target=pump, args=(upstream, client), daemon=True).start()


# 待ち受けソケットを開き、接続ごとにスレッドを立てて処理する (無限ループ)。
def main():
    server = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    server.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    server.bind((LISTEN_HOST, LISTEN_PORT))
    server.listen(64)
    print(f"relay listening on {LISTEN_HOST}:{LISTEN_PORT} -> {TARGET_HOST}:{TARGET_PORT}", flush=True)
    while True:
        client, _addr = server.accept()
        threading.Thread(target=handle_client, args=(client,), daemon=True).start()


if __name__ == "__main__":
    main()
