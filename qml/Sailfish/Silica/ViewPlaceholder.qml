import QtQuick
import QtQuick.Controls as C

// Silica's ViewPlaceholder: a message in the middle of an empty list (stays put while the list moves)
Item {
    id: ph
    property bool enabled: false
    property string text
    property string hintText
    property real verticalOffset: 0
    visible: enabled
    width: _flick ? _flick.width : 0
    height: col.height
    property Item _flick: null
    Component.onCompleted: {
        var f = parent
        while (f && f.contentY === undefined) f = f.parent
        if (f) { _flick = f; parent = f }
    }
    y: _flick ? Math.max(0, (_flick.height - height) / 2 + verticalOffset) : 0
    z: 5
    Column {
        id: col
        x: Theme.horizontalPageMargin
        width: parent.width - 2 * Theme.horizontalPageMargin
        spacing: Theme.paddingMedium
        C.Label {
            width: parent.width
            text: ph.text
            wrapMode: Text.Wrap
            horizontalAlignment: Text.AlignHCenter
            font.pixelSize: Theme.fontSizeLarge
            color: Theme.secondaryColor
        }
        C.Label {
            width: parent.width
            visible: text.length > 0
            text: ph.hintText
            wrapMode: Text.Wrap
            horizontalAlignment: Text.AlignHCenter
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.rgba(Theme.secondaryColor, 0.6)
        }
    }
}
