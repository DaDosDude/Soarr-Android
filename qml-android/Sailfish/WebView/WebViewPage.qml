import QtQuick
import Sailfish.Silica

// A page with a web view: back goes back in the web page first; the title is the web page's.
// Leaving a page that kept no logins (private): the web view's cookies go, unless another service keeps its logins
// (Android can only delete all of them at once).
Page {
    id: wp
    property Item _web: null
    function _findWeb(it) {
        if (!it) return null
        if (it.canGoBack !== undefined && it.loadProgress !== undefined) return it
        for (var i = 0; i < it.children.length; i++) { var w = _findWeb(it.children[i]); if (w) return w }
        return null
    }
    Component.onCompleted: _web = _findWeb(wp)
    _title: _web && _web.title ? _web.title : ""
    function _handleBack() {
        if (_web && _web.canGoBack) { _web.goBack(); return true }
        return false
    }
    Component.onDestruction: {
        if (!_web || !_web.privateMode) return
        var keep = Services.services.some(function(s) { return !!s.keepLogins })
            || String(Services.setting("webUiLogins", false)) === "true"
        if (!keep) _web.deleteAllCookies()
    }
}
