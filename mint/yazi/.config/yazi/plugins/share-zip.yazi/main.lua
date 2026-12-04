--- @since 26.9.1
--- `c a`: zip the selection (or the hovered item) for sending, in one press.
--- The work is done by ~/.local/bin/share-zip (tested on its own); this plugin
--- only gathers paths and turns the script's key=value output into
--- notifications. Design: ~/.config/yazi/docs/2026-11-15-share-zip-design.md

local SCRIPT = os.getenv("HOME") .. "/.local/bin/share-zip"

local targets = ya.sync(function()
	local paths = {}
	for _, f in pairs(cx.active.selected) do
		paths[#paths + 1] = tostring(f.url)
	end
	if #paths == 0 and cx.active.current.hovered then
		paths[1] = tostring(cx.active.current.hovered.url)
	end
	return paths, tostring(cx.active.current.cwd)
end)

local function notify(title, content, level)
	ya.notify { title = title, content = content, level = level or "info", timeout = 5 }
end

local function basename(p) return p:match("[^/]+$") or p end

local function entry()
	local paths, cwd = targets()
	if #paths == 0 then
		return notify("Zip", "Nothing to zip", "warn")
	end

	-- No "Zipping…" notice: yazi shows only the 3 oldest notifications, so an
	-- extra one per zip pushed results (and the "skipped" line) out of view.
	-- A long zip still shows as a running task in the status bar.
	local out, err = Command(SCRIPT):arg(cwd):arg(paths):stdout(Command.PIPED):stderr(Command.PIPED):output()
	if not out then
		return notify("Zip failed", tostring(err), "error")
	elseif not out.status.success then
		return notify("Zip failed", out.stderr ~= "" and out.stderr or "share-zip exited with an error", "error")
	end

	local r = {}
	for k, v in out.stdout:gmatch("([%w_]+)=([^\n]*)") do
		r[k] = v
	end

	local lines = { basename(r.archive or "?") .. " · " .. ya.readable_size(tonumber(r.size) or 0) }
	if r.skipped and r.skipped ~= "" then
		lines[#lines + 1] = "skipped " .. r.skipped:gsub(",", ", ")
	end
	local level = "info"
	if r.unreadable == "1" then
		lines[#lines + 1] = "some files could not be read"
		level = "warn"
	end
	notify("Zipped", table.concat(lines, "\n"), level)
end

return { entry = entry }
