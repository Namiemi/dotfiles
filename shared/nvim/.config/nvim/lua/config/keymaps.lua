-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
local keymap = vim.keymap.set
local opts = { noremap = true, silent = true }

-- Select All
keymap("n", "<C-a>", "gg<S-v>G")

-- Ctrl-D and Ctrl-U with zz
keymap("n", "<C-d>", "<C-d>zz")
keymap("n", "<C-u>", "<C-u>zz")

-- Alt moves like in VSCode
keymap("v", "<C-k>", ":m '<-2<CR>gv=gv", { noremap = true, silent = true })
keymap("v", "<C-j>", ":m '>+1<CR>gv=gv", { noremap = true, silent = true })

-- Alt moves like vim (window navigation)
vim.keymap.set("n", "<M-h>", "<C-w>h", { desc = "Move to left window" })
vim.keymap.set("n", "<M-j>", "<C-w>j", { desc = "Move to lower window" })
vim.keymap.set("n", "<M-k>", "<C-w>k", { desc = "Move to upper window" })
vim.keymap.set("n", "<M-l>", "<C-w>l", { desc = "Move to right window" })

-- Keybinds copied from VS Code's keybindings.json (Navigation, Coding, Terminal).
-- File explorer ones live in plugins/vscode-keys.lua. Already LazyVim defaults
-- and so not repeated here: <C-h>/<C-l>, <leader>, <leader>e, K, <leader>ca,
-- <leader>cr, <leader>bd, <leader><space>, <leader>sg.
if not vim.g.vscode then
  -- Navigation: Tab / Shift-Tab cycle through open files
  keymap("n", "<Tab>", "<cmd>bnext<cr>", { desc = "Next Buffer" })
  keymap("n", "<S-Tab>", "<cmd>bprevious<cr>", { desc = "Prev Buffer" })

  -- Coding: in a file, Ctrl-J/K move the line (like VS Code's editor);
  -- in explorer/terminal/other panels they still move between windows.
  local function move_or_nav(dir)
    return function()
      if vim.bo.buftype == "" then
        vim.cmd(
          "execute 'move " .. (dir == "j" and ".+" or ".-") .. "' . " .. (dir == "j" and "v:count1" or "(v:count1 + 1)")
        )
        vim.cmd("normal! ==")
      else
        vim.cmd("wincmd " .. dir)
      end
    end
  end
  keymap("n", "<C-j>", move_or_nav("j"), { desc = "Move Line Down / Lower Window" })
  keymap("n", "<C-k>", move_or_nav("k"), { desc = "Move Line Up / Upper Window" })

  keymap("n", "<leader>cs", function()
    Snacks.picker.lsp_symbols({ filter = LazyVim.config.kind_filter })
  end, { desc = "Go to Symbol" })

  -- Terminal: <leader>' toggles the built-in terminal, <leader>" opens kitty here
  keymap("n", "<leader>'", function()
    Snacks.terminal(nil, { cwd = LazyVim.root() })
  end, { desc = "Toggle Terminal" })
  keymap("n", '<leader>"', function()
    vim.fn.jobstart({ "kitty", "--directory", LazyVim.root() }, { detach = true })
  end, { desc = "Open kitty Here" })

  -- Rename word under cursor (see config/rename.lua); LSP files get the same
  -- key from plugins/rename.lua.
  keymap("n", "<leader>cr", function()
    require("config.rename").rename()
  end, { desc = "Rename" })

  -- LeetCode (leetcode.nvim) under <leader>L, replacing LazyVim's changelog key.
  pcall(vim.keymap.del, "n", "<leader>L")
  for _, m in ipairs({
    { "l", "", "Menu" },
    { "p", "list", "Problem List" },
    { "d", "daily", "Daily Problem" },
    { "R", "random", "Random Problem" },
    { "r", "run", "Run" },
    { "s", "submit", "Submit" },
    { "c", "console", "Console (test cases)" },
    { "i", "info", "Problem Info" },
    { "D", "desc", "Toggle Description" },
    { "g", "lang", "Change Language" },
    { "t", "tabs", "Open Problems (tabs)" },
    { "o", "open", "Open in Browser" },
    { "x", "exit", "Exit LeetCode" },
  }) do
    keymap("n", "<leader>L" .. m[1], "<cmd>Leet " .. m[2] .. "<cr>", { desc = m[3] })
  end
  local ok, wk = pcall(require, "which-key")
  if ok then
    wk.add({ { "<leader>L", group = "leetcode" } })
  end

  -- gx: open text files (expands $VARS and ~, relative paths are tried next
  -- to the current file first) inside Neovim instead of the system's text
  -- editor (Mousepad). URLs, images, PDFs, folders still use the system app.
  local function is_text_file(path)
    local stat = vim.uv.fs_stat(path)
    if not stat or stat.type ~= "file" then
      return false
    end
    local f = io.open(path, "rb")
    if not f then
      return false
    end
    local head = f:read(8192) or ""
    f:close()
    return not head:find("\0", 1, true)
  end

  keymap("n", "gx", function()
    for _, target in ipairs(require("vim.ui")._get_urls()) do
      local path
      if not target:match("^%a[%w+.-]*:") then
        path = vim.fs.normalize(target)
        if not path:match("^/") then
          local beside = vim.fs.joinpath(vim.fn.expand("%:p:h"), path)
          path = vim.uv.fs_stat(beside) and beside or vim.fn.fnamemodify(path, ":p")
        end
      end
      if path and is_text_file(path) then
        vim.cmd.edit(vim.fn.fnameescape(path))
      else
        local cmd, err = vim.ui.open(target)
        local rv = cmd and cmd:wait(1000)
        if err or (rv and rv.code ~= 0) then
          vim.notify(err or ("Could not open " .. target), vim.log.levels.ERROR)
        end
      end
    end
  end, { desc = "Open file in Neovim / link with system app" })
end

if vim.g.vscode then
  local vscode = require("vscode")
  local map = function(lhs, cmd)
    keymap("n", lhs, function()
      vscode.action(cmd)
    end)
  end

  -- Toggle the explorer. The flag is reset from keybindings.json when it is closed from inside the explorer.
  vim.g.vscode_explorer_open = false
  keymap("n", "<leader>e", function()
    if vim.g.vscode_explorer_open then
      vscode.action("workbench.action.closeSidebar")
    else
      vscode.action("workbench.view.explorer")
    end
    vim.g.vscode_explorer_open = not vim.g.vscode_explorer_open
  end)
  map("<leader>ff", "workbench.action.quickOpen")
  map("<leader>sg", "workbench.action.findInFiles")
  map("gr", "editor.action.goToReferences")
  map("<leader>ca", "editor.action.quickFix")
  map("<leader>cr", "editor.action.rename")
  map("]d", "editor.action.marker.next")
  map("[d", "editor.action.marker.prev")
  map("<S-h>", "workbench.action.previousEditor")
  map("<S-l>", "workbench.action.nextEditor")
end
