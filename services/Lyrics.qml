pragma Singleton
pragma ComponentBehavior: Bound

import qs.services
import QtQuick
import Quickshell
import Quickshell.Io

/**
 * Synced lyrics (lrclib.net) for the active MPRIS player.
 */
Singleton {
    id: root

    readonly property var player: MprisController.activePlayer
    readonly property string title: player?.trackTitle ?? ""
    readonly property string artist: player?.trackArtist ?? ""
    readonly property string trackKey: title ? artist + "\n" + title : ""

    property var lines: [] // [{time, text}]
    property bool loading: false
    property int currentIndex: -1
    property var cache: ({})

    onTrackKeyChanged: {
        lines = [];
        currentIndex = -1;
        loading = trackKey !== "";
        debounce.restart(); // MPRIS metadata arrives in pieces
    }
    Component.onCompleted: debounce.restart()

    Timer {
        id: debounce
        interval: 600
        onTriggered: root.fetch()
    }

    Timer {
        interval: 200
        repeat: true
        running: root.lines.length > 0 && (root.player?.isPlaying ?? false)
        triggeredOnStart: true
        onTriggered: root.updateIndex()
    }
    Connections {
        target: root.player
        function onPositionChanged() { root.updateIndex() }
    }

    function updateIndex() {
        const pos = (player?.position ?? 0) + 0.2;
        let i = -1;
        while (i + 1 < lines.length && lines[i + 1].time <= pos) i++;
        currentIndex = i;
    }

    // Strip the noise that video titles carry
    function cleanTitle(t) {
        return t.replace(/\s*[\(\[][^\)\]]*(official|video|audio|lyric|letra|visualizer|remaster)[^\)\]]*[\)\]]/gi, "").trim();
    }
    function cleanArtist(a) {
        return a.replace(/\s*-\s*Topic$/i, "").replace(/VEVO$/i, "").trim();
    }

    function parse(lrc) {
        const out = [];
        for (const row of lrc.split("\n")) {
            const m = row.match(/^\[(\d+):(\d+(?:\.\d+)?)\](.*)$/);
            if (m) out.push({ time: Number(m[1]) * 60 + Number(m[2]), text: m[3].trim() || "♪" });
        }
        return out;
    }

    function fetch() {
        if (!trackKey) { loading = false; return; }
        if (cache[trackKey]) {
            lines = cache[trackKey];
            loading = false;
            updateIndex();
            return;
        }
        if (proc.running) return; // onExited picks up the new track
        proc.key = trackKey;
        proc.duration = player?.length ?? 0;
        const t = cleanTitle(title);
        const a = cleanArtist(artist);
        // Titles like "Artist - Song" already name the artist
        const query = (t.includes(" - ") || !a) ? t : a + " " + t;
        proc.command = ["curl", "-sfG", "--max-time", "10", "https://lrclib.net/api/search",
            "--data-urlencode", "q=" + query];
        proc.running = true;
    }

    Process {
        id: proc
        property string key: ""
        property real duration: 0
        stdout: StdioCollector { id: collector }
        onExited: exitCode => {
            if (key !== root.trackKey) { debounce.restart(); return; }
            root.loading = false;
            if (exitCode !== 0) return;
            try {
                const hits = JSON.parse(collector.text).filter(h => h.syncedLyrics);
                if (duration > 0) hits.sort((x, y) => Math.abs(x.duration - duration) - Math.abs(y.duration - duration));
                root.lines = hits.length ? root.parse(hits[0].syncedLyrics) : [];
                root.cache[key] = root.lines;
                root.updateIndex();
            } catch (e) {
                console.warn("[Lyrics] bad response:", e);
            }
        }
    }
}
