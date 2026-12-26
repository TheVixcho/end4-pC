# AGENTS.md

Dotfiles de TheVixcho: Hyprland (config en Lua) + shell Quickshell `ii` (illogical-impulse de end-4).

## Reglas

- **Sin co-autor:** los commits no llevan líneas `Co-Authored-By` ni menciones a asistentes.
- Todo lo relacionado con los dotfiles se guarda en `~/Documentos/dotsforVixcho` (este repo).
- Se sube a `origin` (`TheVixcho/end4-pC`, público). No subir claves, tokens ni datos personales.
- Responder al usuario en español (también escribe en inglés).

## Estructura

| En el repo | En el sistema |
|---|---|
| raíz (`shell.qml`, `modules/`, `services/`...) | `~/.config/quickshell/ii/` |
| `hypr/custom/` | `~/.config/hypr/custom/` |
| `illogical-impulse/config.json` | `~/.config/illogical-impulse/config.json` |

El sistema no usa enlaces al repo: tras cambiar algo en `~/.config`, hay que copiarlo aquí y hacer commit.

## Equipo

- ASUS VG27AQ1A (`DP-3`, principal): 2560x1440 a 144Hz, VRR en pantalla completa.
- Samsung (`HDMI-A-1`, a la izquierda): 1360x768.
- GPU NVIDIA RTX 5060. PC de escritorio.

## Cambios sobre illogical-impulse

- `Super + Space` abre el lanzador (`hypr/custom/keybinds.lua`).
- Monitores (`hypr/custom/general.lua`).
- 4 escritorios fijos por monitor: ASUS 1-4, Samsung 5-8 (`hypr/custom/rules.lua`).
- La barra y el overview muestran solo los escritorios de su monitor (`WorkspaceModel.qml`, `Workspaces.qml`, `OverviewWidget.qml`).
- Botón `+` en la barra para crear un escritorio (`BarContent.qml`).
- Sin control de brillo en barra y esquinas, ni botón de teclado virtual.
- Música en la barra: anterior, pausa y siguiente (`Media.qml`). El grupo de música es más ancho en pantallas de 1920 px o más.
- Ecualizador de 10 bandas dentro de la isla de música (`EqPanel.qml`, `PlayerControl.qml`, `scripts/eq/eq.py`). Usa `filter-chain` de PipeWire como filtro inteligente; no usa EasyEffects. Primera vez en un equipo: `python3 ~/.config/quickshell/ii/scripts/eq/eq.py init`. Estado en `~/.local/state/quickshell/user/eq.json`.
- Auto EQ: `eq.py auto on|off` lanza la unidad transitoria `eq-auto`, que escucha la señal antes del filtro y ajusta las bandas (necesita `python-numpy`). Se reactiva al iniciar sesión (`hypr/custom/execs.lua`).
- La barra muestra un solo indicador de rendimiento, la RAM; CPU y swap se ven al pasar el ratón (`Resources.qml`).
- El botón de la esquina abre Claude Code en kitty (`LeftSidebarButton.qml`). La barra lateral de IA sigue en `Super + A`.
- Diseño de la barra (`BarContent.qml`): izquierda con Claude, ajustes, botones, escritorios, RAM y música; centro con el título de la ventana (`WindowTitle.qml`); derecha con clima, hora y bandeja. Grupos en forma de píldora (`BarGroup.qml`).
- Widget decorativo de un héroe de Deadlock en el fondo del escritorio 1 (`background/widgets/deadlock/`, `scripts/deadlock/hero.py`). El arte se descarga a `~/.cache/quickshell/deadlock` y no se sube al repo. Héroe y tamaño en `background.widgets.deadlock`.
- Clima en la barra (`bar.weather` en `config.json`). La ciudad va en blanco en el repo por ser público; ponerla en `~/.config/illogical-impulse/config.json`.
- Teclado US `altgr-intl`: AltGr + letra da á é í ó ú ñ ü (`hypr/custom/general.lua`).
- Barra inferior autoocultable (`modules/ii/quickLaunch/QuickLaunch.qml`): accesos rápidos y todas las ventanas abiertas; el clic las minimiza o las muestra.
- Mesa de sonido en la barra inferior: volumen general y por app (`modules/ii/quickLaunch/MixerPanel.qml`).
- Minimizar con `Super + H` (escritorio oculto `special:minimized`) y recuperar con `Super + Shift + H`, en el escritorio de origen (etiqueta `origen-N`).
- Widget con los atajos básicos en el escritorio 1 (`background/widgets/shortcuts/`). Actualizarlo si cambian los atajos.
- El IPC del panel de música cambia `GlobalStates`, para no desconectar `Super + M` (`MediaControls.qml`).

## Probar cambios

```sh
hyprctl reload && hyprctl configerrors
hyprctl dispatch 'hl.dsp.exec_cmd("killall qs quickshell; qs -c ii")'
qs -c ii log
```

La rama `end4-pc-original` conserva el contenido del fork antes de reemplazarlo.
