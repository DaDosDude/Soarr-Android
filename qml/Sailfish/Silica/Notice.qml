import QtQuick
import QtQuick.Controls as C
import Nemo.Notifications

// Silica's Notice: a short message at the bottom (as Soarr's snackbar)
Item {
    enum Duration { Short = 3000, Long = 5000 }
    property string text
    property int duration: 3000
    property real verticalOffset
    property int anchor
    function show() { n.previewBody = text; n.expireTimeout = duration; n.publish() }
    function hide() { n.close() }
    Notification { id: n }
}
