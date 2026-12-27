import QtQuick 2.0
import Sailfish.Silica 1.0
import QtQuick.Dialogs as D
import "../js/Format.js" as Format

// Android's version (qml-overrides/, copied over Soarr's by sync-from-soarr.sh): Android lets apps not look into
// Downloads, so the backup is picked with Android's file picker ("Choose a backup file"), which gives Soarr that
// one file. Soarr's own backups (Settings → Backup) are listed too.
// Restore settings: the Soarr backup files in Downloads; a tap asks for its password, then this page restores it
// (Services.restoreBackup: opened off the UI thread; overwrites every server and setting) and goes back.
// Used from Settings and from the first start.
Page {
    id: page
    allowedOrientations: Orientation.All

    property var files: Services.backupFiles()
    property bool busy: false
    signal restored()

    function ask(file) {
        var d = pageStack.push(Qt.resolvedUrl("RestoreDialog.qml"), { file: file })
        d.accepted.connect(function() { page.run(file.path, d.password) })
        return d
    }

    function run(path, password) {
        busy = true
        Services.restoreBackup(path, password, function(ok, result) {
            if (typeof page === "undefined" || !page) return
            busy = false
            if (!ok) return app.notify(result)
            app.notify(result.services === 1 ? qsTr("Settings restored, with 1 service")
                                             : qsTr("Settings restored, with %1 services").arg(result.services))
            page.restored()
            if (page.status === PageStatus.Active) pageStack.pop()
        })
    }

    SilicaListView {
        id: view
        anchors.fill: parent
        model: page.files
        header: Column {
            width: view.width
            PageHeader { title: qsTr("Restore settings") }
            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                text: qsTr("Choose a backup file")
                enabled: !page.busy
                onClicked: picker.open()
            }
            Label {
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * Theme.horizontalPageMargin
                topPadding: Theme.paddingMedium
                bottomPadding: Theme.paddingLarge
                text: qsTr("A Soarr backup (.soarr), for example from your Sailfish phone or saved with Settings → Backup")
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeExtraSmall
                color: Theme.secondaryColor
            }
        }

        PullDownMenu {
            MenuItem { text: qsTr("Choose a backup file"); enabled: !page.busy; onClicked: picker.open() }
        }

        delegate: ListItem {
            contentHeight: Theme.itemSizeMedium
            enabled: !page.busy
            onClicked: page.ask(modelData)
            Column {
                anchors {
                    left: parent.left; leftMargin: Theme.horizontalPageMargin
                    right: parent.right; rightMargin: Theme.horizontalPageMargin
                    verticalCenter: parent.verticalCenter
                }
                Label {
                    width: parent.width
                    text: modelData.name
                    truncationMode: TruncationMode.Fade
                    color: highlighted ? Theme.highlightColor : Theme.primaryColor
                }
                Label {
                    width: parent.width
                    text: Format.dateTime(new Date(modelData.date).toISOString())
                    font.pixelSize: Theme.fontSizeExtraSmall
                    color: Theme.secondaryColor
                }
            }
        }
        VerticalScrollDecorator { }
    }

    D.FileDialog {
        id: picker
        title: qsTr("Choose a Soarr backup")
        fileMode: D.FileDialog.OpenFile
        onAccepted: {
            var u = selectedFile.toString()
            var name = decodeURIComponent(u.split("/").pop()).split(":").pop()
            page.ask({ name: name.indexOf(".soarr") > 0 ? name : qsTr("Backup file"), path: u, date: 0 })
        }
    }

    BusyIndicator {
        anchors.centerIn: parent
        size: BusyIndicatorSize.Large
        running: page.busy
    }
}
