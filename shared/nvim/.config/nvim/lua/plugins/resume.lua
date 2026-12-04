-- Bring nvim back after a reboot, together with tmux-resurrect.
-- tmux-resurrect restarts every nvim pane as `nvim +Resume` (see
-- @resurrect-processes in ~/.config/tmux/tmux.conf). :Resume then:
--   * in the leetcode.nvim folder: opens leetcode.nvim on the problem whose
--     solution file was edited last (falls back to the leetcode menu);
--   * anywhere else: loads the persistence.nvim session for this folder.
-- persistence.nvim only saves when nvim quits normally, but tmux kills nvim at
-- shutdown, so the session is also saved whenever you switch buffers.

local function real_buffers()
  return vim.tbl_filter(function(b)
    return vim.bo[b].buflisted and vim.bo[b].buftype == "" and vim.api.nvim_buf_get_name(b) ~= ""
  end, vim.api.nvim_list_bufs())
end

local function last_problem_slug(dir)
  local slug, newest = nil, -1
  for name, kind in vim.fs.dir(dir) do
    local s = kind == "file" and name:match("^%d+%.([%w%-]+)%.%w+$")
    local st = s and vim.uv.fs_stat(dir .. "/" .. name)
    if st and st.mtime.sec > newest then
      slug, newest = s, st.mtime.sec
    end
  end
  return slug
end

-- leetcode.nvim signs in asynchronously; wait for it before opening the problem
local function open_problem(slug, tries)
  local config = require("leetcode.config")
  if not (config.auth and config.auth.is_signed_in) then
    if tries > 0 then
      vim.defer_fn(function() open_problem(slug, tries - 1) end, 500)
    end
    return
  end
  local ok = pcall(function()
    local q = require("leetcode.cache.problemlist").get_by_title_slug(slug)
    require("leetcode-ui.question")(q):mount()
  end)
  if not ok then
    vim.notify("Resume: could not reopen " .. slug .. ", staying on the menu", vim.log.levels.WARN)
  end
end

local function resume()
  local leet_home = vim.fn.stdpath("data") .. "/leetcode"
  if vim.fn.getcwd() == leet_home then
    local slug = last_problem_slug(leet_home)
    vim.cmd("Leet")
    if slug then
      open_problem(slug, 40)
    end
  else
    require("persistence").load()
  end
end

return {
  "folke/persistence.nvim",
  init = function()
    vim.api.nvim_create_user_command("Resume", function()
      if vim.v.vim_did_enter == 1 then
        resume()
      else
        -- run after LazyVim has finished starting (and drawn its dashboard)
        vim.api.nvim_create_autocmd("User", { pattern = "VeryLazy", once = true, callback = vim.schedule_wrap(resume) })
      end
    end, { desc = "Restore this folder's session (used by tmux-resurrect)" })

    vim.api.nvim_create_autocmd({ "BufEnter", "FocusLost" }, {
      group = vim.api.nvim_create_augroup("resume_autosave", { clear = true }),
      callback = function()
        local p = package.loaded["persistence"]
        if p and p.active() and #real_buffers() > 0 then
          p.save()
        end
      end,
    })
  end,
}
