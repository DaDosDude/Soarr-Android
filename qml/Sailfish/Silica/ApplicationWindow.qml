import QtQuick
import QtQuick.Controls as C
import QtQuick.Controls.Material

// Silica's ApplicationWindow: the page stack (pageStack) fills the window; Android's back goes back a page (a
// dialog: cancel) until the first page, then closes the app as usual. The cover has no Android counterpart.
C.ApplicationWindow {
    id: win
    width: 412
    height: 892
    visible: true
    title: "Soarr"
    color: Theme.backgroundColor
    Material.theme: Material.Dark
    Material.accent: Theme.highlightColor
    Material.primary: Theme.surfaceColor
    Material.background: Theme.backgroundColor

    property var initialPage
    property var cover
    property int allowedOrientations
    readonly property int defaultAllowedOrientations: Orientation.All
    property alias pageStack: stack
    property real bottomMargin: 0
    readonly property Item _rotatingItem: stack
    readonly property bool applicationActive: Qt.application.state === Qt.ApplicationActive
    function activate() { win.requestActivate() }
    function deactivate() { }

    // One top bar for the page on top: its title, back / ✕, accept, forward and ⋮
    header: PageBar { page: stack.currentPage }

    PageStack {
        id: stack
        anchors { fill: parent; bottomMargin: win.bottomMargin }
        focus: true
        Keys.onBackPressed: (e) => { e.accepted = stack.goBack() }
    }
    onClosing: (close) => { if (stack.depth > 1) { close.accepted = false; stack.goBack() } }
    Component.onCompleted: if (initialPage) stack.push(initialPage, {}, PageStackAction.Immediate)
}
