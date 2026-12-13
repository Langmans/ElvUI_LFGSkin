-- The log for _DebugLog (Debug.lua), on a stand-in for that addon's DLAPI.

describe("the debug log", function()
    local lines
    before_each(function()
        lines = {}
        _G.DLAPI = {
            DebugLog = function(tab, format, ...)
                lines[#lines + 1] = tab .. ": " .. format:format(...)
            end,
        }
    end)
    after_each(function()
        _G.DLAPI = nil
    end)

    it("has the start and the group browser, once, in a tab under the folder name", function()
        local client = NewClient({ name = "Tester", openFirst = true })
        client:OpenFinder()
        local start, browser = 0, 0
        for _, line in ipairs(lines) do
            if line:find("^Tester: skin~started, %d+ frames waited$") then start = start + 1 end
            if line == "Tester: skin~group browser" then browser = browser + 1 end
        end
        assert.are.same({ 1, 1 }, { start, browser })
    end)

    it("says when the group browser is not built yet", function()
        NewClient()
        assert.are.equal("ElvUI_LFGSkin: WARN~skin~not built yet: group browser", lines[#lines])
    end)

    it("says when LFG - How It Should Be is not loaded", function()
        NewClient({ lfg = false })
        assert.are.same({ "ElvUI_LFGSkin: WARN~start~not loaded: LFG - How It Should Be" }, lines)
    end)

    it("keeps a | from colouring the line, a ~ from ending a flag, and a % as it is", function()
        local log = NewClient().ns.Log
        lines = {}
        log("skin", "a | b ~8 100%")
        assert.are.same({ "ElvUI_LFGSkin: skin~a || b ≈8 100%" }, lines)
    end)
end)
