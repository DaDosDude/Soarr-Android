cmake_minimum_required(VERSION 3.21)
project(soarr VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)

find_package(Qt6 6.8 REQUIRED COMPONENTS Core Gui Network Qml Quick QuickControls2 Svg)
qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(soarr
    src/main.cpp
    src/apiclient.cpp src/apiclient.h
    src/servicemanager.cpp src/servicemanager.h
    src/secretstore.cpp src/secretstore.h
    src/mdnsresolver.cpp src/mdnsresolver.h
    src/networkfactory.cpp src/networkfactory.h
    src/logbuffer.cpp src/logbuffer.h
    src/linkhandler.cpp src/linkhandler.h
    src/silica.cpp src/silica.h
)
target_compile_definitions(soarr PRIVATE APP_VERSION="${PROJECT_VERSION}")

# Soarr's own TMDB key (Discover, opt-in): from the file tmdb.key, never in git
if(EXISTS "${CMAKE_SOURCE_DIR}/tmdb.key")
    file(STRINGS "${CMAKE_SOURCE_DIR}/tmdb.key" SOARR_TMDB_KEY LIMIT_COUNT 1)
    set_source_files_properties(src/servicemanager.cpp PROPERTIES COMPILE_DEFINITIONS SOARR_TMDB_KEY="${SOARR_TMDB_KEY}")
    set_property(DIRECTORY APPEND PROPERTY CMAKE_CONFIGURE_DEPENDS "${CMAKE_SOURCE_DIR}/tmdb.key")
endif()

# The QML, its JavaScript logic and the images, as resources (qrc:/qml/...)
file(GLOB_RECURSE SOARR_QML RELATIVE "${CMAKE_SOURCE_DIR}" CONFIGURE_DEPENDS
     qml/*.qml qml/*.js qml/*.png qml/*.svg qml/*qmldir)
qt_add_resources(soarr soarr_qml PREFIX "/" FILES ${SOARR_QML})
# Android's own versions of some modules (Sailfish.WebView with Android's WebView); found before qml/ (main.cpp)
if(ANDROID)
    find_package(Qt6 REQUIRED COMPONENTS WebView WebViewQuick)
    file(GLOB_RECURSE SOARR_QML_ANDROID RELATIVE "${CMAKE_SOURCE_DIR}" CONFIGURE_DEPENDS qml-android/*.qml qml-android/*qmldir)
    qt_add_resources(soarr soarr_qml_android PREFIX "/" FILES ${SOARR_QML_ANDROID})
    target_link_libraries(soarr PRIVATE Qt6::WebView Qt6::WebViewQuick)
    target_compile_definitions(soarr PRIVATE SOARR_WEBVIEW)
    # HTTPS: Qt for Android brings no OpenSSL; KDAB's prebuilt libraries (github.com/KDAB/android_openssl,
    # Apache 2.0) go into the APK. Fetched once into ~/.cache (build-android.sh), not part of the repo.
    set(SOARR_OPENSSL "$ENV{HOME}/.cache/soarr-android-openssl" CACHE PATH "KDAB android_openssl checkout")
    include("${SOARR_OPENSSL}/android_openssl.cmake")
    add_android_openssl_libraries(soarr)
endif()

target_link_libraries(soarr PRIVATE Qt6::Core Qt6::Gui Qt6::Network Qt6::Qml Qt6::Quick Qt6::QuickControls2 Qt6::Svg)

set_target_properties(soarr PROPERTIES
    QT_ANDROID_PACKAGE_SOURCE_DIR "${CMAKE_SOURCE_DIR}/android"
    QT_ANDROID_PACKAGE_NAME "io.github.dadosdude.soarr"
    QT_ANDROID_APP_NAME "Soarr"
    QT_ANDROID_TARGET_SDK_VERSION 34
    QT_ANDROID_MIN_SDK_VERSION 28
    QT_ANDROID_VERSION_NAME "${PROJECT_VERSION}"
    QT_ANDROID_VERSION_CODE 1
)

# Desktop page test (tests/run_page_tests.sh): every page with the real components against Soarr's mock server
if(NOT ANDROID)
    qt_add_executable(page_harness EXCLUDE_FROM_ALL
        tests/page_harness.cpp
        src/apiclient.cpp src/servicemanager.cpp src/secretstore.cpp src/mdnsresolver.cpp src/networkfactory.cpp
        src/logbuffer.cpp src/linkhandler.cpp src/silica.cpp)
    target_include_directories(page_harness PRIVATE src)
    target_compile_definitions(page_harness PRIVATE SCRIPT_FILE="${CMAKE_SOURCE_DIR}/../Soarr/tests/page_steps.js")
    qt_add_resources(page_harness harness_qml PREFIX "/" FILES ${SOARR_QML})
    target_link_libraries(page_harness PRIVATE Qt6::Core Qt6::Gui Qt6::Network Qt6::Qml Qt6::Quick Qt6::QuickControls2 Qt6::Svg)
endif()
