

-- 4 escritorios fijos por monitor: ASUS 1-4, Samsung 5-8
for i = 1, 8 do
    hl.workspace_rule({ workspace = tostring(i), monitor = i <= 4 and "DP-3" or "HDMI-A-1", persistent = true, default = (i == 1 or i == 5) })
end
