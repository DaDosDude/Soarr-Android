import QtQuick

// Silica's DialogHeader: its title and accept / cancel texts go to the dialog's top bar
Item {
    id: hd
    width: parent ? parent.width : 0
    height: 0
    property string title
    property string acceptText
    property string cancelText
    property string defaultAcceptText: qsTr("Accept")
    property bool reserveExtraContent: false
    property Item _page: null
    function _findPage() { var p = parent; while (p && !p.__silicaPage) p = p.parent; return p }
    function _apply() {
        if (!_page) return
        _page._title = title
        _page._acceptText = acceptText || defaultAcceptText
    }
    onTitleChanged: _apply()
    onAcceptTextChanged: _apply()
    Component.onCompleted: { _page = _findPage(); _apply() }
}
