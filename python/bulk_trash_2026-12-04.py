#!/usr/bin/env python3
"""Bulk-trash mail from senders the user marked unwanted (2026-12-04).
Resumable: queries exclude trash/spam, so re-running continues where it stopped.
Progress is appended to cleanup-2026-12-04.log beside this script.
"""
import subprocess, json, sys, os, datetime

CLI = "/opt/hatch/bin/hatch_gws_cli"
LOG = os.path.join(os.path.dirname(os.path.abspath(__file__)), "cleanup-2026-12-04.log")

# 対象グループ: (表示名, Gmail検索クエリ) のリスト。転用時はここを書き換える。
GROUPS = [
    ("日経", "(from:mx.nikkei.com OR from:mx.nikkei.co.jp)"),
    ("朝日", "from:asahi.com"),
    ("まぐまぐ", "(from:mag2official.com OR from:mag2-tayori.com)"),
    ("メルカリ", "from:mercari.jp"),
    ("ストアカ", "from:street-academy.com"),
    ("DMM", "(from:dmm.co.jp OR from:dmm.com)"),
    ("Ponta", "from:ponta.jp"),
    ("BEAMS", "(from:club.beams.co.jp OR from:beams.co.jp)"),
    ("リクルート", "(from:point.recruit.co.jp OR from:recruit.co.jp OR from:hotpepper.jp)"),
    ("求人系", "(from:doda.jp OR from:mynavi.jp OR from:baitoru.com OR from:en-japan.com "
               "OR from:indeed.com OR from:townwork.net OR from:rikunabi.com OR from:tempstaff.co.jp "
               "OR from:pasona.co.jp OR from:adecco.co.jp OR from:manpowergroup.jp "
               "OR from:freelance-mikata.com OR from:rimopuru.jp OR from:bizreach.jp OR from:levtech.jp)"),
]

# 進捗を標準出力とログファイルの両方へ、時刻付きで1行記録する。
def log(msg):
    line = f"[{datetime.datetime.now().isoformat(timespec='seconds')}] {msg}"
    print(line, flush=True)
    with open(LOG, "a") as f:
        f.write(line + "\n")

# 検索クエリに一致するメッセージIDを全ページ走査して集める。
# ゴミ箱・スパムを除外するため、再実行時は未処理分だけが対象になる（再開可能）。
# レートリミット応答を検知したら RuntimeError を送出して呼び出し側に中止させる。
def list_ids(query):
    out = subprocess.run(
        [CLI, "gmail", "users", "messages", "list", "--params",
         json.dumps({"userId": "me", "q": query + " -in:trash -in:spam", "maxResults": 500}),
         "--page-all", "--page-limit", "120"],
        capture_output=True, text=True)
    ids = []
    for line in out.stdout.splitlines():
        line = line.strip()
        if not line:
            continue
        try:
            d = json.loads(line)
        except json.JSONDecodeError:
            continue
        if "connector_rate_limited" in line:
            raise RuntimeError("RATE_LIMITED")
        for m in d.get("messages", []):
            ids.append(m["id"])
    return ids

# IDの塊（最大100件）を +trash でまとめてゴミ箱へ移し、成功したら True を返す。
# レートリミット応答を検知したら RuntimeError を送出して呼び出し側に中止させる。
def trash_chunk(ids):
    args = [CLI, "gmail", "+trash"]
    for i in ids:
        args += ["--message-id", i]
    out = subprocess.run(args, capture_output=True, text=True)
    blob = out.stdout + out.stderr
    if "connector_rate_limited" in blob:
        raise RuntimeError("RATE_LIMITED")
    return out.returncode == 0

# グループごとに「ID収集 → 100件ずつゴミ箱移動」を実行し、件数をログに残す。
# レートリミット時は処理済み分を記録したうえで終了コード2で中止する（再実行で再開できる）。
def main():
    total = 0
    for name, q in GROUPS:
        try:
            ids = list_ids(q)
        except RuntimeError:
            log(f"{name}: RATE LIMITED during listing — aborting (rerun to resume)")
            sys.exit(2)
        log(f"{name}: {len(ids)} messages to trash")
        done = 0
        for i in range(0, len(ids), 100):
            chunk = ids[i:i + 100]
            try:
                ok = trash_chunk(chunk)
            except RuntimeError:
                log(f"{name}: RATE LIMITED after {done}/{len(ids)} — aborting (rerun to resume)")
                sys.exit(2)
            if ok:
                done += len(chunk)
            else:
                log(f"{name}: chunk at {i} returned non-zero, continuing")
        total += done
        log(f"{name}: trashed {done}")
    log(f"ALL DONE: total trashed {total}")

if __name__ == "__main__":
    main()
