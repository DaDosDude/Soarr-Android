import QtQuick
import QtQuick.Controls as C
import Sailfish.Silica as S

// A TextField with the search icon and a clear button
TextField {
    id: sf
    property bool canHide: false
    property bool active: true
    property bool inputMethodHintsEnabled
    leftPadding: 48
    rightPadding: text.length ? 48 : Theme.horizontalPageMargin
    inputMethodHints: Qt.ImhNoAutoUppercase
    S.EnterKey.iconSource: "image://theme/icon-m-search"
    Icon {
        source: "image://theme/icon-m-search"
        color: Theme.secondaryColor
        anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
    }
    C.ToolButton {
        visible: sf.text.length > 0
        anchors { right: parent.right; verticalCenter: parent.verticalCenter }
        icon.source: "image://theme/icon-m-clear"
        onClicked: { sf.text = ""; sf.forceActiveFocus() }
    }
}
