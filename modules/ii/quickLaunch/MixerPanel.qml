import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Pipewire
import qs.services
import qs.modules.common
import qs.modules.common.widgets

// Mesa de sonido: un fader para la salida general y otro por cada app que suena.
Rectangle {
    id: root

    // Las salidas "effect_*" son internas del ecualizador, no son apps
    readonly property var apps: Audio.outputAppNodes.filter(n => !n.name.startsWith("effect_"))
    readonly property var strips: (Audio.sink ? [Audio.sink] : []).concat(apps)
    property int dragging: 0 // faders agarrados con el ratón

    implicitWidth: Math.max(row.implicitWidth + 24, 200)
    implicitHeight: row.implicitHeight + 24
    radius: Appearance.rounding.large
    color: Appearance.colors.colLayer0
    border.width: 1
    border.color: Appearance.colors.colLayer0Border

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 8

        Repeater {
            model: ScriptModel { values: root.strips } // no recrea los faders al aparecer otra app
            delegate: ColumnLayout {
                id: strip
                required property var modelData
                readonly property bool master: modelData === Audio.sink
                readonly property real volume: modelData.audio?.volume ?? 0
                readonly property bool muted: modelData.audio?.muted ?? false
                readonly property string label: master ? "General" : Audio.appNodeDisplayName(modelData)
                Layout.preferredWidth: 68
                Layout.maximumWidth: 68
                spacing: 6

                PwObjectTracker { objects: [strip.modelData] }

                function setVolume(v) {
                    if (strip.modelData.audio) strip.modelData.audio.volume = Math.max(0, Math.min(1, v));
                }

                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    text: `${Math.round(strip.volume * 100)}%`
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: Appearance.colors.colSubtext
                }

                Slider {
                    id: fader
                    Layout.alignment: Qt.AlignHCenter
                    orientation: Qt.Vertical
                    implicitWidth: 40
                    implicitHeight: 170
                    padding: 0
                    from: 0
                    to: 1
                    value: strip.volume
                    opacity: strip.muted ? 0.4 : 1
                    onMoved: strip.setVolume(value)
                    onPressedChanged: root.dragging += pressed ? 1 : -1

                    background: Rectangle { // carril
                        x: (fader.width - width) / 2
                        width: 6
                        height: fader.height
                        radius: 3
                        color: Appearance.colors.colSecondaryContainer
                        Rectangle {
                            anchors.bottom: parent.bottom
                            width: parent.width
                            height: (1 - fader.visualPosition) * parent.height
                            radius: 3
                            color: Appearance.colors.colPrimary
                        }
                    }
                    handle: Rectangle { // tirador de mesa de mezclas
                        x: (fader.width - width) / 2
                        y: fader.visualPosition * (fader.height - height)
                        width: 30
                        height: 14
                        radius: 4
                        color: Appearance.colors.colPrimary
                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width - 8
                            height: 2
                            color: Appearance.colors.colLayer0
                        }
                    }
                    WheelHandler {
                        onWheel: event => strip.setVolume(strip.volume + (event.angleDelta.y > 0 ? 0.05 : -0.05))
                    }
                }

                RippleButton { // icono: silenciar
                    Layout.alignment: Qt.AlignHCenter
                    implicitWidth: 40
                    implicitHeight: 40
                    buttonRadius: Appearance.rounding.full
                    onClicked: if (strip.modelData.audio) strip.modelData.audio.muted = !strip.muted
                    contentItem: Item {
                        MaterialSymbol {
                            anchors.centerIn: parent
                            visible: strip.master || strip.muted
                            text: strip.muted ? "volume_off" : "speaker"
                            iconSize: 26
                            color: Appearance.colors.colOnLayer0
                        }
                        IconImage {
                            anchors.centerIn: parent
                            visible: !strip.master && !strip.muted
                            implicitSize: 28
                            source: {
                                let icon = AppSearch.guessIcon(strip.modelData.properties["application.icon-name"] ?? "");
                                if (!AppSearch.iconExists(icon)) icon = AppSearch.guessIcon(strip.modelData.name);
                                return Quickshell.iconPath(icon, "image-missing");
                            }
                        }
                    }
                }

                StyledText {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    text: strip.label
                    font.pixelSize: Appearance.font.pixelSize.smaller
                    color: Appearance.colors.colOnLayer0
                }
            }
        }
    }
}
