import QtQuick

// The page's web view (webView), filling the flickable's place
Item {
    id: f
    property alias webView: wv
    default property alias _content: extra.data
    WebView { id: wv; anchors.fill: parent }
    Item { id: extra; width: 0; height: 0 }
}
