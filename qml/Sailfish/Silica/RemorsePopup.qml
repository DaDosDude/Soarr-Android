import QtQuick
import QtQuick.Controls as C

// Silica's remorse: "Deleting…" with a countdown; the action runs when it ends unless Undo is tapped (canceled).
// The countdown itself lives in the window (RemorseBar). A new execute() runs the previous action at once (Silica).
Item {
    id: remorse
    width: 0; height: 0
    property string text
    property var _bar: null
    readonly property bool active: !!_bar
    // Page tests: the next execute() is cancelled (as if Undo was tapped); countdowns take 150 ms
    property bool cancelNext: false
    readonly property bool _test: typeof __silicaTest !== "undefined" && __silicaTest
    signal canceled()
    signal triggered()

    function execute(title, callback, timeout) {
        if (_bar) _bar.fire()
        if (cancelNext) { cancelNext = false; canceled(); return }
        if (_test) timeout = 150
        text = title || ""
        var c = Qt.createComponent("RemorseBar.qml")
        var self = remorse
        _bar = c.createObject(C.Overlay.overlay, {
            text: text, timeout: timeout > 0 ? timeout : 4000,
            callback: function() { if (self) { self._bar = null; self.triggered() } if (callback) callback() },
            onCancel: function() { if (self) { self._bar = null; self.canceled() } }
        })
    }
    function cancel() { if (_bar) _bar.cancel() }
    function trigger() { if (_bar) _bar.fire() }
}
