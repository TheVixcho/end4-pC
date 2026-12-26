

-- Monitor ASUS VG27AQ1A: 1440p a 144Hz
hl.monitor({ output = "DP-3", mode = "2560x1440@144", position = "1360x0", scale = 1, vrr = 2, cm = "srgb", bitdepth = 8, supports_hdr = -1, supports_wide_color = -1 })
-- Samsung a la izquierda del ASUS
hl.monitor({ output = "HDMI-A-1", mode = "1360x768@60", position = "0x0", scale = 1, cm = "srgb", bitdepth = 8, supports_hdr = -1, supports_wide_color = -1 })
-- HDR desactivado, tambien el automatico en pantalla completa
hl.config({ render = { cm_auto_hdr = 0 } })

-- AltGr (Alt derecho) + letra: á é í ó ú ñ ü
hl.config({ input = { kb_variant = "altgr-intl" } })
