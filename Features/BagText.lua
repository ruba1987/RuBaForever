-- BagText.lua: a size and color of your own for the text at the bottom of NF Bags: your gold, tracked balances and the Bag Worth line.
local _, R = ...
local ns = _G.NaowhForever
local Bridge, Store = R.Bridge, R.Store

local NAME = "Bag Text"
local SIZE_RANGE = { 8, 28, 1 }
local LINE = 1.2
local FOOTER, RISE = 20, 3
local WORTH_PAD = 4
local BAGS_OFF = "Turn on NF Bags"

local noteHeight, worthBar, worthHeight

local function BagsOn()
    return ns.Bags ~= nil and ns.Bags.On ~= nil and ns.Bags.On()
end

local function On() return Store.Get("bagText") == true end

local function LineHeight() return math.ceil(Store.Get("bagTextSize") * LINE) end

local function Paint(text)
    local c = Store.Get("bagTextColor")
    ns.Shared.Parts.HudFont(text, ns.Bags.Settings.Get("font"), Store.Get("bagTextSize"), "")
    text:SetTextColor(c.r, c.g, c.b)
end

-- NF has just set the footer's own font and color, so with the feature off there is nothing to undo but the height.
local function Footer(_, note)
    if not note then return end
    noteHeight = noteHeight or note:GetHeight()
    note:SetHeight(On() and math.max(noteHeight, LineHeight()) or noteHeight)
    if On() then Paint(note.text) end
end

local function FindWorth(window)
    local worth = ns.Market and ns.Market.BagWorth
    if not (worth and worth.Text) then return end
    local shown = worth.Text()
    for _, child in ipairs({ window:GetChildren() }) do
        local text = child ~= window.note and child ~= window.brand and child.text
        if type(text) == "table" and text.GetText and text:GetText() == shown then
            worthBar, worthHeight = child, child:GetHeight()
            hooksecurefunc(text, "SetText", function(self) if On() then Paint(self) end end)
            return
        end
    end
end

-- The Bag Worth line is not in every NF release. It sits on the footer, so both make room for bigger text here.
local function WrapWorth(WorthBar)
    local Update = WorthBar.Update
    WorthBar.Update = function(window, bottom)
        local lift = On() and bottom > 0 and math.max(0, RISE + LineHeight() - FOOTER) or 0
        local height = Update(window, bottom + lift)
        if height > 0 then
            if not worthBar then FindWorth(window) end
            if worthBar then
                local room = On() and math.max(worthHeight, LineHeight() + WORTH_PAD) or worthHeight
                worthBar:SetHeight(room)
                if On() then Paint(worthBar.text) end
                height = room
            end
        end
        return height + lift
    end
end

local function Redraw(key)
    if not BagsOn() then return end
    if key == "bagTextColor" then ns.Bags.Themes.Repaint() else ns.Bags.Window.Refresh() end
end

local function Start()
    if not Bridge.Has("Bags") then return end
    if not Bridge.Has("Shared.Parts.FooterText", "Shared.Parts.HudFont", "Bags.Settings.Get", "Bags.Themes.Repaint",
        "Bags.Window.Refresh") then
        return Bridge.Missing(NAME)
    end
    hooksecurefunc(ns.Shared.Parts, "FooterText", Footer)
    if Bridge.Has("Bags.WorthBar.Update") then WrapWorth(ns.Bags.WorthBar) end
    Store.OnChange(Redraw)
end

local function Summary() return Store.Get("bagTextSize") .. " pt" end

local function Card()
    local page = Bridge.Page("Bags")
    if not page then return end
    page:Card({
        id = "bagText", name = NAME, order = 10, switch = "bagText", summary = Summary,
        switchWhy = function() if not BagsOn() then return BAGS_OFF end end,
        help = "Your own size and color for the gold and Bag Worth at the bottom of your bags.",
        rows = {
            { key = "bagTextSize", label = "Text Size", slider = SIZE_RANGE,
              help = "Used in place of NF's own Gold Size." },
            { key = "bagTextColor", label = "Text Color", colour = true },
        },
    })
end

Start()
Card()
