pragma ComponentBehavior: Bound

import QtQuick
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets

AbstractBackgroundWidget {
    id: root

    configEntryName: "lyrics"

    implicitWidth: 560
    implicitHeight: 260

    readonly property bool hasLyrics: Lyrics.lines.length > 0
    readonly property int shownIndex: Math.max(0, Lyrics.currentIndex)

    ListView {
        id: list
        anchors.fill: parent
        visible: root.hasLyrics
        interactive: false // dragging moves the widget
        clip: true
        spacing: 10
        model: Lyrics.lines
        currentIndex: root.shownIndex
        preferredHighlightBegin: height / 2 - 20
        preferredHighlightEnd: height / 2 + 20
        highlightRangeMode: ListView.StrictlyEnforceRange
        highlightMoveDuration: 300

        delegate: StyledText {
            required property var modelData
            required property int index
            readonly property bool current: index === Lyrics.currentIndex
            width: list.width
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: modelData.text
            font.pixelSize: 24
            font.weight: current ? Font.Bold : Font.Medium
            color: current ? Appearance.colors.colPrimary : "#ffffff"
            opacity: current ? 1 : Math.max(0.15, 0.6 - 0.2 * (Math.abs(index - root.shownIndex) - 1))
            style: Text.Outline
            styleColor: "#80000000"
        }
    }

    StyledText {
        anchors.centerIn: parent
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.Wrap
        visible: !root.hasLyrics
        text: !Lyrics.trackKey ? "♪ Nada sonando"
            : Lyrics.loading ? "Buscando letra…"
            : "Sin letra sincronizada"
        font.pixelSize: 20
        color: "#ffffff"
        style: Text.Outline
        styleColor: "#80000000"
    }
}
