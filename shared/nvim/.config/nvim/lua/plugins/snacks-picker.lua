-- Alt+h / Alt+i are the default hidden/ignored toggles in snacks pickers, but
-- Alt+hjkl is used for movement on this device, so they never arrive.
-- Alt+. and Alt+, are used instead (works in the input and list windows).
return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        win = {
          input = {
            keys = {
              ["<a-.>"] = { "toggle_hidden", mode = { "i", "n" } },
              ["<a-,>"] = { "toggle_ignored", mode = { "i", "n" } },
            },
          },
          list = {
            keys = {
              ["<a-.>"] = "toggle_hidden",
              ["<a-,>"] = "toggle_ignored",
            },
          },
        },
      },
    },
  },
}
