-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

vim.api.nvim_create_autocmd("ColorScheme", {
  callback = function()
    vim.api.nvim_set_hl(0, "DiagnosticUnnecessary", { fg = "NONE", bg = "NONE", underline = false })
    -- Nomor baris lebih cerah biar gampang jumping (relativenumber)
    vim.api.nvim_set_hl(0, "LineNr", { fg = "#9AA5CE" })
    vim.api.nvim_set_hl(0, "LineNrAbove", { fg = "#9AA5CE" })
    vim.api.nvim_set_hl(0, "LineNrBelow", { fg = "#9AA5CE" })
    vim.api.nvim_set_hl(0, "CursorLineNr", { fg = "#FFC777", bold = true })
    -- LSP labels every variable (even ALL_CAPS constants) as a plain variable,
    -- which overrode treesitter's constant color once a line was redrawn.
    -- Let treesitter decide how variables look.
    vim.api.nvim_set_hl(0, "@lsp.type.variable", {})
  end,
})
vim.api.nvim_set_hl(0, "@lsp.type.variable", {})
vim.api.nvim_set_hl(0, "DiagnosticUnnecessary", { fg = "NONE", bg = "NONE", underline = false })
-- Terapkan langsung untuk sesi berjalan (tanpa menunggu ganti colorscheme)
vim.api.nvim_set_hl(0, "LineNr", { fg = "#9AA5CE" })
vim.api.nvim_set_hl(0, "LineNrAbove", { fg = "#9AA5CE" })
vim.api.nvim_set_hl(0, "LineNrBelow", { fg = "#9AA5CE" })
vim.api.nvim_set_hl(0, "CursorLineNr", { fg = "#FFC777", bold = true })
