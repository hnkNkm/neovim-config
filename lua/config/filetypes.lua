-- Custom filetype settings
vim.filetype.add({
  -- Detect and assign filetype based on extension
  extension = {
    -- Web development
    jsx = "javascriptreact",
    tsx = "typescriptreact",
    mdx = "markdown.mdx",
    -- Shell scripts
    zsh = "zsh",
    -- Custom extensions
    template = "template",
  },
  -- Detect and assign filetype based on filename
  filename = {
    ["Dockerfile"] = "dockerfile",
    [".dockerignore"] = "gitignore",
    [".eslintrc"] = "json",
    [".prettierrc"] = "json",
    ["tsconfig.json"] = "jsonc",
    ["package.json"] = "json",
  },
  -- Detect and assign filetype based on pattern
  -- (.env / .env.* use Neovim's native "env" filetype: not sh, so shfmt never
  -- reformats them on save)
  pattern = {
    -- Generic fallback only: specific detections (nginx.conf, ...) win
    [".*%.conf"] = { "conf", { priority = -math.huge } },
  },
})

-- Load this module in init.lua
return {}
