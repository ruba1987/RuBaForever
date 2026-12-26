-- Store.lua: this addon's own saved settings, in the shape Naowh Forever's settings pages expect.
local _, R = ...
_G.RuBaForever = R

local DEFAULTS = {
    bagText = false,
    bagTextSize = 14,
    bagTextColor = { r = 1, g = 1, b = 1 },
}

local listeners = {}
local Store = {}
R.Store = Store

local function DB()
    if type(_G.RuBaForeverDB) ~= "table" then _G.RuBaForeverDB = {} end
    return _G.RuBaForeverDB
end

function Store.Raw(key) return DB()[key] end
function Store.Default(key) return DEFAULTS[key] end

function Store.Get(key)
    local value = DB()[key]
    if value == nil then return DEFAULTS[key] end
    return value
end

function Store.Set(key, value)
    DB()[key] = value
    for _, fn in ipairs(listeners) do fn(key, value) end
end

function Store.OnChange(fn) listeners[#listeners + 1] = fn end
