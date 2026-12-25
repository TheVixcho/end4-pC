import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets

// Decorative Deadlock hero card. The art is fetched at runtime into ~/.cache.
AbstractBackgroundWidget {
    id: root

    configEntryName: "deadlock"

    implicitWidth: column.implicitWidth
    implicitHeight: column.implicitHeight

    readonly property string hero: configEntry.hero
    property var info: null

    function load() {
        proc.running = false;
        proc.command = ["python3", Quickshell.shellPath("scripts/deadlock/hero.py"), root.hero];
        proc.running = true;
    }
    onHeroChanged: load()
    Component.onCompleted: load()

    Process {
        id: proc
        stdout: StdioCollector {
            onStreamFinished: {
                if (!text.trim()) return;
                try { root.info = JSON.parse(text); }
                catch (e) { console.warn("[Deadlock] bad hero data:", e); }
            }
        }
        stderr: SplitParser { onRead: line => console.warn("[Deadlock]", line) }
    }

    Column {
        id: column
        spacing: 8

        Image {
            anchors.horizontalCenter: parent.horizontalCenter
            source: root.info ? "file://" + root.info.card : ""
            height: root.configEntry.size
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            mipmap: true
        }
        Image {
            anchors.horizontalCenter: parent.horizontalCenter
            source: root.info ? "file://" + root.info.logo : ""
            sourceSize.height: Math.round(root.configEntry.size * 0.12)
            fillMode: Image.PreserveAspectFit
        }
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 80
            height: 3
            radius: 2
            color: root.info?.color ?? "transparent"
        }
        StyledText {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.max(260, root.configEntry.size)
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: root.info?.role ?? ""
            font.pixelSize: 17
            color: "#ffffff"
            style: Text.Outline
            styleColor: "#80000000"
        }
    }
}
