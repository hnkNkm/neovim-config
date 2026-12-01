# VSCode Compatible Neovim Configuration

A modern Neovim configuration that works seamlessly in both standalone Neovim and VSCode Neovim extension.

## Features

- **Plugin Management**: Uses [lazy.nvim](https://github.com/folke/lazy.nvim) for efficient plugin management
- **VSCode Compatibility**: Automatically detects and adapts when running inside VSCode
- **Modern UI**: Beautiful interface with Tokyo Night theme, status line, and file explorer (in standalone mode)
- **LSP Support**: Neovim 0.12 native LSP via `vim.lsp.config` / `vim.lsp.enable` and `lsp/*.lua` (in standalone mode). Servers are enabled lazily per filetype, and only when their binary is on `$PATH`; binaries are provided by Nix (project `flake.nix` + direnv, or home-manager)
- **Autocompletion**: Smart code completion with blink.cmp (in standalone mode)
- **Commenting**: Neovim 0.12's built-in `gcc` / `gc` text object (no plugin; no `gb` variant)
- **Syntax Highlighting**: Treesitter (main branch, per-buffer highlighting)
- **Terminal Integration**: ToggleTerm with floating terminal and REPL support (in standalone mode)
- **File Navigation**: Fuzzy finding with Telescope (limited functionality in VSCode)
- **Git Integration**: Lazygit, Gitsigns and Diffview for comprehensive Git support (in standalone mode)
- **Session Management**: Automatic session saving with Persistence; restoring is manual (`<leader>Ss` / `<leader>Sl`) (in standalone mode)

## Included Plugins

### Core Plugins (Both Modes)

- **tokyonight.nvim**: Colorscheme with transparency support
- **nvim-autopairs**: Automatic bracket pairing
- **todo-comments.nvim**: Highlight and search TODO comments
- **flash.nvim**: Fast motion / jump
- **telescope.nvim** (+ plenary.nvim, telescope-fzf-native.nvim): Fuzzy finder (limited functionality in VSCode)

### Standalone Neovim Only

- **lualine.nvim**: Enhanced status line
- **oil.nvim**: File explorer (edit filesystem like a buffer)
- **oil-git-status.nvim**: Git status in oil buffers
- **direnv.nvim**: Per-project environment loading (powers LSP server discovery via Nix flakes)
- **fidget.nvim**: LSP progress indicator
- **blink.cmp**: Fast completion engine
- **conform.nvim**: Formatting
- **nvim-lint**: Linting
- **toggleterm.nvim**: Terminal management with REPL support
- **persistence.nvim**: Session management
- **bufferline.nvim**: Buffer management
- **which-key.nvim**: Keymap hints
- **nvim-treesitter**: Parser-based syntax highlighting and indentation
- **nvim-web-devicons**: File icons
- **nvim-notify**: Notification system
- **gitsigns.nvim**: Git integration in buffers
- **diffview-plus.nvim**: Two-pane review of uncommitted changes and file history (maintained fork of diffview.nvim)

## Installation

### Prerequisites

- Neovim 0.12 or later
- Git
- Nix for LSP servers, formatters and linters (global via home-manager, or per-project with `flake.nix` + direnv)
- (Optional) direnv for project-local environments; without it, only globally available servers are found
- `tree-sitter` CLI + C compiler, needed only to install parsers missing from `ensure_installed` (nothing is probed when all are present)
- `make` + C compiler, needed only to build telescope-fzf-native's `libfzf.so`; the built extension is reused afterwards
- (Optional) Ripgrep for Telescope search
- (Optional) fd for directory scoping in `<leader>fi`; without it the picker degrades silently to files-only (`rg --files`)

This repository ships its own `flake.nix` + `.envrc`: running `direnv allow` in
`~/.config/nvim` provides `lua-language-server` and `stylua` for editing the
config itself.

On WSL2, the Windows-interop PATH adds ~50 `/mnt/c/...` entries; lookups of
**missing** binaries cost 75–300 ms each. The config avoids such lookups on its
hot paths. As an environment-level remedy the user may stop WSL from appending
the Windows PATH in `/etc/wsl.conf` (takes effect after `wsl --shutdown`):

```ini
[interop]
appendWindowsPath = false
```

Windows programs still run that way, but only by full path or via an explicit
PATH entry (`code`, `explorer.exe`, `clip.exe`, … will not resolve by name).

### Setup

1. Clone this repository to your Neovim configuration directory:

   ```bash
   git clone https://github.com/hnkNkm/neovim-config.git ~/.config/nvim
   ```

2. Start Neovim:

   ```bash
   nvim
   ```

3. The configuration will automatically install lazy.nvim and all plugins on first launch.
4. `telescope.nvim` is pinned to semver tags (v0.2.x). If you already had it installed, run `:Lazy update telescope.nvim` once after pulling.

### VSCode Setup

1. Install the [VSCode Neovim extension](https://marketplace.visualstudio.com/items?itemName=asvetliakov.vscode-neovim)
2. Clone this repository to your Neovim configuration directory
3. Configure the extension to use your Neovim executable

## Key Mappings

See [neovim-cheatsheet.md](./neovim-cheatsheet.md) for complete key mapping reference.

### Essential Mappings

- **Leader key**: `<Space>`
- **Save file**: `<leader>w`
- **Smart quit**: `<leader>q` (closes a float, a window, or the buffer; returns to a file buffer from oil/help)
- **Smart buffer close**: `<leader>x`

### Navigation

- **File explorer**: `<leader>e`
- **Find files**: `<leader>ff` (Git-aware)
- **Live grep**: `<leader>fg`
- **Buffer navigation**: `Shift-l`/`Shift-h`, or `]b`/`[b` (Neovim 0.12 defaults, count-aware)
- **Window navigation**: `Ctrl-h/j/k/l`

### Features

- **Terminal**: `<leader>tt` (floating)
- **Lazygit**: `<leader>gg`
- **Diffview**: `<leader>gd` (review uncommitted changes), `<leader>gH` (file history)
- **Comment**: `gcc` (line), `gc{motion}` / visual `gc` (built-in)
- **LSP hover**: `K` (with LSP attached; otherwise `'keywordprg'`, e.g. `:help` for Lua)
- **Code action**: `<leader>ca`

## Customization

### Configuration Structure

```
init.lua                 # Bootstraps lazy.nvim, loads config modules, sets colorscheme
lua/
├── config/
│   ├── options.lua    # Vim options, LSP commands, auto-reload autocmds
│   ├── keymaps.lua    # Centralized key mappings
│   ├── filetypes.lua  # Extra filetype detection (mdx, template)
│   ├── lsp.lua        # Lazy per-filetype LSP enablement, diagnostics
│   └── exe.lua        # Memoized executable() helper
└── plugins/
    ├── ui.lua         # UI plugins (lualine, oil.nvim)
    ├── editor.lua     # Editor enhancements
    ├── formatting.lua # Formatters and linters
    └── ...            # Other plugin configurations
lsp/
└── <server>.lua       # Per-server config (cmd, filetypes; root_markers or root_dir; settings/init_options optional)
after/
└── ftplugin/          # C3 indent settings, Lua keywordprg
syntax/, compiler/     # C3 syntax and :compiler c3c
stylua.toml            # Formatter config used by conform and manual checks
```

### Adding Custom Settings

- **Vim options**: Edit `lua/config/options.lua`
- **Key mappings**: Edit `lua/config/keymaps.lua` (all global mappings live here, except the documented plugin-owned ones: direnv `<leader>d*`, which-key `<leader>?`, flash `s`/`r`, toggleterm `<C-\>`)
- **New plugins**: Create a new file in `lua/plugins/` returning a plugin spec

### Project-Specific Instructions

Create a `CLAUDE.md` file in your project root to provide Claude Code with project-specific instructions and context.

## License

MIT
