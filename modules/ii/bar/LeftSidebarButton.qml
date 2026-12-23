import QtQuick
import Quickshell
import qs.modules.common
import qs.modules.common.widgets

// Corner button: opens Claude Code in a terminal
RippleButton {
    id: root

    property real buttonPadding: 5
    implicitWidth: claudeIcon.width + buttonPadding * 2
    implicitHeight: claudeIcon.height + buttonPadding * 2
    buttonRadius: Appearance.rounding.full
    colBackgroundHover: Appearance.colors.colLayer1Hover
    colRipple: Appearance.colors.colLayer1Active

    onClicked: {
        const home = Quickshell.env("HOME");
        Quickshell.execDetached(["kitty", "--directory", home, "--title", "Claude", "-e", `${home}/.local/bin/claude`]);
    }

    CustomIcon {
        id: claudeIcon
        anchors.centerIn: parent
        width: 19.5
        height: 19.5
        source: "claude-symbolic"
        colorize: true
        color: Appearance.colors.colOnLayer0
    }

    StyledToolTip {
        text: "Claude"
    }
}
