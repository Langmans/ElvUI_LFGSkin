-- The skin's frame painters, and the factories of LFG - How It Should Be wrapped so every button,
-- side panel and listing pane it makes is painted. The addon builds most of its frames at login,
-- maybe before ElvUI starts the plugin's module: what it makes before then waits here until Start.
-- A frame whose look follows ElvUI's value colour or a setting is kept with its painter, to be
-- painted again by Refresh.

local _, ns = ... ---@type string, ElvUILFGSkinNamespace
local E = ElvUI[1]
local S = E:GetModule("Skins") ---@type ElvUISkins

local Skin = { ready = false } --[[@as ElvUILFGSkinSkin]]
ns.Skin = Skin

-- Frames already painted, so a frame two factories made (Whispers is a burgundy button) or one
-- found again is painted once.
local painted = setmetatable({}, { __mode = "k" }) ---@type table<Frame, boolean>
-- Frames painted again on Refresh, with their painter.
local kept = setmetatable({}, { __mode = "k" }) ---@type table<Frame, fun(frame: Frame)>
-- Frames made before Start, with their painters, in order.
local waiting, waitingPainters = {}, {} ---@type Frame[], (fun(frame: Frame))[]
-- The frame each pane's rows sit in, once a row is there.
local containers = setmetatable({}, { __mode = "k" }) ---@type table<Frame, Frame>

-- Blizzard's fold icons on a listing pane's header, and ElvUI's textures for them.
local foldIcons = { ["common-button-list-minus"] = "MinusButton", ["common-button-list-plus"] = "PlusButton" }

