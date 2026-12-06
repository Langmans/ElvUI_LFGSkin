local L = LibStub("AceLocale-3.0"):NewLocale((...), "enUS", true)

-- One line per string: a line StyLua splits after the "=" counts as missed in CI's coverage.
-- stylua: ignore start
L.TITLE = "LFG Skin"
L.DESC = "ElvUI's look for LFG - How It Should Be's group browser: its backdrops, borders, buttons, drop-downs and value colour, with the role and class icons of ElvUI, Eltruism or WindTools."

L.shadow_TITLE = "Shadows"
L.shadow_DESC = "Eltruism's or WindTools' shadow round the side panels (listing details, whispers), while that addon's own shadows are on."

L.roleIcons_TITLE = "Role icons"
L.roleIcons_DESC = "The tank, healer and damage icons on the role filters and in the listings.\n\nAutomatic: the party frames' while Eltruism's or WindTools' unit frame role icons are on, else WindTools' LFG list pack while that module is on, else ElvUI's.\nParty frames: the icons your party frames show, in the style picked in Eltruism or WindTools. Where Eltruism hides the damage icon there, ElvUI's.\nWindTools: the pack picked in WindTools' LFG list settings.\n\nListings already shown keep their icons until they change."
L.classIcons_TITLE = "Class icons"
L.classIcons_DESC = "The class icons on the class filter and in colourblind mode.\n\nAutomatic: Eltruism's while its portrait class icons are on, else WindTools' while its Group Info tooltip or its chat class icons are on (in the style picked there), else LFG - How It Should Be's own.\nEltruism: the class icon style of Eltruism's portraits.\nWindTools: the style picked below."
L.windtoolsClassStyle_TITLE = "WindTools class style"
L.windtoolsClassStyle_DESC = "Which of WindTools' class icon sets the class icons use when WindTools is picked above. Automatic takes the style of WindTools' own module instead."

L.source_auto = "Automatic"
L.source_unitframes = "Party frames"
L.source_addon = "LFG - How It Should Be"
L.source_elvui = "ElvUI"
L.source_eltruism = "Eltruism"
L.source_windtools = "WindTools"
-- stylua: ignore end
