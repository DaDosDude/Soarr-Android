#!/bin/sh
# Every page with the real Silica-on-Material components against Soarr's mock server, running Soarr's own steps
# (../Soarr/tests/page_steps.js). Fails on any QML warning, JS error or EXPECT FAILED.
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
SOARR=${SOARR:-$ROOT/../Soarr}
QT=${SOARR_QT:-$HOME/.cache/soarr-android-qt/Qt/6.8.3}/gcc_64
cmake -Wno-dev -S "$ROOT" -B "$ROOT/build-desktop" -G Ninja -DCMAKE_PREFIX_PATH="$QT" -DCMAKE_BUILD_TYPE=Debug >/dev/null
cmake --build "$ROOT/build-desktop" --target page_harness >"$ROOT/build-desktop/harness.log" 2>&1 || { grep -E "error" "$ROOT/build-desktop/harness.log"; echo "FAIL build"; exit 1; }
OUT=$(mktemp)
trap 'kill $MOCK 2>/dev/null; rm -f "$OUT"; rm -rf "$HOME/.qttest/share/harbour-soarr-pagetest" "$HOME/.qttest/config/harbour-soarr-pagetest" "$HOME/.qttest/cache/harbour-soarr-pagetest"' EXIT
(cd "$SOARR/tests" && exec python3 mock_server.py >/dev/null 2>&1) &
MOCK=$!
sleep 1
case "${STEPS:-}" in /*) ;; ?*) STEPS="$SOARR/$STEPS"; export STEPS ;; esac
if SOARR_WOL_TARGET=127.0.0.1 SOARR_WOL_PORT=40010 SOARR_BACKUP_DIR="$(mktemp -d)" SOARR_TMDB_URL=http://127.0.0.1:8765/tmdb3 \
   SOARR_LB_URL=http://127.0.0.1:8765/lb SOARR_OL_URL=http://127.0.0.1:8765/ol SOARR_OL_COVERS=http://127.0.0.1:8765/olc \
   SOARR_CV_URL=http://127.0.0.1:8765/cv SOARR_AL_URL=http://127.0.0.1:8765/al QT_FORCE_STDERR_LOGGING=1 \
   QT_QPA_PLATFORM=offscreen timeout ${PAGE_TIMEOUT:-500} "$ROOT/build-desktop/page_harness" >"$OUT" 2>&1; then
    grep -E "^(>>>|\[.\] (ok:|LOG ))" "$OUT" | sed "s/^\[.\] /   /" | tail -n "${SHOW:-5}"
    echo "PASS pages"
else
    [ -n "${KEEP_LOG:-}" ] && cp "$OUT" "$KEEP_LOG"
    sed -n '/==== .* problem(s) ====/,$p' "$OUT" | head -n "${SHOW_PROBLEMS:-40}"
    echo "FAIL pages"
    exit 1
fi
