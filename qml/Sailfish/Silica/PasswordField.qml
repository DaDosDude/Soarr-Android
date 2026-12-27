import QtQuick
import QtQuick.Controls as C

// A TextField whose text is hidden; the eye shows it
TextField {
    id: pf
    property bool passwordMaskDelay: true
    property bool showEchoModeToggle: true
    property bool _shown: false
    echoMode: _shown ? TextInput.Normal : TextInput.Password
    inputMethodHints: Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase | Qt.ImhSensitiveData
    rightPadding: showEchoModeToggle ? 48 : Theme.horizontalPageMargin
    C.ToolButton {
        visible: pf.showEchoModeToggle
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        icon.source: pf._shown ? "image://theme/icon-m-hide" : "image://theme/icon-m-show"
        onClicked: pf._shown = !pf._shown
    }
}
