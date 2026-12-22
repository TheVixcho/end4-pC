import QtQuick
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.services
import qs.modules.common as C

NestableObject {
    id: root

    required property HyprlandMonitor monitor
    readonly property var liveMonitorData: HyprlandData.monitors.find(m => m.id === monitor.id)
    readonly property Toplevel activeWindow: ToplevelManager.activeToplevel
    readonly property int activeWorkspace: monitor?.activeWorkspace?.id ?? 1
    readonly property bool currentWorkspaceNotFake: activeWindow?.activated ?? false // Active empty workspace = fake. At least, that's how I like to call it.
    readonly property int fakeWorkspace: currentWorkspaceNotFake ? -9999 : activeWorkspace
    // Only the workspaces that live on this monitor
    readonly property var shownIds: {
        const ids = HyprlandData.workspaces.filter(ws => ws.monitor === root.monitor?.name && ws.id >= 1 && ws.id <= 100).map(ws => ws.id);
        const current = Math.max(1, Math.min(100, root.activeWorkspace));
        if (!ids.includes(current)) ids.push(current);
        return ids.sort((a, b) => a - b);
    }
    readonly property int shownCount: shownIds.length
    readonly property var specialWorkspace: liveMonitorData?.specialWorkspace
    readonly property string specialWorkspaceName: specialWorkspace?.name.replace("special:", "") ?? "special"
    readonly property bool specialWorkspaceActive: specialWorkspaceName !== ""

    property list<bool> occupied: shownIds.map(id => HyprlandData.windowList.some(w => w.workspace.id === id))
    property list<var> biggestWindow: shownIds.map(id => HyprlandData.biggestWindowForWorkspace(id))

    function getWorkspaceIdAt(index) {
        return root.shownIds[index] ?? root.activeWorkspace;
    }
}
