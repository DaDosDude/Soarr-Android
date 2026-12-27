import QtQuick
Flow {
    property real preferredWidth
    property real rowSpacing: Theme.paddingMedium
    width: parent ? parent.width : 300
    spacing: Theme.paddingMedium
    leftPadding: Theme.horizontalPageMargin
    rightPadding: Theme.horizontalPageMargin
}
