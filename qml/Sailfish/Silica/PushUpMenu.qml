import QtQuick

// Silica's push-up menu (at a list's end): its items go to the page's ⋮ menu too, after the pull-down's
MenuBase {
    id: menu
    property bool quickSelect: false
    property Item _page: null
    function _findPage() { var p = parent; while (p && !p.__silicaPage) p = p.parent; return p }
    Component.onCompleted: { _page = _findPage(); if (_page) _page._addMenu(menu); _watch() }
    Component.onDestruction: if (_page) _page._removeMenu(menu)
    function close() { }
}
