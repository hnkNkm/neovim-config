return {
  -- Git signs in the gutter (only load in regular Neovim)
  {
    "lewis6991/gitsigns.nvim",
    enabled = not vim.g.vscode,
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      local gs = require("gitsigns")

      gs.setup({
        signs = {
          add = { text = "│" },
          change = { text = "│" },
          delete = { text = "_" },
          topdelete = { text = "‾" },
          changedelete = { text = "~" },
          untracked = { text = "┆" },
        },
        attach_to_untracked = true,
        current_line_blame_formatter = "<author>, <author_time:%Y-%m-%d> - <summary>",
        preview_config = { border = "single" },
      })
    end,
  },

  -- Two-pane review of uncommitted changes (where terminal-run Claude/AI edits
  -- land). Command-lazy: no cost until :DiffviewOpen/:DiffviewFileHistory.
  {
    "sindrets/diffview.nvim",
    enabled = not vim.g.vscode,
    cmd = { "DiffviewOpen", "DiffviewFileHistory", "DiffviewClose" },
  },
}
