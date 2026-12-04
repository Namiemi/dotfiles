-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

vim.g.snacks_animate = false
vim.opt.scrolloff = 999

-- Node.js comes from nvm, which is only on PATH in shells that load ~/.bashrc.
-- When nvim is launched from elsewhere (e.g. yazi), add nvm's default Node so
-- Mason language servers, prettier and markdown-preview still work.
if vim.fn.executable("node") == 0 then
  local nvm_dir = vim.env.NVM_DIR or (vim.env.HOME .. "/.nvm")
  local alias_file = io.open(nvm_dir .. "/alias/default", "r")
  local alias = alias_file and vim.trim(alias_file:read("*a")) or ""
  if alias_file then
    alias_file:close()
  end
  local version = alias:gsub("^v", "")
  local bins = vim.fn.glob(nvm_dir .. "/versions/node/v" .. version .. "*/bin", false, true)
  if #bins == 0 then
    bins = vim.fn.glob(nvm_dir .. "/versions/node/*/bin", false, true)
  end
  table.sort(bins, function(a, b)
    return vim.version.lt(a:match("/v([%d%.]+)/bin$") or "0", b:match("/v([%d%.]+)/bin$") or "0")
  end)
  if #bins > 0 then
    vim.env.PATH = bins[#bins] .. ":" .. vim.env.PATH
  end
end

-- Syntax colors: pywal main colors + fixed SynthWave '84 accents.
-- Remove this line to go back to plain pywal syntax colors.
require("config.synthwave").setup()
