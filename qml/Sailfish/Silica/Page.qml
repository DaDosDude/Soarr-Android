import QtQuick

// Silica's Page. Its title (PageHeader / DialogHeader), back, the arrow to an attached page and ⋮ (its
// PullDownMenu / PushUpMenu) show in the window's top bar (PageBar, ApplicationWindow); the page itself is only
// its own items, as in Silica.
Rectangle {
    id: page
    property int allowedOrientations
    property int orientation: width > height ? Orientation.Landscape : Orientation.Portrait
    readonly property bool isPortrait: width <= height
    readonly property bool isLandscape: width > height
    property color backgroundColor: "transparent"
    color: backgroundColor.a > 0 ? backgroundColor : Theme.backgroundColor
    property bool backNavigation: true
    property bool forwardNavigation: true
    property bool showNavigationIndicator: true
    property int status: PageStatus.Inactive
    property bool canNavigateForward: false
    property var _attachedPage: null
    property Item _stack: null
    readonly property bool __silicaPage: true
    property bool _isDialog: false
    property bool _menuOpen: false          // a menu of the page is open (a web view steps aside meanwhile)

    // Set by PageHeader / DialogHeader / the menus inside the page
    property string _title: ""
    property string _description: ""
    property var _menus: []
    property bool _menuBusy: _menus.some(function(m) { return m && m.busy && m.visible })
    function _addMenu(m) { if (_menus.indexOf(m) < 0) { var a = _menus.slice(); a.push(m); _menus = a } }
    function _removeMenu(m) { var a = _menus.filter(function(x) { return x !== m }); if (a.length !== _menus.length) _menus = a }
    // The accept button for dialogs (Dialog sets these)
    property string _acceptText: ""
    property bool _canAccept: true
    signal _acceptClicked()

}
