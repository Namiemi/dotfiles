-- VSCode-like completion: popup shows suggestions, <Tab> accepts the
-- selected one, <S-Tab> goes back. <CR> still accepts too.
return {
  "saghen/blink.cmp",
  opts = {
    completion = {
      trigger = {
        -- Don't pop up just because insert mode starts right after a trigger
        -- character (e.g. `a` after `>` in HTML), so Enter makes a new line.
        -- Typing a trigger character still opens it.
        show_on_insert_on_trigger_character = false,
      },
    },
    keymap = {
      preset = "enter",
      ["<Tab>"] = {
        function(cmp)
          if cmp.snippet_active() then
            return cmp.accept()
          else
            return cmp.select_and_accept()
          end
        end,
        "snippet_forward",
        "fallback",
      },
      ["<S-Tab>"] = { "snippet_backward", "fallback" },
    },
  },
}
