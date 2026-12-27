import QtQuick

// The part PullDownMenu, PushUpMenu and ContextMenu share: their MenuItems (children), counted when one changes
// (_version) so the page's ⋮ shows and hides with them.
Item {
    id: menu
    width: 0; height: 0
    property bool busy: false
    property bool active: false
    property int _version: 0
    readonly property var items: children     // as Soarr's desktop stand-in (the page tests click through it)
    property bool _pullDown: false
    function _menuItems() {
        var out = []
        for (var i = 0; i < children.length; i++) {
            var c = children[i]
            if (c && c.__silicaMenuItem && c.visible && c.text) out.push(c)
        }
        return out
    }
    function _watch() {
        for (var i = 0; i < children.length; i++) {
            var c = children[i]
            if (!c || !c.__silicaMenuItem || c.__watched) continue
            c.__watched = true
            c.visibleChanged.connect(menu._bump)
            c.textChanged.connect(menu._bump)
            c.enabledChanged.connect(menu._bump)
        }
        _bump()
    }
    function _bump() { _version++ }
    onChildrenChanged: _watch()
    onVisibleChanged: _bump()
}
