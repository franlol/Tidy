-------------------------------------------------------------------------------
-- Tidy - Holders for the rest of Blizzard's bars
-- Pet bar, stance bar, totem bar, micro menu, bags, XP/reputation, extra
-- button, leave vehicle and queue status. Native and light: Blizzard's own buttons and
-- frames keep working as always (events, updates, clicks); Tidy only moves
-- them into its own frame ("holder"), which is moved, snapped, scaled and
-- selected exactly like the action bars (see Bars.lua).
--   * button groups (pet, stance, micro, bags): Tidy lays the buttons out
--     in rows with a padding
--   * single frames (XP, totems, extra, vehicle, queue): the frame sits in
--     the holder; when Blizzard re-anchors it, it is put back
-- Everything taken is remembered and given back when the bars are turned
-- off, without a reload.
-------------------------------------------------------------------------------

local _, ns = ...
local L = ns.L
local bars = ns.bars

ns.HOLDER_IDS = { "pet", "stance", "totem", "micro", "bags", "status", "extra", "vehicle", "queue" }
local NAMES = {
    pet = "Pet bar", stance = "Stance bar", totem = "Totem bar", micro = "Micro menu", bags = "Bags",
    status = "XP / reputation", extra = "Extra button", vehicle = "Leave vehicle", queue = "Queue status",
}
function ns.HolderName(id) return L[NAMES[id]] end

local function Names(prefix, n)
    local t = {}
    for i = 1, n do t[i] = prefix .. i end
    return t
end

local MICRO = MICRO_BUTTONS or {
    "CharacterMicroButton", "ProfessionMicroButton", "SpellbookMicroButton", "TalentMicroButton",
    "LegacyMicroButton", "QuestLogMicroButton", "SocialsMicroButton", "GuildMicroButton",
    "LFDMicroButton", "CollectionsMicroButton", "EJMicroButton", "StoreMicroButton",
    "MainMenuMicroButton", "HelpMicroButton",
}

-- How each holder is made
local HIDE_IN_VEHICLE = "[petbattle][overridebar][vehicleui][possessbar] hide; "
local DEFS = {
    -- emptiedFrame: Blizzard's bar the buttons leave; it takes the mouse
    -- (enableMouse, frame level 70), so empty it would catch the clicks and
    -- the hover of whatever is under it: mouse off meanwhile, on again after
    pet = { group = Names("PetActionButton", 10), secure = true, padding = 2, emptiedFrame = "PetActionBar",
        sample = "class", -- no pet ability icons are known without a pet: the class icon
        visibility = HIDE_IN_VEHICLE .. "[pet] show; hide" },
    stance = { group = Names("StanceButton", 10), secure = true, padding = 2, emptiedFrame = "StanceBar",
        sample = "stance", -- the forms of the class (CLASS_FORMS), else the class icon
        count = function() return GetNumShapeshiftForms and GetNumShapeshiftForms() or 0 end,
        visibility = HIDE_IN_VEHICLE .. "show" },
    -- emptied: art of the Blizzard frame the buttons leave ({ frame, key }):
    -- an empty box otherwise; invisible meanwhile, given back after
    micro = { group = MICRO, padding = 0, packShown = true,
        emptied = { { "MicroMenu", "BorderArt" }, { "MicroMenu", "BackgroundArt" } } },
    bags = { group = { "CharacterReagentBag0Slot", "CharacterBag3Slot", "CharacterBag2Slot",
        "CharacterBag1Slot", "CharacterBag0Slot", "MainMenuBarBackpackButton", "KeyRingButton" },
        padding = 2, packShown = true,
        emptied = { { "BagsBar", "BorderArt" }, { "BagsBar", "BackgroundArt" } } },
    -- Shaman totem bar: Blizzard's whole frame (call button, one slot per
    -- element with its totem menu, the three pages, recall button). It shows
    -- and hides itself and lays its buttons out on every update; the holder
    -- fits what is shown (fit), and the frame's own empty area takes no
    -- mouse meanwhile (emptiedFrame)
    totem = { frame = "MultiCastActionBarFrame", class = "SHAMAN", secure = true, sample = "totems",
        emptiedFrame = "MultiCastActionBarFrame", update = "MultiCastActionBarFrame_Update",
        fit = { "MultiCastSummonSpellButton", "MultiCastSlotButton1", "MultiCastSlotButton2",
            "MultiCastSlotButton3", "MultiCastSlotButton4", "MultiCastRecallSpellButton" },
        size = { 150, 36 }, visibility = HIDE_IN_VEHICLE .. "show" },
    status = { frame = "StatusTrackingBarManager", width = true, sample = "bar" },
    extra = { frame = ExtraAbilityContainer and "ExtraAbilityContainer" or "ExtraActionBarFrame", secure = true, size = { 128, 128 },
        sample = "Interface\\Icons\\INV_Misc_QuestionMark", sampleSize = 0.45 },
    vehicle = { frame = "MainMenuBarVehicleLeaveButton", size = { 32, 32 },
        sample = "Interface\\Vehicles\\UI-Vehicles-Button-Exit-Up", sampleFull = true },
    queue = { frame = "QueueStatusButton", size = { 32, 32 }, sample = "Interface\\Icons\\INV_Misc_Spyglass_02" },
}

