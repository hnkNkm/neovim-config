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
  -- Maintained continuation fork: upstream sindrets/diffview.nvim is frozen
  -- since 2024-06; this fork also carries the memory-leak fix (its PR #24).
  -- `version` follows the monthly semver tags; lazy-lock pins the exact one.
  {
    "dlyongemallo/diffview-plus.nvim",
    enabled = not vim.g.vscode,
    version = "*",
    cmd = { "DiffviewOpen", "DiffviewFileHistory", "DiffviewClose" },
  },
}
