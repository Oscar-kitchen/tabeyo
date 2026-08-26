#!/usr/bin/env bash
# 見出し用 Noto Serif JP を、このアプリに出る文字だけに絞って取得する。
#
# 全部入りは1ウェイト約5MBあり、スマホのブラウザで開く前提のこのアプリには重い。
# 表示する文字はすべて自分の管理下（画面の固定文と assets/recipes.json）なので、
# その和集合だけを取り寄せれば足りる。
#
# 画面の文言やレシピを増やしたら再実行する。実行後は必ずブラウザで見て、
# 見出しに □ が出ていないことを確かめること。
set -euo pipefail
cd "$(dirname "$0")/.."

OUT="assets/fonts/TabeyoSerif-subset.ttf"
# 古い Android の UA だと TrueType が返る。今どきの UA には woff2 が返り、
# Flutter はアセットとして読めない。
UA="Mozilla/5.0 (Linux; U; Android 4.0.3; ko-kr; LG-L160L Build/IML74K) AppleWebkit/534.30 (KHTML, like Gecko) Version/4.0 Mobile Safari/534.30"

CHARS="$(python3 - <<'PY'
import glob, json, re

chars = set()
chars.update(chr(c) for c in range(0x20, 0x7F))          # ASCII
chars.update(chr(c) for c in range(0x3041, 0x3100))      # ひらがな・カタカナ
chars.update("、。「」『』・ー〜（）［］：；！？…　％℃")

for path in glob.glob("lib/**/*.dart", recursive=True):
    chars.update(open(path, encoding="utf-8").read())
chars.update(json.dumps(json.load(open("assets/recipes.json", encoding="utf-8")),
                        ensure_ascii=False))

# 制御文字と、フォントに要らないものを落とす。
chars = {c for c in chars if c.isprintable() and not c.isspace()} | {" "}
print("".join(sorted(chars)))
PY
)"

echo "==> ${#CHARS} 文字分をリクエストします"
ENC="$(python3 -c "import urllib.parse,sys;print(urllib.parse.quote(sys.argv[1]))" "$CHARS")"
URL="$(curl -sf -H "User-Agent: $UA" \
  "https://fonts.googleapis.com/css?family=Noto+Serif+JP:600&text=${ENC}" \
  | grep -oE 'https://[^)]+')"

if [ -z "$URL" ]; then
  echo "エラー: Google Fonts からフォントURLを取得できませんでした。" >&2
  exit 1
fi

curl -sf -o "$OUT" "$URL"
if ! file "$OUT" | grep -q "TrueType"; then
  echo "エラー: TrueType 以外が返ってきました（$(file -b "$OUT")）。" >&2
  rm -f "$OUT"; exit 1
fi
echo "==> $OUT ($(du -h "$OUT" | cut -f1))"
