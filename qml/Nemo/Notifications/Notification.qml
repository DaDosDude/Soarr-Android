import QtQuick
import QtQuick.Controls as C

// Nemo's Notification, for Soarr's short messages (app.notify): a snackbar at the bottom of the window
Item {
    id: n
    width: 0; height: 0
    property bool isTransient: true
    property string appName
    property string appIcon
    property string summary
    property string body
    property string previewSummary
    property string previewBody
    property int expireTimeout: 3000
    property int replacesId: 0
    property int urgency
    property string category
    property var remoteActions: []
    signal clicked()
    signal closed(int reason)
    function publish() {
        label.text = previewBody || body || previewSummary || summary
        bar.open()
        timer.interval = expireTimeout > 0 ? expireTimeout : 3000
        timer.restart()
    }
    function close() { bar.close() }
    Timer { id: timer; onTriggered: bar.close() }
    C.Popup {
        id: bar
        parent: C.Overlay.overlay
        modal: false
        closePolicy: C.Popup.CloseOnPressOutside
        x: 12
        width: parent ? parent.width - 24 : 300
        y: parent ? parent.height - height - 24 : 0
        padding: 14
        background: Rectangle { radius: 4; color: "#323232" }
        contentItem: C.Label {
            id: label
            color: "white"
            wrapMode: Text.Wrap
            font.pixelSize: 14
        }
        onClosed: n.closed(1)
    }
}
