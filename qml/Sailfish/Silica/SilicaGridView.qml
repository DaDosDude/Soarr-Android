import QtQuick
GridView {
    property bool quickScroll: true
    property Item pullDownMenu
    property Item pushUpMenu
    boundsBehavior: Flickable.DragOverBounds
}
