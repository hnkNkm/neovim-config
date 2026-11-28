return {
  -- Telescope for fuzzy finding (load with limited functionality in VSCode)
  {
    "nvim-telescope/telescope.nvim",
    version = "*", -- semver tags (v0.2.x); the 0.1.x branch predates nvim-treesitter main
    dependencies = {
      "nvim-lua/plenary.nvim",
      {
        "nvim-telescope/telescope-fzf-native.nvim",
        build = "make",
        -- The build product decides, not the build tool: with a bare
        -- executable("make") check, a built libfzf.so is disabled (and a
        -- 150-400 ms WSL /mnt/* PATH walk is paid at every startup) whenever
        -- make is not on PATH. Keep make as the fallback so a fresh machine
        -- can still build it.
        cond = function(plugin)
          return vim.uv.fs_stat(plugin.dir .. "/build/libfzf.so") ~= nil or vim.fn.executable("make") == 1
        end,
      },
      "nvim-tree/nvim-web-devicons",
    },
    config = function()
      local telescope = require("telescope")
      local actions = require("telescope.actions")

      telescope.setup({
        defaults = {
          path_display = { "truncate" },
          sorting_strategy = "ascending",
          layout_config = {
            horizontal = {
              prompt_position = "top",
              preview_width = 0.55,
            },
            vertical = {
              mirror = false,
            },
            width = 0.87,
            height = 0.80,
            preview_cutoff = 120,
          },
          mappings = {
            i = {
              ["<C-k>"] = actions.move_selection_previous, -- move to prev result
              ["<C-j>"] = actions.move_selection_next, -- move to next result
            },
          },
        },
        extensions = {
          fzf = {
            fuzzy = true,
            override_generic_sorter = true,
            override_file_sorter = true,
            case_mode = "smart_case",
          },
        },
      })

      -- Load extensions
      pcall(telescope.load_extension, "fzf")

      -- Keymaps are now centralized in lua/config/keymaps.lua
    end,
  },
}
