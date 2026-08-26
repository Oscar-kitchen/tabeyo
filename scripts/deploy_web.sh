#!/usr/bin/env bash
# Builds the web version and publishes it to the gh-pages branch.
#
# GitHub Pages serves this repository at /tabeyo/, so the build needs a
# matching base href — without it every asset 404s and the page stays blank.
set -euo pipefail

BASE_HREF="/tabeyo/"
WORKTREE=".deploy"

cd "$(dirname "$0")/.."
REPO_ROOT="$(pwd)"

if ! git remote get-url origin >/dev/null 2>&1; then
  echo "エラー: リモート origin がありません。先に GitHub にリポジトリを作ってください。" >&2
  exit 1
fi

echo "==> 静的解析とテスト"
# flutter analyze はこの作業フォルダ名（マルチバイト）で解析サーバが落ちるため dart analyze を使う
dart analyze
flutter test

echo "==> Web をビルド"
# --no-web-resources-cdn: CanvasKit とフォントを自前で配信する。
# これが無いと実行時に gstatic.com へ取りに行き、(1) 通信が無いとアプリが
# 起動しない (2) 漢字が一瞬 □ で表示される (3) 訪問者の情報が第三者に渡る。
# 3つとも 2026-08-23 にブラウザで再現を確認済み。
# --pwa-strategy=none: Flutter の Service Worker を作らせない。
# 付けていた間、公開しても利用者のブラウザが古い版を配り続け、再読み込みしても
# 変わらない状態になった（2026-08-24 に実機で確認）。Flutter 側でも非推奨。
# 引き換えにオフライン起動は無くなる。フォント同梱で消した「通信必須」の問題とは
# 別件で、必要になったら PWA として作り直す（docs/公開チェックリスト.md）。
flutter build web --base-href "$BASE_HREF" --no-web-resources-cdn --pwa-strategy=none

echo "==> gh-pages ブランチへ公開"
git worktree remove --force "$WORKTREE" 2>/dev/null || true
rm -rf "$WORKTREE"

# 既に公開済みなら、その続きとして積む。main から作り直すと履歴が分岐して
# push が拒否される（2回目以降が必ず失敗する）。
git fetch --quiet origin gh-pages 2>/dev/null || true
if git show-ref --verify --quiet refs/remotes/origin/gh-pages; then
  git worktree add -B gh-pages "$WORKTREE" origin/gh-pages
else
  git worktree add -B gh-pages "$WORKTREE"
fi

# 前回の内容を消してから入れ直す。消し忘れたファイルが残り続けるのを防ぐ。
find "$WORKTREE" -mindepth 1 -maxdepth 1 ! -name '.git' -exec rm -rf {} +
cp -R "$REPO_ROOT/build/web/." "$WORKTREE/"

# GitHub Pages の Jekyll 処理を止める。これが無いと一部のファイルが無視される。
touch "$WORKTREE/.nojekyll"

cd "$WORKTREE"
git add -A
if git diff --cached --quiet; then
  echo "変更はありませんでした。"
else
  git commit -q -m "Web版を公開: $(date '+%Y-%m-%d %H:%M')"
  git push -q -u origin gh-pages
  echo "公開しました。"
fi

cd "$REPO_ROOT"
git worktree remove --force "$WORKTREE"
