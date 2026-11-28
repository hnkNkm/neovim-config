return {
  -- Formatting with conform.nvim (only load in regular Neovim, not in VSCode)
  {
    "stevearc/conform.nvim",
    enabled = not vim.g.vscode,
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    opts = {
      -- Missing formatters (Nix-provided) must degrade silently: conform would
      -- otherwise warn "Formatters unavailable for <ft> file" once per filetype
      notify_no_formatters = false,
      formatters_by_ft = {
        lua = { "stylua" },
        python = { "black" },
        javascript = { "prettier" },
        typescript = { "prettier" },
        javascriptreact = { "prettier" },
        typescriptreact = { "prettier" },
        css = { "prettier" },
        html = { "prettier" },
        json = { "prettier" },
        jsonc = { "prettier" },
        yaml = { "prettier" },
        markdown = { "prettier" },
        sh = { "shfmt" },
        bash = { "shfmt" },
        -- zsh intentionally omitted: shfmt does not support zsh syntax
      },
      format_on_save = {
        timeout_ms = 1500, -- prettier/black cold starts exceed 500ms and get skipped
        lsp_format = "fallback",
      },
    },
  },

  -- Linting with nvim-lint (only load in regular Neovim, not in VSCode)
  {
    "mfussenegger/nvim-lint",
    enabled = not vim.g.vscode,
    event = { "BufReadPre", "BufNewFile" },
    config = function()
      local lint = require("lint")
      local exe = require("config.exe") -- memoized executable(), keyed on $PATH

      lint.linters_by_ft = {
        javascript = { "eslint_d" },
        typescript = { "eslint_d" },
        javascriptreact = { "eslint_d" },
        typescriptreact = { "eslint_d" },
        python = { "ruff" },
      }

      -- Auto-lint on events
      local lint_group = vim.api.nvim_create_augroup("UserLint", { clear = true })
      vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
        group = lint_group,
        callback = function()
          -- Only lint if the buffer has a file type configured, and only run
          -- linters whose binary is on PATH (they come from direnv/Nix, so a
          -- project without them would otherwise trigger a warning)
          local names = lint.linters_by_ft[vim.bo.filetype]
          if not names then
            return
          end
          local available = vim.tbl_filter(function(name)
            local linter = lint.linters[name]
            if type(linter) == "function" then
              linter = linter()
            end
            local cmd = linter and linter.cmd
            if type(cmd) == "function" then
              cmd = cmd()
            end
            return cmd and exe.has(cmd)
          end, names)
          if #available > 0 then
            lint.try_lint(available)
          end
        end,
      })
    end,
  },
}
