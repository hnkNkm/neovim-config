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
        float_opts = {
          border = "curved",
          winblend = 0,
        },
        highlights = {
          FloatBorder = { link = "Normal" },
          NormalFloat = { link = "Normal" },
        },
        -- Hide terminal buffers from buffer list
        on_create = function(term)
          vim.opt_local.buflisted = false
        end,
      })

      -- Custom terminal instances
      local Terminal = require("toggleterm.terminal").Terminal

      -- Custom terminals get explicit high counts (91-93) so their ids never
      -- collide with the numbered terminals (1-6) used by toggle_exclusive.

      -- Lazygit
      local lazygit = Terminal:new({
        cmd = "lazygit",
        count = 91,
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
        count = 92,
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
        count = 93,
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
        -- include_hidden=true: lazygit/node/python are created with hidden=true
        -- and would otherwise be invisible to the exclusive-close sweep
        local terms = require("toggleterm.terminal").get_all(true)
        local target = nil
        local closed_other = false
        for _, t in ipairs(terms) do
          if t:is_open() then
            if t.id == id then
              target = t
            else
              t:close()
              closed_other = true
            end
          end
        end
        -- If the target was the only open terminal, close it. If other terminals
        -- were closed above, leave the target visible as the exclusive terminal.
        if target and not closed_other then
          target:close()
        elseif not target then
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