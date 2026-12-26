import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import qs
import qs.services
import qs.modules.common
import qs.modules.common.widgets

// Barra de accesos rápidos, centrada abajo en cada monitor.
// Se oculta sola y aparece al llevar el ratón al borde inferior.
Scope {
    id: root
    // IDs de los .desktop, en el orden en que se muestran
    readonly property list<string> apps: ["brave-browser", "com.microsoft.VSCode", "steam", "kitty", "cachyos-pi", "org.kde.krita"]
    // Solo las instaladas; la lista de aplicaciones puede cargar después que la barra
    readonly property var entries: apps.map(id => DesktopEntries.applications.values.find(a => a.id === id)).filter(e => e !== undefined)

    // Las minimizadas viven en el escritorio oculto "special:minimized"
    readonly property var minimized: HyprlandData.windowList.filter(w => w.workspace.name === "special:minimized")
    // Todas las ventanas abiertas, en orden de apertura para que los iconos no salten
    readonly property var windows: HyprlandData.windowList.filter(w => w.mapped && w.class !== "")
        .sort((a, b) => String(a.stableId ?? a.address).localeCompare(String(b.stableId ?? b.address)))
    readonly property var items: entries.map(e => ({ entry: e, win: null })).concat(windows.map(w => ({ entry: null, win: w })))
    readonly property real separatorSpace: windows.length > 0 ? 9 : 0

    // Clic en una ventana: minimizada -> vuelve; a la vista -> se esconde; en otro escritorio -> ir a ella
    function toggle(win, screenName) {
        if (win.workspace.name === "special:minimized") {
            const monitor = HyprlandData.monitors.find(m => m.name === screenName);
            if (monitor) restore(win, monitor.activeWorkspace.id);
        } else if (HyprlandData.monitors.some(m => m.activeWorkspace.id === win.workspace.id)) {
            minimize(win);
        } else {
            Hyprland.dispatch(`hl.dsp.focus({ window = "address:${win.address}" })`);
        }
    }

    // El escritorio de origen se guarda como etiqueta "origen-N" en la propia ventana,
    // así sobrevive a recargas de la barra
    function minimize(win) {
        const window = `window = "address:${win.address}"`;
        Hyprland.dispatch(`hl.dsp.window.tag({ tag = "+origen-${win.workspace.id}", ${window} })`);
        Hyprland.dispatch(`hl.dsp.window.move({ workspace = "special:minimized", follow = false, ${window} })`);
    }

    function restore(win, fallbackWorkspaceId) {
        const window = `window = "address:${win.address}"`;
        const tags = (win.tags ?? []).map(t => t.match(/^origen-(\d+)/)).filter(m => m);
        const target = tags.length > 0 ? tags[tags.length - 1][1] : fallbackWorkspaceId;
        tags.forEach(m => Hyprland.dispatch(`hl.dsp.window.tag({ tag = "-origen-${m[1]}", ${window} })`));
        Hyprland.dispatch(`hl.dsp.window.move({ workspace = ${target}, follow = false, ${window} })`);
        Hyprland.dispatch(`hl.dsp.focus({ ${window} })`);
    }

    // Algunos iconos (Vesktop) están en hicolor y el tema no los encuentra: se usa el archivo
    function iconFor(item) {
        const name = item.entry?.icon ?? (DesktopEntries.heuristicLookup(item.win.class)?.icon || AppSearch.guessIcon(item.win.class));
        return Quickshell.iconPath(name, true) || `file:///usr/share/icons/hicolor/scalable/apps/${name}.svg`;
    }

    // Super+H: minimiza la ventana activa
    GlobalShortcut {
        name: "minimizeActive"
        description: "Minimiza la ventana activa"
        onPressed: {
            const address = `0x${ToplevelManager.activeToplevel?.HyprlandToplevel?.address}`;
            const win = HyprlandData.windowByAddress[address];
            if (win && win.workspace.name !== "special:minimized") root.minimize(win);
        }
    }

    // Super+Shift+H: recupera la última minimizada en el monitor activo
    GlobalShortcut {
        name: "restoreMinimized"
        description: "Restaura la última ventana minimizada"
        onPressed: {
            const last = [...root.minimized].sort((a, b) => a.focusHistoryID - b.focusHistoryID)[0];
            const workspace = Hyprland.focusedMonitor?.activeWorkspace?.id;
            if (last && workspace !== undefined) root.restore(last, workspace);
        }
    }

    // Ampliación al pasar el ratón, como el Dock de macOS
    readonly property real iconBox: 40
    readonly property real iconGap: 4
    readonly property real maxGrow: 28 // cuánto crece el icono bajo el cursor
    readonly property real reach: 110  // distancia a la que deja de afectar

    Variants {
        model: Quickshell.screens
        LazyLoader {
            id: loader
            required property ShellScreen modelData
            active: !GlobalStates.screenLocked
            component: PanelWindow {
                id: win
                screen: loader.modelData
                color: "transparent"
                WlrLayershell.namespace: "quickshell:quickLaunch"
                anchors.bottom: true
                // No reserva espacio: las ventanas usan toda la pantalla
                exclusionMode: ExclusionMode.Ignore
                exclusiveZone: 0
                property bool shown: false
                property bool mixerOpen: false
                readonly property bool pointerInside: hover.hovered || mixerHover.hovered || mixer.dragging > 0
                onPointerInsideChanged: {
                    if (pointerInside) {
                        hideTimer.stop();
                        shown = true;
                    } else {
                        hideTimer.restart();
                    }
                }
                readonly property real baseRowWidth: root.items.length * (root.iconBox + root.iconGap) - root.iconGap + root.separatorSpace
                    + root.iconGap + root.iconBox + 9 // botón de la mesa de sonido
                // Ancho fijo con sitio para la ampliación, para no redimensionar la ventana al moverse
                implicitWidth: Math.max(baseRowWidth + 12 + 4 * root.maxGrow + 2 * Appearance.sizes.elevationMargin, mixer.implicitWidth + 2 * Appearance.sizes.elevationMargin, 260)
                implicitHeight: Appearance.sizes.hyprlandGapsOut + pill.height + Math.max(root.maxGrow + 40, mixer.implicitHeight + 16) // icono ampliado y nombre, o la mesa
                property real mouseX: 0
                property real zoom: hover.hovered ? 1 : 0
                Behavior on zoom {
                    animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
                }

                // Se calcula sobre las posiciones sin ampliar para que los iconos no tiemblen
                function sizeFor(index) {
                    const center = (width - baseRowWidth) / 2 + index * (root.iconBox + root.iconGap) + root.iconBox / 2
                        + (index >= root.entries.length ? root.separatorSpace : 0);
                    const d = Math.min(Math.abs(mouseX - center) / root.reach, 1);
                    return root.iconBox + root.maxGrow * zoom * (1 + Math.cos(Math.PI * d)) / 2;
                }
                mask: Region {
                    item: hoverArea
                    Region { item: mixer.visible ? mixer : null }
                }

                // Margen para que no desaparezca si el ratón se sale un instante
                Timer {
                    id: hideTimer
                    interval: win.mixerOpen ? 900 : 400
                    onTriggered: {
                        win.shown = false;
                        win.mixerOpen = false;
                    }
                }

                StyledRectangularShadow {
                    target: pill
                    visible: pill.visible
                }

                Rectangle {
                    id: pill
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: win.shown ? win.height - height - Appearance.sizes.hyprlandGapsOut : win.height + Appearance.sizes.elevationMargin
                    visible: y < win.height
                    Behavior on y {
                        animation: Appearance.animation.elementMoveFast.numberAnimation.createObject(this)
                    }
                    width: row.implicitWidth + 12
                    height: root.iconBox + 8
                    radius: Appearance.rounding.full
                    color: Appearance.colors.colLayer0
                    border.width: 1
                    border.color: Appearance.colors.colLayer0Border

                    RowLayout {
                        id: row
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 4
                        spacing: root.iconGap

                        Repeater {
                            model: root.items
                            delegate: RippleButton {
                                id: button
                                required property var modelData
                                required property int index
                                readonly property real size: win.sizeFor(index)
                                Layout.alignment: Qt.AlignBottom // crecen hacia arriba
                                implicitWidth: size
                                implicitHeight: size
                                buttonRadius: Appearance.rounding.full
                                Layout.leftMargin: index === root.entries.length ? root.separatorSpace : 0
                                onClicked: {
                                    if (modelData.entry) return modelData.entry.execute();
                                    root.toggle(modelData.win, loader.modelData.name);
                                }

                                Rectangle { // separador antes de las minimizadas
                                    visible: button.index === root.entries.length
                                    x: -(root.iconGap + root.separatorSpace) / 2
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 1
                                    height: root.iconBox * 0.6
                                    color: Appearance.colors.colLayer0Border
                                }

                                contentItem: Item {
                                    Rectangle { // punto: ventana abierta (apagado si está minimizada)
                                        visible: button.modelData.win !== null
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.bottom: parent.bottom
                                        width: 5
                                        height: 5
                                        radius: 3
                                        color: button.modelData.win?.workspace.name === "special:minimized" ? Appearance.colors.colSubtext : Appearance.colors.colPrimary
                                    }
                                    IconImage {
                                        opacity: button.modelData.win?.workspace.name === "special:minimized" ? 0.45 : 1
                                        anchors.centerIn: parent
                                        implicitSize: 48
                                        scale: button.size * 0.7 / implicitSize
                                        source: root.iconFor(button.modelData)
                                    }
                                }

                                StyledToolTip {
                                    text: button.modelData.entry?.name ?? button.modelData.win?.title ?? ""
                                    y: -height - 8
                                }
                            }
                        }

                        Rectangle { // separador antes de la mesa de sonido
                            Layout.alignment: Qt.AlignBottom
                            Layout.bottomMargin: root.iconBox * 0.2
                            implicitWidth: 1
                            implicitHeight: root.iconBox * 0.6
                            Layout.leftMargin: 4 - root.iconGap / 2
                            Layout.rightMargin: 4 - root.iconGap / 2
                            color: Appearance.colors.colLayer0Border
                        }

                        RippleButton {
                            Layout.alignment: Qt.AlignBottom
                            implicitWidth: root.iconBox
                            implicitHeight: root.iconBox
                            buttonRadius: Appearance.rounding.full
                            toggled: win.mixerOpen
                            onClicked: win.mixerOpen = !win.mixerOpen
                            contentItem: MaterialSymbol {
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                text: "tune"
                                iconSize: 26
                                color: win.mixerOpen ? Appearance.colors.colOnPrimary : Appearance.colors.colOnLayer0
                            }
                        }
                    }
                }

                MixerPanel {
                    id: mixer
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: pill.y - height - 8
                    z: 1
                    visible: win.mixerOpen && pill.visible
                    HoverHandler { id: mixerHover }
                }

                // Oculta: solo una franja de 2 px en el borde. Visible: hasta el final de la barra.
                Item {
                    id: hoverArea
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    width: pill.width
                    height: win.shown ? Appearance.sizes.hyprlandGapsOut + pill.height + root.maxGrow : 2

                    HoverHandler {
                        id: hover
                        onPointChanged: if (hovered) win.mouseX = hoverArea.x + point.position.x
                    }
                }
            }
        }
    }
}
