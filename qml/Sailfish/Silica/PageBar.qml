import QtQuick
import QtQuick.Controls as C
import QtQuick.Controls.Material

// A page's top bar (Page): back (or ✕ in a dialog), title and description, the dialog's accept button, the arrow
// to an attached page, and ⋮ with the page's pull-down / push-up menu items. Silica lists its pull-down items
// bottom-up (the bottom one is reached first): the menu here lists them top-down, the most used first.
C.ToolBar {
    id: bar
    property Item page
    visible: !!page
    readonly property bool canBack: !!page && !!page._stack && page._stack.depth > 1 && page.backNavigation
    readonly property var items: {
        var out = []
        if (!page) return out
        page._menus.forEach(function(m) {
            if (!m) return
            void m._version                       // re-evaluated when an item shows, hides or changes
            if (!m.visible) return
            var list = m._menuItems()
            if (m._pullDown) list = list.slice().reverse()
            out = out.concat(list)
        })
        return out
    }
    Material.background: Theme.surfaceColor
    Material.elevation: 2
    height: 56

    Row {
        id: left
        anchors { left: parent.left; verticalCenter: parent.verticalCenter }
        C.ToolButton {
            visible: bar.canBack || (bar.page && bar.page._isDialog)
            icon.source: bar.page && bar.page._isDialog ? "image://theme/icon-m-dismiss" : "image://theme/icon-m-back"
            onClicked: bar.page && bar.page._stack && bar.page._stack.goBack()
        }
    }
    Column {
        anchors {
            left: left.right; leftMargin: left.width > 0 ? 4 : Theme.horizontalPageMargin
            right: right.left; rightMargin: 4
            verticalCenter: parent.verticalCenter
        }
        C.Label {
            width: parent.width
            text: bar.page ? bar.page._title : ""
            font.pixelSize: bar.page && bar.page._description ? 18 : 20
            font.weight: Font.Medium
            elide: Text.ElideRight
        }
        C.Label {
            width: parent.width
            visible: text.length > 0
            text: bar.page ? bar.page._description : ""
            font.pixelSize: 12
            color: Theme.secondaryColor
            elide: Text.ElideRight
        }
    }
    Row {
        id: right
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        C.BusyIndicator {
            visible: !!bar.page && bar.page._menuBusy
            running: visible
            width: 32; height: 32
            anchors.verticalCenter: parent.verticalCenter
        }
        C.Button {
            visible: !!bar.page && bar.page._isDialog && bar.page._acceptText.length > 0
            enabled: !!bar.page && bar.page._canAccept
            flat: true
            text: bar.page ? bar.page._acceptText : ""
            onClicked: bar.page._acceptClicked()
        }
        C.ToolButton {
            visible: !!bar.page && bar.page.canNavigateForward && bar.page.forwardNavigation
            icon.source: "image://theme/icon-m-forward"
            onClicked: bar.page._stack.navigateForward()
        }
        C.ToolButton {
            visible: bar.items.length > 0
            icon.source: "image://theme/icon-m-more"
            onClicked: menu.popup(this, 0, height)
        }
    }
    C.Menu {
        id: menu
        onOpened: if (bar.page) bar.page._menuOpen = true
        onClosed: if (bar.page) bar.page._menuOpen = false
        Repeater {
            model: menu.visible ? bar.items : []
            C.MenuItem {
                text: modelData.text
                enabled: modelData.enabled
                onTriggered: modelData.clicked()
            }
        }
    }
}
