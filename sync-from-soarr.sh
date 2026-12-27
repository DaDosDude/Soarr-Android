#!/bin/sh
# Copies the shared parts from Soarr (Sailfish OS) into this tree: the JavaScript logic, the pages, the components
# and the images. They run unchanged on Android: qml/Sailfish/Silica here draws Silica's components with Material.
# Android's own parts (qml/Sailfish, qml/Nemo, qml/images/theme, src/, android/) are not touched;
# qml-overrides/ is copied over the shared pages last.
set -e
SRC=${1:-$(dirname "$0")/../Soarr}
HERE=$(cd "$(dirname "$0")" && pwd)
for d in js pages components cover; do
    rm -rf "$HERE/qml/$d"
    cp -r "$SRC/qml/$d" "$HERE/qml/$d"
done
cp "$SRC/qml/harbour-soarr.qml" "$HERE/qml/harbour-soarr.qml"
mkdir -p "$HERE/qml/images"
cp -r "$SRC/qml/images/services" "$HERE/qml/images/"
cp "$SRC"/qml/images/*.png "$HERE/qml/images/"
# Android's own versions of some shared pages (qml-overrides/, e.g. RestorePage with Android's file picker)
cp -r "$HERE/qml-overrides/." "$HERE/qml/"
echo "Synced from $SRC (Soarr $(cd "$SRC" && git describe --tags --always 2>/dev/null))"
