-- The prebuilt markdown-preview binary segfaults on this system, so drop it
-- and run the preview server with the system Node.js instead.
return {
  "iamcco/markdown-preview.nvim",
  -- npm rewrites the plugin's yarn.lock, which blocks lazy.nvim updates; restore it.
  build = "cd app && rm -rf bin && npm install --no-audit --no-fund --no-package-lock && git checkout -- yarn.lock",
}
