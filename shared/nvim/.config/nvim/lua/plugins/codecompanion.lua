-- AI chat / code explanations, using qwen2.5-coder on qserver1 (Ollama over Tailscale).
local ollama_url = "http://100.116.45.79:11434"
local model = "qwen2.5-coder:7b"

return {
  "olimorris/codecompanion.nvim",
  dependencies = { "nvim-lua/plenary.nvim", "nvim-treesitter/nvim-treesitter" },
  cmd = { "CodeCompanion", "CodeCompanionChat", "CodeCompanionActions" },
  keys = {
    { "<leader>ae", ":CodeCompanion /explain<cr>", mode = "v", desc = "Explain selected code" },
    { "<leader>ai", "<cmd>CodeCompanionChat Toggle<cr>", mode = { "n", "v" }, desc = "Toggle AI chat (qwen)" },
    { "<leader>ap", "<cmd>CodeCompanionActions<cr>", mode = { "n", "v" }, desc = "AI actions" },
  },
  opts = {
    adapters = {
      http = {
        ollama = function()
          return require("codecompanion.adapters").extend("ollama", {
            env = { url = ollama_url },
            schema = { model = { default = model } },
          })
        end,
      },
    },
    interactions = {
      chat = { adapter = { name = "ollama", model = model } },
      inline = { adapter = { name = "ollama", model = model } },
      cmd = { adapter = { name = "ollama", model = model } },
      background = { adapter = { name = "ollama", model = model } },
    },
  },
}
