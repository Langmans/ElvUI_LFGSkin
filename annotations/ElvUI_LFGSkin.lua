---@meta
-- Editor-only types: the parts of ElvUI, Eltruism, WindTools and LFG - How It Should Be the plugin
-- touches, as their own code defines them (ElvUI's General\Core.lua, Toolkit.lua and Skins.lua;
-- Eltruism's Media\ClassIcons.lua; WindTools' Media\Media.lua; LFG - How It Should Be's
-- Appearance.lua, Details.lua, Listings.lua and Browse.lua), and the plugin's own tables. Not in
-- the .toc, not in releases.

---ElvUI's global: { E, L, V, P, G }; the plugin uses the engine and the profile defaults.
---@class ElvUIGlobal
---@field [1] ElvUIEngine
---@field [4] table<string, table> profile defaults (P)

---@type ElvUIGlobal
ElvUI = nil

---An ElvUI colour: a table with r, g, b and sometimes a.
---@class ElvUIColor
---@field r number
---@field g number
---@field b number
---@field a? number

---@class ElvUIMedia
---@field backdropcolor ElvUIColor
---@field backdropfadecolor ElvUIColor
---@field bordercolor ElvUIColor
---@field rgbvaluecolor ElvUIColor

---@class ElvUIEngine
---@field media ElvUIMedia
---@field Media {Textures: table<string, string>} ElvUI's media paths: Tank, Healer, DPS, MinusButton, PlusButton
---@field db table<string, any> the profile; the plugin's settings under its folder name
---@field public private table<string, any> the private settings
---@field Libs {ACH: LibAceConfigHelper}
---@field Options {args: table<string, table>}
---@field NewModule fun(self: ElvUIEngine, name: string, ...: string): ElvUILFGSkinModule
---@field RegisterModule fun(self: ElvUIEngine, name: string)
---@field GetModule fun(self: ElvUIEngine, name: string): any
---@field UpdateMedia fun(self: ElvUIEngine, mediaType: string?)

---@class ElvUILFGSkinModule
---@field GetName fun(self: ElvUILFGSkinModule): string
---@field SecureHook fun(self: ElvUILFGSkinModule, object: table, method: string, handler: string)

---ElvUI's Skins module (Skins.lua): what the plugin uses of it.
---@class ElvUISkins
---@field HandleButton fun(self: ElvUISkins, button: Frame)
---@field HandleEditBox fun(self: ElvUISkins, editBox: Frame)
---@field HandleDropDownBox fun(self: ElvUISkins, dropdown: Frame, width: number?)
---@field HandleCheckBox fun(self: ElvUISkins, checkbox: Frame)

---@class ElvUIUnitFrames
---@field RoleIconTextures table<string, string> the role icons the unit frames show, by role token; Eltruism and WindTools replace it

---@class LibElvUIPlugin
---@field RegisterPlugin fun(self: LibElvUIPlugin, name: string, callback: fun())

---ElvUI's LibAceConfigHelper: the option builders the page uses.
---@class LibAceConfigHelper
---@field Group fun(self: LibAceConfigHelper, name: string, desc: string?, order: number, childGroups: string?, get: function?, set: function?, disabled: function?): {args: table<string, table>}
---@field Select fun(self: LibAceConfigHelper, name: string, desc: string?, order: number, values: table<string, string>|fun(): table<string, string>, confirm: boolean?, width: (string|number)?, get: function?, set: function?, disabled: function?): table
---@field Toggle fun(self: LibAceConfigHelper, name: string, desc: string?, order: number, tristate: boolean?, confirm: boolean?, width: (string|number)?, get: function?, set: function?, disabled: function?): table
---@field Description fun(self: LibAceConfigHelper, name: string, order: number): table

---ElvUI's Toolkit adds these to every frame; the plugin marks the frames it painted.
---@class Frame
---@field SetTemplate fun(self: Frame, template: string?)
---@field CreateShadow fun(self: Frame, size: number?)
---@field shadow? Frame the shadow CreateShadow made
---@field customBackdropAlpha? number the alpha SetTemplate gives the backdrop over the template's
---@field SetBackdropColor fun(self: Frame, r: number, g: number, b: number, a: number?) BackdropTemplateMixin's, which SetTemplate mixes in
---@field SetBackdropBorderColor fun(self: Frame, r: number, g: number, b: number, a: number?)
---@field lfgsRows? integer how many rows of this pane's container the plugin painted
---@field SetupMenu? function Blizzard's DropdownButtonMixin: only a drop-down has it

---A role glyph keeps the role icon name the addon gave it.
---@class Texture
---@field lfgsRole? string tank, heal or dps

