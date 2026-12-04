-- ES7+ React/Redux/React-Native snippets (rnf, rnfs, rafce, imr, ...), read
-- straight from the VS Code extension so both editors share the same version.
-- friendly-snippets ships an older copy of the same set; hide it to avoid
-- duplicates. If the VS Code extension is ever removed, that copy is used.

local vscode_dirs = vim.fn.glob(vim.env.HOME .. "/.vscode/extensions/dsznajder.es7-react-js-snippets-*", false, true)
table.sort(vscode_dirs, function(a, b)
  return vim.version.lt(a:match("%-(%d[%d.]*)$") or "0", b:match("%-(%d[%d.]*)$") or "0")
end)
local es7_dir = vscode_dirs[#vscode_dirs]

if not es7_dir then
  return {}
end

return {
  "saghen/blink.cmp",
  opts = {
    sources = {
      providers = {
        snippets = {
          opts = {
            search_paths = { vim.fn.stdpath("config") .. "/snippets", es7_dir },
            filter_snippets = function(_, file)
              return not file:match("friendly%-snippets/snippets/javascript/react%-es7%.json$")
            end,
          },
        },
      },
    },
  },
}
