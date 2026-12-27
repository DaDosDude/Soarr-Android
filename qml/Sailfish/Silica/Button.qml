import QtQuick
import QtQuick.Controls as C

C.Button {
    property real preferredWidth: 0
    property color color: Theme.primaryColor
    implicitWidth: Math.max(preferredWidth, implicitContentWidth + leftPadding + rightPadding)
}
