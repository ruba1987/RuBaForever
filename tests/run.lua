-- run.lua: loads this addon on a Naowh Forever checkout's real settings and Bag Worth files, with stub frames.
-- NF=/path/to/NaowhForever lua5.1 tests/run.lua
local NF = assert(os.getenv("NF"), "set NF to a Naowh Forever checkout") .. "/"
local checks = 0
local function Check(label, ok) assert(ok, "FAILED: " .. label); checks = checks + 1 end
local function noop() end

local function Region()
    local r = { shown = true, height = 20, scripts = {} }
    return setmetatable(r, { __index = function(_, k)
        if k == "SetText" then return function(s, t) s.value = t end end
        if k == "GetText" then return function(s) return s.value end end
        if k == "SetTextColor" then return function(s, cr, cg, cb) s.color = cr .. "," .. cg .. "," .. cb end end
        if k == "SetHeight" then return function(s, h) s.height = h end end
        if k == "GetHeight" then return function(s) return s.height end end
        if k == "SetPoint" then return function(s, p, _, y) s[p] = y end end
        if k == "Show" then return function(s) s.shown = true end end
        if k == "Hide" then return function(s) s.shown = false end end
        if k == "IsShown" then return function(s) return s.shown end end
        if type(k) == "string" and k:find("^%u") and k ~= "BOTTOMLEFT" then return noop end
    end })
end