function ns.HolderDefaults(id)
    local d = DEFS[id] or {}
    return ns.CommonBarDefaults({
        enabled = true,
        rows = 1,
        padding = d.padding or 0,
        scale = 1,
        alpha = 1,
        width = 571,        -- XP / reputation only
        oneBag = false,     -- bags only: just the backpack
        keyring = true,     -- bags only: the keyring button, if the game has one
        hideArt = false,    -- extra button only: no frame art around it
        -- pos: taken from where Blizzard has it the first time
    })
end

-- Bags: which buttons the options leave out (only backpack / no keyring)
local function BagLeftOut(c, b)
    if b == KeyRingButton then return not c.keyring end
    return c.oneBag and b ~= MainMenuBarBackpackButton
end

-------------------------------------------------------------------------------
-- Taking and giving back Blizzard regions
-------------------------------------------------------------------------------
local taken = {} -- region -> { parent, points }
local busy       -- true while Tidy itself moves things (hooks ignore it)

local function Points(r)
    local list = {}
    for i = 1, r:GetNumPoints() do list[i] = { r:GetPoint(i) } end
    return list
end

-- Edit Mode's frames are placed with their plain methods (Core), and
-- their fields are never written: a field written by an addon taints
-- Edit Mode when it reads it
local Clear, Point = ns.ClearPoints, ns.SetPointRaw

local function Take(r, parent)
    if not taken[r] then
        taken[r] = { parent = r:GetParent(), points = Points(r) }
    end
    if r:GetParent() ~= parent then r:SetParent(parent) end
end

-- Gives regions back in two steps: first every original position, then
-- every parent. Blizzard lays its bar out again as soon as a button gets
-- its parent back (micro menu), so all of them must already have a place.
local function GiveAll(list)
    for _, r in ipairs(list) do
        local o = taken[r]
        busy = true
        Clear(r)
        for _, p in ipairs(o.points) do pcall(Point, r, unpack(p)) end
        busy = nil
    end
    for _, r in ipairs(list) do
        local o = taken[r]
        taken[r] = nil
        busy = true
        r:SetParent(o.parent)
        busy = nil
    end
end

-- Where a region is now (UIParent units): left, top
local function TopLeft(r)
    local l, t = r:GetLeft(), r:GetTop()
    if not l then return end
    local k = r:GetEffectiveScale() / UIParent:GetEffectiveScale()
    return l * k, t * k
end

-------------------------------------------------------------------------------
-- Holders
-------------------------------------------------------------------------------
local holders = {} -- [id] = holder (also in ns.bars, for moving/snapping)

-- Holders are secure frames: in combat their size waits for combat to end
-- (what they hold is still placed right away)
local function SizeHolder(h, w, hh)
    ns.RunOOC("size" .. h.id, function() h:SetSize(w, hh) end)
end

