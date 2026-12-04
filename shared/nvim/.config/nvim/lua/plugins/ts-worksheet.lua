-- RunJS-style results for plain .js / .ts files (no JSX): each line's result
-- shows as grey text at the end of the line. Runs the file with `tsx` (Node).
--   <leader>rj  run          <leader>rv  run + show variable values
--   <leader>rc  clear results and stop re-running on save
-- After a run, every save of that file re-runs it automatically.
--
-- The plugin's own :Tsw runs with os.execute, freezing Neovim for the whole
-- run (~2.5 s). This runs the plugin's same helper in the background instead
-- and keeps old results on screen until the new ones are ready.

local ns = vim.api.nvim_create_namespace("tsw_async")
local running, pending = {}, {}

local function notify(msg, level)
  vim.notify(msg, level or vim.log.levels.ERROR, { title = "Run JS/TS" })
end

local function run(buf, show_variables)
  if running[buf] then
    pending[buf] = show_variables -- run once more when the current run ends
    return
  end
  local file = vim.api.nvim_buf_get_name(buf)
  if file == "" then
    return notify("Save the file first")
  end
  vim.b[buf].tsw_show_variables = show_variables
  if vim.bo[buf].modified then
    -- the helper reads the file from disk; saving triggers the run below
    vim.api.nvim_buf_call(buf, function()
      vim.cmd("silent write")
    end)
    return
  end
  if vim.fn.executable("tsx") == 0 then
    return notify("`tsx` is not installed. Run: npm i -g tsx@4.7.0")
  end

  local utils = require("tsw.utils")
  local cli = require("lazy.core.config").plugins["ts-worksheet-neovim"].dir .. "/ts-worksheet-cli.js"
  local json_path = vim.fn.fnamemodify(file, ":h") .. "/.ws.data.json"
  local only_lines = vim.api.nvim_buf_call(buf, utils.find_lines_with_comment_suffix)

  running[buf] = true
  vim.system({ "node", cli }, { env = { CLI = "tsx", FILE = file } }, function(obj)
    vim.schedule(function()
      running[buf] = nil
      local f = io.open(json_path, "r")
      local content = f and f:read("*a")
      if f then
        f:close()
        os.remove(json_path)
      end
      local ok, response = pcall(vim.json.decode, content or "")
      if obj.code ~= 0 or not ok or type(response) ~= "table" then
        notify("Could not run this file")
      elseif response.error then
        vim.diagnostic.reset(ns, buf)
        notify("Could not run this file: " .. tostring(response.error.message or "invalid code"))
      elseif vim.api.nvim_buf_is_valid(buf) and vim.b[buf].tsw_show_variables ~= nil then
        local diags = utils.createInlays(response.data or {}, ns, show_variables, only_lines)
        vim.diagnostic.set(ns, buf, diags)
      end
      if pending[buf] ~= nil then
        local again = pending[buf]
        pending[buf] = nil
        run(buf, again)
      end
    end)
  end)
end

return {
  "typed-rocks/ts-worksheet-neovim",
  ft = { "javascript", "typescript" },
  keys = {
    { "<leader>r", "", desc = "+run", ft = { "javascript", "typescript" } },
    { "<leader>rj", function() run(vim.api.nvim_get_current_buf(), false) end, desc = "Run JS/TS (inline results)", ft = { "javascript", "typescript" } },
    { "<leader>rv", function() run(vim.api.nvim_get_current_buf(), true) end, desc = "Run JS/TS + show variables", ft = { "javascript", "typescript" } },
    {
      "<leader>rc",
      function()
        vim.b.tsw_show_variables = nil
        vim.diagnostic.reset(ns, 0)
      end,
      desc = "Clear inline results",
      ft = { "javascript", "typescript" },
    },
  },
  config = function()
    -- The plugin anchors each result at column = number of digits in the line
    -- number (a bug), so an underline would land on a random character, e.g.
    -- the "n" of console on line 13. Results only need the end-of-line text.
    vim.diagnostic.config({ underline = false, signs = false, virtual_text = true }, ns)

    vim.api.nvim_create_autocmd("BufWritePost", {
      pattern = { "*.js", "*.ts" },
      group = vim.api.nvim_create_augroup("tsw_rerun_on_save", { clear = true }),
      callback = function(ev)
        local show_variables = vim.b[ev.buf].tsw_show_variables
        if show_variables ~= nil then
          run(ev.buf, show_variables)
        end
      end,
    })
  end,
}
