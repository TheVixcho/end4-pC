

-- Ecualizador en segundo plano (si EasyEffects está instalado)
hl.on("hyprland.start", function()
    hl.exec_cmd("command -v easyeffects && easyeffects --hide-window --service-mode")
end)
