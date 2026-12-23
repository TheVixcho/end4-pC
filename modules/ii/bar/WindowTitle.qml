import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets

// Centred pill with the icon, app name and title of this monitor's window
Item {
    id: root
    property real maxWidth: 400
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(root.QsWindow.window?.screen)
    readonly property Toplevel activeWindow: ToplevelManager.activeToplevel
    readonly property bool focusingThisMonitor: HyprlandData.activeWorkspace?.monitor == monitor?.name
    readonly property var biggestWindow: HyprlandData.biggestWindowForWorkspace(HyprlandData.monitors[root.monitor?.id]?.activeWorkspace.id)
    readonly property bool useActive: !!(focusingThisMonitor && activeWindow?.activated && biggestWindow)
    readonly property string appClass: (useActive ? activeWindow?.appId : biggestWindow?.class) ?? ""
    readonly property string appName: appClass === "" ? Translation.tr("Desktop") : (DesktopEntries.heuristicLookup(appClass)?.name ?? appClass)
    readonly property string windowTitle: (useActive ? activeWindow?.title : biggestWindow?.title) ?? `${Translation.tr("Workspace")} ${monitor?.activeWorkspace?.id ?? 1}`

    implicitWidth: Math.min(maxWidth, row.implicitWidth + 28)
    implicitHeight: Appearance.sizes.baseBarHeight
    visible: maxWidth > 80

    Rectangle {
        anchors {
            fill: parent
            topMargin: 4
            bottomMargin: 4
        }
        radius: Appearance.rounding.full
        color: Appearance.colors.colLayer1
    }

    RowLayout {
        id: row
        anchors.centerIn: parent
        width: Math.min(implicitWidth, root.width - 28)
        spacing: 8

        IconImage {
            visible: root.appClass !== ""
            implicitSize: 20
            source: Quickshell.iconPath(AppSearch.guessIcon(root.appClass), "image-missing")
        }
        StyledText {
            Layout.maximumWidth: 160
            elide: Text.ElideRight
            text: root.appName
            font.pixelSize: Appearance.font.pixelSize.small
            font.weight: Font.DemiBold
            color: Appearance.colors.colPrimary
        }
        StyledText {
            Layout.fillWidth: true
            elide: Text.ElideRight
            text: root.windowTitle
            font.pixelSize: Appearance.font.pixelSize.small
            color: Appearance.colors.colOnLayer1
        }
    }
}
