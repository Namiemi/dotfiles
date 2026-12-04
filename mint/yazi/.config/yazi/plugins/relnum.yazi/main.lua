--- @sync entry
--- @since 26.9.1
--- Relative line numbers and count-based jumps, Neovim style.
---
--- setup() adds a number column through Entity:children_add and a count
--- indicator through Status:children_add. Both are yazi's supported hooks, so
--- unlike relative-motions.yazi this doesn't replace Current:redraw and
--- doesn't use the removed ya.mgr_emit.
---
--- Keys (see keymap.toml) call `plugin relnum -- <arg>`:
---   0-9         add a digit to the pending count
---   down / up   j, k, arrows: move by the count, or one row (wrapping) without one
---   top         g g: go to row <count>, or the top without one
---   esc         drop a pending count, otherwise yazi's normal escape
---
--- This is a sync plugin on purpose. An async one has to start listening for
--- the next key after the digit, and a fast "4j" lands its j before that, so
--- it moves one row and leaves the 4 hanging. Sync entries run on the main
--- thread in key order, so there is no gap.

local EXPIRE = 3 -- seconds a pending count stays valid

local function pending(state)
	if state.count and ya.time() - state.at <= EXPIRE then
		return state.count
	end
end

local function take(state)
	local n = pending(state)
	state.count, state.at = nil, nil
	return n and tonumber(n)
end

local function number_column(self)
	local f = self._file
	if not f.in_current then
		return ""
	end

	local cur = cx.active.current
	local width = #tostring(#cur.files)
	if f.is_hovered then
		return ui.Span(string.format("%" .. width .. "d ", f.idx))
	end
	-- ANSI bright cyan (color14), so it follows the pywal palette
	return ui.Span(string.format("%" .. width .. "d ", math.abs(f.idx - 1 - cur.cursor))):style(ui.Style():fg("lightcyan"))
end

local function setup(state)
	-- after "padding" (1000), so the hovered row's highlight pill opens at the
	-- left edge and covers the number too
	Entity:children_add(number_column, 1500)
	Status:children_add(function()
		local n = pending(state)
		return n and ui.Span(" " .. n .. " ") or ""
	end, 500, Status.RIGHT)
end

local function entry(state, job)
	local a = tostring(job.args[1] or "")

	if a:match("^%d$") then
		local n = pending(state)
		if n or a ~= "0" then
			state.count, state.at = (n or "") .. a, ya.time()
		end
	elseif a == "down" or a == "up" then
		local n = take(state)
		if n then
			ya.emit("arrow", { a == "down" and n or -n })
		else
			ya.emit("arrow", { a == "down" and "next" or "prev" })
		end
	elseif a == "top" then
		local n = take(state)
		ya.emit("arrow", { "top" })
		if n then
			ya.emit("arrow", { n - 1 })
		end
	elseif a == "esc" then
		if not take(state) then
			ya.emit("escape", {})
		end
	end
	ui.render()
end

return { setup = setup, entry = entry }
