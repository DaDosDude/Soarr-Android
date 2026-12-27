import QtQuick

// A menu entry: shown by the page's ⋮ (PullDownMenu / PushUpMenu) or a ListItem's long-press menu (ContextMenu)
Item {
    property string text
    property bool down: false
    property int horizontalAlignment
    property color color
    readonly property bool __silicaMenuItem: true
    property bool __watched: false
    signal clicked()
    signal earlyClickedChanged()
    width: 0; height: 0
}