local function GroupButtons(def)
    local list = {}
    for _, name in ipairs(def.group) do
        local b = _G[name]
        if b then list[#list + 1] = b end
    end
    return list
end

local function Content(def)
    return def.frame and _G[def.frame]
end

local function Exists(id)
    local def = DEFS[id]
    if def.class and select(2, UnitClass("player")) ~= def.class then return false end
    if def.group then return #GroupButtons(def) > 0 end
    return Content(def) ~= nil
end

-------------------------------------------------------------------------------
-- Samples: while unlocked, a faded example of what a bar can show, where it
-- shows nothing now (pet bar without a pet, no forms, no extra button...).
-- Drawn on the mover, so they only exist while unlocked.
-------------------------------------------------------------------------------
local SAMPLE_ALPHA = 0.45

local CROP = { 0.08, 0.92, 0.08, 0.92 }
local FULL = { 0, 1, 0, 1 }
-- last resort for any class / any missing icon (exists in every client)
local QUESTION = { tex = "Interface\\Icons\\INV_Misc_QuestionMark", coords = CROP }

-- Stance / form spells of each class on this client. Their icons are asked
-- to the game: a spell the client lacks just gives no icon.
local CLASS_FORMS = {
    WARRIOR = { 2457, 71, 2458 },          -- battle, defensive, berserker stance
    DRUID = { 5487, 768, 24858 },          -- bear, cat, moonkin form
    ROGUE = { 1784 },                      -- stealth
    PRIEST = { 15473 },                    -- shadowform
}

local function SpellIcon(id)
    -- (protected: an id the client does not know must never error)
    local ok, tex
    if C_Spell and C_Spell.GetSpellTexture then ok, tex = pcall(C_Spell.GetSpellTexture, id) end
    if not (ok and tex) and GetSpellTexture then ok, tex = pcall(GetSpellTexture, id) end
    return ok and tex and { tex = tex, coords = CROP } or nil
end

-- The class icon (character creation art), or the question mark
local function ClassIcon()
    local _, class = UnitClass("player")
    local c = CLASS_ICON_TCOORDS and class and CLASS_ICON_TCOORDS[class]
    if c then
        return { tex = "Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes", coords = { c[1], c[2], c[3], c[4] } }
    end
    return QUESTION
end

-- Blizzard's empty totem slots (earth, fire, water, air: its order on the
-- bar), from its own totem bar art
local TOTEM_ART = "Interface\\Buttons\\UI-TotemBar"
local TOTEM_SLOTS = {
    { 66 / 128, 96 / 128, 3 / 256, 33 / 256 },
    { 67 / 128, 97 / 128, 100 / 256, 130 / 256 },
    { 39 / 128, 69 / 128, 209 / 256, 239 / 256 },
    { 66 / 128, 96 / 128, 36 / 256, 66 / 256 },
}
-- Blizzard's totem bar measures: button size, gap, and its edge
local TOTEM_BUTTON, TOTEM_GAP, TOTEM_EDGE = 30, 8, 3

