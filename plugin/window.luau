--!strict
-- Window half of the 2026 Dark plugin: chrome formatters and program icons.
-- The palette lives in chrome.css; the formatters are in lib/titles.luau.

local titles = require("./lib/titles")

tern.chrome.tab_title(titles.tab)
tern.chrome.window_title(titles.window)
tern.chrome.status(titles.status)

-- Program key or command name -> icon. Only names from
-- https://docs.stencil.so/tern/elements/data.html#icon-names. Programs that
-- already have an app tile (claude, codex, omp, vim, docker, node, ...) keep it.
local PROGRAM_ICONS: { [string]: string } = {
	shell = "terminal",
	git = "branch",
	lazygit = "branch",
	gemini = "sparkle",
	ssh = "server",
	make = "wrench",
	build = "wrench",
	database = "database",
	pager = "doc",
	tmux = "columns",
	terraform = "layers",
	kubernetes = "box",
}

-- An unknown icon name raises, so one bad entry must not stop the plugin.
for program, icon in PROGRAM_ICONS do
	local ok, err = pcall(tern.chrome.program_icon, program, icon)
	if not ok then
		tern.log.warn(`dark-2026: program_icon {program} -> {icon} failed: {err}`)
	end
end
