import QtQuick
import QtQuick.Controls as C

// Silica's ValueButton: a name and its current value; a tap usually opens a picker
BackgroundItem {
    id: vb
    property string label
    property string value
    property string description
    property color valueColor: Theme.highlightColor
    property int labelMargin
    height: Math.max(Theme.itemSizeSmall, col.height + 2 * Theme.paddingMedium)
    Column {
        id: col
        anchors {
            left: parent.left; leftMargin: Theme.horizontalPageMargin
            right: parent.right; rightMargin: Theme.horizontalPageMargin
            verticalCenter: parent.verticalCenter
        }
        C.Label {
            width: parent.width
            text: vb.label
            font.pixelSize: Theme.fontSizeMedium
            color: vb.enabled ? Theme.primaryColor : Theme.secondaryColor
            elide: Text.ElideRight
        }
        C.Label {
            width: parent.width
            visible: text.length > 0
            text: vb.value
            font.pixelSize: Theme.fontSizeSmall
            color: vb.valueColor
            wrapMode: Text.Wrap
        }
        C.Label {
            width: parent.width
            visible: text.length > 0
            text: vb.description
            font.pixelSize: Theme.fontSizeExtraSmall
            color: Theme.secondaryColor
            wrapMode: Text.Wrap
        }
    }
}
