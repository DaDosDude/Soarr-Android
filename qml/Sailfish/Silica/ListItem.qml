import QtQuick
import QtQuick.Controls as C

// Silica's ListItem: a row; a long press (or openMenu()) opens its menu (a ContextMenu, or a Component of one)
// as a popup at the row. remorseDelete / remorseAction: "Deleting" with Undo, then the callback.
BackgroundItem {
    id: li
    property real contentHeight: Theme.itemSizeSmall
    height: contentHeight
    property var menu: null
    property Item menuItem: null
    readonly property bool menuOpen: !!menuItem && menuItem._open
    property bool showMenuOnPressAndHold: true
    property bool _remorsing: false
    highlighted: down || menuOpen

    function openMenu(props) {
        if (!menu) return null
        if (!menuItem) {
            if (menu.createObject) menuItem = menu.createObject(li, props || {})
            else menuItem = menu
        }
        if (menuItem && !menuItem._show(li)) return null
        return menuItem
    }
    function closeMenu() { if (menuItem) menuItem.close() }
    // The countdown lives in the window (RemorseBar), not in the row: a list that rebuilds its rows meanwhile
    // doesn't lose it. One per row at a time: a second one runs the first at once (Silica).
    property var _bar: null
    readonly property bool _test: typeof __silicaTest !== "undefined" && __silicaTest
    function remorseAction(text, callback, timeout) {
        closeMenu()
        if (_bar) _bar.fire()
        var self = li
        _bar = Qt.createComponent("RemorseBar.qml").createObject(C.Overlay.overlay, {
            text: text || "", timeout: _test ? 150 : (timeout > 0 ? timeout : 4000),
            callback: function() { if (self) self._bar = null; if (callback) callback() },
            onCancel: function() { if (self) self._bar = null }
        })
    }
    function remorseDelete(callback, timeout) { return remorseAction(qsTr("Deleting"), callback, timeout) }

    onPressAndHold: if (showMenuOnPressAndHold && menu) openMenu()
}
