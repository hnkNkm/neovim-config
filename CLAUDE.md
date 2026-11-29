# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Repository Overview

VSCode-compatible Neovim configuration using lazy.nvim. VSCode-Neovim sets `vim.g.vscode`; plugin specs and keymaps test its truthiness to load conditionally. Used on both macOS and Linux (WSL2); system tools (LSP servers, formatters, compilers) are managed with Nix + home-manager and per-project direnv, not from inside Neovim.

## Architecture

```
init.lua                 # Bootstraps lazy.nvim (rocks disabled), loads config modules, sets colorscheme
lua/config/
  options.lua            # Vim options, :LspStart/Stop/Restart/Info commands, auto-reload autocmds
  keymaps.lua            # All keymaps with VSCode conditional logic, LSP and terminal-mode maps
  filetypes.lua          # Extra filetype detection (mdx, template)
  lsp.lua                # Diagnostics, lazy per-filetype server enablement, direnv re-evaluation
  exe.lua                # Memoized executable() helper, keyed on $PATH
lua/plugins/
  *.lua                  # Each file returns a lazy.nvim plugin spec table
lsp/
  <server>.lua           # Per-server config (cmd, filetypes, root_markers, settings)
                         # Auto-loaded by Neovim 0.12 via runtimepath convention
after/ftplugin/
  c3.vim, lua.lua        # C3 indent settings; keywordprg=:help for Lua
syntax/, compiler/       # C3 regex syntax and :compiler c3c
```

Key patterns:
- Plugins use `enabled = not vim.g.vscode` to disable in VSCode
- Keymaps are centralized in lua/config/keymaps.lua; LSP keymaps live in its `LspAttach` autocmd (`buf = ev.buf`, desc prefixed `LSP: `), gitsigns maps use a lazy `pcall(require)` wrapper
- Terminal integration uses toggleterm with custom REPL functions (lua/plugins/terminal.lua)
- `lua/config/lsp.lua` enables servers lazily on `FileType`: it maps each filetype to `server_cmds` entries and calls `vim.lsp.enable()` the first time a matching buffer appears. The executable check is `require("config.exe").has()` (memoized, invalidated by any `$PATH` change, e.g. a direnv load); a server therefore activates only when its binary is on PATH
- blink.cmp registers its LSP capabilities globally itself (its own `plugin/` calls `vim.lsp.config("*")`), so `lua/config/lsp.lua` passes none; Neovim 0.12 provides the default omnifunc
- nvim-treesitter uses the `main` branch (new API): no `nvim-treesitter.configs`, highlighting is enabled per-buffer via a `FileType` autocmd (lua/plugins/treesitter.lua). Parser compilation requires the `tree-sitter` CLI and a C compiler (provided via home-manager), but the CLI is probed asynchronously only when a parser from `ensure_installed` is missing; nothing is probed or spawned when all parsers are present.

## Commands

```vim
:Lazy sync              " Update all plugins
:Lazy reload <name>     " Reload specific plugin
:source %               " Reload current Lua file
:messages               " Check for errors
:checkhealth vim.lsp    " LSP health
:LspInfo                " Alias for :checkhealth vim.lsp
:LspRestart [server]    " Also :LspStart / :LspStop; optional server names, completed
:ConformInfo            " Debug formatters
```

## LSP Configuration (Neovim 0.12 native)

No Mason, no nvim-lspconfig. Uses the built-in `vim.lsp.config()` / `vim.lsp.enable()`
API with per-server files under `lsp/*.lua`.

- LSP server binaries are provided by Nix:
  1. **Per-project**: `flake.nix` + direnv in the project directory (picked up by
     `direnv.nvim` at startup, adding the Nix store paths to `$PATH`)
  2. **Global**: home-manager packages
- `lua/config/lsp.lua` holds a `server_cmds` table mapping server-name → executable;
  a server is enabled the first time a buffer of one of its filetypes opens, and only
  if its executable is on PATH. `User DirenvLoaded` re-evaluates every loaded buffer's
  filetype, so servers become available after direnv updates PATH. Without the Nix
  env, no server attaches (silently).
- blink.cmp supplies LSP capabilities globally via `vim.lsp.config("*")`.
- Currently wired servers: lua_ls, ts_ls, pyright, nil_ls, gopls, zls, jsonls,
  rust_analyzer, denols, elixirls, c3_lsp.
- ts_ls and denols are separated by their nearest root marker (a tie goes to Deno);
  ts_ls falls back to the `.git` root, then the cwd, so the two never double-attach.
- lua_ls sets `workspace.library` in `on_init` to `$VIMRUNTIME` for every workspace;
  only for this config repo (root compared by real path with `stdpath("config")`) it also
  adds every `require("lazy").plugins()` dir and `runtime.path = { "lua/?.lua", "lua/?/init.lua" }`.
  A project shipping its own `.luarc.json(.jsonc)` keeps its settings (on_init returns early).

To add a new LSP server:
1. Add an entry to `server_cmds` in `lua/config/lsp.lua`
2. Create `lsp/<server>.lua` returning `{ cmd, filetypes, root_markers, settings }`
3. Ensure the binary is available via Nix (project `flake.nix` or home-manager)

## Claude Code Integration

The `claudecode.nvim` plugin (lua/plugins/claudecode.lua) provides MCP integration:
- `<leader>ac` toggles Claude Code terminal
- `<leader>as` sends visual selection to Claude
- The claude CLI path is auto-detected cross-platform (`~/.claude/local/claude`, `~/.local/bin/claude`, then PATH)
