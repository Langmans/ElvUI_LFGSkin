-- The plugin's page in ElvUI's options (/ec > LFG Skin): every option read and written by its own
-- key in the profile, and the skin painted again at once.

local NAME, ns = ... ---@type string, ElvUILFGSkinNamespace
local E = ElvUI[1]
local L = LibStub("AceLocale-3.0"):GetLocale(NAME)

---@param info string[]
---@return boolean|string
local function get(info)
    return ns.db()[info[#info]] --[[@as boolean|string]]
end

---@param info string[]
---@param value boolean|string
local function set(info, value)
    ns.db()[info[#info]] = value
    ns.Update()
end

---The shadow switch does something only with Eltruism or WindTools loaded.
---@return boolean
local function noShadow()
    return not ns.look:HasShadowAddon()
end

---@return boolean
local function noWindTools()
    return _G.WindTools == nil
end

---WindTools' class icon styles, each under its own name; none without WindTools.
---@return table<string, string>
local function windtoolsStyles()
    local styles = {} ---@type table<string, string>
    local windTools = _G.WindTools
    if windTools then
        for _, style in ipairs(windTools[2].GetClassIconStyleList()) do
            styles[style] = style
        end
    end
    return styles
end

---The choice of sources, each under its name in the locale.
---@param keys string[]
---@return table<string, string>
local function sourceNames(keys)
    local names = {}
    for _, key in ipairs(keys) do
        names[key] = L["source_" .. key]
    end
    return names
end

---Adds the page; LibElvUIPlugin calls it once ElvUI_Options is loaded.
function ns.InsertOptions()
    local ACH = E.Libs.ACH
    local sources = ns.iconSources
    local page = ACH:Group(L.TITLE, nil, 50, nil, get, set)
    page.args.desc = ACH:Description(L.DESC, 1)
    page.args.shadow = ACH:Toggle(L.shadow_TITLE, L.shadow_DESC, 2, nil, nil, "full", nil, nil, noShadow)
    local roles = sourceNames({ sources.auto, sources.unitframes, sources.addon, sources.elvui, sources.windtools })
    page.args.roleIcons = ACH:Select(L.roleIcons_TITLE, L.roleIcons_DESC, 3, roles)
    local classes = sourceNames({ sources.auto, sources.addon, sources.eltruism, sources.windtools })
    page.args.classIcons = ACH:Select(L.classIcons_TITLE, L.classIcons_DESC, 4, classes)
    page.args.windtoolsClassStyle = ACH:Select(
        L.windtoolsClassStyle_TITLE,
        L.windtoolsClassStyle_DESC,
        5,
        windtoolsStyles,
        nil,
        nil,
        nil,
        nil,
        noWindTools
    )
    E.Options.args[NAME] = page
end
