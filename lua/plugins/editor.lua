return {
  -- Auto pairs
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    config = function()
      local autopairs = require("nvim-autopairs")
      autopairs.setup({
        disable_filetype = { "TelescopePrompt", "vim" },
        fast_wrap = {
          map = "<M-e>", -- Alt+e to wrap with brackets
          chars = { "{", "[", "(", '"', "'" },
          pattern = string.gsub([[ [%'%"%)%>%]%)%}%,] ]], "%s+", ""),
          offset = 0, -- Offset from pattern match
          end_key = "$",
          keys = "qwertyuiopzxcvbnmasdfghjkl",
          check_comma = true,
          highlight = "PmenuSel",
          highlight_grey = "LineNr",
        },
      })
      -- Note: blink.cmp has built-in auto-bracket support
    end,
  },

  -- Todo comments
  {
    "folke/todo-comments.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    event = { "BufReadPre", "BufNewFile" },
    -- The commands must exist before a file is read (start screen, oil buffers)
    cmd = { "TodoTelescope", "TodoQuickFix", "TodoLocList" },
    opts = {},
  },

  -- Which-key (show keybindings in popup)
  {
    "folke/which-key.nvim",
    enabled = not vim.g.vscode,
    event = "VeryLazy",
    opts = {
      preset = "modern",
      delay = 300,
      spec = {
        { "<leader>a", group = "Claude Code" },
        { "<leader>b", group = "Buffers" },
        { "<leader>c", group = "Code" },
        { "<leader>d", group = "Direnv" },
        { "<leader>f", group = "Find" },
        { "<leader>g", group = "Git" },
        { "<leader>h", group = "Help / Hunks" },
        { "<leader>l", group = "LSP" },
        { "<leader>n", group = "Notifications / Search" },
        { "<leader>r", group = "Resize" },
        { "<leader>s", group = "Splits / Substitute" },
        { "<leader>S", group = "Sessions" },
        { "<leader>t", group = "Tabs / Terminal" },
        { "<leader>u", group = "UI Toggles" },
        { "<leader>lw", group = "LSP Workspace" },
      },
    },
    keys = {
      {
        "<leader>?",
        function()
          require("which-key").show({ global = false })
        end,
        desc = "Buffer Local Keymaps (which-key)",
      },
    },
  },

  -- Flash (fast navigation)
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    opts = {},
    keys = {
      {
        "s",
        mode = { "n", "x", "o" },
        function()
          require("flash").jump()
        end,
        desc = "Flash",
      },
      {
        "r",
        mode = "o",
        function()
          require("flash").remote()
        end,
        desc = "Remote Flash",
      },
    },
  },
}
