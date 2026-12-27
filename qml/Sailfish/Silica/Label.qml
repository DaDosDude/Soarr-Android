import QtQuick

// Silica's Label: a plain Text (as in Silica) with Theme colours and sizes; truncationMode Fade / Elide ends long
// lines with "…"
Text {
    property int truncationMode: TruncationMode.None
    property bool highlighted: false
    color: highlighted ? Theme.highlightColor : Theme.primaryColor
    linkColor: Theme.highlightColor
    font.pixelSize: Theme.fontSizeMedium
    elide: truncationMode !== TruncationMode.None && wrapMode === Text.NoWrap ? Text.ElideRight : Text.ElideNone
    textFormat: Text.AutoText
}
