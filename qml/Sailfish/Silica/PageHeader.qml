import QtQuick

// Silica's PageHeader: its title and description go to the page's top bar (which stays put while the list
// scrolls). Items inside it (an icon) aren't shown.
Item {
    id: hd
    width: parent ? parent.width : 0
    height: 0
    property string title
    property string description
    property string extraContent
    property int _preferredHeight: 0
    default property alias _hidden: holder.data
    Item { id: holder; visible: false }
    property Item _page: null
    function _findPage() { var p = parent; while (p && !p.__silicaPage) p = p.parent; return p }
    function _apply() { if (_page) { _page._title = title; _page._description = description } }
    onTitleChanged: _apply()
    onDescriptionChanged: _apply()
    Component.onCompleted: { _page = _findPage(); _apply() }
}
