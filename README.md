# VSCode Compatible Neovim Configuration

A modern Neovim configuration that works seamlessly in both standalone Neovim and VSCode Neovim extension.

## Features

- **Plugin Management**: Uses [lazy.nvim](https://github.com/folke/lazy.nvim) for efficient plugin management
- **VSCode Compatibility**: Automatically detects and adapts when running inside VSCode
- **Modern UI**: Beautiful interface with Tokyo Night theme, status line, and file explorer (in standalone mode)
- **LSP Support**: Neovim 0.12 native LSP via `vim.lsp.config` / `vim.lsp.enable` and `lsp/*.lua` (in standalone mode). LSP servers are provided by Nix (project `flake.nix` + direnv, or home-manager)
- **Autocompletion**: Smart code completion with blink.cmp (in standalone mode)
- **Syntax Highlighting**: Treesitter (main branch, per-buffer highlighting)
- **Terminal Integration**: ToggleTerm with floating terminal and REPL support (in standalone mode)
- **File Navigation**: Fuzzy finding with Telescope (limited functionality in VSCode)
- **Git Integration**: Lazygit and Gitsigns for comprehensive Git support (in standalone mode)
- **Session Management**: Automatic session saving and restoration with Persistence (in standalone mode)
- **Claude Code Integration**: AI assistant integration via claudecode.nvim (in standalone mode)

## Included Plugins

### Core Plugins (Both Modes)

- **Comment.nvim**: Easy code commenting
- **nvim-autopairs**: Automatic bracket pairing
- **todo-comments.nvim**: Highlight and search TODO comments

### Standalone Neovim Only

- **tokyonight.nvim**: Modern colorscheme with transparency support
- **lualine.nvim**: Enhanced status line
- **oil.nvim**: File explorer (edit filesystem like a buffer)
- **direnv.nvim**: Per-project environment loading (powers LSP server discovery via Nix flakes)
- **fidget.nvim**: LSP progress indicator
- **blink.cmp**: Fast completion engine
- **conform.nvim**: Formatting
- **nvim-lint**: Linting
- **toggleterm.nvim**: Terminal management with REPL support
- **persistence.nvim**: Session management
- **telescope.nvim**: Fuzzy finder
- **bufferline.nvim**: Buffer management
- **nvim-notify**: Notification system
- **gitsigns.nvim**: Git integration in buffers
- **claudecode.nvim**: Claude AI assistant integration

## Installation

### Prerequisites

- Neovim 0.12 or later
- Git
- Nix + direnv (for LSP servers; project-local via `flake.nix` + direnv, or global via home-manager)
- `tree-sitter` CLI + C compiler (to build Treesitter parsers; installation is skipped when the CLI is missing)
- (Optional) Ripgrep for Telescope search

This repository ships its own `flake.nix` + `.envrc`: running `direnv allow` in
`~/.config/nvim` provides `lua-language-server` and `stylua` for editing the
config itself.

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

### VSCode Setup

1. Install the [VSCode Neovim extension](https://marketplace.visualstudio.com/items?itemName=asvetliakov.vscode-neovim)
2. Clone this repository to your Neovim configuration directory
3. Configure the extension to use your Neovim executable

## Key Mappings

See [neovim-cheatsheet.md](./neovim-cheatsheet.md) for complete key mapping reference.

### Essential Mappings

- **Leader key**: `<Space>`
- **Save file**: `<leader>w`
- **Smart quit**: `<leader>q`
- **Smart buffer close**: `<leader>x`

### Navigation

- **File explorer**: `<leader>e`
- **Find files**: `<leader>ff` (Git-aware)
- **Live grep**: `<leader>fg`
- **Buffer navigation**: `Shift-l`/`Shift-h` (or `]b`/`[b`)
- **Window navigation**: `Ctrl-h/j/k/l`

### Features

- **Terminal**: `<leader>tt` (floating)
- **Lazygit**: `<leader>gg`
- **Comment line**: `gcc`
- **Claude Code**: `<leader>ac`
- **LSP hover**: `K`
- **Code action**: `<leader>ca`

## Customization

### Configuration Structure

```
lua/
├── config/
│   ├── options.lua    # Vim options and settings
│   ├── keymaps.lua    # Centralized key mappings
│   ├── filetypes.lua  # Filetype-specific settings
│   └── lsp.lua        # LSP setup (vim.lsp.enable, gated on executables)
└── plugins/
    ├── ui.lua         # UI plugins (lualine, oil.nvim)
    ├── editor.lua     # Editor enhancements
    ├── formatting.lua # Formatters and linters
    └── ...            # Other plugin configurations
lsp/
└── <server>.lua       # Per-server config (cmd, filetypes, root_markers)
```

### Adding Custom Settings

- **Vim options**: Edit `lua/config/options.lua`
- **Key mappings**: Edit `lua/config/keymaps.lua` (all mappings are centralized here)
- **New plugins**: Create a new file in `lua/plugins/` returning a plugin spec

### Project-Specific Instructions

Create a `CLAUDE.md` file in your project root to provide Claude Code with project-specific instructions and context.

## License

MIT
