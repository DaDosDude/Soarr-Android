import QtQuick
import QtQuick.Controls as C
import QtQuick.Controls.Material

// One running remorse (RemorsePopup / ListItem.remorseDelete) as a snackbar in the window's overlay, so the
// action still runs when the row or page that started it is gone meanwhile. Destroys itself when done.
C.Popup {
    id: bar
    property string text
    property var callback: null
    property var onCancel: null
    property int timeout: 4000
    property bool _done: false
    closePolicy: C.Popup.NoAutoClose
    modal: false
    x: 12
    width: parent ? parent.width - 24 : 300
    y: parent ? parent.height - height - 24 : 0
    padding: 0
    Material.elevation: 6
    background: Rectangle { radius: 4; color: "#323232" }

    function fire() {
        if (_done) return
        _done = true
        timer.stop()
        close()
        var cb = callback
        callback = null
        if (cb) cb()
        destroy(300)
    }
    function cancel() {
        if (_done) return
        _done = true
        timer.stop()
        close()
        if (onCancel) onCancel()
        destroy(300)
    }
    Component.onCompleted: { open(); timer.start(); shrink.start() }
    Timer { id: timer; interval: bar.timeout; onTriggered: bar.fire() }

    contentItem: Item {
        implicitHeight: 52
        C.Label {
            anchors { left: parent.left; leftMargin: 16; right: undo.left; verticalCenter: parent.verticalCenter }
            text: bar.text
            color: "white"
            elide: Text.ElideRight
        }
        C.Button {
            id: undo
            anchors { right: parent.right; rightMargin: 4; verticalCenter: parent.verticalCenter }
            flat: true
            text: qsTr("Undo")
            Material.foreground: Theme.highlightColor
            onClicked: bar.cancel()
        }
        Rectangle {
            anchors { left: parent.left; bottom: parent.bottom }
            height: 3
            color: Theme.highlightColor
            NumberAnimation on width { id: shrink; from: bar.width; to: 0; duration: bar.timeout; running: false }
        }
    }
}
