-- Colors follow the desktop's pywal palette (~/.cache/wal/colors-wal.vim),
-- regenerated on every wallpaper change. Running nvim instances reload it
-- live (see watch_palette below).
-- Previous Everforest setup: ~/.local/share/theme-backups/everforest/nvim/

local function luminance(c)
  local r, g, b = bit.rshift(c, 16) % 256, bit.rshift(c, 8) % 256, c % 256
  return (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255
end

-- Every highlight changed below goes through set_hl, which remembers the
-- group's definition from before the change (often a plugin's link) and
-- what we set. On a palette reload pywal16 redefines its own groups, but
-- plugin groups would keep our tints of the old palette, so those get
-- their original definition back first and are recomputed from scratch.
local originals, applied = {}, {}

local function set_hl(name, def)
  if originals[name] == nil then
    originals[name] = vim.api.nvim_get_hl(0, { name = name })
  end
  vim.api.nvim_set_hl(0, name, def)
  applied[name] = vim.api.nvim_get_hl(0, { name = name })
end

local function restore_untouched()
  for name, mine in pairs(applied) do
    if vim.deep_equal(vim.api.nvim_get_hl(0, { name = name }), mine) then
      -- Plugins define their links with default = true, which would be
      -- ignored here because the group currently has our definition.
      local def = vim.deepcopy(originals[name])
      def.default = nil
      vim.api.nvim_set_hl(0, name, def)
    end
  end
  originals, applied = {}, {}
end

-- pywal's accent colors can come out nearly white (its contrast setting
-- pushes them away from the dark background), and pywal16.nvim draws
-- selections, search hits, picker rows, markdown headings, diffs, etc. as
-- light text on those accents, which is unreadable. Give every highlight
-- with a light background the dark pywal background as its text color.
local function darken_text_on_light_backgrounds()
  if vim.g.colors_name ~= "pywal16" then
    return
  end
  local ok, core = pcall(require, "pywal16.core")
  if not ok then
    return
  end
  local dark = core.get_colors().background
  if luminance(tonumber(dark:sub(2), 16)) > 0.5 then
    return -- light palette: nothing to fix
  end

  -- Paint the editor in the shade kitty draws at 88% opacity rather than
  -- the shell's 70%: the wallpaper still shows, but dimmer behind code.
  -- The shade comes from ~/.cache/wal/nvim-bg; kitty's matching
  -- transparent_background_colors line is generated from the same value.
  local f = io.open(vim.fn.expand("~/.cache/wal/nvim-bg"))
  local editor_bg = f and f:read("*l")
  if f then
    f:close()
  end
  if editor_bg and editor_bg:match("^#%x%x%x%x%x%x$") then
    for _, name in ipairs({
      "Normal", "NormalNC", "NormalFloat", "FloatBorder", "FloatTitle",
      "SignColumn", "FoldColumn", "EndOfBuffer", "WinSeparator",
      "LineNr", "LineNrAbove", "LineNrBelow", "CursorLineNr",
      -- completion menu (blink.cmp links its menu to these)
      "Pmenu", "PmenuKind", "PmenuExtra", "PmenuSbar",
    }) do
      local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
      hl.bg = editor_bg
      set_hl(name, hl)
    end
    -- pywal16 colors NonText with the background itself, so everything
    -- linked to it vanished: hidden/ignored files in the explorer, the
    -- folder part of picker paths, whitespace markers. Use the comment grey
    -- (still dimmer than normal text). EndOfBuffer was copied above while
    -- it still resolved to the old color, so the "~" filler stays hidden.
    local muted = vim.api.nvim_get_hl(0, { name = "Comment", link = false }).fg
    local nontext = vim.api.nvim_get_hl(0, { name = "NonText", link = false })
    if muted and nontext.fg and math.abs(luminance(nontext.fg) - luminance(tonumber(editor_bg:sub(2), 16))) < 0.1 then
      nontext.fg = muted
      set_hl("NonText", nontext)
    end
    -- blink.cmp's borders (see plugins/blink-look.lua) match other floats.
    for _, name in ipairs({
      "BlinkCmpMenuBorder", "BlinkCmpDocBorder", "BlinkCmpSignatureHelpBorder",
    }) do
      set_hl(name, { link = "FloatBorder" })
    end
  end
  for name in pairs(vim.api.nvim_get_hl(0, {})) do
    local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
    if hl.bg and luminance(hl.bg) > 0.5 and (not hl.fg or luminance(hl.fg) > 0.45) then
      hl.fg = dark
      set_hl(name, hl)
    end
  end

  -- Exceptions: picker rows and markdown heading bands sit under text that
  -- carries its own colors (file names, icons, heading text), which win
  -- over the band's text color, so dark text never shows there. Use a dark
  -- tint of the band's accent instead and keep the light text.
  local base = tonumber(dark:sub(2), 16)
  local function tint(accent)
    local out = 0
    for _, shift in ipairs({ 16, 8, 0 }) do
      local a, b = bit.rshift(accent, shift) % 256, bit.rshift(base, shift) % 256
      out = out + bit.lshift(math.floor(a * 0.35 + b * 0.65), shift)
    end
    return out
  end

  local visual = vim.api.nvim_get_hl(0, { name = "Visual", link = false }).bg
  if visual then
    for _, name in ipairs({
      "SnacksPickerListCursorLine",
      "TelescopeSelection",
      "PmenuSel", -- completion menu's selected item (blink.cmp links to it)
    }) do
      set_hl(name, { bg = tint(visual), bold = true })
    end
  end

  -- Other uses of the word under the cursor (LazyVim's Snacks words / LSP
  -- document highlight). A pale band here hid the light cursor block and
  -- shouted on every move; a dark tint keeps it a quiet hint.
  local bands = {
    "LspReferenceText",
    "LspReferenceRead",
    "LspReferenceWrite",
    "LspReferenceTarget",
    "illuminatedWord",
    "illuminatedCurWord",
  }
  for level = 1, 6 do
    table.insert(bands, "RenderMarkdownH" .. level .. "Bg")
  end
  for _, name in ipairs(bands) do
    local band = vim.api.nvim_get_hl(0, { name = name, link = false }).bg
    if band and luminance(band) > 0.5 then
      set_hl(name, { bg = tint(band) })
    end
  end
