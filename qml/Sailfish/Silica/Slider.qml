import QtQuick
import QtQuick.Controls as C

// Silica's Slider: label, the value as text (valueText), min / max / step; `down` while it is dragged
Column {
    id: sl
    property string label
    property string valueText
    property real minimumValue: 0
    property real maximumValue: 1
    property real stepSize: 0
    property real value: 0
    property bool down: s.pressed
    property bool highlighted: down
    width: parent ? parent.width : 300
    Item {
        width: parent.width
        height: 24
        C.Label {
            x: Theme.horizontalPageMargin
            text: sl.label
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.secondaryColor
        }
        C.Label {
            anchors { right: parent.right; rightMargin: Theme.horizontalPageMargin }
            text: sl.valueText
            font.pixelSize: Theme.fontSizeSmall
            color: Theme.highlightColor
        }
    }
    C.Slider {
        id: s
        x: Theme.paddingMedium
        width: parent.width - 2 * Theme.paddingMedium
        from: sl.minimumValue
        to: sl.maximumValue
        stepSize: sl.stepSize
        snapMode: sl.stepSize > 0 ? C.Slider.SnapAlways : C.Slider.NoSnap
        value: sl.value
        onMoved: sl.value = value
    }
}
