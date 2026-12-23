

-- Vuelve a activar el Auto EQ si estaba encendido
hl.on("hyprland.start", function()
    hl.exec_cmd("python3 $HOME/.config/quickshell/ii/scripts/eq/eq.py resume")
end)
