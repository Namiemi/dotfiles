-- When wrapping an existing word in quotes ("|word -> "word|), the closing
-- quote got auto-paired into "word"|". Treesitter doesn't see an unclosed
-- string as a string, so LazyVim's skip_ts check misses it. Extra rule: if the
-- text before the cursor has an odd number of that quote, insert just one.
return {
  "nvim-mini/mini.pairs",
  config = function(_, opts)
    LazyVim.mini.pairs(opts)

    local pairs = require("mini.pairs")
    local open = pairs.open
    pairs.open = function(pair, neigh_pattern)
      local o, c = pair:sub(1, 1), pair:sub(2, 2)
      if o == c and vim.fn.getcmdline() == "" then
        local col = vim.api.nvim_win_get_cursor(0)[2]
        local before = vim.api.nvim_get_current_line():sub(1, col):gsub("\\.", "")
        local _, count = before:gsub(vim.pesc(o), "")
        if count % 2 == 1 then
          return o
        end
      end
      return open(pair, neigh_pattern)
    end
  end,
}
