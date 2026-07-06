return {
  -- Treesitter configuration (main branch, new API)
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      -- Parsers to install (Neovim bundles c, lua, vim, vimdoc, query, markdown)
      local ensure_installed = {
        "c",
        "lua",
        "vim",
        "vimdoc",
        "query",
        "javascript",
        "typescript",
        "python",
        "html",
        "css",
        "json",
        "yaml",
        "markdown",
        "markdown_inline",
      }
      require("nvim-treesitter").install(ensure_installed)

      -- Enable highlighting and indentation per buffer
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("TreesitterSetup", { clear = true }),
        callback = function(ev)
          local lang = vim.treesitter.language.get_lang(ev.match)
          -- language.add returns nil (without throwing) when no parser exists
          if lang and vim.treesitter.language.add(lang) and pcall(vim.treesitter.start, ev.buf, lang) then
            vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },
}
