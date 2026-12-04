return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        lua_ls = {
          settings = {
            Lua = {
              diagnostics = {
                disable = { "unused-local", "unused-function", "unused-vararg" },
              },
            },
          },
        },
      },
    },
  },
}