---Paints a frame with a painter: now once ElvUI's skins are up, else at Start. Each frame once.
---@param painter fun(frame: Frame)
---@param frame Frame
function Skin.Add(painter, frame)
    if painted[frame] then return end
    if not Skin.ready then
        waiting[#waiting + 1], waitingPainters[#waitingPainters + 1] = frame, painter
        return
    end
    painted[frame] = true
    painter(frame)
end

---Keeps a frame to be painted again by Refresh, and paints it now.
---@param frame Frame
---@param repaint fun(frame: Frame)
function Skin.Keep(frame, repaint)
    kept[frame] = repaint
    repaint(frame)
end

-- BackdropTemplate's pieces: textures of the frame itself, which ElvUI's SetTemplate reuses.
local backdropPieces = {
    "TopLeftCorner",
    "TopRightCorner",
    "BottomLeftCorner",
    "BottomRightCorner",
    "TopEdge",
    "BottomEdge",
    "LeftEdge",
    "RightEdge",
    "Center",
}

---Whether a texture is one of the frame's backdrop pieces.
---@param frame Frame
---@param region Region
---@return boolean
local function isBackdropPiece(frame, region)
    for _, piece in ipairs(backdropPieces) do
        if frame[piece] == region then return true end
    end
    return false
end

---Hides every texture of a frame, or only those on one draw layer: alpha 0 and hidden too, as in
---the client a vertex colour or gradient the addon sets again makes alpha 1. The frame's backdrop pieces only get alpha 0: ElvUI's template shows them again.
---@param frame Frame
---@param layer string?
function Skin.Hide(frame, layer)
    for _, region in ipairs({ frame:GetRegions() }) do
        if region:IsObjectType("Texture") and (not layer or region:GetDrawLayer() == layer) then
            ---@cast region Texture
            region:SetAlpha(0)
            if not isBackdropPiece(frame, region) then region:Hide() end
        end
    end
end

---A panel button (MakePanelButton): its tooltip border, paper and highlight hidden, ElvUI's button
---under its caption. The caption is the button's Text too (unless the addon set one), as on
---Blizzard's buttons, so Eltruism's skin (hooked on HandleButton) finds and colours it; without
---that it is white, as ElvUI writes. Text is the only field the plugin sets on the addon's frames
---without its lfgs prefix: that name is what those skins look for.
---It is in ElvUI's font, following ElvUI's font settings, and gets font and colour back when
---Browse.lua gives it a font of its own after the factory.
---@param button LFGEnhancedPanelButton
function Skin.Button(button)
    local label = button.label
    if button.Text == nil then button.Text = label end
    Skin.Hide(button)
    S:HandleButton(button)
    if not button.EltruismAnimation then label:SetTextColor(1, 1, 1) end
    local r, g, b = label:GetTextColor()
    local function paintCaption()
        label:FontTemplate()
        label:SetTextColor(r, g, b)
    end
    paintCaption()
    hooksecurefunc(label, "SetFontObject", paintCaption)
end

---A side panel (CreateBrowseSidePanel): ElvUI's transparent backdrop for its own background and
---border, with Eltruism's or WindTools' shadow.
---@param panel Frame
function Skin.SidePanel(panel)
    Skin.Hide(panel)
    panel:SetTemplate("Transparent")
    Skin.Keep(panel, ns.Shadow.Update)
end

---A row of a listing pane (MakeListingRow): the pointer's light, the selection and its marker in
---ElvUI's value colour.
---@param row LFGEnhancedRow
local function paintRow(row)
    local v = E.media.rgbvaluecolor
    for _, region in ipairs({ row:GetRegions() }) do
        if region:IsObjectType("Texture") and region:GetDrawLayer() == "HIGHLIGHT" then
            ---@cast region Texture
            region:SetColorTexture(v.r, v.g, v.b, 0.15)
        end
    end
    local selection = row.selection
    if selection:IsObjectType("Texture") then
        ---@cast selection Texture
        selection:SetColorTexture(v.r, v.g, v.b, 0.3)
    else
        ---@cast selection Frame
        selection:SetBackdropBorderColor(v.r, v.g, v.b, 1)
    end
    if row.marker then row.marker:SetColorTexture(v.r, v.g, v.b, 1) end
end

---The frame a pane's rows sit in: the parent of the first row (a frame with a selection) found
---up to three levels under the pane.
---@param frame Frame
---@param depth integer
---@return Frame?
local function findContainer(frame, depth)
    for i = 1, select("#", frame:GetChildren()) do
        local child = select(i, frame:GetChildren()) --[[@as LFGEnhancedRow]]
        if child.selection then return frame end
        local found = depth > 1 and findContainer(child, depth - 1)
        if found then return found end
    end
    return nil
end

---Paints the rows a pane made since the last time. Runs on every SetListings, so it only counts
---the rows (they are never taken away) and makes no tables.
---@param pane Frame
local function paintRows(pane)
    local container = containers[pane] or findContainer(pane, 3)
    if not container then return end
    containers[pane] = container
    local count = select("#", container:GetChildren())
    for i = (container.lfgsRows or 0) + 1, count do
        local row = select(i, container:GetChildren()) --[[@as LFGEnhancedRow]]
        if row.selection then Skin.Keep(row, paintRow) end
    end
    container.lfgsRows = count
end

---A scroll bar's thumb in ElvUI's value colour.
---@param scroll Slider
local function paintThumb(scroll)
    local v = E.media.rgbvaluecolor
    scroll:GetThumbTexture():SetColorTexture(v.r, v.g, v.b, 1)
end

---A listing pane (CreateListingPane): its header and filter bar on ElvUI's transparent backdrop
---with ElvUI's fold icons, its scroll bar too, and its rows as they come.
---@param pane LFGEnhancedPane
function Skin.Pane(pane)
    local header = pane.header
    Skin.Hide(header, "BACKGROUND")
    header:SetTemplate("Transparent")
    for _, region in ipairs({ header:GetRegions() }) do
        if region:IsObjectType("Texture") then
            ---@cast region Texture
            local icon = foldIcons[region:GetAtlas()]
            if icon then region:SetTexture(E.Media.Textures[icon]) end
        end
    end
    if pane.filterBar then
        Skin.Hide(pane.filterBar)
        pane.filterBar:SetTemplate("Transparent")
    end
    local scroll = pane.scroll
    Skin.Hide(scroll, "BACKGROUND")
    scroll:SetTemplate("Transparent")
    Skin.Keep(scroll, paintThumb)
    hooksecurefunc(pane, "SetListings", paintRows)
    paintRows(pane)
end

---Paints every kept frame again: after ElvUI's media or a setting changed.
function Skin.Refresh()
    for frame, repaint in pairs(kept) do
        repaint(frame)
    end
end

---ElvUI's skins are up: paints what waited, then the group browser if it is built already.
function Skin.Start()
    Skin.ready = true
    ns.Log("skin", ("started, %d frames waited"):format(#waiting))
    for i, frame in ipairs(waiting) do
        Skin.Add(waitingPainters[i], frame)
    end
    wipe(waiting)
    wipe(waitingPainters)
    ns.Browse.Skin()
end

---Wraps a factory of the addon: whatever it makes is painted with `painter`, its other results
---passed on unchanged. A factory gives at most four: the frame, its label, its paper, its parts.
---@param lfg LFGEnhancedGlobal
---@param key string the factory's name
---@param painter fun(frame: Frame)
local function wrap(lfg, key, painter)
    local make = lfg[key] --[[@as fun(...: LFGEnhancedFactoryArg): Frame, LFGEnhancedFactoryResult, LFGEnhancedFactoryResult, LFGEnhancedFactoryResult]]
    ---@param ... LFGEnhancedFactoryArg
    ---@return Frame frame
    ---@return LFGEnhancedFactoryResult label
    ---@return LFGEnhancedFactoryResult paper
    ---@return LFGEnhancedFactoryResult parts
    local function made(...)
        local frame, label, paper, parts = make(...)
        Skin.Add(painter, frame)
        return frame, label, paper, parts
    end
    lfg[key] = made
end

---Wraps the addon's factories and Appearance, and skins the group browser once Browse.lua's
---Attach has built it (AttachAutoSearch is the call that follows BuildPanel).
---@param lfg LFGEnhancedGlobal
function Skin.Wrap(lfg)
    local buttons =
        { "CreateDarkPanelButton", "CreateBurgundyPanelButton", "CreateWhisperPanelButton", "CreateClosePanelButton" }
    for _, key in ipairs(buttons) do
        wrap(lfg, key, Skin.Button)
    end
    wrap(lfg, "CreateBrowseSidePanel", Skin.SidePanel)
    wrap(lfg, "CreateListingPane", Skin.Pane)
    ns.Icons.Wrap(lfg.Appearance, lfg.Filters.Readable)
    hooksecurefunc(lfg, "AttachAutoSearch", function()
        if Skin.ready then ns.Browse.Skin() end
    end)
end

-- LFG - How It Should Be is wrapped as soon as it is there: now, or when it loads. In the game it
-- loaded after the plugin although the game reads it as one of the plugin's OptionalDeps.
if _G.LFGEnhanced then
    Skin.Wrap(_G.LFGEnhanced --[[@as LFGEnhancedGlobal]])
else
    local loader = CreateFrame("Frame")
    loader:RegisterEvent("ADDON_LOADED")
    ---@param self Frame
    ---@param _ string the event
    ---@param addon string the addon that loaded
    local function loaded(self, _, addon)
        if addon ~= ns.LFG then return end
        self:UnregisterEvent("ADDON_LOADED")
        Skin.Wrap(_G.LFGEnhanced --[[@as LFGEnhancedGlobal]])
    end
    loader:SetScript("OnEvent", loaded)
end
