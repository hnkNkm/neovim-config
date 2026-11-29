return {
  -- Treesitter configuration (main branch, new API)
  {
    "nvim-treesitter/nvim-treesitter",
    enabled = not vim.g.vscode, -- VSCode does its own highlighting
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
        -- Languages with a wired LSP server (lua/config/lsp.lua) plus common
        -- config formats; typescriptreact (.tsx) needs the separate tsx parser
        "tsx",
        "go",
        "rust",
        "nix",
        "zig",
        "elixir",
        "bash",
        "toml",
        -- Filetypes of the wired LSP servers that were missing: heex/eex and
        -- surface (elixirls), c3 (c3_lsp; once its parser is installed,
        -- treesitter highlighting wins over the regex fallback in
        -- syntax/c3.vim), gomod/gowork/gotmpl (gopls)
        "heex",
        "eex",
        "surface",
        "c3",
        "gomod",
        "gowork",
        "gotmpl",
        "zsh",
      }
      -- Only when a parser is missing, probe for the tree-sitter CLI off the
      -- main thread: a failing executable() walks every WSL /mnt/* PATH entry
      -- (100-200 ms here), and vim.system of a bare command would pay the same
      -- walk before returning, so spawn a shell to do the lookup.
      local installed = {}
      for _, lang in ipairs(require("nvim-treesitter").get_installed("parsers")) do
        installed[lang] = true
      end
      local missing = vim.tbl_filter(function(lang)
        return not installed[lang]
      end, ensure_installed)
      if #missing > 0 then
        vim.system({ "sh", "-c", "command -v tree-sitter" }, {}, function(obj)
          if obj.code == 0 then
            vim.schedule(function()
              require("nvim-treesitter").install(missing)
            end)
          end
        end)
      end

      -- Enable highlighting and indentation per buffer
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true }),
        callback = function(ev)
          local lang = vim.treesitter.language.get_lang(ev.match)
          -- language.add returns nil (without throwing) when no parser exists
          if lang and vim.treesitter.language.add(lang) and pcall(vim.treesitter.start, ev.buf, lang) then
            -- Only override the ftplugin's indent when nvim-treesitter ships an
            -- indents query for this language (vim/vimdoc have none, and the
            -- treesitter expr would flatten them)
            if #vim.treesitter.query.get_files(lang, "indents") > 0 then
              vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end
          end
        end,
      })
    end,
  },
}