end

-- wal-polybar rewrites ~/.cache/wal on every wallpaper change. nvim-bg is
-- one of the files written there, so its change means a new palette:
-- reapply the colorscheme (pywal16 re-reads colors-wal.vim each time) and
-- lualine's theme. Debounced, since wal writes many files in a burst.
local function watch_palette()
  local dir = vim.fn.expand("~/.cache/wal")
  local watcher = vim.uv.new_fs_event()
  local timer = vim.uv.new_timer()
  if not (watcher and timer) then
    return
  end
  local reload = vim.schedule_wrap(function()
    if vim.g.colors_name ~= "pywal16" then
      return
    end
    vim.cmd.colorscheme("pywal16")
    package.loaded["lualine.themes.pywal16-nvim"] = nil
    local has_lualine, lualine = pcall(require, "lualine")
    if has_lualine then
      lualine.setup(lualine.get_config())
    end
  end)
  watcher:start(dir, {}, function(err, filename)
    if not err and filename == "nvim-bg" then
      timer:stop()
      timer:start(500, 0, reload)
    end
  end)
end

return {
  {
    "uZer/pywal16.nvim",
    name = "pywal16",
    lazy = false,
    priority = 1000, -- load before other start plugins
    init = function()
      vim.api.nvim_create_autocmd("ColorScheme", {
        pattern = "pywal16",
        callback = function()
          -- pywal16.nvim doesn't set colors_name itself.
          vim.g.colors_name = "pywal16"
          restore_untouched()
          darken_text_on_light_backgrounds()
          -- Plugins (e.g. render-markdown) regenerate some colors in their
          -- own ColorScheme handlers, which run after this one.
          vim.schedule(darken_text_on_light_backgrounds)
        end,
      })
      -- Plugins loaded later (pickers, render-markdown, gitsigns, ...)
      -- define their own highlights, so check again after each one.
      vim.api.nvim_create_autocmd("User", {
        pattern = { "VeryLazy", "LazyLoad" },
        callback = function()
          vim.schedule(darken_text_on_light_backgrounds)
        end,
      })
      watch_palette()
    end,
  },

  -- make LazyVim use pywal16 by default
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "pywal16",
    },
  },

  -- match lualine to pywal16
  {
    "nvim-lualine/lualine.nvim",
    optional = true,
    opts = {
      options = { theme = "pywal16-nvim" },
    },
  },
}
