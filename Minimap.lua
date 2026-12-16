-------------------------------------------------------------------------------
-- Tidy - Minimap button (LibFlatyUI's, on LibDBIcon): click opens the
-- options, right click locks / unlocks the bars, drag moves it around the
-- minimap (saved for the whole account)
-------------------------------------------------------------------------------

local ADDON, ns = ...
local L = ns.L

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_LOGIN")
    ns.minimapButton = ns.UI.MinimapButton({
        name = ADDON, version = ns.version,
        icon = "Interface\\AddOns\\Tidy\\Media\\IconRound",
        db = ns.db.minimap,
        onClick = ns.ToggleOptions,
        rightClick = { L["Lock / unlock bars"], function()
            if ns.SetBarsLocked and ns.barsActive then ns.SetBarsLocked(not ns.P.bars.locked) end
        end },
        info = function() return { { L["Profile"], ns.profileName } } end,
    })
end)
