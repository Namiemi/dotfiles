-- <leader>cr: rename the word under the cursor.
-- 1. If a language server can rename it (variable, function, ...), do a real
--    rename, across files when needed.
-- 2. Otherwise (strings, JSX text, comments, files without a language server),
--    replace every whole-word match of it in the current file.
-- Neovim's own vim.lsp.buf.rename() stops with "Error on prepareRename" in
-- case 2, which is why this exists.
local M = {}

local function escape(s)
  return vim.fn.escape(s, [[\/]])
end

-- Replace whole-word matches of `old` in `buf`; returns how many were replaced.
function M.replace_in_buffer(buf, old, new)
  local re = vim.regex([[\V\C\<]] .. vim.fn.escape(old, [[\]]) .. [[\>]])
  local count = 0
  for i = 0, vim.api.nvim_buf_line_count(buf) - 1 do
    local line = vim.api.nvim_buf_get_lines(buf, i, i + 1, false)[1]
    local start = 0
    while true do
      local s, e = re:match_str(line:sub(start + 1))
      if not s then
        break
      end
      count = count + 1
      start = start + e
    end
  end
  if count > 0 then
    vim.api.nvim_buf_call(buf, function()
      vim.cmd(("keeppatterns keepjumps %%s/\\V\\C\\<%s\\>/%s/g"):format(escape(old), escape(new)))
    end)
  end
  return count
end

-- Try a language-server rename at the cursor; returns true if it renamed.
function M.lsp_rename(buf, new)
  local win = vim.api.nvim_get_current_win()
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf, method = "textDocument/rename" })) do
    local params = vim.lsp.util.make_position_params(win, client.offset_encoding)
    local ok_to_rename = true
    if client:supports_method("textDocument/prepareRename") then
      local prep = client:request_sync("textDocument/prepareRename", params, 3000, buf)
      ok_to_rename = prep ~= nil and prep.err == nil and prep.result ~= nil
    end
    if ok_to_rename then
      params.newName = new
      local res = client:request_sync("textDocument/rename", params, 5000, buf)
      if res and res.err == nil and res.result and next(res.result) then
        vim.lsp.util.apply_workspace_edit(res.result, client.offset_encoding)
        return true
      end
    end
  end
  return false
end

function M.rename()
  local buf = vim.api.nvim_get_current_buf()
  local old = vim.fn.expand("<cword>")
  if old == "" then
    return vim.notify("No word under the cursor", vim.log.levels.WARN)
  end
  vim.ui.input({ prompt = "Rename to: ", default = old }, function(new)
    if not new or new == "" or new == old then
      return
    end
    if M.lsp_rename(buf, new) then
      return
    end
    local n = M.replace_in_buffer(buf, old, new)
    vim.notify(("Replaced %d × '%s' → '%s' in this file"):format(n, old, new))
  end)
end

return M
