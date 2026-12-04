-- Shorter surround keys (classic vim-surround style), on top of LazyVim's
-- gsa / gsd / gsr which still work:
--   ys{motion}{char}  add       ysiw)  -> (word)     ys$)  -> wrap to end of line
--   ds{char}          delete    ds(    -> removes the ( )
--   cs{old}{new}      change    cs({   -> ( ) becomes { }
--   S{char} (visual)  wrap the selection
-- These replace d/c/y + Flash's `s` jump and Flash Treesitter `S` in visual
-- mode (Flash still works on its own with `s` / `S` in normal mode).
return {
  "nvim-mini/mini.surround",
  keys = {
    { "ys", "gsa", remap = true, desc = "Add Surrounding" },
    { "ds", "gsd", remap = true, desc = "Delete Surrounding" },
    { "cs", "gsr", remap = true, desc = "Change Surrounding" },
    { "S", "gsa", mode = "x", remap = true, desc = "Surround Selection" },
  },
}
