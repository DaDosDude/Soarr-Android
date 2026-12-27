import QtQuick
import QtQuick.Controls as C

C.TextArea {
    property string label
    width: parent ? parent.width : implicitWidth
    leftPadding: Theme.horizontalPageMargin
    rightPadding: Theme.horizontalPageMargin
    placeholderText: label
    wrapMode: TextEdit.Wrap
    font.pixelSize: Theme.fontSizeMedium
}
