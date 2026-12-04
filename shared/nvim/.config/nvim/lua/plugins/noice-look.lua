-- Rounded border around hover docs (K) and signature help, which noice
-- draws itself, matching the completion menu's border (blink-look.lua).
return {
  "folke/noice.nvim",
  opts = {
    presets = { lsp_doc_border = true },
  },
}
