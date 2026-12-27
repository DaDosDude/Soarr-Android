pragma Singleton
import QtQuick

// Sailfish's Theme in Android sizes (dp: Qt scales them by the screen's density) and a dark Material palette.
QtObject {
    enum ColorScheme { LightOnDark, DarkOnLight }
    property int colorScheme: Theme.LightOnDark

    property int horizontalPageMargin: 16
    property int paddingSmall: 4
    property int paddingMedium: 8
    property int paddingLarge: 16

    property int fontSizeTiny: 11
    property int fontSizeExtraSmall: 12
    property int fontSizeSmall: 14
    property int fontSizeMedium: 16
    property int fontSizeLarge: 20
    property int fontSizeExtraLarge: 26
    property int fontSizeHuge: 36

    property int itemSizeExtraSmall: 48
    property int itemSizeSmall: 56
    property int itemSizeMedium: 64
    property int itemSizeLarge: 80
    property int itemSizeExtraLarge: 104
    property int itemSizeHuge: 136
    property int startDragDistance: 16

    property int buttonWidthSmall: 140
    property int buttonWidthMedium: 180
    property int buttonWidthLarge: 280

    property int iconSizeSmall: 20
    property int iconSizeSmallPlus: 28
    property int iconSizeMedium: 36
    property int iconSizeLarge: 56

    property color backgroundColor: "#121212"
    property color surfaceColor: "#1e1e1e"
    property color primaryColor: "#ffffff"
    property color secondaryColor: "#b3ffffff"
    property color highlightColor: "#4fc3f7"
    property color secondaryHighlightColor: "#9fd8f2"
    property color highlightBackgroundColor: "#4fc3f7"
    property color highlightDimmerColor: "#0b3a52"
    property color overlayBackgroundColor: "#000000"
    property color errorColor: "#ff6e6e"

    function rgba(c, a) { var k = Qt.darker(c, 1.0); return Qt.rgba(k.r, k.g, k.b, a) }
}
