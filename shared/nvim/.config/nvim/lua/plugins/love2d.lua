return {
  { "LuaCATS/love2d", name = "love2d", ft = "lua" },
  {
    "folke/lazydev.nvim",
    opts = {
      library = {
        { path = "love2d/library", words = { "love" } },
      },
    },
  },
}
