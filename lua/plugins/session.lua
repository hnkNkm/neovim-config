return {
  -- Session management (only load in regular Neovim, not in VSCode)
  {
    "folke/persistence.nvim",
    enabled = not vim.g.vscode,
    event = "BufReadPre",
    config = function()
      require("persistence").setup({
        dir = vim.fn.expand(vim.fn.stdpath("state") .. "/sessions/"), -- directory where session files are saved
        need = 1, -- don't save sessions without at least one file buffer
        -- sessionoptions are set in lua/config/options.lua (persistence v3 has no `options`)
      })

      -- Keymaps are now centralized in lua/config/keymaps.lua
    end,
  },
}
