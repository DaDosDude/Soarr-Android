import QtQuick
import QtQuick.Controls as C

// A ListItem's menu: opened by a long press (or the item's openMenu()) as a popup menu at the item
MenuBase {
    id: cm
    signal closed()
    signal activated(int index)
    property bool _open: false
    function _show(item) {
        _watch()
        popup.items = _menuItems()
        if (!popup.items.length) return false
        active = true
        _open = true
        popup.parent = item
        popup.popup(item, Math.min(item.width * 0.25, 64), Math.min(item.height, 48))
        return true
    }
    function close() { popup.close() }
    C.Menu {
        id: popup
        property var items: []
        onClosed: {
            cm.active = false
            cm._open = false
            cm.closed()
        }
        Repeater {
            model: popup.items
            C.MenuItem {
                text: modelData.text
                enabled: modelData.enabled
                onTriggered: modelData.clicked()
            }
        }
    }
}