-- What a bar's samples show: a list of { tex, coords } (or "bar")
local function SampleSources(def)
    if def.sample == "bar" then return { "bar" } end
    if def.sample == "totems" then
        local list = {}
        for i, c in ipairs(TOTEM_SLOTS) do list[i] = { tex = TOTEM_ART, coords = c } end
        return list
    end
    if def.sample == "stance" then
        -- the forms the class has (learned or not yet), else the class icon
        local list = {}
        local _, class = UnitClass("player")
        for _, id in ipairs(CLASS_FORMS[class] or {}) do
            local icon = SpellIcon(id)
            if icon then list[#list + 1] = icon end
        end
        if #list == 0 then list[1] = ClassIcon() end
        return list
    end
    if def.sample == "class" then return { ClassIcon() } end
    return { { tex = def.sample, coords = def.sampleFull and FULL or CROP } }
end

local function Sample(h, i, src)
    h.samples = h.samples or {}
    local t = h.samples[i]
    if not t then
        t = h.mover:CreateTexture(nil, "ARTWORK")
        h.samples[i] = t
    end
    t:ClearAllPoints()
    if src == "bar" then
        t:SetColorTexture(0.58, 0.3, 0.9, 1) -- an XP bar
    else
        t:SetTexture(src.tex)
        t:SetTexCoord(unpack(src.coords))
    end
    t:SetAlpha(SAMPLE_ALPHA)
    t:Show()
    return t
end

local function HideSamples(h, from)
    for i = from, #(h.samples or {}) do h.samples[i]:Hide() end
end

-- Buttons in rows: cell = biggest button, each one centered in its cell
local function LayoutGroup(h, c, def)
    local list = GroupButtons(def)
    local shown = {}
    local count = def.count and def.count() or #list
    for i, b in ipairs(list) do
        -- bags left out by the options: invisible and not clickable (not
        -- hidden: Blizzard shows them again); they take no place
        local out = h.id == "bags" and BagLeftOut(c, b)
        if h.id == "bags" then
            busy = true
            b:SetAlpha(out and 0 or 1)
            if out then
                b:EnableMouse(false)
                b:ClearAllPoints()
                b:SetPoint("TOPLEFT", h, "TOPLEFT")
            end
            busy = nil
        end
        if not out and i <= count and (not def.packShown or b:IsShown()) then shown[#shown + 1] = b end
    end
    local cw, ch = 1, 1
    for _, b in ipairs(shown) do
        local w, hh = b:GetSize()
        cw, ch = math.max(cw, w), math.max(ch, hh)
    end
    local n = math.max(1, #shown)
    local rows = math.max(1, math.min(n, c.rows))
    local cols = math.ceil(n / rows)
    local pad = c.padding
    busy = true
    -- slots the class does not use (stance bar has 10, a warrior uses 3):
    -- kept inside the holder and hidden, so none floats on its own
    -- (the ones the class has are shown: they may have been hidden while
    -- the game still said 0 forms, at login)
    if def.count then
        for i, b in ipairs(list) do
            if i > count then
                b:ClearAllPoints()
                b:SetPoint("TOPLEFT", h, "TOPLEFT")
                b:Hide()
            elseif not b:IsShown() then
                b:Show()
            end
        end
    end
    local totalW, totalH
    if rows == 1 or cols == 1 then
        -- one row / one column: each button by its own size, so the padding
        -- is the real gap (the key ring is narrower than the bags)
        local across = rows == 1
        local reverse = (across and c.growH == "LEFT") or (not across and c.growV == "UP")
        local pos = 0
        for k = 1, #shown do
            local b = shown[reverse and (#shown - k + 1) or k]
            b:EnableMouse(not c.clickThrough)
            b:ClearAllPoints()
            if across then
                b:SetPoint("LEFT", h, "TOPLEFT", pos, -ch / 2)
                pos = pos + b:GetWidth() + pad
            else
                b:SetPoint("TOP", h, "TOPLEFT", cw / 2, -pos)
                pos = pos + b:GetHeight() + pad
            end
        end
        pos = math.max(0, pos - pad)
        if across then totalW, totalH = pos, ch else totalW, totalH = cw, pos end
    else
        -- grid: equal cells, so the columns line up
        for i, b in ipairs(shown) do
            local r, col = math.floor((i - 1) / cols), (i - 1) % cols
            if c.growH == "LEFT" then col = cols - 1 - col end
            if c.growV == "UP" then r = rows - 1 - r end
            b:EnableMouse(not c.clickThrough)
            b:ClearAllPoints()
            b:SetPoint("CENTER", h, "TOPLEFT", col * (cw + pad) + cw / 2, -r * (ch + pad) - ch / 2)
        end
        totalW, totalH = cols * cw + (cols - 1) * pad, rows * ch + (rows - 1) * pad
    end
    busy = nil
    -- nothing to show (no forms yet, no pet...): a box the size of a button
    -- row, so the bar can still be seen and moved while unlocked
    local empty = #shown == 0
    h.label = ns.HolderName(h.id)
    h.mover.text:SetText(h.label)
    local sources = def.sample and SampleSources(def) or {}
    local n = 0
    if empty then
        -- nothing to show: as many slots as samples (one per form of the
        -- class, or one), laid out like real buttons (rows, padding, fill)
        local w, hh = 30, 30
        if list[1] then w, hh = list[1]:GetSize() end
        local k = math.max(1, #sources)
        local srows = math.max(1, math.min(k, c.rows))
        local scols = math.ceil(k / srows)
        for i = 1, #sources do
            local r, col = math.floor((i - 1) / scols), (i - 1) % scols
            if c.growH == "LEFT" then col = scols - 1 - col end
            if c.growV == "UP" then r = srows - 1 - r end
            local t = Sample(h, i, sources[i])
            t:SetSize(w, hh)
            t:SetPoint("TOPLEFT", h, "TOPLEFT", col * (w + pad), -r * (hh + pad))
        end
        n = #sources
        SizeHolder(h, math.max(1, scols * w + (scols - 1) * pad), math.max(1, srows * hh + (srows - 1) * pad))
    else
        SizeHolder(h, math.max(1, totalW), math.max(1, totalH))
        -- samples on the slots that show nothing now (pet bar without a pet)
        if #sources > 0 then
            for _, b in ipairs(shown) do
                if not b:IsShown() then
                    n = n + 1
                    Sample(h, n, sources[(n - 1) % #sources + 1]):SetAllPoints(b)
                end
            end
        end
    end
    HideSamples(h, n + 1)
    -- buttons (or samples) laid out, for the options' fill controls
    h.count = empty and math.max(1, #sources) or #shown
end

-- Width of Blizzard's XP bar as it is drawn: its main bar, or else the
-- widest visible piece inside the manager
local function StatusWidth(f)
    local main = f.MainStatusTrackingBarContainer
    local w = main and main:GetWidth()
    if not w or w < 50 then
        w = 0
        for _, child in ipairs({ f:GetChildren() }) do
            if child:IsShown() then w = math.max(w, child:GetWidth() or 0) end
        end
    end
    return w >= 50 and math.floor(w + 0.5) or nil
end

-- Each bar inside a container (XP, reputation...) has its own fixed size:
-- they are resized too, and the segment marks redrawn
local function ResizeContainer(container, width)
    if not container then return end
    local adjust = STATUS_BAR_SIZE_ADJUSTMENT or 6
    local bw, bh = width - adjust, container:GetHeight() - adjust
    for _, bar in ipairs(container.bars or {}) do
        pcall(bar.SetSize, bar, bw, bh)
        if bar.StatusBar then pcall(bar.StatusBar.SetSize, bar.StatusBar, bw, bh) end
        -- parts Blizzard sizes from the bar's width when it redraws it (the
        -- blue rested XP, the tick): redrawn at the new width
        if type(bar.Update) == "function" then pcall(bar.Update, bar) end
    end
    container:SetWidth(width)
    if container.UpdateDividers and container.GetExpectedSegments then
        pcall(function() container:UpdateDividers(container:GetExpectedSegments()) end)
    end
end

-- XP / reputation: the two Blizzard containers stacked, as wide as chosen
local function LayoutStatus(h, c, f)
    local main, second = f.MainStatusTrackingBarContainer, f.SecondaryStatusTrackingBarContainer
    local height = 14
    -- Blizzard's own sizes (the frame, both containers, every bar inside),
    -- read before Tidy changes anything, to give them back exactly
    if not h.origSizes then
        local sizes = {}
        local function Remember(r)
            if r and r.GetSize and not sizes[r] then sizes[r] = { r:GetSize() } end
        end
        Remember(f)
        for _, container in ipairs({ main or false, second or false }) do
            if container then
                Remember(container)
                for _, bar in ipairs(container.bars or {}) do
                    Remember(bar)
                    Remember(bar.StatusBar)
                end
            end
        end
        h.origSizes = sizes
    end
    -- the first time, the box takes the real width of Blizzard's XP bar
    if not c.widthTaken then
        c.widthTaken = true
        c.width = StatusWidth(f) or c.width
    end
    busy = true
    Clear(f)
    Point(f, "BOTTOMLEFT", h, "BOTTOMLEFT")
    Point(f, "BOTTOMRIGHT", h, "BOTTOMRIGHT")
    if main and second then
        for _, bar in ipairs({ main, second }) do
            Take(bar, f)
            bar:SetClampedToScreen(false)
        end
        Clear(main)
        Point(main, "BOTTOMLEFT", f, "BOTTOMLEFT")
        Point(main, "BOTTOMRIGHT", f, "BOTTOMRIGHT")
        Clear(second)
        Point(second, "BOTTOMLEFT", main, "TOPLEFT", 0, -6)
        Point(second, "BOTTOMRIGHT", main, "TOPRIGHT", 0, -6)
        height = math.max(14, (main:GetHeight() or 0) + (second:GetHeight() or 0) - 6)
        f:SetWidth(c.width)
        ResizeContainer(main, c.width)
        ResizeContainer(second, c.width)
    end
    busy = nil
    SizeHolder(h, c.width, height)
end

-- Extra button / zone ability: the decorative frame around the button
-- (by alpha: Blizzard shows and hides it on every update)
function ns.ExtraArt(show)
    local a = show and 1 or 0
    local eb = ExtraActionBarFrame and ExtraActionBarFrame.button
    if eb and eb.style then eb.style:SetAlpha(a) end
    if ZoneAbilityFrame and ZoneAbilityFrame.Style then ZoneAbilityFrame.Style:SetAlpha(a) end
end

local function LayoutFrame(h, c, def, f)
    -- the box is the frame's real size; the fixed size only when the game
    -- gives none yet (frame never shown)
    local w, hh = f:GetSize()
    if (not w or w < 2 or not hh or hh < 2) and def.size then
        w, hh = def.size[1], def.size[2]
    end
    busy = true
    Clear(f)
    Point(f, "CENTER", h, "CENTER")
    busy = nil
    SizeHolder(h, math.max(1, w or 1), math.max(1, hh or 1))
end

-- A frame bigger than what it shows (totem bar: 230 px wide whatever
-- the number of slots): the holder takes the size of the parts shown
-- (def.fit) plus Blizzard's edge, and the frame is placed so they sit
-- inside it. Nothing shown yet: the fixed size.
local function LayoutFit(h, def, f)
    busy = true
    Clear(f)
    Point(f, "BOTTOMLEFT", h, "BOTTOMLEFT")
    busy = nil
    local fl, fb = f:GetLeft(), f:GetBottom()
    local l, r, b, t
    if f:IsShown() and fl and fb then
        for _, name in ipairs(def.fit) do
            local p = _G[name]
            local pl = p and p:IsShown() and p:GetLeft()
            if pl then
                local pr, pb, pt = p:GetRight() - fl, p:GetBottom() - fb, p:GetTop() - fb
                pl = pl - fl
                l, r = l and math.min(l, pl) or pl, r and math.max(r, pr) or pr
                b, t = b and math.min(b, pb) or pb, t and math.max(t, pt) or pt
            end
        end
    end
    -- the frame's units in the holder's (Blizzard may scale its frame)
    local k = f:GetScale() or 1
    if l then
        busy = true
        Clear(f)
        Point(f, "BOTTOMLEFT", h, "BOTTOMLEFT", TOTEM_EDGE - l, TOTEM_EDGE - b)
        busy = nil
        SizeHolder(h, (r - l + 2 * TOTEM_EDGE) * k, (t - b + 2 * TOTEM_EDGE) * k)
    else
        SizeHolder(h, def.size[1], def.size[2])
    end
end

-- Totem bar sample: Blizzard's four empty element slots, in its own layout
local function TotemSamples(h, def)
    for i, src in ipairs(SampleSources(def)) do
        local t = Sample(h, i, src)
        t:SetSize(TOTEM_BUTTON, TOTEM_BUTTON)
        t:SetPoint("LEFT", h, "LEFT", TOTEM_EDGE + (i - 1) * (TOTEM_BUTTON + TOTEM_GAP), 0)
    end
    return #TOTEM_SLOTS
end

-- Keeps a piece of Blizzard art invisible while the holder is active, even
-- if Blizzard shows it again (its layout does); hooked once
local artHooked = {}
local function HideArt(art, id)
    if not artHooked[art] then
        artHooked[art] = true
        local function Keep(self)
            if busy or not (holders[id] and holders[id].active) then return end
            busy = true
            self:SetAlpha(0)
            busy = nil
        end
        hooksecurefunc(art, "Show", Keep)
        hooksecurefunc(art, "SetAlpha", Keep)
        if art.SetShown then hooksecurefunc(art, "SetShown", Keep) end
    end
    busy = true
    art:SetAlpha(0)
    busy = nil
end

-- (a frame with protected buttons in it: only out of combat)
local function EmptiedMouse(def, on)
    local f = def.emptiedFrame and _G[def.emptiedFrame]
    if f and not InCombatLockdown() and f:IsMouseEnabled() ~= on then f:EnableMouse(on) end
end

local function Layout(id)
    local h, def = holders[id], DEFS[id]
    if not h or not h.active then return end
    local c = ns.BarConfig(id)
    -- in a vehicle / pet battle Blizzard shows the micro buttons on its own
    -- bar: leave them there, they come back by themselves (SetParent hook)
    if id == "micro" and ((OverrideActionBar and OverrideActionBar:IsShown())
        or (PetBattleFrame and PetBattleFrame:IsShown())) then return end
    if def.group then
        for _, b in ipairs(GroupButtons(def)) do Take(b, h) end
        LayoutGroup(h, c, def)
        -- Blizzard's frames the buttons came from are left empty: their
        -- art (micro menu background and border) would be an empty box
        for _, e in ipairs(def.emptied or {}) do
            local art = _G[e[1]] and _G[e[1]][e[2]]
            if art then HideArt(art, id) end
        end
        EmptiedMouse(def, false)
    else
        local f = Content(def)
        Take(f, h)
        -- Blizzard's manager of bottom frames must leave it alone
        local mgr = UIParentBottomManagedFrameContainer
        if mgr and mgr.showingFrames then mgr.showingFrames[f] = nil end
        if def.width then
            LayoutStatus(h, c, f)
        elseif def.fit then
            LayoutFit(h, def, f)
        else
            LayoutFrame(h, c, def, f)
        end
        EmptiedMouse(def, false)
        if id == "extra" then ns.ExtraArt(not c.hideArt) end
        -- a sample when the frame shows nothing now
        if def.sample == "totems" and not f:IsShown() then
            HideSamples(h, TotemSamples(h, def) + 1)
        elseif def.sample and not f:IsShown() then
            local t = Sample(h, 1, SampleSources(def)[1])
            local k = def.sampleSize
            if k then
                local s = math.min(h:GetWidth(), h:GetHeight()) * k
                t:SetSize(s, s)
                t:SetPoint("CENTER", h, "CENTER")
            else
                t:SetAllPoints(h)
            end
            -- extra button: Blizzard's own frame art around it, read from the
            -- game (unless "Hide the artwork"); none if the game has none
            local shown = 1
            local style = id == "extra" and ExtraActionBarFrame and ExtraActionBarFrame.button
                and ExtraActionBarFrame.button.style
            if style and not c.hideArt and style:GetWidth() > 1 then
                local atlas = style.GetAtlas and style:GetAtlas()
                local tex = not atlas and style:GetTexture()
                if atlas or tex then
                    local a = Sample(h, 2, QUESTION)
                    if atlas then a:SetAtlas(atlas) else a:SetTexture(tex) a:SetTexCoord(style:GetTexCoord()) end
                    a:SetSize(style:GetWidth(), style:GetHeight())
                    a:SetPoint("CENTER", h, "CENTER")
                    a:SetDrawLayer("OVERLAY")
                    shown = 2
                end
            end
            HideSamples(h, shown + 1)
        else
            HideSamples(h, 1)
        end
    end
    h.mover:SetShown(not ns.P.bars.locked and c.enabled)
end

-- Blizzard moved something of ours: put it back (after combat if secure)
local function Relayout(id)
    if busy then return end
    local h = holders[id]
    if not h or not h.active then return end
    if DEFS[id].secure then ns.RunOOC("relayout" .. id, function() Layout(id) end) else Layout(id) end
end

-- Hooks: installed once, they only act while the holder is active
local function Hook(id)
    local def = DEFS[id]
    local function Again() Relayout(id) end
    local function HookMethod(obj, m) if obj and type(obj[m]) == "function" then hooksecurefunc(obj, m, Again) end end
    if def.group then
        for _, b in ipairs(GroupButtons(def)) do
            hooksecurefunc(b, "SetPoint", Again)
            if def.packShown or def.sample then -- (samples follow what is shown)
                b:HookScript("OnShow", Again)
                b:HookScript("OnHide", Again)
            end
            -- micro buttons go to the vehicle / pet battle bar and come back
            -- through SetParent: take them again only when they come back
            if id == "micro" then
                hooksecurefunc(b, "SetParent", function(_, parent)
                    if busy or not (holders.micro and holders.micro.active) then return end
                    if parent == MicroMenu or parent == MicroMenuContainer or parent == UIParent then Again() end
                end)
            end
        end
        if id == "stance" then
            local ev = CreateFrame("Frame")
            ev:RegisterEvent("UPDATE_SHAPESHIFT_FORMS")
            ev:SetScript("OnEvent", Again)
        end
        if id == "micro" and type(UpdateMicroButtons) == "function" then hooksecurefunc("UpdateMicroButtons", Again) end
        if id == "bags" then HookMethod(BagsBar, "Layout") end
    else
        -- no SetPoint hook here (it would be a raw field, mixed up with
        -- Edit Mode's overrides): the places where Blizzard re-anchors
        local f = Content(def)
        if def.sample then
            f:HookScript("OnShow", Again)
            f:HookScript("OnHide", Again)
        end
        HookMethod(f, "ApplySystemAnchor")
        HookMethod(f, "UpdatePosition")
        HookMethod(f, "Update")
        HookMethod(f, "UpdateBarsShown") -- XP bar: Blizzard redraws its bars at their own size
        -- totem bar: Blizzard lays its buttons out again (totems learned,
        -- page changed): the holder fits them again
        if def.update and type(_G[def.update]) == "function" then hooksecurefunc(def.update, Again) end
        HookMethod(EditModeManagerFrame, "UpdateBottomActionBarPositions")
        HookMethod(UIParentBottomManagedFrameContainer, "Layout")
        if type(UIParent_ManageFramePositions) == "function" then
            hooksecurefunc("UIParent_ManageFramePositions", Again)
        end
    end
end

local function CreateHolder(id)
    local h = CreateFrame("Frame", "TidyHolder_" .. id, UIParent, "SecureHandlerStateTemplate")
    h.id, h.kind, h.label = id, "holder", ns.HolderName(id)
    h:SetMovable(true)
    h:SetClampedToScreen(true)
    h.buttons = {}
    ns.CreateMover(h)
    -- the totem menus open above the bar: it stays shown while one is open
    -- or under the mouse
    if id == "totem" then
        h.keepShown = function()
            local menu, open = MultiCastFlyoutFrame, MultiCastFlyoutFrameOpenButton
            return (menu and menu:IsVisible()) or (open and open:IsVisible() and open:IsMouseOver()) or false
        end
    end
    holders[id] = h
    bars[id] = h
    Hook(id)
    return h
end

-- Where each holder starts when Blizzard's own place cannot be read (no pet,
-- no forms, nothing shown yet): near the action bars, all on screen. The
-- top left corner of the holder, from a point of the screen.
local DEFAULT_POS = {
    pet = { point = "BOTTOM", x = 10, y = 245 },
    stance = { point = "BOTTOM", x = -281, y = 245 },
    totem = { point = "BOTTOM", x = -281, y = 290 },
    micro = { point = "BOTTOMRIGHT", x = -340, y = 46 },
    bags = { point = "BOTTOMRIGHT", x = -230, y = 92 },
    status = { point = "BOTTOM", x = -285, y = 14 },
    extra = { point = "BOTTOM", x = -64, y = 400 },
    vehicle = { point = "BOTTOM", x = 300, y = 110 },
    queue = { point = "BOTTOMRIGHT", x = -60, y = 150 },
}

-- Blizzard's own place, from the buttons / frame that are really on screen
-- (hidden or unused buttons may have no place or a wrong one)
local function CapturePosition(id, c)
    if c.pos then return end
    local def = DEFS[id]
    local regions = {}
    if def.group then
        local count = def.count and def.count() or math.huge
        for i, b in ipairs(GroupButtons(def)) do
            if i <= count and b:IsVisible() then regions[#regions + 1] = b end
        end
    elseif Content(def):IsVisible() then
        regions[1] = Content(def)
    end
    local left, top
    for _, r in ipairs(regions) do
        local l, t = TopLeft(r)
        if l then
            left = left and math.min(left, l) or l
            top = top and math.max(top, t) or t
        end
    end
    -- must be well inside the screen to be trusted
    local sw, sh = UIParent:GetWidth(), UIParent:GetHeight()
    if left and left >= 0 and left < sw - 20 and top > 0 and top <= sh then
        c.pos = { point = "BOTTOMLEFT", x = left, y = top }
    else
        c.pos = ns.Copy(DEFAULT_POS[id])
    end
end

function ns.HolderDefaultPos(id)
    return DEFAULT_POS[id] and ns.Copy(DEFAULT_POS[id])
end

-- Applies one holder (out of combat)
function ns.ApplyHolder(id)
    if not Exists(id) then return end
    ns.RunOOC("holder" .. id, function()
        local c = ns.BarConfig(id)
        local h = holders[id]
        -- "Show this bar" off: the bar stays with Tidy, hidden (like an
        -- action bar). Blizzard only gets it back when Tidy's bars are off.
        CapturePosition(id, c)
        h = h or CreateHolder(id)
        h.active = true
        ns.PlaceBar(h, c)
        h:SetAlpha(c.alpha)
        Layout(id)
        -- Blizzard's bag dividers follow its own layout, not the holder's
        if id == "bags" and ns.BagDividers then ns.BagDividers() end
        -- the user's hide conditions first, then the bar's own (pet: only
        -- with a pet...); unlocked: always visible, to move it
        local vis = "show"
        if not c.enabled then
            vis = "hide"
        elseif ns.P.bars.locked then
            vis = ns.VisibilityDriver(c, DEFS[id].visibility)
        end
        RegisterStateDriver(h, "visibility", vis)
        h.mover:SetShown(c.enabled and not ns.P.bars.locked)
        ns.SetFade(h, c)
    end)
end

-- Gives everything of one holder back to Blizzard
function ns.ReleaseHolder(id)
    local h = holders[id]
    if not h or not h.active then return end
    h.active = nil
    UnregisterStateDriver(h, "visibility")
    ns.SetFade(h, { fade = false, alpha = 1 })
    -- give back while the holder is still shown (positions stay readable),
    -- in Blizzard's order for button groups; hide it after
    local list = {}
    local def = DEFS[id]
    if def.group then
        for _, b in ipairs(GroupButtons(def)) do
            if taken[b] then list[#list + 1] = b end
        end
    end
    for r in pairs(taken) do
        local p = r:GetParent()
        if not tContains(list, r) and (p == h or (id == "status" and p == Content(DEFS.status))) then
            list[#list + 1] = r
        end
    end
    -- what Tidy changed on the buttons themselves (left-out bags, click-
    -- through, extra button art) goes back to normal
    if def.group then
        for _, b in ipairs(list) do
            if b:GetObjectType() ~= "Texture" then
                b:SetAlpha(1)
                b:EnableMouse(true)
            end
        end
    end
    if id == "extra" then ns.ExtraArt(true) end
    GiveAll(list)
    -- the XP bar: every size exactly as Blizzard had it
    if id == "status" and h.origSizes then
        for r, s in pairs(h.origSizes) do pcall(r.SetSize, r, s[1], s[2]) end
        h.origSizes = nil
    end
    h:Hide()
    for _, e in ipairs(def.emptied or {}) do
        local art = _G[e[1]] and _G[e[1]][e[2]]
        if art then art:SetAlpha(1) end
    end
    EmptiedMouse(def, true)
    -- Blizzard's own layout code (Edit Mode, bar layouts) is not called
    -- from here: run by Tidy it would leave Edit Mode tainted. The frames
    -- already have their own points back.
end

-- Whether Tidy's bag holder lays the bags out now
function ns.BagsHeld()
    return holders.bags and holders.bags.active and true or false
end

function ns.ReleaseHolders()
    for _, id in ipairs(ns.HOLDER_IDS) do ns.ReleaseHolder(id) end
end

-- Buttons a group holder lays out now (nil before its first layout)
function ns.HolderCount(id)
    local h = holders[id]
    return h and h.count
end

-- Holders that exist in this game version (for the options)
function ns.HolderIDs()
    local list = {}
    for _, id in ipairs(ns.HOLDER_IDS) do
        if Exists(id) then list[#list + 1] = id end
    end
    return list
end
