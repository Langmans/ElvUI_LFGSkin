-- The role and class icons: LFG - How It Should Be paints every role glyph and class icon through
-- its Appearance (SetRoleGlyph, SetClassIcon); wrapped, those paint the art LibElvLook finds (the
-- party frames', ElvUI's, Eltruism's or WindTools') instead, and the addon's own where it finds
-- none or the addon's is picked. Until ElvUI's skins are up the addon's own art stays, as the
-- settings are not read yet.

local _, ns = ... ---@type string, ElvUILFGSkinNamespace

local Icons = {}
ns.Icons = Icons

-- The addon's role icon names, as Blizzard's role tokens.
local roles = { tank = "TANK", heal = "HEALER", dps = "DAMAGER" }

---Paints a role icon from the source picked. False when the addon's own art is wanted: before
---ElvUI's skins are up, with the addon picked, or for an icon that is not a role.
---@param texture Texture
---@param icon string the addon's role icon name: tank, heal or dps
---@return boolean painted
function Icons.Role(texture, icon)
    local source = ns.db().roleIcons
    if not ns.Skin.ready or source == ns.iconSources.addon then return false end
    return ns.look:SetRoleIcon(texture, roles[icon], source)
end

---Paints a class icon from the source picked; WindTools' in the style picked here when WindTools
---is. False when the addon's own art is wanted: before ElvUI's skins are up, with the addon
---picked, or for a class or style the source lacks.
---@param texture Texture
---@param class string a class token, WARRIOR
---@return boolean painted
function Icons.Class(texture, class)
    local db = ns.db()
    if not ns.Skin.ready or db.classIcons == ns.iconSources.addon then return false end
    return ns.look:SetClassIcon(texture, class, db.classIcons, db.windtoolsClassStyle)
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
