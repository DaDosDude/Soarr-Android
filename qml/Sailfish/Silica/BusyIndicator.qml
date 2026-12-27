import QtQuick
import QtQuick.Controls as C

C.BusyIndicator {
    property int size: BusyIndicatorSize.Medium
    readonly property int _d: size === BusyIndicatorSize.ExtraSmall ? 20 : size === BusyIndicatorSize.Small ? 32
                            : size === BusyIndicatorSize.Large ? 72 : 48
    implicitWidth: _d
    implicitHeight: _d
    visible: running
}
