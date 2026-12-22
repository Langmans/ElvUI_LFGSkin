-- A simulated client for the plugin. ElvUI: E with its media, profile and options, SetTemplate,
-- CreateBackdrop and CreateShadow as Toolkit.lua has them, the Skins module's
-- handlers, LibElvUIPlugin, AceLocale and LibAceConfigHelper. Eltruism and
-- WindTools: their shadow settings and makers, and their class and role icons. LFG - How It Should
-- Be (LFGEnhanced): its Appearance and Filters, its factories, and a group browser built from them
-- the way Browse.lua's BuildPanel builds it, each texture on the layer and with the art and colours
-- the real one gives it. NewClient() resets the globals, loads the .toc's files, then logs in.

---@class TestClientOptions
---@field name string? the folder name the plugin is loaded under, default ElvUI_LFGSkin
---@field lfg boolean? default true: LFG - How It Should Be is loaded
---@field lfgAfter boolean? LFG - How It Should Be loads after the plugin, as it does in the game
---@field openFirst boolean? the group browser is built before ElvUI starts the plugin's module
---@field noOptions boolean? ElvUI_Options not loaded
---@field db table? the plugin's settings in the profile, over its defaults
---@field eltruism boolean? Eltruism (ElvUI_EltreumUI) is loaded, with its shadows on (true) or off
---@field eltruismClassStyle string? Eltruism's portrait class icon style, default BLIZZARD
---@field windtools boolean? ElvUI_WindTools is loaded, with its skins on (true) or off
---@field windtoolsShadow boolean? WindTools' own shadow option, default on
---@field windtoolsRolePack string? WindTools' LFG list role icon pack, default SQUARE
---@field windtoolsLFGList boolean? WindTools' LFG list module with its role icons, default on
---@field windtoolsUnitRoles string? WindTools' unit frame role icons on, in this pack
---@field windtoolsGroupInfo string? WindTools' Group Info tooltip on, with class icons in this style
---@field windtoolsChatClass string? WindTools' Chat Text class icons on, in this style
---@field eltruismUnitRoles boolean? Eltruism's unit frame role icons on
---@field eltruismHideDPS boolean? Eltruism's unit frame role icons hide the damage icon
---@field eltruismClassIcons boolean? Eltruism's portrait class icons, default on
---@field autoMatch boolean? the browser has the Auto match check box
---@field playstyleSkinned boolean? LFG - How It Should Be skinned its playstyle drop-down itself
---@field selectedClass boolean? the first class filter is on when the browser is built

---@param t table
---@return table
local function copy(t)
    local c = {}
    for k, v in pairs(t) do
        c[k] = type(v) == "table" and copy(v) or v
    end
    return c
end

-- ShowFilterSelection's border colours (Browse.lua): selected class, selected role, excluded,
-- neutral.
FILTER_BORDER = {
    class = { 0.25, 0.90, 0.35, 1 },
    role = { 0.96, 0.73, 0.37, 1 },
    excluded = { 0.89, 0.30, 0.23, 1 },
    neutral = { 0.54, 0.42, 0.29, 1 },
}

