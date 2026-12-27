import QtQuick
import QtQuick.Controls as C

// Silica's SectionHeader: a small heading in the highlight colour
C.Label {
    x: Theme.horizontalPageMargin
    width: parent ? parent.width - 2 * Theme.horizontalPageMargin : implicitWidth
    topPadding: Theme.paddingLarge
    bottomPadding: Theme.paddingSmall
    color: Theme.highlightColor
    font.pixelSize: Theme.fontSizeSmall
    font.weight: Font.Medium
    elide: Text.ElideRight
}
