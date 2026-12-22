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
- Música en la barra: anterior, pausa, siguiente y ecualizador (`Media.qml`). El centro es más ancho en pantallas de 1920 px o más.
- EasyEffects arranca en segundo plano (`hypr/custom/execs.lua`). Requiere `easyeffects` y `lsp-plugins-lv2`.

## Probar cambios

```sh
hyprctl reload && hyprctl configerrors
hyprctl dispatch 'hl.dsp.exec_cmd("killall qs quickshell; qs -c ii")'
qs -c ii log
```

La rama `end4-pc-original` conserva el contenido del fork antes de reemplazarlo.
