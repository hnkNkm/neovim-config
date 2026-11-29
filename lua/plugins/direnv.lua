return {
  -- direnv integration for project-specific environments
  -- The environment is loaded on VimEnter/DirChanged (not at plugin load);
  -- lua/config/lsp.lua reacts to the User DirenvLoaded event and enables the
  -- servers that became available.
  {
    "NotAShelf/direnv.nvim",
    enabled = not vim.g.vscode,
    lazy = false, -- no lazy trigger: the autoload autocmds must exist before VimEnter
    priority = 1000,
    -- direnv.nvim notifies an ERROR when the binary is missing; a Nix-provided
    -- tool that is absent must degrade silently (same pattern as fzf-native)
    cond = function()
      return vim.fn.executable("direnv") == 1
    end,
    opts = {
      autoload_direnv = true,
      -- AGENTS.md documents this spec as the home of the <leader>d* maps;
      -- edit only existed through direnv.nvim's defaults before.
      keybindings = {
        allow = "<Leader>da",
        deny = "<Leader>dd",
        edit = "<Leader>de",
        reload = "<Leader>dr",
      },
    },
  },
}
