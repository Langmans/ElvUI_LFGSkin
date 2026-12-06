-- The role and class icons: LFG - How It Should Be paints every role glyph and class icon through
-- its Appearance (SetRoleGlyph, SetClassIcon); wrapped, those paint ElvUI's, Eltruism's or
-- WindTools' art instead, and the addon's own where the source has none. Until ElvUI's skins are
-- up the addon's own art stays, as the settings are not read yet.

local _, ns = ... ---@type string, ElvUILFGSkinNamespace
local E = ElvUI[1]

local Icons = {}
ns.Icons = Icons

local sources = ns.iconSources
-- The addon's role icon names, as Blizzard's role tokens.
local roles = { tank = "TANK", heal = "HEALER", dps = "DAMAGER" }
-- ElvUI's role textures (E.Media.Textures) by role token.
local elvuiRoles = { TANK = "Tank", HEALER = "Healer", DAMAGER = "DPS" }
-- WindTools' role packs drawn from its one sheet of role icons. Spec needs a spec, which the
-- listings do not have, so it takes the sheet as WindTools does without one.
local windtoolsSheets = { SQUARE = true, SPEC = true }

---Where the role icons come from now: Automatic as WindTools' with WindTools loaded, else
---ElvUI's; WindTools' falls back to ElvUI's without WindTools.
---@return string source one of ns.iconSources
local function roleSource()
    local source = ns.db().roleIcons
    if source == sources.auto then return _G.WindTools and sources.windtools or sources.elvui end
    if source == sources.windtools and not _G.WindTools then return sources.elvui end
    return source
end

---Where the class icons come from now: Automatic as Eltruism's, else WindTools', else the addon's;
---an edit that is not loaded falls back to the addon's.
---@return string source one of ns.iconSources
local function classSource()
    local source = ns.db().classIcons
    if source == sources.auto then
        return _G.ElvUI_EltreumUI and sources.eltruism or _G.WindTools and sources.windtools or sources.addon
    end
    if source == sources.eltruism and not _G.ElvUI_EltreumUI then return sources.addon end
    if source == sources.windtools and not _G.WindTools then return sources.addon end
    return source
end

---Paints a role icon from the source picked. False when the addon's own art is wanted: before
---ElvUI's skins are up, with the addon picked, or for an icon that is not a role.
---@param texture Texture
---@param icon string the addon's role icon name: tank, heal or dps
---@return boolean painted
function Icons.Role(texture, icon)
    local role = roles[icon]
    if not role or not ns.Skin.ready then return false end
    local source = roleSource()
    if source == sources.addon then return false end
    if source == sources.windtools then
        local windTools = _G.WindTools --[[@as WindToolsGlobal]]
        local W, F = windTools[1], windTools[2]
        local pack = E.private.WT.misc.lfgList.icon.pack --[[@as string]]
        if windtoolsSheets[pack] then
            texture:SetTexture(W.Media.Textures.ROLES)
            texture:SetTexCoord(F.GetRoleTexCoord(role))
            return true
        end
        texture:SetTexture(W.Media.RoleIcons[pack][role])
    else
        texture:SetTexture(E.Media.Textures[elvuiRoles[role]])
    end
    texture:SetTexCoord(0, 1, 0, 1)
    return true
end

---Paints a class icon from the source picked. False when the addon's own art is wanted: before
---ElvUI's skins are up, with the addon picked, or for a class or style the source lacks.
---@param texture Texture
---@param class string a class token, WARRIOR
---@return boolean painted
function Icons.Class(texture, class)
    if not ns.Skin.ready then return false end
    local source = classSource()
    if source == sources.eltruism then
        local classIcons = (_G.ElvUI_EltreumUI --[[@as EltruismAddon]]).ClassIcons
        local style = E.db.ElvUI_EltreumUI.unitframes.portraits.general.classiconstyle --[[@as string]]
        local icons = classIcons.mMT[style] or classIcons.Custom[style]
        if not icons then return false end
        local shared = classIcons.data[class]
        local coords = icons.texCoords and icons.texCoords[class] or shared and shared.texCoords
        if not coords then return false end
        texture:SetTexture(icons.texture)
        texture:SetTexCoord(unpack(coords))
        return true
    elseif source == sources.windtools then
        local windTools = _G.WindTools --[[@as WindToolsGlobal]]
        local path = windTools[2].GetClassIconWithStyle(class, ns.db().windtoolsClassStyle)
        if not path then return false end
        texture:SetTexture(path)
        texture:SetTexCoord(0, 1, 0, 1)
        return true
    end
    return false
end

---Wraps the addon's Appearance so its role glyphs and class icons come from Icons. A role
---texture keeps its icon name (lfgsRole), so the browser can paint it again on a setting change.
---@param appearance LFGEnhancedAppearance
---@param readable fun(value: unknown, kind: string): unknown the addon's Filters.Readable
function Icons.Wrap(appearance, readable)
    local setRole, setClass = appearance.SetRoleGlyph, appearance.SetClassIcon
    ---@param texture Texture
    ---@param icon string
    ---@param isGroup boolean?
    function appearance:SetRoleGlyph(texture, icon, isGroup)
        texture.lfgsRole = icon
        if not Icons.Role(texture, icon) then setRole(self, texture, icon, isGroup) end
    end
    ---@param texture Texture
    ---@param class string? a class token as the game gives it, which may be unreadable
    ---@return boolean shown
    function appearance:SetClassIcon(texture, class)
        local key = readable(class, "string") --[[@as string?]]
        if key and Icons.Class(texture, key) then
            texture:SetDesaturated(false)
            texture:SetVertexColor(1, 1, 1, 1)
            texture:Show()
            return true
        end
        return setClass(self, texture, class)
    end
end
