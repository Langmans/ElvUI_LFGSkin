-- The group browser (Browse.lua's BuildPanel): the addon's own panel over the game's results, in
-- LFGBrowseFrame. Its buttons, side panels and listing panes come from the factories Skin.lua
-- paints; this paints the rest: the panel's backdrop, the filter tray, the class and role filter
-- buttons, the level range, the drop-downs and the listing tooltip.

local _, ns = ... ---@type string, ElvUILFGSkinNamespace
local E = ElvUI[1]
local S = E:GetModule("Skins") ---@type ElvUISkins
local Skin = ns.Skin

local Browse = {}
ns.Browse = Browse

-- What a filter button shows (ShowFilterSelection): on, hiding what it names, or no filter.
local states = { on = "on", hiding = "hiding", none = "none" }
-- ShowFilterSelection's border colours by their red part: a class on, a role on, hiding.
local stateByRed = { [0.25] = states.on, [0.96] = states.on, [0.89] = states.hiding }
-- The red the addon shows a hiding filter in, kept for ElvUI's look.
local HIDING = { r = 0.89, g = 0.30, b = 0.23 } ---@type ElvUIColor
-- How strongly a filter that is on or hiding tints its backdrop.
local TINT = 0.35

---The addon's panel in LFGBrowseFrame: the child with its listing panes and details.
---@return LFGEnhancedPanel?
local function findPanel()
    local browse = _G.LFGBrowseFrame
    if not browse then return nil end
    for _, child in ipairs({ browse:GetChildren() }) do
        ---@cast child LFGEnhancedPanel
        if child.groups and child.players and child.details then return child end
    end
    return nil
end

---Calls fn for every frame under `frame`, down to `depth` levels.
---@param frame Frame
---@param depth integer
---@param fn fun(child: Frame)
local function each(frame, depth, fn)
    for _, child in ipairs({ frame:GetChildren() }) do
        ---@cast child Frame
        fn(child)
        if depth > 1 then each(child, depth - 1, fn) end
    end
end

---Whether one of a frame's or texture's points is set against `target`.
---@param region Frame|Texture
---@param target Frame|Texture
---@return boolean
local function anchoredTo(region, target)
    for i = 1, region:GetNumPoints() do
        if select(2, region:GetPoint(i)) == target then return true end
    end
    return false
end

---A filter button in ElvUI's look for its state, with its icon from the source picked: a class
---icon (lfgsClass) back to the addon's atlas when the source has none, a role glyph painted again
---through the wrapped Appearance.
---@param button LFGEnhancedFilterButton
local function paintFilter(button)
    local m = E.media
    local c = button.lfgsState == states.on and m.rgbvaluecolor or button.lfgsState == states.hiding and HIDING
    if c then
        button:SetBackdropBorderColor(c.r, c.g, c.b, 1)
        button:SetBackdropColor(c.r, c.g, c.b, TINT)
    else
        local b, d = m.bordercolor, m.backdropcolor
        button:SetBackdropBorderColor(b.r, b.g, b.b, 1)
        button:SetBackdropColor(d.r, d.g, d.b, 1)
    end
    local icon = button.lfgsIcon
    if not icon then return end
    if button.lfgsClass then
        if not ns.Icons.Class(icon, button.lfgsClass) then
            icon:SetAtlas(button.lfgsAtlas --[[@as string]])
        end
    else
        local lfg = _G.LFGEnhanced --[[@as LFGEnhancedGlobal]]
        lfg.Appearance:SetRoleGlyph(icon, icon.lfgsRole --[[@as string]])
    end
end

---A class or role filter button (MakeFilterButton): its border and fill hidden, a white hover,
---ElvUI's backdrop, and its state followed from every colour the addon gives its border.
---@param button LFGEnhancedFilterButton
local function skinFilter(button)
    button.border:SetAlpha(0)
    button.fill:SetAlpha(0)
    for _, region in ipairs({ button:GetRegions() }) do
        if region:IsObjectType("Texture") then
            ---@cast region Texture
            local layer = region:GetDrawLayer()
            local atlas = region:GetAtlas() or ""
            local class = layer == "ARTWORK" and atlas:match("^groupfinder%-icon%-class%-(%a+)$")
            if layer == "HIGHLIGHT" then
                region:SetColorTexture(1, 1, 1, 0.15)
            elseif class then
                button.lfgsIcon, button.lfgsClass, button.lfgsAtlas = region, class:upper(), atlas
            elseif region.lfgsRole then
                button.lfgsIcon = region
            end
        end
    end
    button:SetTemplate()
    ---ShowFilterSelection coloured the border: the state it shows, by the red part.
    ---@param _ Texture
    ---@param r number
    local function follow(_, r)
        button.lfgsState = stateByRed[r] or states.none
        paintFilter(button)
    end
    hooksecurefunc(button.border, "SetColorTexture", follow)
    Skin.Keep(button, paintFilter)
end

---Every filter button under a frame, down to three levels (the role buttons sit in a row and
---then a Has or Needs bar): a button with the addon's border and fill.
---@param frame Frame
local function skinFilters(frame)
    each(frame, 3, function(child)
        ---@cast child LFGEnhancedFilterButton
        if child.border and child.fill then skinFilter(child) end
    end)
end

---ElvUI's drop-down at the width the addon gave it.
---@param dropdown Frame
local function skinDropdown(dropdown)
    S:HandleDropDownBox(dropdown, dropdown:GetWidth())
end

---A frame's own textures hidden, on ElvUI's transparent backdrop made opaque.
---@param frame Frame
local function opaque(frame)
    Skin.Hide(frame)
    frame.customBackdropAlpha = 1
    frame:SetTemplate("Transparent")
end

---The group browser, once: the panel and the strip above it behind the search controls on ElvUI's
---transparent backdrop, opaque, as the panel covers the game's own results; the tray's controls
---and filter buttons; the tooltip's black backing hidden, as ElvUI styles the tooltip itself. Then
---the filters show their state again on the new look.
function Browse.Skin()
    local panel = findPanel()
    if not panel then
        ns.Log("skin", "group browser", "not built yet")
        return
    end
    if panel.lfgsSkinned then return end
    panel.lfgsSkinned = true
    ns.Log("skin", "group browser")
    opaque(panel)
    each(panel:GetParent() --[[@as Frame]], 1, function(child)
        if child ~= panel and anchoredTo(child, panel) then opaque(child) end
    end)

    -- Whispers in the footer as high as Settings beside it, at its own width.
    panel.whispersButton:SetHeight(panel.tutorialOptionsButton:GetHeight())

    local tray = panel.tutorialFilterTray
    Skin.Hide(tray)
    S:HandleEditBox(panel.levelRange.minLevel)
    S:HandleEditBox(panel.levelRange.maxLevel)
    skinFilters(tray)
    skinFilters(panel.groups.filterBar --[[@as Frame]])
    skinDropdown(panel.languageDropdown)
    if not panel.elvuiPlaystyleSkinned then skinDropdown(panel.playstyleDropdown) end
    -- A drop-down there is a Button with Blizzard's DropdownButtonMixin: it has SetupMenu.
    each(panel.players.filterBar --[[@as Frame]], 1, function(child)
        if child.SetupMenu then skinDropdown(child) end
    end)
    if panel.autoMatchButton then
        each(panel.autoMatchButton, 1, function(child)
            if child:IsObjectType("CheckButton") then S:HandleCheckBox(child) end
        end)
    end

    local tooltip = _G.LFGEnhancedBrowseTooltip --[[@as LFGEnhancedTooltip]]
    for _, region in ipairs({ tooltip:GetRegions() }) do
        if region:IsObjectType("Texture") then
            ---@cast region Texture
            if anchoredTo(region, tooltip.NineSlice.Center) then region:SetAlpha(0) end
        end
    end
    panel.UpdateFilterControls()
end
