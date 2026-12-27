#!/bin/sh
# Soarr's own API tests (../Soarr/tests/run_api_tests.sh: api_test.qml, its C++ checks and its list of expected
# results) against this tree's Qt 6 port of the C++ core. Soarr's script is taken as it is; only its Qt 5 build
# (qmake) is swapped for a Qt 6 one (cmake) of src/ here.
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
SOARR=${SOARR:-$ROOT/../Soarr}
QT=${SOARR_QT:-$HOME/.cache/soarr-android-qt/Qt/6.8.3}/gcc_64
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
python3 - "$SOARR/tests/run_api_tests.sh" "$WORK/run.sh" "$ROOT" "$QT" <<'PY'
import sys, re
src, out, root, qt = sys.argv[1:5]
s = open(src).read()
a = s.index('cat > "$BUILD/rt.pro"'); b = s.index('echo "wlan0=')
build = '''mkdir -p "$BUILD/b"
cat > "$BUILD/CMakeLists.txt" <<CM
cmake_minimum_required(VERSION 3.21)
project(rt LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_AUTOMOC ON)
find_package(Qt6 REQUIRED COMPONENTS Core Gui Network Qml Quick Svg)
add_executable(rt $BUILD/main.cpp %(r)s/src/apiclient.cpp %(r)s/src/secretstore.cpp %(r)s/src/mdnsresolver.cpp
    %(r)s/src/servicemanager.cpp %(r)s/src/silica.cpp)
target_include_directories(rt PRIVATE %(r)s/src)
target_compile_definitions(rt PRIVATE TEST_QML="$ROOT/tests/api_test.qml")
target_link_libraries(rt PRIVATE Qt6::Core Qt6::Gui Qt6::Network Qt6::Qml Qt6::Quick Qt6::Svg)
CM
cmake -Wno-dev -S "$BUILD" -B "$BUILD/b" -G Ninja -DCMAKE_PREFIX_PATH=%(q)s >/dev/null
cmake --build "$BUILD/b" >"$BUILD/build.log" 2>&1 || { grep -E "error" "$BUILD/build.log"; echo "FAIL build"; exit 1; }
cp "$BUILD/b/rt" "$BUILD/rt"
cd "$BUILD"

''' % {"r": root, "q": qt}
s = s[:a] + build + s[b:]
# ROOT stays Soarr (its tests, mock and api_test.qml); the C++ main gets the engine the Qt 6 core needs
s = s.replace('ServiceManager services;\n    engine.rootContext()->setContextProperty("Services", &services);',
              'ServiceManager services;\n    services.setEngine(&engine);\n    engine.rootContext()->setContextProperty("Services", &services);')
# C++ checks read settings directly: the plain value (setting() hands QML a JavaScript value here)
s = s.replace('sm.setting("', 'sm.settingVariant("')
open(out, "w").write(s)
PY
mkdir -p "$WORK/tests"
# Soarr's script finds its files from its own place: run it from Soarr's tests/
cp "$WORK/run.sh" "$SOARR/tests/.run_api_tests_android.sh"
trap 'rm -rf "$WORK" "$SOARR/tests/.run_api_tests_android.sh"' EXIT
sh "$SOARR/tests/.run_api_tests_android.sh"
