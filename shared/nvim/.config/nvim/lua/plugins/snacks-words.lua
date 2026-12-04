-- Highlighting other uses of the word under the cursor (Snacks words, on by
-- default in LazyVim) waited 200ms after the cursor stopped, which felt
-- laggy. 50ms still skips the in-between positions while a movement key is
-- held, so the language server isn't asked on every step.
return {
  "folke/snacks.nvim",
  opts = {
    picker = {
      words = { debounce = 50 },
    },
  },
}
