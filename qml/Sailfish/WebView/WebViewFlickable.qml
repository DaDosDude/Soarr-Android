import QtQuick
Item {
    property alias webView: wv
    default property alias _content: extra.data
    WebView { id: wv; anchors.fill: parent }
    Item { id: extra; width: 0; height: 0 }
}