---A listing row (Listings.lua's MakeListingRow).
---@class LFGEnhancedRow : Button
---@field selection Texture|Frame a texture, or a bordered frame on whisper rows
---@field marker? Texture the selected row's bar

---A listing pane (Listings.lua's CreateListingPane).
---@class LFGEnhancedPane : Frame
---@field header Frame
---@field filterBar? Frame
---@field scroll Slider
---@field SetListings fun(self: LFGEnhancedPane, ...: any)

---A class or role filter button (Browse.lua's MakeFilterButton), with what the plugin keeps on it.
---@class LFGEnhancedFilterButton : Button
---@field border Texture its border, coloured by the filter's state
---@field fill Texture
---@field lfgsState? string one of the states in Browse.lua
---@field lfgsIcon? Texture its class or role icon
---@field lfgsClass? string the class token of a class filter
---@field lfgsAtlas? string the addon's atlas for a class filter's icon

---ElvUI's Toolkit adds this to every font string.
---@class FontString
---@field FontTemplate fun(self: FontString, font: string?, size: number?, style: string?)

---A panel button (MakePanelButton), with its caption.
---@class LFGEnhancedPanelButton : Button
---@field label FontString

---The group browser (Browse.lua's BuildPanel).
---@class LFGEnhancedPanel : Frame
---@field groups LFGEnhancedPane
---@field players LFGEnhancedPane
---@field details Frame
---@field tutorialFilterTray Frame
---@field levelRange {minLevel: EditBox, maxLevel: EditBox}
---@field languageDropdown Frame
---@field playstyleDropdown Frame
---@field elvuiPlaystyleSkinned? boolean the addon skinned the playstyle drop-down for ElvUI itself
---@field autoMatchButton? Frame
---@field whispersButton LFGEnhancedPanelButton
---@field tutorialOptionsButton LFGEnhancedPanelButton the Settings button
---@field UpdateFilterControls fun() every filter control shows its state again
---@field lfgsSkinned? boolean the plugin skinned it

---LFG - How It Should Be's Appearance (Appearance.lua): what the plugin wraps.
---@class LFGEnhancedAppearance
---@field SetRoleGlyph fun(self: LFGEnhancedAppearance, texture: Texture, icon: string, isGroup: boolean?)
---@field SetClassIcon fun(self: LFGEnhancedAppearance, texture: Texture, class: string?): boolean

---What the addon's factories take: a parent, its Label maker, a caption, a font, options.
---@alias LFGEnhancedFactoryArg Frame|function|string|table|nil

---What the addon's factories give besides the frame: its label, its paper, its parts.
---@alias LFGEnhancedFactoryResult FontString|Texture|table|nil

---LFG - How It Should Be's global: its modules and the factories the plugin wraps (Details.lua,
---Listings.lua), and AttachAutoSearch (AutoSearch.lua), which Browse.lua calls after BuildPanel.
---@class LFGEnhancedGlobal
---@field Appearance LFGEnhancedAppearance
---@field Filters {Readable: fun(value: unknown, kind: string): unknown}
---@field AttachAutoSearch function
---@field CreateDarkPanelButton function
---@field CreateBurgundyPanelButton function
---@field CreateWhisperPanelButton function
---@field CreateClosePanelButton function
---@field CreateBrowseSidePanel function
---@field CreateListingPane function

---@type LFGEnhancedGlobal?
LFGEnhanced = nil

---The listing tooltip (Browse.lua): a GameTooltip with Blizzard's NineSlice.
---@class LFGEnhancedTooltip : GameTooltip
---@field NineSlice {Center: Texture}

---@type LFGEnhancedTooltip?
LFGEnhancedBrowseTooltip = nil

---@type Frame?
LFGBrowseFrame = nil

---Eltruism's class icon set (Media\ClassIcons.lua): its texture and coordinates per class token,
---or none, to use the shared ones.
---@class EltruismClassIcons
---@field texture string
---@field texCoords? table<string, number[]>

---Eltruism's addon object: ShadowColor colours a shadow CreateShadow made; its class icon styles.
---@class EltruismAddon
---@field ShadowColor fun(self: EltruismAddon, shadow: Frame?)
---@field ClassIcons {mMT: table<string, EltruismClassIcons>, Custom: table<string, EltruismClassIcons>, data: table<string, {texCoords: number[]}>}

---@type EltruismAddon?
ElvUI_EltreumUI = nil

---Eltruism's shadow settings in ElvUI's profile (E.db.ElvUI_EltreumUI.skins.shadow).
---@class EltruismShadowSettings
---@field enable boolean
---@field length number

---WindTools' skin settings in ElvUI's private settings (E.private.WT.skins).
---@class WindToolsSkinSettings
---@field enable boolean
---@field shadow boolean

---WindTools' profile settings the plugin reads (E.db.WT): the modules that show class icons.
---@class WindToolsProfile
---@field tooltips {groupInfo: {enable: boolean, classIconStyle: string}} its Group Info tooltip on the LFG list
---@field social {chatText: {enable: boolean, classIcon: boolean, classIconStyle: string}} its Chat Text

---WindTools' LFG list module settings (E.private.WT.misc.lfgList).
---@class WindToolsLFGListSettings
---@field enable boolean
---@field icon {enable: boolean, pack: string}

---Eltruism's other settings the plugin reads (E.db.ElvUI_EltreumUI.otherstuff).
---@class EltruismOtherSettings
---@field eltruismroleicons boolean its unit frame role icons are on
---@field eltruismroleiconsdisabledps boolean they hide the damage icon

---WindTools' addon (W): its Skins module and its media.
---@class WindToolsAddon
---@field Modules {Skins: {CreateShadow: fun(self: table, frame: Frame)}}
---@field Media {Textures: {ROLES: string}, RoleIcons: table<string, table<string, string>>}

---WindTools' functions (F) the plugin uses.
---@class WindToolsFunctions
---@field GetRoleTexCoord fun(role: string): number, number, number, number
---@field GetClassIconWithStyle fun(class: string, style: string): string?
---@field GetClassIconStyleList fun(): string[]

---WindTools' global: [1] the addon, [2] its functions.
---@class WindToolsGlobal
---@field [1] WindToolsAddon
---@field [2] WindToolsFunctions

---@type WindToolsGlobal?
WindTools = nil

---The plugin's settings in ElvUI's profile (E.db[NAME]).
---@class ElvUILFGSkinSettings
---@field shadow boolean Eltruism's or WindTools' shadow round the side panels
---@field roleIcons string one of ns.iconSources: where the role icons come from
---@field classIcons string one of ns.iconSources: where the class icons come from
---@field windtoolsClassStyle string WindTools' class icon style, when the class icons are WindTools'

---LibElvLook-1.0 (Libs/, which the editor leaves out: its own annotations declare ElvUI and the
---edits' globals more narrowly than these): what the plugin calls of it, as its README has it.
---@class LibElvLook
---@field sources {auto: string, unitframes: string, elvui: string, eltruism: string, windtools: string}
---@field SetRoleIcon fun(self: LibElvLook, texture: Texture, role: string?, source: string?): boolean
---@field SetClassIcon fun(self: LibElvLook, texture: Texture, class: string?, source: string?, style: string?): boolean
---@field SetShadow fun(self: LibElvLook, frame: Frame, wanted: boolean?): boolean
---@field HasShadowAddon fun(self: LibElvLook): boolean

---Shadow.lua.
---@class ElvUILFGSkinShadow
---@field Update fun(frame: Frame)

---Icons.lua.
---@class ElvUILFGSkinIcons
---@field Role fun(texture: Texture, icon: string): boolean
---@field Class fun(texture: Texture, class: string): boolean
---@field Wrap fun(appearance: LFGEnhancedAppearance, readable: fun(value: any, kind: string): any)

---Skin.lua.
---@class ElvUILFGSkinSkin
---@field ready boolean ElvUI's skins are up
---@field Add fun(painter: fun(frame: Frame), frame: Frame)
---@field Keep fun(frame: Frame, repaint: fun(frame: Frame))
---@field Hide fun(frame: Frame, layer: string?)
---@field Button fun(button: Frame)
---@field SidePanel fun(panel: Frame)
---@field Pane fun(pane: LFGEnhancedPane)
---@field Refresh fun()
---@field Start fun()
---@field Wrap fun(lfg: LFGEnhancedGlobal)

---_DebugLog's global (a window of log tabs); nil when it is not loaded.
---@class DebugLogApi
---@field DebugLog fun(tab: string, format: string, ...: string) adds a line to the tab, made on first use

---@type DebugLogApi?
DLAPI = nil

---The addon's private namespace, shared by its files.
---@class ElvUILFGSkinNamespace
---@field NAME string
---@field LFG string the folder of LFG - How It Should Be
---@field look LibElvLook
---@field iconSources table<string, string> LibElvLook's sources, and addon
---@field db fun(): ElvUILFGSkinSettings
---@field Update fun()
---@field InsertOptions fun()
---@field Shadow ElvUILFGSkinShadow
---@field Icons ElvUILFGSkinIcons
---@field Skin ElvUILFGSkinSkin
---@field Browse {Skin: fun()} Browse.lua
---@field Log fun(category: string, text: string, problem: string?)
