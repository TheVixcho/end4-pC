hl.bind("CTRL+SUPER+ALT+Slash", hl.dsp.exec_cmd("xdg-open ~/.config/hypr/custom/keybinds.lua"), {description = "Edit user keybinds"} )

-- Launcher con Super + Space
hl.bind("SUPER + Space", hl.dsp.exec_cmd("qs -c $qsConfig ipc call search toggle || pkill fuzzel || fuzzel"), { description = "Shell: Toggle search (Super+Space)" })

-- Minimizar: la ventana va a un escritorio oculto y aparece en la barra de abajo
hl.bind("SUPER + H", hl.dsp.global("quickshell:minimizeActive"), { description = "Window: Minimize" })
hl.bind("SUPER + SHIFT + H", hl.dsp.global("quickshell:restoreMinimized"), { description = "Window: Restore last minimized" })
