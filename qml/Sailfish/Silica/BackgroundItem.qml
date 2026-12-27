import QtQuick

// Silica's BackgroundItem: a tappable area that lights up while pressed
Item {
    id: item
    width: parent ? parent.width : 0
    height: Theme.itemSizeSmall
    implicitHeight: height
    property bool down: area.pressed && area.containsMouse
    property bool highlighted: down
    property bool _showPress: true
    property alias contentItem: item
    signal clicked(var mouse)
    signal pressAndHold(var mouse)
    signal pressed(var mouse)
    signal released(var mouse)

    Rectangle {
        anchors.fill: parent
        z: -1
        color: Theme.highlightBackgroundColor
        opacity: item.highlighted && item._showPress ? 0.18 : 0
        Behavior on opacity { NumberAnimation { duration: 80 } }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        z: -1
        enabled: item.enabled
        onClicked: (m) => item.clicked(m)
        onPressAndHold: (m) => item.pressAndHold(m)
        onPressed: (m) => item.pressed(m)
        onReleased: (m) => item.released(m)
    }
}
