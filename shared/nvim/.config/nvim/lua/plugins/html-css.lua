-- HTML/CSS completion (LazyVim has no extra for these).
-- Python, C/C++ and JS/TS/React come from extras in lazyvim.json.
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        html = {},
        cssls = {},
        emmet_language_server = {
          filetypes = { "html", "css", "scss", "javascriptreact", "typescriptreact" },
        },
      },
    },
  },
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "html", "css", "javascript", "tsx" } },
  },
}
