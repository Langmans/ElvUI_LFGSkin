--@debug@
-- Tests that run in the game, through WoWUnit (an addon of its own: install it to run them). They
-- check what the busted specs' test client only assumes: ElvUI's media and skin handlers, how
-- textures and drop-downs behave, what LFG - How It Should Be offers and builds, and the settings,
-- icons and shadow makers of Eltruism and WindTools where they are loaded. The packager drops what
-- is between the debug markers. tests/ingame_spec.lua runs the same tests on the test client.

local NAME = ... ---@type string
local Unit = WoWUnit
if not Unit then return end

local E = ElvUI[1]
local AreEqual, IsTrue = Unit.AreEqual, Unit.IsTrue
local Tests = Unit(NAME, "PLAYER_LOGIN")

---@param value function|table|string|number|boolean|nil
---@return boolean
local function isFunction(value)
    return type(value) == "function"
end

---@param value table|string|number|boolean|nil
---@return boolean
local function isColor(value)
    return type(value) == "table"
        and type(value.r) == "number"
        and type(value.g) == "number"
        and type(value.b) == "number"
end

function Tests:ElvUIMediaHasTheColoursAndTexturesUsed()
    local m = E.media
    for _, key in ipairs({ "backdropcolor", "backdropfadecolor", "bordercolor", "rgbvaluecolor" }) do
        IsTrue(isColor(m[key]))
    end
    for _, key in ipairs({ "Tank", "Healer", "DPS", "MinusButton", "PlusButton" }) do
        AreEqual("string", type(E.Media.Textures[key]))
    end
end

function Tests:ElvUIGivesEveryFrameItsToolkit()
    local f = CreateFrame("Frame", nil, UIParent)
    f:Hide()
    IsTrue(isFunction(f.SetTemplate))
    IsTrue(isFunction(f.CreateShadow))
    IsTrue(isFunction(f:CreateFontString().FontTemplate))
end

-- Why Skin.Hide hides textures as well as making them see-through: a colour the addon sets again
-- brings the alpha back. A texture's own Hide holds.
function Tests:AVertexColourOrGradientBringsATexturesAlphaBack()
    local f = CreateFrame("Frame", nil, UIParent)
    f:Hide()
    local t = f:CreateTexture(nil, "BACKGROUND")
    t:SetColorTexture(1, 1, 1, 1)
    t:SetAlpha(0)
    t:SetVertexColor(1, 1, 1, 1)
    AreEqual(1, t:GetAlpha())
    t:SetAlpha(0)
    t:SetGradient("VERTICAL", CreateColor(0, 0, 0, 1), CreateColor(1, 1, 1, 1))
    AreEqual(1, t:GetAlpha())
end

function Tests:ElvUIHasTheSkinHandlersUsed()
    local S = E:GetModule("Skins") --[[@as ElvUISkins]]
    IsTrue(isFunction(S.HandleButton) and isFunction(S.HandleEditBox))
    IsTrue(isFunction(S.HandleDropDownBox) and isFunction(S.HandleCheckBox))
end

function Tests:ATextureKeepsItsLayerAtlasAndAnchors()
    local f = CreateFrame("Frame", nil, UIParent)
    f:Hide()
    local target = f:CreateTexture(nil, "BACKGROUND")
    local t = f:CreateTexture(nil, "HIGHLIGHT", nil, 1)
    AreEqual("HIGHLIGHT", (t:GetDrawLayer()))
    t:SetAtlas("common-button-list-minus")
    AreEqual("common-button-list-minus", t:GetAtlas())
    t:SetAllPoints(target)
    AreEqual(target, select(2, t:GetPoint(1)))
end

function Tests:AHookOnATexturesColourSeesTheRedPart()
    local f = CreateFrame("Frame", nil, UIParent)
    f:Hide()
    local t = f:CreateTexture()
    local seen ---@type number?
    ---@param _ Texture
    ---@param r number
    local function see(_, r)
        seen = r
    end
    hooksecurefunc(t, "SetColorTexture", see)
    t:SetColorTexture(0.96, 0.73, 0.37, 1)
    AreEqual(0.96, seen)
end

function Tests:ADropdownButtonHasSetupMenu()
    local dropdown = CreateFrame("DropdownButton", nil, UIParent, "WowStyle1DropdownTemplate")
    dropdown:Hide()
    IsTrue(isFunction(dropdown.SetupMenu))
    IsTrue(not isFunction(CreateFrame("Button", nil, UIParent).SetupMenu))
end

