import QtQuick
import QtQuick.Controls as C
import QtQuick as QQ
import Sailfish.Silica as S
import QtQuick.Controls.Material

// Silica's TextField: `label` (the field's name) shows as its floating hint; EnterKey (Silica's attached
// object: iconSource, enabled, onClicked) runs on the keyboard's enter key, which shows search / next / done
C.TextField {
    id: f
    property string label
    property real textLeftMargin
    property real textRightMargin
    property bool errorHighlight: false
    property int labelVisible
    property var description
    width: parent ? parent.width : implicitWidth
    // Material's filled field, the full width as in Silica (Material places its floating label for that)
    Material.containerStyle: Material.Filled
    leftPadding: Theme.horizontalPageMargin
    rightPadding: Theme.horizontalPageMargin
    placeholderText: label.length ? label : ""
    property string _placeholder: ""
    font.pixelSize: Theme.fontSizeMedium
    QQ.EnterKey.type: {
        var s = String(S.EnterKey.iconSource)
        return s.indexOf("search") >= 0 ? Qt.EnterKeySearch : s.indexOf("next") >= 0 ? Qt.EnterKeyNext
             : s.length ? Qt.EnterKeyDone : Qt.EnterKeyDefault
    }
    onAccepted: if (S.EnterKey.enabled) S.EnterKey.clicked()

}
