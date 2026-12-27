import QtQuick
import QtQuick.Controls.impl as CI

// Silica's Icon: a theme icon (image://theme/…), tinted with `color`
CI.IconImage {
    property bool highlighted: false
    color: highlighted ? Theme.highlightColor : Theme.primaryColor
    sourceSize.width: 24
    sourceSize.height: 24
    width: 24; height: 24
}
