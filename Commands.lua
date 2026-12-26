-- Commands.lua: /rbforever opens the settings, and can set everything itself if NF's settings window changes.
local _, R = ...
local Bridge, Store = R.Bridge, R.Store

local MIN_SIZE, MAX_SIZE = 8, 28
local HELP = "/rbforever on, off, size 8 to 28, or color ffffff"

local function Hex(text)
    local r, g, b = text:match("^#?(%x%x)(%x%x)(%x%x)$")
    if not r then return nil end
    return { r = tonumber(r, 16) / 255, g = tonumber(g, 16) / 255, b = tonumber(b, 16) / 255 }
end

SLASH_RUBAFOREVER1 = "/rbforever"
SlashCmdList.RUBAFOREVER = function(message)
    local command, value = (message or ""):lower():match("^%s*(%S*)%s*(.-)%s*$")
    local size, color = tonumber(value), Hex(value)
    if command == "" and Bridge.OpenSettings() then return end
    if command == "on" or command == "off" then return Store.Set("bagText", command == "on") end
    if command == "size" and size then
        return Store.Set("bagTextSize", math.max(MIN_SIZE, math.min(MAX_SIZE, math.floor(size))))
    end
    if command == "color" and color then return Store.Set("bagTextColor", color) end
    Bridge.Print(HELP)
end
