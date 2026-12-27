import QtQuick

// Silica's pull-down menu: its items go to the page's ⋮ menu, the bottom one (reached first in Silica) on top
MenuBase {
    id: menu
    _pullDown: true
    property bool quickSelect: false
    property Item _page: null
    function _findPage() { var p = parent; while (p && !p.__silicaPage) p = p.parent; return p }
    Component.onCompleted: { _page = _findPage(); if (_page) _page._addMenu(menu); _watch() }
    Component.onDestruction: if (_page) _page._removeMenu(menu)
    function close() { }
}
