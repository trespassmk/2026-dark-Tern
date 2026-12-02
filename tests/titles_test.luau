--!strict
-- Run: .superpowers/tools/luau/luau.exe tests/titles_test.luau
local titles = require("../plugin/lib/titles")

local failed = 0
local total = 0

local function eq(name: string, got: any, want: any)
	total += 1
	if got ~= want then
		failed += 1
		print(`FAIL {name}: got {got}, want {want}`)
	end
end

local function tab(over: { [string]: any }): any
	local t = { id = 1, name = nil, cwd = "", program = "", title = "", panes = 1, busy = false }
	for k, v in over do
		t[k] = v
	end
	return t
end

-- tab_title
eq("user name wins", titles.tab(tab({ name = "mine", cwd = "/a/b", program = "nvim" })), nil)
eq("dir + program", titles.tab(tab({ cwd = "/a/b", program = "nvim" })), "b · nvim")
eq("windows path", titles.tab(tab({ cwd = "C:\\Users\\x\\proj", program = "nvim" })), "proj · nvim")
eq("mixed separators", titles.tab(tab({ cwd = "~/develop\\plugins\\x", program = "nvim" })), "x · nvim")
eq("trailing slash", titles.tab(tab({ cwd = "/a/b/", program = "nvim" })), "b · nvim")
eq("trailing backslash", titles.tab(tab({ cwd = "C:\\a\\b\\", program = "nvim" })), "b · nvim")
eq("empty cwd, no program", titles.tab(tab({})), "~")
eq("empty cwd, program", titles.tab(tab({ program = "zsh" })), "~ · zsh")
eq("panes suffix", titles.tab(tab({ cwd = "/a/b", panes = 2 })), "b (2)")
eq("panes suffix + program", titles.tab(tab({ cwd = "/a/b", program = "nvim", panes = 3 })), "b · nvim (3)")
eq("root path", titles.tab(tab({ cwd = "/" })), "/")
eq("drive root", titles.tab(tab({ cwd = "C:\\" })), "C:")

-- window_title
eq("no tab", titles.window({ space = "main", tab = nil, tabs = 1 }), nil)
eq("space + tab", titles.window({ space = "main", tab = "b · nvim", tabs = 1 }), "main — b · nvim")

-- status
eq("status empty cwd", titles.status({ pane = 1, cwd = "", program = "", title = "" }), nil)
local seg = titles.status({ pane = 1, cwd = "/a/b", program = "", title = "" })
eq("status one segment", seg and #seg, 1)
eq("status text", seg and seg[1].text, "b")
eq("status tone", seg and seg[1].tone, "muted")
local wseg = titles.status({ pane = 1, cwd = "C:\\Users\\x\\proj", program = "", title = "" })
eq("status windows text", wseg and wseg[1].text, "proj")
local mseg = titles.status({ pane = 1, cwd = "~/develop\\plugins\\x\\", program = "", title = "" })
eq("status mixed + trailing", mseg and mseg[1].text, "x")

print(`{total - failed}/{total} passed`)
if failed > 0 then
	error(`{failed} failed`)
end