local function World(options)
    local printed, children, repaints, refreshes, themed = {}, {}, 0, 0, noop
    local window = Region()
    window.note, window.brand = Region(), Region()
    window.note.text, window.brand.text = Region(), Region()
    children[1], children[2] = window.brand, window.note
    window.GetChildren = function() return unpack(children) end
    local base = { r = 0.5, g = 0.5, b = 0.5 }
    local Parts = {}
    function Parts.HudFont(text, _, size) text.size = size end
    function Parts.FooterText(brand, note, font, size, colors)
        Parts.HudFont(brand.text, font, size)
        if note then
            Parts.HudFont(note.text, font, size)
            note.text:SetTextColor(colors.muted.r, colors.muted.g, colors.muted.b)
        end
    end
    local ns = { L = function(t) return t end, UI = {}, THEME = {}, Font = Region,
        Shared = { Parts = Parts, Style = { ALPHA_RANGE = { 0, 1, 1 }, PERCENT_SCALE = 1 } } }
    local env = setmetatable({ NaowhForever = ns, SlashCmdList = {}, unpack = unpack,
        print = function(t) printed[#printed + 1] = t end,
        CreateFrame = function() local f = Region(); children[#children + 1] = f; return f end,
        UnitClass = function() return "", "WARRIOR" end, UnitGUID = function() return "guid" end,
        C_AddOns = { IsAddOnLoaded = function() return true end, GetAddOnEnableState = function() return 2 end },
        GameTooltip = { IsOwned = function() return false end },
        hooksecurefunc = function(t, name, fn)
            local was = t[name]
            t[name] = function(...) was(...); fn(...) end
        end }, { __index = _G })
    env._G = env
    local function Load(path, ...) setfenv(assert(loadfile(path)), env)(...) end
    for _, f in ipairs({ "Core/Features.lua", "Core/Options/Modules.lua", "Shared/Settings/Settings.lua",
        "Core/Options/Categories.lua" }) do Load(NF .. f) end
    ns.OpenOptionsWindow = function(name) env.opened = ns.Options.NavPage(name) end
    if options.bags then
        ns.Bags = { On = function() return true end, Settings = { Get = function() return 12 end },
            C = { BAG_PAD = 8, BAR_GAP = 4, WORTH_H = 22, MARK_SIZE = 11 },
            Themes = { FooterColors = function() return { muted = base } end, OnChange = function(fn) themed = fn end,
                Repaint = function() repaints = repaints + 1; themed() end },
            Window = { IsShown = function() return true end, Refresh = function() refreshes = refreshes + 1 end } }
        ns.Market = { BagWorth = { On = function() return true end, Text = function() return "Bags worth 5" end,
            OnChange = noop, Leave = noop } }
        local worth = io.open(NF .. "NaowhForever_Bags/View/WorthBar.lua")
        if worth then worth:close(); Load(NF .. "NaowhForever_Bags/View/WorthBar.lua") end
    end
    if options.broken then ns.Bags.Themes.Repaint = nil end
    local R = {}
    for _, f in ipairs({ "Store.lua", "Bridge.lua", "Features/BagText.lua", "Commands.lua" }) do Load(f, "RuBaForever", R) end
    return { ns = ns, env = env, R = R, window = window, children = children, printed = printed,
        Footer = function() Parts.FooterText(window.brand, window.note, "", 12, { muted = base }) end,
        Counts = function() return repaints, refreshes end }
end

local w = World({ bags = true })
local O, Store, note = w.ns.Options, w.R.Store, w.window.note
local key = "RuBa Forever > Bags"
Check("the category is last in the sidebar", O.CATEGORIES[#O.CATEGORIES].name == "RuBa Forever")
Check("its name opens its page", O.NavPage("RuBa Forever") == key)
local page = w.ns.Shared.Settings.pages[key]
O.Compose(O.PAGES[key])
Check("the page holds its card", page and #page.items == 1 and page.items[1].uid == key .. ":bagText")
Check("the size and color rows", page.items[1].rows[1].kind == "slider" and page.items[1].rows[2].kind == "colour")
local module = O.MODULES[#O.MODULES]
Check("listed under Modules, and on", module.addon == "RuBaForever" and O.ModuleOn(module))
for _, m in ipairs(w.ns.ModuleAddons()) do Check("not in exported profiles", m.addon ~= "RuBaForever") end

w.Footer()
Check("off by default: NF's own look", note.text.size == 12 and note.text.color == "0.5,0.5,0.5" and note.height == 20)
page.items[1].switchSet(true)
w.Footer()
Check("on: white, at its own size", note.text.size == 14 and note.text.color == "1,1,1")
Check("the logo text is left alone", w.window.brand.text.size == 12)
page.items[1].rows[1].set(28)
w.Footer()
Check("bigger text gets a taller footer line", note.text.size == 28 and note.height == 34)
local _, refreshes = w.Counts()
Check("a size change lays the window out again", refreshes == 2)
page.items[1].rows[2].set(1, 1, 0)
Check("a color change only repaints", (w.Counts()) == 1 and select(2, w.Counts()) == 2)
local WorthBar = w.ns.Bags.WorthBar
if WorthBar then
    local height = WorthBar.Update(w.window, 20)
    local bar = w.children[3]
    Check("Bag Worth sits above the bigger gold", bar.BOTTOMLEFT == 37 and height == 38 + 17)
    Check("and matches it", bar.text.size == 28 and bar.text.color == "1,1,0" and bar.height == 38)
    w.ns.Bags.Themes.Repaint()
    Check("also after NF repaints it", bar.text.size == 28 and bar.text.color == "1,1,0")
    Store.Set("bagText", false)
    height = WorthBar.Update(w.window, 20)
    Check("off again: NF's look and room", bar.text.size == 12 and bar.height == 22 and height == 22 and bar.BOTTOMLEFT == 20)
end
Store.Set("bagText", false)
w.Footer()
Check("off again: NF's footer", note.text.size == 12 and note.height == 20 and note.text.color == "0.5,0.5,0.5")

local slash = w.env.SlashCmdList.RUBAFOREVER
slash("")
Check("/rbforever opens the page", w.env.opened == key)
slash("on"); slash("size 99"); slash("color #ff0000")
Check("and sets everything", Store.Get("bagText") and Store.Get("bagTextSize") == 28 and Store.Get("bagTextColor").g == 0)

Check("without NF Bags it stays quiet", #World({}).printed == 0)
local broken = World({ bags = true, broken = true })
Check("with a part missing it says so once", #broken.printed == 1)
broken.R.Store.Set("bagText", true)
broken.Footer()
Check("and leaves NF alone", broken.window.note.text.size == 12)
print(checks .. " checks passed" .. (WorthBar and "" or " (this NF has no Bag Worth line)"))
