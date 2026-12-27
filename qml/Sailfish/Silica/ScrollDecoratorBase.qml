import QtQuick

// A thin bar at the flickable's edge while it moves (VerticalScrollDecorator / HorizontalScrollDecorator)
Rectangle {
    id: dec
    property bool vertical: true
    property Item flickable: null
    property Item _f: flickable
    Component.onCompleted: {
        if (!_f) {
            var f = parent
            while (f && f.contentY === undefined) f = f.parent
            _f = f
        }
        if (_f) parent = _f
    }
    readonly property bool _active: !!_f && (_f.moving || _f.flicking)
    color: Theme.highlightColor
    radius: 2
    z: 20
    opacity: _active ? 0.7 : 0
    Behavior on opacity { NumberAnimation { duration: 300 } }
    visible: !!_f && (vertical ? _f.visibleArea.heightRatio < 1 : _f.visibleArea.widthRatio < 1)
    x: !_f ? 0 : vertical ? _f.width - width - 2 : _f.visibleArea.xPosition * _f.width
    y: !_f ? 0 : vertical ? _f.visibleArea.yPosition * _f.height : _f.height - height - 2
    width: !_f ? 0 : vertical ? 3 : _f.visibleArea.widthRatio * _f.width
    height: !_f ? 0 : vertical ? _f.visibleArea.heightRatio * _f.height : 3
}
