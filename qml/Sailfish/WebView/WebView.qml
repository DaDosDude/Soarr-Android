import QtQuick
// Desktop builds and page tests: a stand-in (the Android build has Android's WebView, qml-android/)
Item {
    property url url; property bool privateMode; property bool canGoBack; property bool canGoForward
    property bool loading; property real loadProgress; property string title; property bool active: true
    property real viewportHeight
    function goBack() { } function goForward() { } function reload() { } function stop() { }
    function deleteAllCookies() { }
}
