# ElvUI LFG Skin

An ElvUI plugin that gives **LFG - How It Should Be** ElvUI's look, for WoW: Forever.

> [!NOTE]
> **Inspiration:** I find groups with LFG - How It Should Be in an ElvUI interface, and its brown
> paper stood out. Same idea as my skins for RestedXP, Zygor and Polestar.

The first phase covers the **group browser** (the Groups and Players panes in the Group Finder):

- **ElvUI's look**: the browser's panel, its listing pane headers, filter bars and scroll bars on
  ElvUI's transparent backdrop; its panel buttons, level fields, drop-downs and the auto-match check
  box through ElvUI's own skins. The addon's brown paper, gold borders and header gradient are gone.
- **Filter buttons**: the class and role filters on ElvUI's backdrop. A filter that is on is
  outlined and tinted in ElvUI's value colour; one that hides what it names keeps the addon's red.
- **Listings**: the row under the pointer, the selected row and its marker in the value colour.
- **Role and class icons** that follow the modules you have on. By default the role icons are
  your party frames' while Eltruism's or WindTools' unit frame role icons are on (in the style
  picked there), else WindTools' LFG list pack while that module is on, else ElvUI's; the class
  icons are Eltruism's while its portrait class icons are on, else WindTools' while its Group
  Info tooltip or its chat class icons are on (in the style picked there), else the addon's own. Or pick a
  source yourself: the party frames', ElvUI's, WindTools', Eltruism's or the addon's own.
- **Shadows**: with Eltruism or WindTools loaded and that addon's own shadows on, the side panels
  (listing details, whispers) get its shadow.
- Everything follows ElvUI's media: change the value colour or border colour and the skin follows.

LFG - How It Should Be, Eltruism and WindTools are optional; without LFG - How It Should Be the
plugin does nothing.

## Use

Nothing to switch on: the skin is there once the plugin is loaded. Options under `/ec` > **LFG
Skin**: the shadows, where the role and class icons come from, and WindTools' class icon style.

## How it works

LFG - How It Should Be builds most of its frames at login through a few factories on its global
`LFGEnhanced` (`CreateDarkPanelButton`, `CreateBrowseSidePanel`, `CreateListingPane`, ...). The
plugin wraps them, so each frame they make is painted once; frames made before ElvUI's skins are
up wait until ElvUI starts the plugin's module. The rest of the browser (its panel, filter
tray, filter buttons, drop-downs, tooltip) is found in `LFGBrowseFrame` once the addon has built it
(after its `AttachAutoSearch`) and painted once.

- A filter button's state is read from the colour the addon gives its border, so the plugin never
  needs the addon's filter data.
- Rows are painted as the panes make them (after each `SetListings`), counting rather than
  collecting, so no tables are built while the lists update.
- Icons go through the addon's `Appearance:SetRoleGlyph` and `SetClassIcon`, wrapped: when the
  picked source has the icon it is used, otherwise the addon's own. Which icon a source has, and
  the shadows, come from the embedded [LibElvLook-1.0](https://github.com/Langmans/LibElvLook-1.0),
  so other ElvUI skins show the same art; the plugin adds only the addon's own art as a source.
- Frames whose look depends on ElvUI's colours or a setting are kept and painted again after
  `E:UpdateMedia` and after an option changes. Anything not found is left alone.

With _DebugLog installed, `Debug.lua` logs what the plugin finds and skins in a tab of its own under
`/dl`.

## Development

`lua tests/check.lua` runs StyLua, WoW Lua LS, the busted specs and the coverage check (100%).
Before the specs it fetches the `.pkgmeta` externals into `Libs/` (gitignored) at the tag the
packager uses; `lua tests/check.lua libs` does only that, for a game folder that needs them too.
`tests/setup-lua.ps1` sets up Lua 5.1 and the test rocks in `.lua\`. `InGame/Tests.lua` holds
WoWUnit tests that check, in the game, what the specs' test client assumes about ElvUI, LFG - How
It Should Be, Eltruism and WindTools; it is only in development builds.

## License

MIT, see [LICENSE](LICENSE).