-- The text colour Eltruism's Ace3 skin gives a button's caption (its class colour, a paladin's).
ELTRUISM_TEXT = { 0.96, 0.55, 0.73, 1 }

-- BackdropTemplate's pieces (Backdrop.lua): eight on the border layer, the centre on the background.
BACKDROP_PIECES = {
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

---@param opts TestClientOptions?
function NewClient(opts)
    opts = opts or {}
    local name = opts.name or "ElvUI_LFGSkin"
    local client = { modules = {}, ns = {}, NAME = name, errors = {}, listeners = {} }

    function wipe(t)
        for k in pairs(t) do
            t[k] = nil
        end
        return t
    end

    function CreateColor(r, g, b, a)
        return { r = r, g = g, b = b, a = a }
    end

    function hooksecurefunc(object, method, hook)
        if hook == nil then
            object, method, hook = _G, object, method
        end
        local original = object[method]
        object[method] = function(...)
            local results = { original(...) }
            hook(...)
            return unpack(results)
        end
    end

    ---A texture as the client keeps one: its layer and sublevel, its art (a file, an atlas or a
    ---colour), its coordinates, alpha and vertex colour.
    ---@param layer string?
    ---@param sublevel number?
    ---@return table
    local function Texture(layer, sublevel)
        local t = { layer = layer or "ARTWORK", sublevel = sublevel or 0, alpha = 1, shown = true }
        function t:IsObjectType(kind)
            return kind == "Texture"
        end
        function t:GetDrawLayer()
            return self.layer, self.sublevel
        end
        function t:SetTexture(file)
            self.file, self.atlas, self.color = file, nil, nil
        end
        function t:SetAtlas(atlas)
            self.atlas, self.file, self.color = atlas ~= "" and atlas or nil, nil, nil
        end
        function t:GetAtlas()
            return self.atlas
        end
        function t:SetColorTexture(r, g, b, a)
            self.color, self.file, self.atlas = { r, g, b, a or 1 }, nil, nil
        end
        -- In the client a texture's alpha is its vertex colour's: a vertex colour or a gradient
        -- makes a texture that was set to alpha 0 seen again (the probe in the game showed it on
        -- the backdrop's border, and on LFG's gradients). Only Hide keeps it away.
        function t:SetGradient(_, from, to)
            self.gradient = { from, to }
            self.alpha = 1
        end
        function t:SetTexCoord(...)
            self.coords = { ... }
        end
        function t:SetVertexColor(r, g, b, a)
            self.vertex = { r, g, b, a or 1 }
            self.alpha = a or 1
        end
        function t:SetDesaturated(value)
            self.desaturated = value
        end
        function t:SetAlpha(a)
            self.alpha = a
        end
        function t:GetAlpha()
            return self.alpha
        end
        function t:Show()
            self.shown = true
        end
        function t:Hide()
            self.shown = false
        end
        function t:SetShown(shown)
            self.shown = shown
        end
        function t:SetSize() end
        ---SetAllPoints as the client keeps it: two points against the target.
        function t:SetAllPoints(target)
            self.points = { { "TOPLEFT", target, "TOPLEFT" }, { "BOTTOMRIGHT", target, "BOTTOMRIGHT" } }
        end
        function t:GetNumPoints()
            return self.points and #self.points or 0
        end
        function t:GetPoint(i)
            return unpack(self.points[i])
        end
        return t
    end
    client.Texture = Texture

    ---A frame as the client makes one, with the backdrop API on every frame (ElvUI's SetTemplate
    ---adds BackdropTemplate where it is missing), ElvUI's toolkit, and the scripts a test can fire.
    ---@param kind string? the object type, default "Frame"
    ---@param parent table?
    ---@param frameName string? a global name, as CreateFrame's
    ---@return table
    local function Frame(kind, parent, frameName)
        local f = {
            kind = kind or "Frame",
            children = {},
            regions = {},
            points = {},
            scripts = {},
            shown = true,
            alpha = 1,
            width = 100,
            parent = parent,
            name = frameName,
        }
        if frameName then _G[frameName] = f end
        f.level = parent and parent.level + 1 or 1
        if parent then parent.children[#parent.children + 1] = f end
        function f:IsObjectType(objectType)
            return self.kind == objectType
        end
        function f:GetObjectType()
            return self.kind
        end
        function f:GetParent()
            return self.parent
        end
        function f:GetChildren()
            return unpack(self.children)
        end
        function f:GetRegions()
            return unpack(self.regions)
        end
        function f:CreateTexture(_, layer, _, sublevel)
            local t = Texture(layer, sublevel)
            self.regions[#self.regions + 1] = t
            return t
        end
        function f:CreateFontString()
            local s = { text = "" }
            function s:IsObjectType(kind)
                return kind == "FontString"
            end
            function s:SetText(text)
                self.text = text
            end
            ---A font object brings its own font and colour.
            function s:SetFontObject(font)
                self.font, self.color = font, nil
            end
            function s:GetFontObject()
                return self.font
            end
            function s:SetTextColor(r, g, b, a)
                self.color = { r, g, b, a or 1 }
            end
            function s:GetTextColor()
                return unpack(self.color or { 1, 0.82, 0, 1 })
            end
            ---Toolkit.lua's FontTemplate: ElvUI's font at its size and outline from the profile.
            function s:FontTemplate()
                self.font = "ElvUI"
            end
            self.regions[#self.regions + 1] = s
            return s
        end
        function f:SetPoint(point, relative, ...)
            self.points[#self.points + 1] = { point, relative, ... }
        end
        function f:GetNumPoints()
            return #self.points
        end
        function f:GetPoint(i)
            return unpack(self.points[i or 1])
        end
        function f:SetAllPoints(target)
            self.allPoints = target
        end
        function f:GetWidth()
            return self.width
        end
        function f:SetWidth(width)
            self.width = width
        end
        function f:GetHeight()
            return self.height
        end
        function f:SetHeight(height)
            self.height = height
        end
        function f:SetSize(width, height)
            self.width, self.height = width, height
        end
        function f:GetFrameLevel()
            return self.level
        end
        function f:SetFrameLevel(level)
            self.level = level
        end
        function f:SetAlpha(a)
            self.alpha = a
        end
        function f:Show()
            self.shown = true
        end
        function f:Hide()
            self.shown = false
        end
        function f:IsShown()
            return self.shown
        end
        function f:SetScript(script, fn)
            self.scripts[script] = fn
        end
        function f:HookScript(script, fn)
            local old = self.scripts[script]
            self.scripts[script] = function(...)
                if old then old(...) end
                fn(...)
            end
        end
        function f:Fire(script)
            if self.scripts[script] then self.scripts[script](self) end
        end
        function f:RegisterEvent(event)
            client.listeners[event] = client.listeners[event] or {}
            client.listeners[event][self] = true
        end
        function f:UnregisterEvent(event)
            client.listeners[event][self] = nil
        end
        ---BackdropTemplate's SetBackdrop: its pieces are textures of the frame itself, made the
        ---first time and kept by every later SetBackdrop (ElvUI's SetTemplate reuses them).
        function f:SetBackdrop(backdrop)
            self.backdrop = backdrop
            if not backdrop or self.Center then return end
            for _, piece in ipairs(BACKDROP_PIECES) do
                self[piece] = self:CreateTexture(nil, piece == "Center" and "BACKGROUND" or "BORDER")
            end
        end
        function f:SetBackdropColor(r, g, b, a)
            self.backdropColor = { r, g, b, a or 1 }
            if self.Center then self.Center:SetVertexColor(r, g, b, a) end
        end
        function f:SetBackdropBorderColor(r, g, b, a)
            self.borderColor = { r, g, b, a or 1 }
            if not self.Center then return end
            for _, piece in ipairs(BACKDROP_PIECES) do
                if piece ~= "Center" then self[piece]:SetVertexColor(r, g, b, a) end
            end
        end
        function f:SetThumbTexture(texture)
            self.thumb = texture
        end
        function f:GetThumbTexture()
            return self.thumb
        end
        function f:SetTemplate(...)
            return client.E:SetTemplate(self, ...)
        end
        ---Toolkit.lua's CreateBackdrop: a frame under this one, on the template.
        function f:CreateBackdrop(template)
            self.backdrop = Frame("Frame", self)
            self.backdrop:SetTemplate(template)
        end
        function f:CreateShadow(size)
            self.shadow = Frame("Frame", self)
            self.shadow.length = size
        end
        return f
    end
    client.Frame = Frame
    -- As on Forever: a DropdownButton is a Button with Blizzard's DropdownButtonMixin.
    function CreateFrame(kind, _, parent)
        if kind ~= "DropdownButton" then return Frame(kind, parent) end
        local f = Frame("Button", parent)
        function f:SetupMenu() end
        return f
    end
    UIParent = Frame("Frame")
    CLASS_ICON_TCOORDS = { WARRIOR = { 0, 0.25, 0, 0.25 }, MAGE = { 0.25, 0.5, 0, 0.25 } }

    -- LibStub with the libraries the plugin asks for.
    local locales = {}
    local ACH = {}
    function ACH:Group(groupName, desc, order, childGroups, get, set)
        return { type = "group", name = groupName, desc = desc, order = order, get = get, set = set, args = {} }
    end
    function ACH:Toggle(toggleName, desc, order, _, _, width, get, set, disabled)
        return {
            type = "toggle",
            name = toggleName,
            desc = desc,
            order = order,
            width = width,
            get = get,
            set = set,
            disabled = disabled,
        }
    end
    function ACH:Select(selectName, desc, order, values, _, width, get, set, disabled)
        return {
            type = "select",
            name = selectName,
            desc = desc,
            order = order,
            values = values,
            width = width,
            get = get,
            set = set,
            disabled = disabled,
        }
    end
    function ACH:Description(descName, order)
        return { type = "description", name = descName, order = order }
    end
    local libs = {
        ["AceLocale-3.0"] = {
            NewLocale = function(_, app, _, isDefault)
                if not isDefault then return nil end
                locales[app] = setmetatable({}, {
                    __newindex = function(t, k, v)
                        rawset(t, k, v == true and k or v)
                    end,
                })
                return locales[app]
            end,
            GetLocale = function(_, app)
                return locales[app]
            end,
        },
        ["LibElvUIPlugin-1.0"] = {
            RegisterPlugin = function(_, pluginName, callback)
                client.plugin = pluginName
                client.optionsCallback = callback
            end,
        },
    }
    -- LibStub as the real one: called for a library, NewLibrary to register one (the .toc's own
    -- libraries, loaded from Libs/ like the addon's files).
    LibStub = setmetatable({
        NewLibrary = function(_, major)
            libs[major] = {}
            return libs[major]
        end,
    }, {
        __call = function(_, libName)
            return assert(libs[libName], "no library " .. libName)
        end,
    })

    -- ElvUI: the engine, its profile defaults (P), private defaults (V) and media.
    local E = { frames = {}, Libs = { ACH = ACH } }
    local P, V = { general = {} }, { general = {} }
    E.media = {
        backdropcolor = { r = 0.1, g = 0.1, b = 0.1 },
        backdropfadecolor = { r = 0.06, g = 0.06, b = 0.06, a = 0.8 },
        bordercolor = { r = 0, g = 0, b = 0 },
        rgbvaluecolor = { r = 0.09, g = 0.52, b = 0.82 },
        blankTex = "Interface\\ElvUI\\Blank",
    }
    E.Media = {
        Textures = {
            PlusButton = "Interface\\ElvUI\\PlusButton",
            MinusButton = "Interface\\ElvUI\\MinusButton",
            Tank = "Interface\\ElvUI\\Tank",
            Healer = "Interface\\ElvUI\\Healer",
            DPS = "Interface\\ElvUI\\DPS",
        },
    }
    E.Options = not opts.noOptions and { args = {} } or nil
    client.E = E

    ---Toolkit.lua's SetTemplate: ElvUI's blank backdrop, its colours (the faded one for
    ---"Transparent", the frame's customBackdropAlpha over the alpha), the border colour.
    function E:SetTemplate(frame, template)
        frame.template = template or "Default"
        frame:SetBackdrop({ edgeFile = self.media.blankTex, bgFile = self.media.blankTex, edgeSize = 1 })
        local c = template == "Transparent" and self.media.backdropfadecolor or self.media.backdropcolor
        local a = frame.customBackdropAlpha or (template == "Transparent" and c.a) or 1
        frame:SetBackdropColor(c.r, c.g, c.b, a)
        local b = self.media.bordercolor
        frame:SetBackdropBorderColor(b.r, b.g, b.b, 1)
        self.frames[frame] = true
    end
    function E:UpdateMedia(_) end

    local S = {}
    -- Skins.lua's handlers: each marks the frame with what handled it and how often. HandleButton
    -- puts the button on the template, as the real one does.
    for _, handler in ipairs({ "HandleButton", "HandleEditBox", "HandleCheckBox", "HandleDropDownBox" }) do
        S[handler] = function(_, frame, arg)
            frame.handled, frame.handledArg = handler, arg
            frame.handledTimes = (frame.handledTimes or 0) + 1
            if handler == "HandleButton" then frame:SetTemplate() end
        end
    end
    -- UnitFrames: the role icons the unit frames show, ElvUI's own until an edit replaces them.
    local UF = {
        RoleIconTextures = {
            TANK = E.Media.Textures.Tank,
            HEALER = E.Media.Textures.Healer,
            DAMAGER = E.Media.Textures.DPS,
        },
    }
    client.UF = UF
    function E:GetModule(moduleName)
        return ({ Skins = S, UnitFrames = UF })[moduleName]
    end
    function E:NewModule(moduleName)
        local module = { name = moduleName }
        function module:GetName()
            return self.name
        end
        function module:SecureHook(object, method, handler)
            hooksecurefunc(object, method, function(...)
                self[handler](self, ...)
            end)
        end
        client.modules[moduleName] = module
        return module
    end
    function E:RegisterModule(moduleName)
        client.registered = moduleName
    end
    ElvUI = { E, {}, V, P, {} }

    -- LFG - How It Should Be: what the plugin wraps, and the group browser it builds.
    _G.LFGEnhanced, _G.LFGBrowseFrame, _G.LFGEnhancedBrowseTooltip = nil, nil, nil
    local lfg, filterButton, showSelection
    if opts.lfg ~= false then
        lfg = {}
        lfg.Filters = {
            Readable = function(value, kind)
                if type(value) == kind then return value end
            end,
        }
        local appearance = {}
        function appearance:SetRoleGlyph(texture, icon, isGroup)
            texture:SetAtlas("groupfinder-icon-role-" .. (isGroup and "large" or "micro") .. "-" .. icon)
        end
        ---Hides the texture for what is not a class token, as the real one does.
        function appearance:SetClassIcon(texture, class)
            if type(class) ~= "string" then
                texture:Hide()
                return false
            end
            texture:SetAtlas("groupfinder-icon-class-" .. class:lower())
            texture:Show()
            return true
        end
        lfg.Appearance = appearance

        ---MakePanelButton (Details.lua): a BackdropTemplate button with Blizzard's tooltip border,
        ---its paper, highlight, pushed and disabled art, and its label.
        local function panelButton(parent, text)
            local button = Frame("Button", parent)
            button:SetBackdrop({ edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 8 })
            button.paper = button:CreateTexture(nil, "BACKGROUND")
            button.paper:SetColorTexture(0.1, 0.08, 0.07, 1)
            button.highlight = button:CreateTexture(nil, "HIGHLIGHT")
            button.pressed = button:CreateTexture(nil, "ARTWORK")
            button.label = button:CreateFontString()
            button.label:SetText(text)
            return button
        end
        function lfg.CreateDarkPanelButton(parent, _, text)
            return panelButton(parent, text)
        end
        function lfg.CreateBurgundyPanelButton(parent, _, text)
            local button = panelButton(parent, text)
            return button, button.label
        end
        function lfg.CreateWhisperPanelButton(parent, label)
            return lfg.CreateBurgundyPanelButton(parent, label, "Whispers")
        end
        function lfg.CreateClosePanelButton(parent, label)
            local button = lfg.CreateBurgundyPanelButton(parent, label, "")
            button.cross = Frame("Frame", button)
            return button
        end
        function lfg.CreateBrowseSidePanel(parent)
            local drawer = Frame("Frame", parent)
            drawer.background = drawer:CreateTexture(nil, "BACKGROUND")
            drawer.background:SetColorTexture(0.1, 0.08, 0.07, 1)
            drawer:SetBackdrop({ edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12 })
            return drawer
        end

        ---MakeFilterButton (Browse.lua): hover, border and fill, the border showing the state.
        function filterButton(parent)
            local button = Frame("Button", parent)
            button.hover = button:CreateTexture(nil, "HIGHLIGHT")
            button.hover:SetColorTexture(1, 0.79, 0.51, 0.28)
            button.border = button:CreateTexture(nil, "BACKGROUND")
            button.fill = button:CreateTexture(nil, "BACKGROUND", nil, 1)
            button.icon = button:CreateTexture(nil, "ARTWORK")
            return button
        end
        ---ShowFilterSelection (Browse.lua): selected true, false (excluded) or nil.
        function showSelection(button, selected)
            button.selected = selected
            local c = selected == true and (button.isClassFilter and FILTER_BORDER.class or FILTER_BORDER.role)
                or selected == false and FILTER_BORDER.excluded
                or FILTER_BORDER.neutral
            button.border:SetColorTexture(unpack(c))
            button.fill:SetColorTexture(0.2, 0.15, 0.12, 1)
        end
        client.ShowFilterSelection = showSelection

        ---addon.CreateListingPane (Listings.lua): a header on Blizzard's list art with its fold
        ---icons, the filter bar, a body holding the rows' container, and the scroll bar.
        function lfg.CreateListingPane(parent, options)
            local pane = Frame("Frame", parent)
            local header = Frame(options.onClose and "Frame" or "Button", pane)
            pane.header = header
            header.fill = header:CreateTexture(nil, "BACKGROUND")
            header.fill:SetAtlas("common-button-list-collapseExpand")
            if not options.onClose then
                header.collapse = header:CreateTexture(nil, "ARTWORK")
                header.collapse:SetAtlas("common-button-list-minus")
                header.expand = header:CreateTexture(nil, "ARTWORK")
                header.expand:SetAtlas("common-button-list-plus")
            else
                lfg.CreateClosePanelButton(header)
            end
            if options.createFilters then
                local filterBar = Frame("Frame", pane)
                filterBar.fill = filterBar:CreateTexture(nil, "BACKGROUND")
                filterBar.fill:SetColorTexture(0.14, 0.115, 0.087, 0.98)
                filterBar.rule = filterBar:CreateTexture(nil, "BORDER")
                pane.filterBar = filterBar
                options.createFilters(filterBar)
            end
            local body = Frame("Frame", pane)
            local container = Frame("Frame", body)
            pane.container = container
            local scroll = Frame("Slider", pane)
            scroll.track = scroll:CreateTexture(nil, "BACKGROUND")
            scroll.track:SetAtlas("!minimal-scrollbar-track-middle")
            local thumb = scroll:CreateTexture(nil, "ARTWORK")
            thumb:SetAtlas("minimal-scrollbar-small-thumb-middle")
            scroll:SetThumbTexture(thumb)
            pane.scroll = scroll
            ---Rows are made as the list needs them (MakeListingRow), never taken away.
            ---A whisper row (options.classLabel) has a bordered frame as its selection, no marker.
            function pane:SetListings(count)
                for _ = #container.children + 1, count do
                    local row = Frame("Button", container)
                    row.fill = row:CreateTexture(nil, "BACKGROUND")
                    row.hover = row:CreateTexture(nil, "HIGHLIGHT")
                    row.hover:SetColorTexture(1, 0.79, 0.51, 0.23)
                    if options.classLabel then
                        row.selection = Frame("Frame", row)
                        row.selection:SetBackdropBorderColor(0.85, 0.65, 0.36, 0.96)
                    else
                        row.selection = row:CreateTexture(nil, "BACKGROUND", nil, 1)
                        row.selection:SetColorTexture(0.83, 0.57, 0.30, 0.38)
                        row.marker = row:CreateTexture(nil, "ARTWORK")
                        row.marker:SetColorTexture(0.97, 0.73, 0.38, 1)
                    end
                    row.newPlayerFriendlyIcon = Frame("Button", row)
                end
            end
            return pane
        end
        function lfg.AttachAutoSearch()
            client.autoSearchAttached = true
        end
        _G.LFGEnhanced = lfg
    end
    client.lfg = lfg

    ---Browse.lua's Attach and BuildPanel: the group browser in LFGBrowseFrame, each part made by
    ---the factory Browse.lua calls, then AttachAutoSearch, as the real one runs it after
    ---BuildPanel. Nothing happens a second time, as Attach returns once the panel exists.
    function client:OpenFinder()
        if self.panel or not lfg then return self.panel end
        local browse = Frame("Frame", UIParent, "LFGBrowseFrame")
        local tooltip = Frame("GameTooltip", UIParent, "LFGEnhancedBrowseTooltip")
        tooltip.NineSlice = Frame("Frame", tooltip)
        tooltip.NineSlice.Center = tooltip.NineSlice:CreateTexture(nil, "BACKGROUND")
        -- ElvUI's backdrop centre, on the same layer, and the addon's black backing.
        tooltip.center = tooltip:CreateTexture(nil, "BACKGROUND", nil, -8)
        tooltip.center:SetAllPoints(tooltip)
        tooltip.backing = tooltip:CreateTexture(nil, "BACKGROUND", nil, -8)
        tooltip.backing:SetAllPoints(tooltip.NineSlice.Center)
        tooltip.backing:SetColorTexture(0, 0, 0, 1)
        tooltip:CreateTexture(nil, "BORDER")
        local panel = Frame("Frame", browse)
        panel:SetPoint("TOPLEFT", browse, "TOPLEFT", 4, -82)
        local header = Frame("Frame", browse)
        header:SetPoint("TOPLEFT", browse, "TOPLEFT", 4, -21)
        header:SetPoint("BOTTOMRIGHT", panel, "TOPRIGHT", 0, 0)
        header.fill = header:CreateTexture(nil, "OVERLAY", nil, 7)
        header.fill:SetColorTexture(1, 1, 1, 1)
        local unrelated = Frame("Frame", browse)
        unrelated:SetPoint("CENTER")
        panel.backing = panel:CreateTexture(nil, "BACKGROUND")
        panel.backing:SetColorTexture(0.10, 0.081, 0.067, 1)
        panel.background = panel:CreateTexture(nil, "BORDER")
        panel.background:SetAtlas("groupfinder-background")
        panel.body = Frame("Frame", panel)
        local roleButtons, classButtons = {}, {}
        -- A WowStyle1DropdownTemplate drop-down: on Forever a Button (not of the DropdownButton
        -- object type) with Blizzard's DropdownButtonMixin, so SetupMenu.
        local function dropdown(parent, width)
            local d = Frame("Button", parent)
            d.width = width
            function d:SetupMenu() end
            return d
        end
        -- MakeGroupRoleFilters: a row in the filter bar, with a Has and a Needs bar of role buttons.
        local function groupFilters(filterBar)
            local row = Frame("Frame", filterBar)
            for _ = 1, 2 do
                local bar = Frame("Frame", row)
                for _, role in ipairs({ "tank", "heal", "dps" }) do
                    local button = filterButton(bar)
                    lfg.Appearance:SetRoleGlyph(button.icon, role)
                    roleButtons[#roleButtons + 1] = button
                end
            end
        end
        local function playerFilter(bar)
            bar.dropdown = dropdown(bar, 120)
            bar.plainButton = Frame("Button", bar)
        end
        panel.groups = lfg.CreateListingPane(panel.body, { createFilters = groupFilters })
        panel.players = lfg.CreateListingPane(panel.body, { createFilters = playerFilter })
        panel.whisperWindow = lfg.CreateBrowseSidePanel(panel)
        panel.whispers = lfg.CreateListingPane(panel.whisperWindow, { onClose = true, classLabel = true })
        panel.details = lfg.CreateBrowseSidePanel(panel)
        -- The footer: Whispers taller, with its own bigger font, than Settings.
        panel.whispersButton = lfg.CreateWhisperPanelButton(panel)
        panel.whispersButton:SetSize(132, 30)
        panel.whispersButton.label:SetFontObject("LFGHowItShouldBeWhispersFont")
        panel.tutorialOptionsButton = lfg.CreateDarkPanelButton(panel, nil, "Settings")
        panel.tutorialOptionsButton.label:SetFontObject("GameFontNormal")
        panel.tutorialOptionsButton:SetSize(90, 28)
        panel.delistButton = lfg.CreateBurgundyPanelButton(panel, nil, "Delist")
        panel.languageDropdown = dropdown(panel, 150)
        panel.playstyleDropdown = dropdown(panel, 150)
        panel.elvuiPlaystyleSkinned = opts.playstyleSkinned
        if opts.autoMatch then
            panel.autoMatchButton = Frame("Button", panel)
            panel.autoMatchButton.check = Frame("CheckButton", panel.autoMatchButton)
        end
        -- MakeFilters: the tray, its rule, the class bar, Clear filters and the level range.
        local tray = Frame("Frame", panel)
        panel.tutorialFilterTray = tray
        tray.rule = tray:CreateTexture(nil, "BORDER")
        tray.clear = lfg.CreateDarkPanelButton(tray, nil, "Clear filters")
        local levelRow = Frame("Frame", tray)
        panel.levelRange = levelRow
        levelRow.minLevel = Frame("EditBox", levelRow)
        levelRow.maxLevel = Frame("EditBox", levelRow)
        local classBar = Frame("Frame", tray)
        for _, class in ipairs({ "WARRIOR", "MAGE" }) do
            local button = filterButton(classBar)
            button.icon:SetAtlas("groupfinder-icon-class-" .. class:lower())
            button.isClassFilter = true
            classButtons[#classButtons + 1] = button
        end
        classButtons[1].selected = opts.selectedClass or nil
        panel.filterFill = panel:CreateTexture(nil, "BORDER", nil, 1)
        panel.filterFill:SetColorTexture(1, 1, 1, 1)
        -- UpdateHeaderGradient: both fills coloured again whenever the tray changes size.
        tray:HookScript("OnSizeChanged", function()
            header.fill:SetGradient("VERTICAL", {}, {})
            panel.filterFill:SetGradient("VERTICAL", {}, {})
        end)
        panel.footerRule = panel:CreateTexture(nil, "BORDER")
        ---UpdateFilterControls: every filter button shows its state again.
        function panel.UpdateFilterControls()
            for _, button in ipairs(classButtons) do
                showSelection(button, button.selected)
            end
            for _, button in ipairs(roleButtons) do
                showSelection(button, button.selected)
            end
        end
        panel.UpdateFilterControls()
        panel.roleButtons, panel.classButtons, panel.headerBackground = roleButtons, classButtons, header
        self.panel = panel
        lfg.AttachAutoSearch(browse)
        return panel
    end

    ---Runs an event's OnEvent on every frame registered for it.
    function client:Event(event, ...)
        local frames = {}
        for frame in pairs(self.listeners[event] or {}) do
            frames[#frames + 1] = frame
        end
        for _, frame in ipairs(frames) do
            frame.scripts.OnEvent(frame, event, ...)
        end
    end

    -- The plugin's files. As seen in the game, LFG - How It Should Be may load after it, its
    -- OptionalDeps notwithstanding.
    if opts.lfgAfter then _G.LFGEnhanced = nil end
    for _, file in ipairs(TOC_FILES) do
        assert(loadfile(file))(name, client.ns)
    end
    if opts.lfgAfter and lfg then
        _G.LFGEnhanced = lfg
        client:Event("ADDON_LOADED", "SomeOtherAddon")
        client:Event("ADDON_LOADED", "LFG - How It Should Be")
    end

    -- Login: ElvUI reads the profile and private settings, defaults included.
    E.db = copy(P)
    E.private = copy(V)
    for k, v in pairs(opts.db or {}) do
        E.db[name][k] = v
    end
    -- WindTools: its settings, its Skins module's CreateShadow, its role icons and class icons.
    _G.WindTools = nil
    if opts.windtools ~= nil then
        E.db.WT = {
            tooltips = {
                groupInfo = {
                    enable = opts.windtoolsGroupInfo ~= nil,
                    classIconStyle = opts.windtoolsGroupInfo or "flat",
                },
            },
            social = {
                chatText = {
                    enable = true,
                    classIcon = opts.windtoolsChatClass ~= nil,
                    classIconStyle = opts.windtoolsChatClass or "flatborder2",
                },
            },
        }
        E.private.WT = {
            skins = { enable = opts.windtools, shadow = opts.windtoolsShadow ~= false },
            misc = {
                lfgList = {
                    enable = opts.windtoolsLFGList ~= false,
                    icon = { enable = true, pack = opts.windtoolsRolePack or "SQUARE" },
                },
            },
            unitFrames = {
                roleIcon = { enable = opts.windtoolsUnitRoles ~= nil, roleIconStyle = opts.windtoolsUnitRoles },
            },
        }
        local W = {
            Modules = {
                Skins = {
                    CreateShadow = function(_, frame)
                        frame.shadow = Frame("Frame", frame)
                        frame.shadow.wind = true
                    end,
                },
            },
            Media = {
                Textures = { ROLES = "Interface\\WindTools\\Roles" },
                RoleIcons = {
                    HEXAGON = {
                        TANK = "Interface\\WindTools\\Hexagon\\Tank",
                        HEALER = "Interface\\WindTools\\Hexagon\\Healer",
                        DAMAGER = "Interface\\WindTools\\Hexagon\\DPS",
                    },
                },
            },
        }
        local F = {
            GetRoleTexCoord = function(role)
                return 0.1, 0.2, 0.3, role == "TANK" and 0.4 or 0.5
            end,
            ---Media.lua's: nil for a class not in CLASS_SORT_ORDER.
            GetClassIconWithStyle = function(class, style)
                if not CLASS_ICON_TCOORDS[class] then return nil end
                return "Interface\\WindTools\\ClassIcon\\" .. class:lower() .. "_" .. style
            end,
            GetClassIconStyleList = function()
                return { "flat", "round" }
            end,
        }
        _G.WindTools = { W, F }
        -- Its RoleIcon module: the unit frames' role icons become the pack picked there.
        if opts.windtoolsUnitRoles then UF.RoleIconTextures = W.Media.RoleIcons[opts.windtoolsUnitRoles] end
    end
    -- Eltruism: its shadow settings and ShadowColor, and its class icon styles.
    _G.ElvUI_EltreumUI = nil
    if opts.eltruism ~= nil then
        E.db.ElvUI_EltreumUI = {
            skins = { shadow = { enable = opts.eltruism, length = 4 } },
            unitframes = {
                portraits = {
                    general = {
                        classicons = opts.eltruismClassIcons ~= false,
                        classiconstyle = opts.eltruismClassStyle or "BLIZZARD",
                    },
                },
            },
            otherstuff = {
                eltruismroleicons = opts.eltruismUnitRoles == true,
                eltruismroleiconsdisabledps = opts.eltruismHideDPS == true,
            },
        }
        -- Its UnitframeRoleIcons: the unit frames' role icons become its style, the damage one an
        -- empty texture when hidden.
        if opts.eltruismUnitRoles then
            UF.RoleIconTextures = {
                TANK = "Interface\\Eltruism\\ELTRUISM\\Tank",
                HEALER = "Interface\\Eltruism\\ELTRUISM\\Healer",
                DAMAGER = opts.eltruismHideDPS and "Interface\\Eltruism\\None" or "Interface\\Eltruism\\ELTRUISM\\DPS",
            }
        end
        -- Its Ace3 skin hooks S:HandleButton: a hover fader, and the caption it finds (Text, text
        -- or <name>Text) in its text colour.
        hooksecurefunc(S, "HandleButton", function(_, button)
            button.EltruismAnimation = true
            local text = button.Text or button.text
            if text then text:SetTextColor(unpack(ELTRUISM_TEXT)) end
        end)
        _G.ElvUI_EltreumUI = {
            ShadowColor = function(_, shadow)
                shadow.colored = true
            end,
            ClassIcons = {
                data = { WARRIOR = { texCoords = { 0, 0, 0, 0.125, 0.125, 0, 0.125, 0.125 } } },
                mMT = {
                    BLIZZARD = { texture = "Interface\\WorldStateFrame\\Icons-Classes", texCoords = CLASS_ICON_TCOORDS },
                    mmt_simple = { texture = "Interface\\Eltruism\\mmt_simple" },
                },
                Custom = {},
            },
        }
    end
    -- ElvUI's Skins keeps the addon callbacks it was given but, as seen in the game, runs none for
    -- an addon loaded before the plugin: only the plugin's module starts.
    if opts.openFirst then client:OpenFinder() end
    for _, module in pairs(client.modules) do
        module:Initialize()
    end

    ---Loads ElvUI_Options: LibElvUIPlugin runs the plugin's callback.
    function client:LoadOptions()
        self.optionsCallback()
        return E.Options.args[name]
    end
    ---An option on the plugin's page by its key.
    function client:Option(key)
        return self:LoadOptions().args[key]
    end
    ---Changes a setting as its option on the page does.
    function client:Set(key, value)
        self:LoadOptions().set({ key }, value)
    end
    return client
end
