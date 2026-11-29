-- Disable unused language providers.
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_python3_provider = 0

-- VSCode Neovim sets g:vscode itself; consumers only test its truthiness.

-- Set leader key to space (must be set before lazy.nvim)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Setup lazy.nvim
require("lazy").setup({
  spec = {
    -- Import plugin specifications from lua/plugins directory
    { import = "plugins" },
  },
  -- Configure lazy.nvim options
  install = {
    colorscheme = { "tokyonight" }, -- Set colorscheme after install
  },
  checker = {
    enabled = true, -- Check for plugin updates
    notify = false, -- Don't notify on updates
  },
  change_detection = {
    enabled = true,
    notify = false, -- Don't notify on config changes
  },
  -- No plugin needs luarocks; avoids the :checkhealth lazy ERROR.
  rocks = { enabled = false },
})

-- Load basic configurations
require("config.options")
require("config.keymaps")
require("config.filetypes")
require("config.lsp")

-- Set colorscheme (only in regular Neovim, not in VSCode)
if not vim.g.vscode then
  local ok = pcall(vim.cmd.colorscheme, "tokyonight")
  if not ok then
    vim.cmd.colorscheme("default")
    vim.notify("tokyonight colorscheme is unavailable; using default", vim.log.levels.WARN)
  end
end
