import QtQuick

// Silica's Dialog: a page with ✕ (reject) and the accept button (DialogHeader's acceptText) in its top bar.
// accept(): accepted, then the dialog closes; reject() (✕ or Android back): rejected, then it closes.
Page {
    id: dialog
    _isDialog: true
    property bool canAccept: true
    property int result: DialogResult.None
    property var acceptDestination
    property int acceptDestinationAction
    property var acceptDestinationProperties
    property bool _closing: false
    signal accepted()
    signal rejected()
    signal acceptBlocked()
    signal done()
    signal opened()
    _canAccept: canAccept
    _acceptText: qsTr("Accept")             // DialogHeader's acceptText replaces it
    on_AcceptClicked: accept()
    onStatusChanged: if (status === PageStatus.Active) opened()

    function accept() {
        if (_closing) return
        if (!canAccept) { acceptBlocked(); return }
        _closing = true
        result = DialogResult.Accepted
        accepted()
        done()
        _close()
    }
    function reject() {
        if (_closing) return
        _closing = true
        result = DialogResult.Rejected
        rejected()
        done()
        _close()
    }
    function close() { reject() }
    function open() { }
    // Page tests: as Soarr's desktop stand-in, accept() / reject() only signal (the steps pop the dialog themselves)
    readonly property bool _test: typeof __silicaTest !== "undefined" && __silicaTest
    function _close() {
        if (_test) { _closing = false; return }
        if (_stack && _stack.currentPage === dialog) _stack.pop()
        else if (_stack) _stack.pop(_stack.previousPage(dialog))
    }
}
