-- Rounded borders around the completion menu, its documentation popup and
-- signature help. Colors (editor background, FloatBorder-colored edges) are
-- set in colorscheme.lua so they follow the pywal palette.
return {
  "saghen/blink.cmp",
  opts = {
    completion = {
      menu = { border = "rounded" },
      documentation = { window = { border = "rounded" } },
    },
    signature = { window = { border = "rounded" } },
  },
}
