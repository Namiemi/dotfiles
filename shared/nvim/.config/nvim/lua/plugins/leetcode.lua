-- Solve LeetCode problems inside Neovim.
-- Start: `nvim leetcode.nvim` from the terminal, or `:Leet` inside Neovim.
-- First time: it asks for your LeetCode cookie (see KEYBINDINGS.md).
local leet_arg = "leetcode.nvim"

return {
  -- "LeetCode" entry on the LazyVim home page (key L), just above Quit
  {
    "folke/snacks.nvim",
    opts = function(_, opts)
      local keys = vim.tbl_get(opts, "dashboard", "preset", "keys")
      if not keys then
        return
      end
      local entry = { icon = "󰘦 ", key = "L", desc = "LeetCode", action = ":Leet" }
      local pos = #keys + 1
      for i, k in ipairs(keys) do
        if k.key == "q" then
          pos = i
          break
        end
      end
      table.insert(keys, pos, entry)
    end,
  },
  {
  "kawre/leetcode.nvim",
  build = ":TSUpdate html",
  dependencies = { "nvim-lua/plenary.nvim", "MunifTanjim/nui.nvim" },
  lazy = leet_arg ~= vim.fn.argv(0, -1),
  cmd = "Leet",
  opts = {
    arg = leet_arg,
    lang = "cpp", -- change per question with :Leet lang
    picker = { provider = "snacks-picker" },
    -- allow :Leet even when other files are already open
    plugins = { non_standalone = true },
  },
  },
}
