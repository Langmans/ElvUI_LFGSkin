-- The plugin on the test client (tests/wow.lua): the group browser of LFG - How It Should Be on
-- ElvUI's look, the role and class icons of ElvUI, Eltruism or WindTools, the shadows of Eltruism
-- and WindTools, and its options page.

---@param c ElvUIColor
---@param a number?
---@return number[]
local function rgba(c, a)
    return { c.r, c.g, c.b, a or 1 }
end

describe("the plugin", function()
    it("takes every name the game sees from its folder", function()
        local client = NewClient({ name = "Tester" })
        assert.are.equal("Tester", client.plugin)
        assert.are.equal("Tester", client.registered)
        assert.is_table(client.E.db.Tester)
        assert.is_table(client:LoadOptions())
    end)

    it("starts without LFG - How It Should Be and skins nothing", function()
        local client = NewClient({ lfg = false })
        assert.is_nil(client:OpenFinder())
        client.E:UpdateMedia()
    end)
end)

describe("the group browser", function()
    it("is on ElvUI's transparent backdrop, opaque so the game's own list stays hidden under it", function()
        local client = NewClient()
        local panel = client:OpenFinder()
        assert.are.equal("Transparent", panel.template)
        assert.are.same(rgba(client.E.media.backdropfadecolor), panel.backdropColor)
        for _, texture in ipairs({ panel.backing, panel.background, panel.filterFill, panel.footerRule }) do
            assert.are.equal(0, texture.alpha)
        end
    end)

    it("hides the gradient behind the search controls, and nothing else of the game's window", function()
        local client = NewClient()
        local panel = client:OpenFinder()
        assert.are.equal(0, panel.headerBackground.fill.alpha)
        assert.is_nil(LFGBrowseFrame.children[3].template)
    end)

    it("puts the strip above it, behind the search controls, on the same opaque backdrop", function()
        local client = NewClient()
        local header = client:OpenFinder().headerBackground
        assert.are.equal("Transparent", header.template)
        assert.are.same(rgba(client.E.media.backdropfadecolor, 1), header.backdropColor)
    end)

    it("keeps those gradients hidden when the filter tray changes size, and its own backdrop shown", function()
        local client = NewClient()
        local panel = client:OpenFinder()
        panel.tutorialFilterTray:Fire("OnSizeChanged")
        assert.is_false(panel.headerBackground.fill.shown)
        assert.is_false(panel.filterFill.shown)
        assert.is_true(panel.Center.shown)
        assert.is_true(panel.TopEdge.shown)
    end)

    it("waits while the game's browser is there without LFG - How It Should Be's panel", function()
        local client = NewClient()
        client.Frame("Frame", UIParent, "LFGBrowseFrame")
        client.ns.Browse.Skin()
        assert.is_nil(LFGBrowseFrame.template)
    end)

    it("is skinned when it was built before ElvUI started the plugin's module, and only once", function()
        local client = NewClient({ openFirst = true })
        local panel = client.panel
        assert.are.equal("Transparent", panel.template)
        assert.are.equal(1, panel.tutorialOptionsButton.handledTimes)
        client.lfg.AttachAutoSearch(LFGBrowseFrame)
        assert.are.equal(1, panel.languageDropdown.handledTimes)
        assert.is_true(client.autoSearchAttached)
    end)

    it("is skinned when LFG - How It Should Be loads after the plugin, as in the game", function()
        local client = NewClient({ lfgAfter = true })
        local panel = client:OpenFinder()
        assert.are.equal("Transparent", panel.template)
        assert.are.equal("HandleButton", panel.tutorialOptionsButton.handled)
        client:Event("ADDON_LOADED", "LFG - How It Should Be")
        assert.are.equal(1, panel.tutorialOptionsButton.handledTimes)
    end)

    it("gives the buttons ElvUI's, their own art hidden and their caption kept", function()
        local client = NewClient()
        local panel = client:OpenFinder()
        local buttons = { panel.whispersButton, panel.tutorialOptionsButton, panel.delistButton }
        buttons[#buttons + 1] = panel.tutorialFilterTray.clear
        for _, button in ipairs(buttons) do
            assert.are.equal("HandleButton", button.handled)
            assert.are.equal(0, button.paper.alpha)
            assert.are.equal(0, button.highlight.alpha)
            assert.are.equal("Default", button.template)
            assert.is_table(button.label)
        end
    end)

    it("gives Whispers the height of Settings beside it", function()
        local client = NewClient()
        local whispers = client:OpenFinder().whispersButton
        assert.are.equal(28, whispers:GetHeight())
        assert.are.equal(132, whispers.width)
    end)

    it("writes the buttons' captions in ElvUI's font in white, also after the addon sets its own", function()
        local client = NewClient()
        local panel = client:OpenFinder()
        local buttons = { panel.whispersButton, panel.tutorialOptionsButton, panel.delistButton }
        for _, button in ipairs(buttons) do
            assert.are.equal("ElvUI", button.label:GetFontObject())
            assert.are.same({ 1, 1, 1, 1 }, button.label.color)
        end
    end)

    it("leaves a Text the addon gave a button itself", function()
        local client = NewClient()
        local own = {}
        client.lfg.CreateDarkPanelButton = function(parent, _, text)
            local button = client.Frame("Button", parent)
            button.label = button:CreateFontString()
            button.label:SetText(text)
            button.Text = own
            return button
        end
        client.ns.Skin.Wrap(client.lfg)
        local button = client.lfg.CreateDarkPanelButton(UIParent, nil, "Own")
        assert.are.equal(own, button.Text)
    end)

    it("leaves the captions' colour to Eltruism, which finds them as ElvUI's buttons' Text", function()
        local client = NewClient({ eltruism = true })
        local panel = client:OpenFinder()
        for _, button in ipairs({ panel.whispersButton, panel.tutorialOptionsButton }) do
            assert.are.equal(button.label, button.Text)
            assert.are.same(ELTRUISM_TEXT, button.label.color)
            assert.are.equal("ElvUI", button.label:GetFontObject())
        end
    end)

    it("keeps a button's own paper hidden when it is coloured again, and ElvUI's backdrop shown", function()
        local client = NewClient()
        local button = client:OpenFinder().whispersButton
        button.paper:SetGradient("VERTICAL", {}, {})
        assert.is_false(button.paper.shown)
        assert.are.equal(1, button.Center.alpha)
        assert.is_true(button.Center.shown)
        assert.is_true(button.LeftEdge.shown)
    end)

    it("gives the level range ElvUI's edit boxes and the drop-downs ElvUI's at their own width", function()
        local client = NewClient()
        local panel = client:OpenFinder()
        assert.are.equal("HandleEditBox", panel.levelRange.minLevel.handled)
        assert.are.equal("HandleEditBox", panel.levelRange.maxLevel.handled)
        for _, dropdown in ipairs({ panel.languageDropdown, panel.playstyleDropdown, panel.players.filterBar.dropdown }) do
            assert.are.equal("HandleDropDownBox", dropdown.handled)
            assert.are.equal(dropdown.width, dropdown.handledArg)
        end
        assert.are.equal(0, panel.tutorialFilterTray.rule.alpha)
    end)

    it("leaves the playstyle drop-down to LFG - How It Should Be when it skinned it for ElvUI itself", function()
        local client = NewClient({ playstyleSkinned = true })
        local panel = client:OpenFinder()
        assert.is_nil(panel.playstyleDropdown.handled)
    end)

    it("gives Auto match ElvUI's check box when the browser has it", function()
        local client = NewClient({ autoMatch = true })
        local panel = client:OpenFinder()
        assert.are.equal("HandleCheckBox", panel.autoMatchButton.check.handled)
    end)

    it("hides the black backing under its listing tooltip, which ElvUI styles itself", function()
        local client = NewClient()
        client:OpenFinder()
        assert.are.equal(0, LFGEnhancedBrowseTooltip.backing.alpha)
        assert.are.equal(1, LFGEnhancedBrowseTooltip.center.alpha)
    end)
end)

describe("the filter buttons", function()
    it("are on ElvUI's backdrop, their own border, fill and gold hover hidden", function()
        local client = NewClient()
        local panel = client:OpenFinder()
        for _, button in ipairs({ panel.classButtons[1], panel.roleButtons[1], panel.roleButtons[6] }) do
            assert.are.equal("Default", button.template)
            assert.are.equal(0, button.border.alpha)
            assert.are.equal(0, button.fill.alpha)
            assert.are.same({ 1, 1, 1, 0.15 }, button.hover.color)
        end
    end)

    it("show a filter that is on in the value colour, one that hides in red, and none in ElvUI's border", function()
        local client = NewClient()
        local panel = client:OpenFinder()
        local m = client.E.media
        for _, button in ipairs({ panel.classButtons[1], panel.roleButtons[1] }) do
            client.ShowFilterSelection(button, true)
            assert.are.same(rgba(m.rgbvaluecolor), button.borderColor)
            assert.are.same(rgba(m.rgbvaluecolor, 0.35), button.backdropColor)
            client.ShowFilterSelection(button, false)
            assert.are.same({ 0.89, 0.30, 0.23, 1 }, button.borderColor)
            assert.are.same({ 0.89, 0.30, 0.23, 0.35 }, button.backdropColor)
            client.ShowFilterSelection(button, nil)
            assert.are.same(rgba(m.bordercolor), button.borderColor)
            assert.are.same(rgba(m.backdropcolor), button.backdropColor)
        end
    end)

    it("show the state they had before the skin came", function()
        for _, openFirst in ipairs({ false, true }) do
            local client = NewClient({ selectedClass = true, openFirst = openFirst })
            local panel = client:OpenFinder()
            assert.are.same(rgba(client.E.media.rgbvaluecolor), panel.classButtons[1].borderColor)
        end
    end)

    it("take a new value colour when ElvUI's media change", function()
        local client = NewClient()
        local panel = client:OpenFinder()
        local button = panel.classButtons[1]
        client.ShowFilterSelection(button, true)
        client.E.media.rgbvaluecolor = { r = 1, g = 0.5, b = 0 }
        client.E:UpdateMedia()
        assert.are.same({ 1, 0.5, 0, 1 }, button.borderColor)
        client.E:UpdateMedia("font")
    end)
end)

describe("the listing panes", function()
    it("have their headers on ElvUI's backdrop with ElvUI's fold icons", function()
        local client = NewClient()
        local panel = client:OpenFinder()
        local header = panel.groups.header
        assert.are.equal("Transparent", header.template)
        assert.are.equal(0, header.fill.alpha)
        assert.are.equal(client.E.Media.Textures.MinusButton, header.collapse.file)
        assert.are.equal(client.E.Media.Textures.PlusButton, header.expand.file)
    end)

    it("have their filter bar on ElvUI's backdrop and their own art hidden", function()
        local client = NewClient()
        local panel = client:OpenFinder()
        local bar = panel.groups.filterBar
        assert.are.equal("Transparent", bar.template)
        assert.are.equal(0, bar.fill.alpha)
        assert.are.equal(0, bar.rule.alpha)
    end)

    it("have a scroll bar on ElvUI's backdrop with a thumb in the value colour", function()
        local client = NewClient()
        local panel = client:OpenFinder()
        local scroll = panel.players.scroll
        assert.are.equal("Transparent", scroll.template)
        assert.are.equal(0, scroll.track.alpha)
        assert.are.same(rgba(client.E.media.rgbvaluecolor), scroll:GetThumbTexture().color)
    end)

    it("light a row under the pointer and mark the selected one in the value colour, rows made later too", function()
        local client = NewClient()
        local panel = client:OpenFinder()
        local pane = panel.groups
        local v = client.E.media.rgbvaluecolor
        pane:SetListings(2)
        pane:SetListings(3)
        assert.are.equal(3, #pane.container.children)
        for _, row in ipairs(pane.container.children) do
            assert.are.same(rgba(v, 0.15), row.hover.color)
            assert.are.same(rgba(v, 0.3), row.selection.color)
            assert.are.same(rgba(v), row.marker.color)
        end
    end)

    it("outline a selected whisper row in the value colour", function()
        local client = NewClient()
        local panel = client:OpenFinder()
        panel.whispers:SetListings(1)
        local row = panel.whispers.container.children[1]
        assert.are.same(rgba(client.E.media.rgbvaluecolor), row.selection.borderColor)
        assert.are.same(rgba(client.E.media.rgbvaluecolor, 0.15), row.hover.color)
    end)

    it("take a new value colour on their rows and thumb when ElvUI's media change", function()
        local client = NewClient()
        local panel = client:OpenFinder()
        panel.groups:SetListings(1)
        client.E.media.rgbvaluecolor = { r = 1, g = 0.5, b = 0 }
        client.E:UpdateMedia()
        assert.are.same({ 1, 0.5, 0, 1 }, panel.groups.container.children[1].marker.color)
        assert.are.same({ 1, 0.5, 0, 1 }, panel.groups.scroll:GetThumbTexture().color)
    end)
end)

describe("the side panels", function()
    it("are on ElvUI's transparent backdrop, their own background hidden", function()
        local client = NewClient()
        local panel = client:OpenFinder()
        for _, side in ipairs({ panel.details, panel.whisperWindow }) do
            assert.are.equal("Transparent", side.template)
            assert.are.equal(0, side.background.alpha)
            assert.is_nil(side.shadow)
        end
    end)

    it("get Eltruism's shadow while its shadows are on, coloured its way", function()
        local client = NewClient({ eltruism = true })
        local panel = client:OpenFinder()
        assert.are.equal(4, panel.details.shadow.length)
        assert.is_true(panel.details.shadow.colored)
        assert.is_true(panel.details.shadow.shown)
    end)

    it("get WindTools' shadow while its skins and shadows are on", function()
        local client = NewClient({ windtools = true })
        local panel = client:OpenFinder()
        assert.is_true(panel.details.shadow.wind)
    end)

    it("get no shadow while Eltruism's or WindTools' own shadows are off", function()
        for _, opts in ipairs({
            { eltruism = false },
            { windtools = false },
            { windtools = true, windtoolsShadow = false },
        }) do
            local client = NewClient(opts)
            assert.is_nil(client:OpenFinder().details.shadow)
        end
    end)

    it("hide and show their shadow with the shadow switch", function()
        local client = NewClient({ eltruism = true })
        local panel = client:OpenFinder()
        client:Set("shadow", false)
        assert.is_false(panel.details.shadow.shown)
        client:Set("shadow", true)
        assert.is_true(panel.details.shadow.shown)
    end)
end)

describe("the role icons", function()
    ---A role glyph as Appearance:SetRoleGlyph paints one.
    local function glyph(client, icon)
        local texture = client.Texture()
        client.lfg.Appearance:SetRoleGlyph(texture, icon or "tank")
        return texture
    end

    it("are ElvUI's without WindTools", function()
        local client = NewClient()
        local textures = client.E.Media.Textures
        assert.are.equal(textures.Tank, glyph(client, "tank").file)
        assert.are.equal(textures.Healer, glyph(client, "heal").file)
        local dps = glyph(client, "dps")
        assert.are.equal(textures.DPS, dps.file)
        assert.are.same({ 0, 1, 0, 1 }, dps.coords)
    end)

    it("follow WindTools' LFG list pack while that module is on, and are ElvUI's while it is off", function()
        local client = NewClient({ windtools = true, windtoolsRolePack = "HEXAGON" })
        local tank = glyph(client)
        assert.are.equal("Interface\\WindTools\\Hexagon\\Tank", tank.file)
        assert.are.same({ 0, 1, 0, 1 }, tank.coords)
        local off = NewClient({ windtools = true, windtoolsRolePack = "HEXAGON", windtoolsLFGList = false })
        assert.are.equal(off.E.Media.Textures.Tank, glyph(off).file)
    end)

    it("are the party frames' in Eltruism's style while its unit frame role icons are on", function()
        local client = NewClient({ eltruism = true, eltruismUnitRoles = true, windtools = true })
        assert.are.equal("Interface\\Eltruism\\ELTRUISM\\Tank", glyph(client).file)
        assert.are.equal("Interface\\Eltruism\\ELTRUISM\\DPS", glyph(client, "dps").file)
        local off = NewClient({ eltruism = true })
        assert.are.equal(off.E.Media.Textures.Tank, glyph(off).file)
    end)

    it("are the party frames' in WindTools' pack while its unit frame role icons are on", function()
        local client = NewClient({ windtools = true, windtoolsUnitRoles = "HEXAGON" })
        assert.are.equal("Interface\\WindTools\\Hexagon\\Healer", glyph(client, "heal").file)
    end)

    it("keep ElvUI's damage icon where Eltruism hides it on the party frames", function()
        local client = NewClient({ eltruism = true, eltruismUnitRoles = true, eltruismHideDPS = true })
        assert.are.equal(client.E.Media.Textures.DPS, glyph(client, "dps").file)
        assert.are.equal("Interface\\Eltruism\\ELTRUISM\\Tank", glyph(client).file)
    end)

    it("are the party frames' when picked, ElvUI's own while no edit replaced them", function()
        local client = NewClient({ db = { roleIcons = "unitframes" } })
        assert.are.equal(client.E.Media.Textures.Tank, glyph(client).file)
        client.UF.RoleIconTextures = { TANK = "Interface\\Other\\Tank" }
        local tank = glyph(client)
        assert.are.equal("Interface\\Other\\Tank", tank.file)
        assert.are.same({ 0, 1, 0, 1 }, tank.coords)
    end)

    it("take WindTools' square sheet for its Square and Spec packs", function()
        for _, pack in ipairs({ "SQUARE", "SPEC" }) do
            local tank = glyph(NewClient({ windtools = true, windtoolsRolePack = pack }))
            assert.are.equal("Interface\\WindTools\\Roles", tank.file)
            assert.are.same({ 0.1, 0.2, 0.3, 0.4 }, tank.coords)
        end
    end)

    it("are ElvUI's when WindTools is picked but not loaded", function()
        local client = NewClient({ db = { roleIcons = "windtools" } })
        assert.are.equal(client.E.Media.Textures.Tank, glyph(client).file)
    end)

    it("are LFG - How It Should Be's own when that is picked, or for a role it does not know", function()
        local client = NewClient({ db = { roleIcons = "addon" } })
        assert.are.equal("groupfinder-icon-role-micro-tank", glyph(client).atlas)
        client = NewClient()
        assert.are.equal("groupfinder-icon-role-micro-leader", glyph(client, "leader").atlas)
    end)

    it("are on the role filter buttons of the browser", function()
        local client = NewClient()
        local panel = client:OpenFinder()
        assert.are.equal(client.E.Media.Textures.Tank, panel.roleButtons[1].icon.file)
    end)
end)

describe("the class icons", function()
    ---A class icon as Appearance:SetClassIcon paints one, and what it returned.
    local function icon(client, class)
        local texture = client.Texture()
        texture.shown, texture.desaturated = false, true
        local shown = client.lfg.Appearance:SetClassIcon(texture, class or "WARRIOR")
        return texture, shown
    end

    it("are the addon's own while Eltruism's portrait class icons are off", function()
        local client = NewClient({ eltruism = true, eltruismClassIcons = false, windtools = true })
        assert.are.equal("groupfinder-icon-class-warrior", icon(client).atlas)
    end)

    it("follow Eltruism's class icon style while its portrait class icons are on, Blizzard's sheet included", function()
        local client = NewClient({ eltruism = true })
        local texture, shown = icon(client)
        assert.is_true(shown)
        assert.are.equal("Interface\\WorldStateFrame\\Icons-Classes", texture.file)
        assert.are.same({ 0, 0.25, 0, 0.25 }, texture.coords)
        assert.is_true(texture.shown)
        assert.is_false(texture.desaturated)
        assert.are.same({ 1, 1, 1, 1 }, texture.vertex)
    end)

    it("take Eltruism's shared coordinates for a style without its own", function()
        local client = NewClient({ eltruism = true, eltruismClassStyle = "mmt_simple" })
        local texture = icon(client)
        assert.are.equal("Interface\\Eltruism\\mmt_simple", texture.file)
        assert.are.same({ 0, 0, 0, 0.125, 0.125, 0, 0.125, 0.125 }, texture.coords)
    end)

    it("are WindTools' in Group Info's style while that module is on, before Chat Text's", function()
        local both = NewClient({ windtools = true, windtoolsGroupInfo = "round", windtoolsChatClass = "flat" })
        local texture = icon(both)
        assert.are.equal("Interface\\WindTools\\ClassIcon\\warrior_round", texture.file)
        assert.are.same({ 0, 1, 0, 1 }, texture.coords)
    end)

    it("are WindTools' in Chat Text's style while its class icons are on", function()
        local client = NewClient({ windtools = true, windtoolsChatClass = "flat" })
        assert.are.equal("Interface\\WindTools\\ClassIcon\\warrior_flat", icon(client).file)
    end)

    it("are Eltruism's portraits' before WindTools' modules", function()
        local client = NewClient({ eltruism = true, windtools = true, windtoolsGroupInfo = "round" })
        assert.are.equal("Interface\\WorldStateFrame\\Icons-Classes", icon(client).file)
    end)

    it("are WindTools' in the style picked here when WindTools is picked", function()
        local client = NewClient({ windtools = true, db = { classIcons = "windtools", windtoolsClassStyle = "round" } })
        local texture = icon(client)
        assert.are.equal("Interface\\WindTools\\ClassIcon\\warrior_round", texture.file)
        assert.are.same({ 0, 1, 0, 1 }, texture.coords)
    end)

    it("are LFG - How It Should Be's own without either, for a class the style lacks, or when picked", function()
        assert.are.equal("groupfinder-icon-class-warrior", icon(NewClient()).atlas)
        local eltruism = NewClient({ eltruism = true, eltruismClassStyle = "mmt_simple" })
        assert.are.equal("groupfinder-icon-class-mage", icon(eltruism, "MAGE").atlas)
        local picked = NewClient({ eltruism = true, db = { classIcons = "addon" } })
        assert.are.equal("groupfinder-icon-class-warrior", icon(picked).atlas)
        local unknownStyle = NewClient({ eltruism = true, eltruismClassStyle = "gone" })
        assert.are.equal("groupfinder-icon-class-warrior", icon(unknownStyle).atlas)
        local wind = NewClient({ windtools = true })
        assert.are.equal("groupfinder-icon-class-monk", icon(wind, "MONK").atlas)
        local texture, shown = icon(wind, 42)
        assert.is_nil(texture.file)
        assert.is_false(shown)
    end)

    it("are WindTools' when it is picked over a loaded Eltruism, and the addon's own without it", function()
        local both = NewClient({ eltruism = true, windtools = true, db = { classIcons = "windtools" } })
        assert.are.equal("Interface\\WindTools\\ClassIcon\\warrior_flat", icon(both).file)
        local none = NewClient({ db = { classIcons = "eltruism" } })
        assert.are.equal("groupfinder-icon-class-warrior", icon(none).atlas)
    end)

    it("are on the class filter buttons, and change there with the setting", function()
        local client = NewClient({ eltruism = true, windtools = true })
        local panel = client:OpenFinder()
        local mage = panel.classButtons[2].icon
        assert.are.equal("Interface\\WorldStateFrame\\Icons-Classes", mage.file)
        client:Set("classIcons", "windtools")
        assert.are.equal("Interface\\WindTools\\ClassIcon\\mage_flat", mage.file)
        client:Set("classIcons", "addon")
        assert.are.equal("groupfinder-icon-class-mage", mage.atlas)
    end)
end)

describe("the options page", function()
    it("greys out the shadow switch without Eltruism and WindTools", function()
        local client = NewClient()
        assert.is_true(client:Option("shadow").disabled())
        assert.is_false(NewClient({ windtools = true }):Option("shadow").disabled())
    end)

    it("offers each icon source, the WindTools ones greyed out without WindTools", function()
        local client = NewClient()
        local roles, classes = client:Option("roleIcons").values, client:Option("classIcons").values
        for _, key in ipairs({ "auto", "unitframes", "addon", "elvui", "windtools" }) do
            assert.is_string(roles[key])
        end
        for _, key in ipairs({ "auto", "addon", "eltruism", "windtools" }) do
            assert.is_string(classes[key])
        end
        assert.is_true(client:Option("windtoolsClassStyle").disabled())
        assert.are.same({}, client:Option("windtoolsClassStyle").values())
        local wind = NewClient({ windtools = true })
        assert.is_false(wind:Option("windtoolsClassStyle").disabled())
        assert.are.same({ flat = "flat", round = "round" }, wind:Option("windtoolsClassStyle").values())
    end)

    it("reads and writes each setting by its key", function()
        local client = NewClient()
        local page = client:LoadOptions()
        client:Set("roleIcons", "addon")
        assert.are.equal("addon", page.get({ "roleIcons" }))
        assert.are.equal("addon", client.E.db.ElvUI_LFGSkin.roleIcons)
    end)

    it("is left out without ElvUI_Options", function()
        local client = NewClient({ noOptions = true })
        assert.is_nil(client.E.Options)
    end)
end)
