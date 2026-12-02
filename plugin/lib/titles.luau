--!strict
-- Pure chrome formatters. No tern API, no I/O: Tern calls these while it draws,
-- under a 4 ms budget, and caches the result per input table.

export type TabInfo = {
	id: number,
	name: string?,
	cwd: string,
	program: string,
	title: string,
	panes: number,
	busy: boolean,
}

export type WindowInfo = {
	space: string,
	tab: string?,
	pane: number?,
	cwd: string?,
	tabs: number,
}

export type PaneInfo = {
	pane: number,
	cwd: string,
	program: string,
	title: string,
}

export type StatusSegment = {
	text: string,
	tone: string?,
}

local titles = {}

-- Tern reports Windows directories with backslashes, sometimes mixed with
-- forward slashes (`~/develop\plugins\x`), so split on both.
local function basename(path: string): string
	return string.match(path, "([^/\\]+)[/\\]*$") or path
end

function titles.tab(tab: TabInfo): string?
	if tab.name then
		return nil -- keep names the user gave
	end
	local dir = if tab.cwd == "" then "~" else basename(tab.cwd)
	local label = if tab.program == "" then dir else dir .. " · " .. tab.program
	if tab.panes > 1 then
		label ..= string.format(" (%d)", tab.panes)
	end
	return label
end

function titles.window(win: WindowInfo): string?
	if win.tab == nil then
		return nil
	end
	return win.space .. " — " .. win.tab
end

function titles.status(pane: PaneInfo): { StatusSegment }?
	if pane.cwd == "" then
		return nil
	end
	return { { text = basename(pane.cwd), tone = "muted" } }
end

return titles
