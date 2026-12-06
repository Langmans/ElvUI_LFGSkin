-- The shadows of the ElvUI edits: Eltruism's or WindTools' round a frame, as that edit puts one
-- round the frames it skins, only while that edit's own shadow option is on.

local _, ns = ... ---@type string, ElvUILFGSkinNamespace
local E = ElvUI[1]

local Shadow = {}
ns.Shadow = Shadow

-- The shadow variants: the ElvUI edit whose shadows the panels get.
Shadow.variants = { eltruism = "eltruism", windtools = "windtools" }

---Whether Eltruism or WindTools is loaded, whatever its own options say.
---@return boolean
function Shadow.AddonLoaded()
    return _G.ElvUI_EltreumUI ~= nil or _G.WindTools ~= nil
end

---The shadow variant in use: Eltruism's when it is loaded with its shadows on, else WindTools'
---when it is loaded with its skins and its shadows on, else none.
---@return string? variant one of Shadow.variants
function Shadow.Variant()
    if _G.ElvUI_EltreumUI then
        ---@type EltruismShadowSettings
        local shadow = E.db.ElvUI_EltreumUI.skins.shadow
        if shadow.enable then return Shadow.variants.eltruism end
    end
    if _G.WindTools then
        ---@type WindToolsSkinSettings
        local skins = E.private.WT.skins
        if skins.enable and skins.shadow then return Shadow.variants.windtools end
    end
    return nil
end

---Shows a frame's shadow when the switch is on and a variant is in use, made the first time as
---that variant makes one; hides it otherwise. A shadow once made stays in its variant's look.
---@param frame table
function Shadow.Update(frame)
    local variant = ns.db().shadow and Shadow.Variant()
    if not variant then
        if frame.shadow then frame.shadow:Hide() end
        return
    end
    if not frame.shadow then
        if variant == Shadow.variants.eltruism then
            local eltruism = _G.ElvUI_EltreumUI --[[@as EltruismAddon]]
            frame:CreateShadow(E.db.ElvUI_EltreumUI.skins.shadow.length)
            eltruism:ShadowColor(frame.shadow)
        else
            local windTools = _G.WindTools --[[@as WindToolsGlobal]]
            windTools[1].Modules.Skins:CreateShadow(frame)
        end
    end
    frame.shadow:Show()
end
