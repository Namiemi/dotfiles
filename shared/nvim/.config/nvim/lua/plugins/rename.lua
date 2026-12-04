-- Use config/rename.lua for <leader>cr in files with a language server
-- (replaces LazyVim's vim.lsp.buf.rename, which fails on strings/JSX text).
-- Files without one get the same key from config/keymaps.lua.
return {
  "neovim/nvim-lspconfig",
  opts = {
    servers = {
      -- rename the real symbol everywhere instead of adding
      -- `import { text as str }` aliases
      vtsls = {
        settings = {
          typescript = {
            preferences = { useAliasesForRenames = false },
            tsserver = {
              maxTsServerMemory = 1024,
              useSyntaxServer = "never",
            },
            disableAutomaticTypeAcquisition = true,
          },
          javascript = {
            preferences = { useAliasesForRenames = false },
            tsserver = {
              maxTsServerMemory = 1024,
              useSyntaxServer = "never",
            },
            disableAutomaticTypeAcquisition = true,
          },
        },
      },
      ["*"] = {
        keys = {
          {
            "<leader>cr",
            function()
              require("config.rename").rename()
            end,
            desc = "Rename",
          },
        },
      },
    },
  },
}
