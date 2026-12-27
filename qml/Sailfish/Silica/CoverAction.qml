import QtQuick
// No cover on Android: kept so the cover's shared logic (cover/CoverPage.qml) loads, and for the page tests
QtObject { property string iconSource; signal triggered() }
