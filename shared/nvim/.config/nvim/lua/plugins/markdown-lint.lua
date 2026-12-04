-- Turn off markdownlint's style warnings in Markdown files (line length,
-- heading spacing, ...). Marksman still warns about real problems like broken links.
return {
  "mfussenegger/nvim-lint",
  optional = true,
  opts = {
    linters_by_ft = {
      markdown = {},
    },
  },
}
