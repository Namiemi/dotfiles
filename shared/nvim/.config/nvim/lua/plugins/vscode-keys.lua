-- File explorer keys copied from VS Code's keybindings.json.
-- Snacks already has: a (new file), d (delete), r (rename).
-- Added: c / x / p (copy, cut, paste like VS Code's clipboard), A (new folder),
-- s (open in side split), S (open in split below).

local clipboard = { paths = {}, cut = false }

local function tree()
  return require("snacks.explorer.tree")
end

local function refresh(picker, dir, target)
  tree():refresh(dir)
  tree():open(dir)
  require("snacks.explorer.actions").update(picker, { target = target or dir })
end

local function grab(picker, cut)
  local items = picker:selected({ fallback = true })
  clipboard.paths = vim.tbl_map(Snacks.picker.util.path, items)
  clipboard.cut = cut
  picker.list:set_selected()
  Snacks.notify.info((cut and "Cut " or "Copied ") .. #clipboard.paths .. " item(s)")
end

-- "name.txt" -> "name copy.txt", "name copy 2.txt", ... when the name is taken
local function free_name(dir, name)
  local to = dir .. "/" .. name
  if not vim.uv.fs_stat(to) then
    return to
  end
  local base, ext = name:match("^(.+)(%.[^.]+)$")
  base, ext = base or name, base and ext or ""
  local n = 1
  repeat
    to = dir .. "/" .. base .. " copy" .. (n > 1 and (" " .. n) or "") .. ext
    n = n + 1
  until not vim.uv.fs_stat(to)
  return to
end

return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        sources = {
          explorer = {
            layout = { layout = { position = "right" } },
            actions = {
              vscode_copy = function(picker)
                grab(picker, false)
              end,
              vscode_cut = function(picker)
                grab(picker, true)
              end,
              vscode_paste = function(picker)
                if #clipboard.paths == 0 then
                  return Snacks.notify.warn("Nothing copied or cut yet")
                end
                local dir = picker:dir()
                local last
                for _, from in ipairs(clipboard.paths) do
                  local name = vim.fn.fnamemodify(from, ":t")
                  if clipboard.cut then
                    if vim.fs.dirname(from) ~= dir then
                      last = dir .. "/" .. name
                      Snacks.rename.rename_file({ from = from, to = last })
                      tree():refresh(vim.fs.dirname(from))
                    end
                  else
                    last = free_name(dir, name)
                    Snacks.picker.util.copy_path(from, last)
                  end
                end
                if clipboard.cut then
                  clipboard.paths = {} -- a cut can only be pasted once
                end
                refresh(picker, dir, last)
              end,
              vscode_new_folder = function(picker)
                Snacks.input({ prompt = "New folder" }, function(value)
                  if not value or vim.trim(value) == "" then
                    return
                  end
                  local path = vim.fs.normalize(picker:dir() .. "/" .. vim.trim(value))
                  vim.fn.mkdir(path, "p")
                  refresh(picker, path)
                end)
              end,
            },
            win = {
              list = {
                keys = {
                  ["c"] = "vscode_copy",
                  ["x"] = "vscode_cut",
                  ["p"] = "vscode_paste",
                  ["A"] = "vscode_new_folder",
                  ["s"] = "edit_vsplit",
                  ["S"] = "edit_split",
                },
              },
            },
          },
        },
      },
    },
  },

  -- <leader>cs is "Go to Symbol" (set in config/keymaps.lua), not Trouble's panel
  {
    "folke/trouble.nvim",
    optional = true,
    keys = {
      { "<leader>cs", false },
    },
  },
}
