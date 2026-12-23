pragma ComponentBehavior: Bound
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.common.functions
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io

// 10 band equalizer shown inside the media island
Item {
    id: root
    required property QtObject colors
    property var gains: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
    property string preset: "Flat"
    property bool auto: false
    readonly property string script: FileUtils.trimFileProtocol(`${Directories.scriptPath}/eq/eq.py`)

    function run(args) {
        Quickshell.execDetached(["python3", root.script, ...args]);
    }
    function setBand(index, value) {
        const next = root.gains.slice();
        next[index] = Math.round(value);
        root.gains = next;
        root.preset = "Custom";
        root.auto = false;
        if (!applyTimer.running) applyTimer.start();
    }

    Timer { // Don't spawn a process for every pixel of a drag
        id: applyTimer
        interval: 120
        onTriggered: root.run(["set", ...root.gains.map(String)])
    }

    FileView {
        id: stateFile
        path: `${Quickshell.env("HOME")}/.local/state/quickshell/user/eq.json`
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            if (applyTimer.running) return;
            const state = JSON.parse(stateFile.text() || "{}");
            if (state.gains) root.gains = state.gains;
            if (state.preset) root.preset = state.preset;
            root.auto = state.auto ?? false;
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 6

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            Repeater {
                model: ["31", "63", "125", "250", "500", "1k", "2k", "4k", "8k", "16k"]
                delegate: ColumnLayout {
                    id: band
                    required property int index
                    required property string modelData
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    spacing: 2

                    Slider {
                        id: slider
                        Layout.fillHeight: true
                        Layout.alignment: Qt.AlignHCenter
                        Layout.fillWidth: true
                        implicitWidth: 24
                        orientation: Qt.Vertical
                        from: -12
                        to: 12
                        stepSize: 1
                        value: root.gains[band.index]
                        onMoved: root.setBand(band.index, value)

                        background: Rectangle {
                            x: (slider.width - width) / 2
                            y: slider.topPadding
                            width: 8
                            height: slider.availableHeight
                            radius: Appearance.rounding.full
                            color: root.colors.colSecondaryContainer

                            Rectangle {
                                anchors.bottom: parent.bottom
                                width: parent.width
                                height: parent.height * (1 - slider.visualPosition)
                                radius: parent.radius
                                color: root.colors.colPrimary
                            }
                        }
                        handle: Rectangle {
                            x: (slider.width - width) / 2
                            y: slider.topPadding + slider.visualPosition * (slider.availableHeight - height)
                            width: 14
                            height: 14
                            radius: 7
                            color: root.colors.colOnLayer0
                        }

                        StyledToolTip {
                            extraVisibleCondition: slider.pressed
                            text: `${Math.round(slider.value)} dB`
                        }
                    }
                    StyledText {
                        Layout.alignment: Qt.AlignHCenter
                        text: band.modelData
                        font.pixelSize: Appearance.font.pixelSize.smallest
                        color: root.colors.colSubtext
                    }
                }
            }
        }

        RippleButton { // Adapts the bands to what is playing
            Layout.fillWidth: true
            implicitHeight: 26
            buttonRadius: Appearance.rounding.full
            colBackground: root.auto ? root.colors.colPrimary : root.colors.colSecondaryContainer
            colBackgroundHover: root.auto ? root.colors.colPrimaryHover : root.colors.colSecondaryContainerHover
            colRipple: root.colors.colPrimaryActive
            onClicked: {
                applyTimer.stop();
                root.auto = !root.auto;
                root.run(["auto", root.auto ? "on" : "off"]);
            }
            contentItem: StyledText {
                horizontalAlignment: Text.AlignHCenter
                text: root.auto ? "✦ Auto: adaptándose a tu música" : "✦ Auto EQ"
                font.pixelSize: Appearance.font.pixelSize.smaller
                color: root.auto ? root.colors.colOnPrimary : root.colors.colOnSecondaryContainer
            }
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 4
            rowSpacing: 4
            columnSpacing: 4

            Repeater {
                model: ["Flat", "Bass", "Treble", "Vocal", "Pop", "Rock", "Jazz", "Classic"]
                delegate: RippleButton {
                    id: presetButton
                    required property string modelData
                    readonly property bool selected: root.preset === modelData
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    implicitHeight: 24
                    buttonRadius: Appearance.rounding.full
                    colBackground: selected ? root.colors.colPrimary : root.colors.colSecondaryContainer
                    colBackgroundHover: selected ? root.colors.colPrimaryHover : root.colors.colSecondaryContainerHover
                    colRipple: root.colors.colPrimaryActive
                    onClicked: {
                        applyTimer.stop();
                        root.auto = false;
                        root.preset = modelData;
                        root.run(["preset", modelData]);
                    }
                    contentItem: StyledText {
                        horizontalAlignment: Text.AlignHCenter
                        text: presetButton.modelData
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        color: presetButton.selected ? root.colors.colOnPrimary : root.colors.colOnSecondaryContainer
                    }
                }
            }
        }
    }
}
