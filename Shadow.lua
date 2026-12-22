-- The shadows of the ElvUI edits, through LibElvLook: Eltruism's or WindTools' round a frame, as
-- that edit puts one round the frames it skins, only while that edit's own shadow option and the
-- plugin's are on.

local _, ns = ... ---@type string, ElvUILFGSkinNamespace

local Shadow = {}
ns.Shadow = Shadow

---Shows a frame's shadow while the plugin's switch and an edit's shadows are on, made the first
---time as that edit makes one; hides it otherwise.
---@param frame Frame
function Shadow.Update(frame)
    ns.look:SetShadow(frame, ns.db().shadow)
end