function Tests:LFGHowItShouldBeHasWhatIsWrapped()
    local lfg = _G.LFGEnhanced
    if not lfg then return end
    for _, key in ipairs({ "CreateDarkPanelButton", "CreateBurgundyPanelButton", "CreateWhisperPanelButton" }) do
        IsTrue(isFunction(lfg[key]))
    end
    IsTrue(isFunction(lfg.CreateClosePanelButton) and isFunction(lfg.CreateBrowseSidePanel))
    IsTrue(isFunction(lfg.CreateListingPane) and isFunction(lfg.AttachAutoSearch))
    IsTrue(isFunction(lfg.Appearance.SetRoleGlyph) and isFunction(lfg.Appearance.SetClassIcon))
    IsTrue(isFunction(lfg.Filters.Readable))
end

function Tests:TheGroupBrowserHasThePartsSkinned()
    local browse = _G.LFGBrowseFrame
    if not browse then return end
    local panel ---@type LFGEnhancedPanel?
    for _, child in ipairs({ browse:GetChildren() }) do
        ---@cast child LFGEnhancedPanel
        if child.groups and child.players and child.details then panel = child end
    end
    if not panel then return end
    IsTrue(panel.lfgsSkinned)
    IsTrue(panel.tutorialFilterTray ~= nil and panel.levelRange.minLevel ~= nil)
    IsTrue(panel.languageDropdown ~= nil and isFunction(panel.UpdateFilterControls))
    IsTrue(panel.groups.filterBar ~= nil and panel.players.filterBar ~= nil)
    local pane = panel.groups
    IsTrue(pane.header ~= nil and isFunction(pane.SetListings))
    IsTrue(pane.scroll:GetThumbTexture() ~= nil)
    local tooltip = _G.LFGEnhancedBrowseTooltip
    IsTrue(tooltip ~= nil and tooltip.NineSlice.Center ~= nil)
end

function Tests:EltruismHasTheSettingsAndIconsUsed()
    local eltruism = _G.ElvUI_EltreumUI
    if not eltruism then return end
    ---@type EltruismShadowSettings
    local shadow = E.db.ElvUI_EltreumUI.skins.shadow
    AreEqual("boolean", type(shadow.enable))
    AreEqual("number", type(shadow.length))
    IsTrue(isFunction(eltruism.ShadowColor))
    local icons = eltruism.ClassIcons
    IsTrue(type(icons.mMT) == "table" and type(icons.Custom) == "table")
    AreEqual("table", type(icons.data.WARRIOR.texCoords))
    AreEqual("string", type(E.db.ElvUI_EltreumUI.unitframes.portraits.general.classiconstyle))
    AreEqual("boolean", type(E.db.ElvUI_EltreumUI.unitframes.portraits.general.classicons))
    local other = E.db.ElvUI_EltreumUI.otherstuff ---@type EltruismOtherSettings
    AreEqual("boolean", type(other.eltruismroleicons))
    AreEqual("boolean", type(other.eltruismroleiconsdisabledps))
end

function Tests:ElvUIUnitFramesHaveTheirRoleIcons()
    local textures = (E:GetModule("UnitFrames") --[[@as ElvUIUnitFrames]]).RoleIconTextures
    for _, role in ipairs({ "TANK", "HEALER", "DAMAGER" }) do
        IsTrue(textures[role] ~= nil)
    end
end

function Tests:WindToolsHasTheSettingsAndIconsUsed()
    local windTools = _G.WindTools
    if not windTools then return end
    local W, F = windTools[1], windTools[2]
    ---@type WindToolsSkinSettings
    local skins = E.private.WT.skins
    AreEqual("boolean", type(skins.enable))
    AreEqual("boolean", type(skins.shadow))
    IsTrue(isFunction(W.Modules.Skins.CreateShadow))
    local list = E.private.WT.misc.lfgList ---@type WindToolsLFGListSettings
    AreEqual("string", type(list.icon.pack))
    AreEqual("boolean", type(list.enable))
    AreEqual("boolean", type(list.icon.enable))
    AreEqual("boolean", type(E.private.WT.unitFrames.roleIcon.enable))
    local WT = E.db.WT ---@type WindToolsProfile
    AreEqual("boolean", type(WT.tooltips.groupInfo.enable))
    AreEqual("string", type(WT.tooltips.groupInfo.classIconStyle))
    AreEqual("boolean", type(WT.social.chatText.enable))
    AreEqual("boolean", type(WT.social.chatText.classIcon))
    AreEqual("string", type(WT.social.chatText.classIconStyle))
    IsTrue(W.Media.Textures.ROLES ~= nil and type(W.Media.RoleIcons) == "table")
    IsTrue(isFunction(F.GetRoleTexCoord) and isFunction(F.GetClassIconStyleList))
    AreEqual("string", type(F.GetClassIconWithStyle("WARRIOR", "flat")))
end
--@end-debug@
