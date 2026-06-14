return {
  -- Terminal management (only load in regular Neovim, not in VSCode)
  {
    "akinsho/toggleterm.nvim",
    enabled = not vim.g.vscode,
    version = "*",
    config = function()
      require("toggleterm").setup({
        size = function(term)
          if term.direction == "horizontal" then
            return 15  -- Height for horizontal split
          elseif term.direction == "vertical" then
            return vim.o.columns * 0.4  -- Width for vertical split (40%)
          end
        end,
        open_mapping = [[<c-\>]], -- Ctrl+\ to toggle terminal
        hide_numbers = true,
        shade_filetypes = {},
        shade_terminals = true,
        shading_factor = 2,
        start_in_insert = true,
        insert_mappings = false, -- Disable to avoid conflicts with Claude Code
        persist_size = true,
        direction = "float", -- Default direction
        close_on_exit = true,
        shell = vim.o.shell,
        hidden = true,
        float_opts = {
          border = "curved",
          winblend = 0,
          highlights = {
            border = "Normal",
            background = "Normal",
          },
        },
        -- Hide terminal buffers from buffer list
        on_create = function(term)
          vim.opt_local.buflisted = false
        end,
      })

      -- Custom terminal instances
      local Terminal = require("toggleterm.terminal").Terminal

      -- Lazygit
      local lazygit = Terminal:new({
        cmd = "lazygit",
        hidden = true,
        direction = "float",
        on_open = function(term)
          vim.opt_local.buflisted = false
        end,
      })

      function _G.toggle_lazygit()
        lazygit:toggle()
      end

      -- Node REPL
      local node = Terminal:new({
        cmd = "node",
        hidden = true,
        direction = "float",
        on_open = function(term)
          vim.opt_local.buflisted = false
        end,
      })

      function _G.toggle_node()
        node:toggle()
      end

      -- Python REPL
      local python = Terminal:new({
        cmd = "python3",
        hidden = true,
        direction = "float",
        on_open = function(term)
          vim.opt_local.buflisted = false
        end,
      })

      function _G.toggle_python()
        python:toggle()
      end

      -- Toggle target terminal exclusively: close any other open toggleterms first,
      -- then toggle the target. This works around toggleterm.nvim issue #428 where
      -- mixing directions (e.g. opening a vertical split while a horizontal one is
      -- already open) causes the new terminal to nest inside the existing one
      -- instead of splitting off the main editor area.
      local function toggle_exclusive(id, cmd)
        local terms = require("toggleterm.terminal").get_all()
        local target_is_open = false
        local closed_other = false
        for _, t in ipairs(terms) do
          if t:is_open() then
            if t.id == id then
              target_is_open = true
            else
              t:close()
              closed_other = true
            end
          end
        end
        -- If the target was the only open terminal, close it. If other terminals
        -- were closed above, leave the target visible as the exclusive terminal.
        if target_is_open and not closed_other then
          require("toggleterm.terminal").get(id):close()
        elseif not target_is_open then
          vim.cmd(cmd)
        end
      end

      function _G.toggle_term_default()
        toggle_exclusive(1, "1ToggleTerm direction=float")
      end

      function _G.toggle_term_float()
        toggle_exclusive(2, "2ToggleTerm direction=float")
      end

      function _G.toggle_term_horizontal()
        toggle_exclusive(3, "3ToggleTerm direction=horizontal")
      end

      function _G.toggle_term_vertical()
        toggle_exclusive(4, "4ToggleTerm direction=vertical")
      end

      function _G.toggle_term_small()
        toggle_exclusive(5, "5ToggleTerm direction=horizontal size=15")
      end

      function _G.toggle_term_tab()
        toggle_exclusive(6, "6ToggleTerm direction=tab")
      end
    end,
  },
}