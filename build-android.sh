#!/bin/sh
# Builds build-android/soarr.apk (arm64) with Qt 6.8 for Android. Tools live outside the repo:
#   Qt       ~/.cache/soarr-android-qt/Qt/6.8.3/{android_arm64_v8a,gcc_64}   (aqtinstall)
#   SDK/NDK  ~/.cache/soarr-android-sdk (platform 34, build-tools 34, NDK 26.1.10909125)
#   JDK 17   ~/.cache/soarr-android-jdk
#   OpenSSL  ~/.cache/soarr-android-openssl (git clone https://github.com/KDAB/android_openssl: HTTPS on Android)
# Install on a connected phone: ./build-android.sh install
# Release: SOARR_BUILD_TYPE=Release ./build-android.sh → build-android/soarr-<version>.apk, signed with the release
# key (~/.config/soarr-android/soarr-release.keystore + .password; never in the repo; backup on the NAS)
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
QT=${SOARR_QT:-$HOME/.cache/soarr-android-qt/Qt/6.8.3}
SDK=${SOARR_ANDROID_SDK:-$HOME/.cache/soarr-android-sdk}
export JAVA_HOME=${SOARR_JDK:-$HOME/.cache/soarr-android-jdk}
export ANDROID_SDK_ROOT=$SDK ANDROID_NDK_ROOT=$SDK/ndk/26.1.10909125
B=$HERE/build-android
O=${SOARR_OPENSSL:-$HOME/.cache/soarr-android-openssl}
[ -f "$O/android_openssl.cmake" ] || git clone -q --depth 1 https://github.com/KDAB/android_openssl.git "$O"
"$QT/android_arm64_v8a/bin/qt-cmake" -S "$HERE" -B "$B" -G Ninja -DCMAKE_BUILD_TYPE=${SOARR_BUILD_TYPE:-Debug} \
    -DQT_HOST_PATH="$QT/gcc_64" -DANDROID_SDK_ROOT="$SDK" -DANDROID_NDK_ROOT="$ANDROID_NDK_ROOT" >/dev/null
cmake --build "$B" --target apk
APK=$(ls -t "$B"/android-build/build/outputs/apk/*/*.apk | head -1)
if [ "${SOARR_BUILD_TYPE:-Debug}" = Release ]; then
    KEYS=${SOARR_ANDROID_KEYS:-$HOME/.config/soarr-android}
    BT=$SDK/build-tools/34.0.0
    VERSION=$(sed -n 's/^project(soarr VERSION \([0-9.]*\).*/\1/p' "$HERE/CMakeLists.txt")
    OUT="$B/soarr-$VERSION.apk"
    "$BT/zipalign" -f -p 4 "$APK" "$B/aligned.apk"
    PATH="$JAVA_HOME/bin:$PATH" "$BT/apksigner" sign --ks "$KEYS/soarr-release.keystore" --ks-key-alias soarr \
        --ks-pass "file:$KEYS/soarr-release.password" \
        --out "$OUT" "$B/aligned.apk"
    rm -f "$B/aligned.apk" "$OUT.idsig"
    PATH="$JAVA_HOME/bin:$PATH" "$BT/apksigner" verify --print-certs "$OUT" | grep -i "SHA-256"
    cp "$OUT" "$B/soarr.apk"
    echo "APK: $OUT (signed with the release key)"
else
    cp "$APK" "$B/soarr.apk"
    echo "APK: $B/soarr.apk"
fi
if [ "$1" = install ]; then
    "$SDK/platform-tools/adb" ${SOARR_DEVICE:+-s "$SOARR_DEVICE"} install -r "$B/soarr.apk"
fi
