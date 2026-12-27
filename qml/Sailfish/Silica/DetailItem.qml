import QtQuick
import QtQuick.Controls as C

// Silica's DetailItem: a name (left, dim) and its value (right)
Item {
    id: di
    property string label
    property string value
    property real leftMargin: Theme.horizontalPageMargin
    property real rightMargin: Theme.horizontalPageMargin
    property bool forceValueBelow: false
    width: parent ? parent.width : 300
    height: Math.max(lab.height, val.height) + Theme.paddingSmall * 2
    C.Label {
        id: lab
        x: di.leftMargin
        y: Theme.paddingSmall
        width: (di.width - di.leftMargin - di.rightMargin) * 0.42
        text: di.label
        wrapMode: Text.Wrap
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.secondaryColor
    }
    C.Label {
        id: val
        anchors { left: lab.right; leftMargin: Theme.paddingMedium; right: parent.right; rightMargin: di.rightMargin }
        y: Theme.paddingSmall
        text: di.value
        wrapMode: Text.Wrap
        font.pixelSize: Theme.fontSizeSmall
        color: Theme.primaryColor
    }
}
