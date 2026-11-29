return {
  -- Session management (only load in regular Neovim, not in VSCode)
  {
    "folke/persistence.nvim",
    enabled = not vim.g.vscode,
    event = "BufReadPre",
    -- sessionoptions are set in lua/config/options.lua (persistence v3 has no
    -- `options`); dir and need are persistence's own defaults
    opts = {},
  },
}
