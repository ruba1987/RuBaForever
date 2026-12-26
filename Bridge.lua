-- Bridge.lua: every place this addon touches Naowh Forever, each checked first, so an NF update turns a feature off instead of breaking it.
local ADDON, R = ...
local ns = _G.NaowhForever

local BAND = "EXTRAS"
local ICON = "spark"
local SUBTITLE = "Unofficial extras for Naowh Forever."
local PAGE_KEY = "%s > %s"
local MISSING = "%s is off: this version of Naowh Forever changed something it needs."

local Bridge = { TITLE = "RuBa Forever" }
R.Bridge = Bridge

local category, module

function Bridge.Print(text) print("|cff0091ed" .. Bridge.TITLE .. "|r " .. text) end

local function Reach(root, path)
    local value = root
    for key in path:gmatch("[^.]+") do
        if type(value) ~= "table" then return nil end
        value = value[key]
    end
    return value
end

function Bridge.Has(...)
    for i = 1, select("#", ...) do
        if Reach(ns, (select(i, ...))) == nil then return false end
    end
    return true
end

function Bridge.Missing(feature) Bridge.Print(MISSING:format(feature)) end

-- NF's list of modules, under Settings > Modules. Kept out of the profiles NF exports.
local function AddModule()
    local O = ns.Options
    module = { name = Bridge.TITLE, addon = ADDON, navIcon = ICON, subtitle = SUBTITLE, tabs = {} }
    O.MODULES[#O.MODULES + 1] = module
    local ModuleAddons = ns.ModuleAddons
    if not ModuleAddons then return end
    ns.ModuleAddons = function(...)
        local list = ModuleAddons(...)
        for i = #list, 1, -1 do
            if list[i].addon == ADDON then table.remove(list, i) end
        end
        return list
    end
end

-- A page under this addon's own heading in NF's settings sidebar. NF draws the sidebar when its window first opens.
function Bridge.Page(name)
    if not Bridge.Has("Options.MODULES", "Options.CATEGORIES", "Options.PAGES", "Shared.Settings.Page") then return nil end
    local O = ns.Options
    if not category then
        AddModule()
        category = { name = Bridge.TITLE, band = BAND, navIcon = ICON, subtitle = SUBTITLE, pages = {}, tabs = {} }
        O.CATEGORIES[#O.CATEGORIES + 1] = category
    end
    local page = { name = name, key = PAGE_KEY:format(category.name, name), category = category, reuse = true,
        modules = { module } }
    O.PAGES[page.key] = page
    category.pages[#category.pages + 1] = page
    category.tabs[#category.tabs + 1] = page
    category.overview = category.overview or page
    return ns.Shared.Settings.Page(page.key, R.Store)
end

function Bridge.OpenSettings()
    if not (category and ns.OpenOptionsWindow) then return false end
    ns.OpenOptionsWindow(category.name)
    return true
end
