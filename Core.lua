-- The plugin's ElvUI module. Its settings live in ElvUI's profile under the folder name
-- (E.db[NAME]). The skin itself is Skin.lua and Browse.lua, started once ElvUI's Skins sees
-- LFG - How It Should Be loaded, and painted again when ElvUI's media or a setting change.

local NAME, ns = ... ---@type string, ElvUILFGSkinNamespace
local E, P = ElvUI[1], ElvUI[4]

ns.NAME = NAME
-- The folder of the addon this skins.
ns.LFG = "LFG - How It Should Be"
-- The icons and shadows the player has in ElvUI, Eltruism and WindTools.
ns.look = LibStub("LibElvLook-1.0")
-- Where the role and class icons come from: LibElvLook's sources (auto follows which module of
-- Eltruism or WindTools is on; unitframes is what the party frames show), and addon, LFG - How It
-- Should Be's own art.
ns.iconSources = { addon = "addon" }
for key, source in pairs(ns.look.sources) do
    ns.iconSources[key] = source
end

P[NAME] = {
    shadow = true,
    roleIcons = ns.iconSources.auto,
    classIcons = ns.iconSources.auto,
    windtoolsClassStyle = "flat",
}

local M = E:NewModule(NAME, "AceHook-3.0")

---The plugin's settings in the current profile.
---@return ElvUILFGSkinSettings
function ns.db()
    return E.db[NAME] --[[@as ElvUILFGSkinSettings]]
end

---Paints every skinned frame again with the current settings and ElvUI's media.
function ns.Update()
    ns.Skin.Refresh()
end

---After ElvUI read its media again. With a media type it is SharedMedia announcing a new font or
---texture, which changes nothing of ElvUI's own.
---@param _ table E
---@param mediaType string?
function M:MediaChanged(_, mediaType)
    if not mediaType then ns.Update() end
end

---Runs after ElvUI's own modules, its Skins among them. LFG - How It Should Be, an optional
---dependency, is loaded before the plugin if at all, so the skin starts here: ElvUI's addon
---callbacks do not run for an addon loaded already. Frames it made before then wait in Skin.lua.
function M:Initialize()
    LibStub("LibElvUIPlugin-1.0"):RegisterPlugin(NAME, ns.InsertOptions)
    self:SecureHook(E, "UpdateMedia", "MediaChanged")
    if _G.LFGEnhanced then
        ns.Skin.Start()
    else
        ns.Log("start", "LFG - How It Should Be", "not loaded")
    end
end

E:RegisterModule(M:GetName())
