import QtQuick
import QtQuick.Controls as C

// Silica's TextSwitch: a line of text with a switch, and its description below. automaticCheck false: a tap
// only says `clicked` (the page decides), so a binding on `checked` stays.
Item {
    id: ts
    property string text
    property string description
    property bool checked: false
    property bool automaticCheck: true
    property bool busy: false
    property bool down: area.pressed
    property bool highlighted: down
    property color palette
    signal clicked()
    width: parent ? parent.width : 300
    height: Math.max(56, col.height + 2 * Theme.paddingMedium)

    Column {
        id: col
        anchors {
            left: parent.left; leftMargin: Theme.horizontalPageMargin
            right: sw.left; rightMargin: Theme.paddingMedium
            verticalCenter: parent.verticalCenter
        }
        C.Label {
            width: parent.width
            text: ts.text
            wrapMode: Text.Wrap
            font.pixelSize: Theme.fontSizeMedium
            color: ts.enabled ? Theme.primaryColor : Theme.secondaryColor
        }
        C.Label {
            width: parent.width
            visible: text.length > 0
            text: ts.description
            wrapMode: Text.Wrap
            font.pixelSize: Theme.fontSizeExtraSmall
            color: Theme.secondaryColor
        }
    }
    C.Switch {
        id: sw
        anchors { right: parent.right; rightMargin: Theme.paddingMedium; verticalCenter: parent.verticalCenter }
        checked: ts.checked
        enabled: ts.enabled
        // the switch only shows; taps go to the row (one place decides, automaticCheck or not)
        MouseArea { anchors.fill: parent; onClicked: ts._tap() }
    }
    C.BusyIndicator {
        anchors.centerIn: sw
        width: 28; height: 28
        running: ts.busy
        visible: ts.busy
    }
    MouseArea {
        id: area
        anchors.fill: parent
        z: -1
        enabled: ts.enabled
        onClicked: ts._tap()
    }
    function _tap() {
        if (automaticCheck) checked = !checked
        clicked()
    }
}
