import QtQuick
import QtWebView as Q

// Sailfish's WebView on Android: Android's own WebView (QtWebView). It is a native view on top of the app: while
// a menu of the page is open it steps aside (Page._menuOpen), else the menu would be behind it.
// privateMode: Android's WebView has none; its cookies are deleted when the page goes (WebViewPage).
Q.WebView {
    id: wv
    property bool privateMode: false
    property bool active: true
    property real viewportHeight: height
    property Item _page: null
    function _findPage() { var p = parent; while (p && !p.__silicaPage) p = p.parent; return p }
    Component.onCompleted: _page = _findPage()
    visible: !_page || !_page._menuOpen
    settings.javaScriptEnabled: true
    settings.localStorageEnabled: true
    settings.allowFileAccess: false
    settings.localContentCanAccessFileUrls: false
}
