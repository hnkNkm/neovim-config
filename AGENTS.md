# Repository Guidelines

## Project Overview

Personal Neovim 0.12 config (`~/.config/nvim`) for both standalone Neovim and the VSCode Neovim extension, on macOS and Linux (WSL2). Plugins come from lazy.nvim. LSP uses the native `vim.lsp.config()`/`vim.lsp.enable()` API: no Mason, no nvim-lspconfig. External binaries (LSP servers, formatters, linters, compilers) come from Nix: home-manager globally, plus per-project `flake.nix` + direnv. Nothing is installed from inside Neovim.

## Architecture & Data Flow

Boot sequence (`init.lua`):

1. Disable node/perl/ruby/python3 providers. Set `vim.g.vscode = vim.fn.exists("g:vscode") == 1` and leader/localleader to `<Space>`.
2. Bootstrap lazy.nvim, then `require("lazy").setup({ spec = { { import = "plugins" } } })`. **Non-lazy plugin `config`s run here, before the `config.*` modules.**
3. `require` `config.options` → `config.keymaps` → `config.filetypes` → `config.lsp`.
4. Outside VSCode: `pcall(vim.cmd.colorscheme, "tokyonight")`, falling back to `default` with a warning.

LSP flow:

```mermaid
flowchart LR
  A[direnv.nvim loads .envrc / flake] -->|PATH updated, User DirenvLoaded| B[config/lsp.lua enable_available_servers]
  B -->|vim.fn.executable per server_cmds| C[vim.lsp.config server, blink capabilities]
  C --> D[vim.lsp.enable list]
  D -->|runtimepath| E[lsp/&lt;server&gt;.lua]
  E --> F[LspAttach: keymaps in config/keymaps.lua, omnifunc in config/lsp.lua]
```

- `lua/config/lsp.lua` returns immediately under VSCode.
- A server is enabled only if its executable is on PATH. Without the direnv/Nix env, **zero servers attach, silently**.
- `ts_ls` and `denols` both use a custom `root_dir`. `ts_ls` skips any directory with `deno.json`/`deno.jsonc`/`deno.lock`, and `denols` attaches only there, so the two never double-attach.

## Key Directories

| Path | Purpose |
|---|---|
| `lua/config/` | Core modules: options (plus `LspStart/Stop/Restart/Info` user commands and the autoread autocmds), keymaps, filetypes (`vim.filetype.add`), lsp |
| `lua/plugins/` | One lazy.nvim spec list per file, auto-imported via `{ import = "plugins" }` |
| `lsp/` | Per-server config `<server>.lua`, auto-loaded by Neovim from the runtimepath |
| `ftdetect/`, `ftplugin/`, `syntax/`, `compiler/` | C3 language support (`*.c3` → `c3` filetype, regex syntax, `:compiler c3c`) |

`lua/plugins/lsp.lua` contains only fidget.nvim. The actual LSP wiring is in `lua/config/lsp.lua`.

## Development Commands

```sh
direnv allow                                   # once: devShell provides lua-language-server + stylua
nvim --headless +qa                            # startup smoke test; errors go to stderr (a ClaudeCode INFO line is normal)
nvim --headless -c 'lua for _,f in ipairs(vim.fn.glob("lua/**/*.lua",0,1)) do local ok,e=loadfile(f); if not ok then print(e) end end' -c qa   # Lua parse check
nvim --headless -c 'lua require("config.lsp")' -c qa   # module load probe
nvim --headless "+Lazy! sync" +qa              # updates plugins: mutates lazy state, needs network
lua-language-server --check lua --checklevel=Warning   # no .luarc.json → ~150 "undefined global vim" noise; diff counts, don't chase
```

Useful commands inside Neovim:

- `:Lazy sync`, `:Lazy reload <name>`, `:messages`
- `:checkhealth vim.lsp`. The custom `:LspInfo` is an alias for this.
- `:LspRestart`, `:ConformInfo`, `:TSUpdate`
- `:LspLog` does **not** exist in this config, even though older docs mention it.

## Code Conventions & Common Patterns

- **Style:** Lua, 2-space indent, double quotes. There is no `stylua.toml`. Default stylua (tabs) disagrees with the repo, and conform's `format_on_save` runs stylua on Lua buffers. Check with `stylua --check --indent-type Spaces --indent-width 2 .` (it currently reports some diffs). Don't mass-reformat unrelated files.
- **VSCode gating:**
  - Plugin specs: `enabled = not vim.g.vscode`, usually as the first key with a comment above it.
  - Keymaps: wrapped in `if not in_vscode then … end` blocks in `lua/config/keymaps.lua`.
  - Intentionally ungated, so they also load in VSCode: tokyonight (`core.lua`), telescope (only its keymaps are gated), and Comment/autopairs/todo-comments/flash (`editor.lua`).
- **Keymap placement:** all maps go in `lua/config/keymaps.lua` with `local map = vim.keymap.set` and a `desc`. That includes plugin maps for bufferline, gitsigns, telescope, toggleterm, persistence, and claudecode.
  - Exceptions: direnv's `<leader>d*` keybindings in `lua/plugins/direnv.lua`, which-key `<leader>?`, flash `s`/`r`, toggleterm `open_mapping = <C-\>`.
  - LSP maps are buffer-local in the `LspAttach` autocmd (`UserLspKeymaps`), with `desc` prefixed `"LSP: "`.
  - Gitsigns maps go through `with_gitsigns(fn)`, a lazy `pcall(require, "gitsigns")` wrapper.
  - Before adding a map, check prefix collisions: a map on `<leader>x` plus any `<leader>x…` map makes `<leader>x` wait `timeoutlen` (1000ms). Kept collision-free on purpose:
    - `<leader>q` (smart quit) vs sessions → sessions live at `<leader>S*`
    - `<leader>w` (save) vs LSP workspace folders → `<leader>lw*`
    - `<leader>e` (oil) vs float oil → `<leader>E`
    - `<leader>d*` is direnv only; line diagnostics use the Neovim default `<C-w>d`
  - Prefer Neovim 0.11+/0.12 LSP defaults (`grr`, `grn`, `gra`, `gri`, `grt`) over custom maps; don't shadow native `gi`/`go`.
  - Terminal-mode maps (`_G.set_terminal_keymaps`): `<Esc>` leaves terminal mode except in lazygit/Claude Code buffers (detected by buffer name), which need raw `<Esc>`; `<C-]>` always works. `<C-w>` stays with the shell.
  - Update the which-key groups in `lua/plugins/editor.lua` and `neovim-cheatsheet.md` when you add maps.
- **Augroups:** `vim.api.nvim_create_augroup("User<Name>", { clear = true })`, e.g. `UserLspDirenv`, `UserLint`, `UserAutoReload`. Every new autocmd needs a group.
- **Error handling:**
  - Optional modules: `pcall(require, "x")`.
  - Risky calls: `pcall(vim.treesitter.start)`, `pcall(vim.cmd.colorscheme, …)`.
  - External tools: check `vim.fn.executable(cmd) == 1` before use (LSP `server_cmds`, nvim-lint `available` filter, claudecode `find_claude`, the fzf-native `cond`). Degrade silently instead of erroring when a tool is missing.
- **Globals:** REPL and terminal helpers are `_G.toggle_*` in `lua/plugins/terminal.lua`. Maps call them as `<cmd>lua toggle_python()<CR>`.
  - Persistent terminals are counts 91–93: lazygit, node, python3.
  - Numbered terminals (1 default float, 2 float, 3 horizontal, 4 vertical, 6 tab) go through `toggle_exclusive`, a workaround for toggleterm #428.
- **Treesitter** uses the `main` branch API: `require("nvim-treesitter").install({...})` (only when the `tree-sitter` CLI is executable) plus a per-buffer `FileType` autocmd that calls `vim.treesitter.start`. Never use `nvim-treesitter.configs`. Add a parser to `ensure_installed` whenever you wire a new LSP language.
- **Formatting/linting** (`lua/plugins/formatting.lua`):
  - conform formatters: stylua, black, prettier, shfmt. `format_on_save` with `lsp_format = "fallback"`.
  - nvim-lint linters: eslint_d, ruff.
  - `<leader>lf` calls `require("conform").format({ async = true, lsp_format = "fallback" })`, the same pipeline as save.
- **Completion** (blink.cmp): `preselect = false`, so `<CR>` only accepts an explicitly selected item and otherwise inserts a newline; `<C-y>` selects and accepts the first item.
- **Filetypes:** `.env`/`.env.*` use Neovim's native `env` filetype (not `sh`, so shfmt never touches them). The `*.conf` → `conf` rule has `priority = -math.huge` so specific detections such as nginx win.

### Adding an LSP server

1. Add `name = "executable"` to `server_cmds` in `lua/config/lsp.lua`.
2. Create `lsp/<name>.lua` returning `{ cmd = {...}, filetypes = {...}, root_markers = {...}, settings = {...} }`.
3. Provide the binary via Nix: a project `flake.nix` or home-manager. Never Mason.

Currently wired (11): lua_ls, ts_ls, pyright, nil_ls, gopls, zls, jsonls, rust_analyzer, denols (`deno`), elixirls (`elixir-ls`), c3_lsp (`c3-lsp`).

## Important Files

- `init.lua`: entry point and lazy bootstrap.
- `lua/config/keymaps.lua`: every keymap (~470 lines), the `LspAttach` maps, and terminal-mode maps (`_G.set_terminal_keymaps` on `TermOpen`).
- `lua/config/lsp.lua`: `server_cmds`, `enable_available_servers()`, and the `DirenvLoaded` re-enable hook.
- `lua/plugins/terminal.lua`: toggleterm setup and the REPL/lazygit helpers.
- `lua/plugins/claudecode.lua`: claudecode.nvim. CLI lookup order: `~/.claude/local/claude`, then `~/.local/bin/claude`, then a bare `claude`.
- `lua/plugins/direnv.lua`: direnv.nvim (`lazy = false`, `priority = 1000`, `autoload_direnv = true`).
- `flake.nix` / `.envrc`: devShell for editing this repo (lua-language-server, stylua only), loaded with `use flake`.
- `README.md` (English) and `neovim-cheatsheet.md` (Japanese keymap reference): keep both in sync with keymap or plugin changes.
- `lazy-lock.json`: plugin lockfile. It is **gitignored** (`**/lazy-lock.json`) and not tracked.
- `init.lua.backup`: an untracked stale duplicate of `init.lua`. Ignore it.

## Runtime/Tooling Preferences

- Neovim **0.12+** is required (native `vim.lsp.config`/`vim.lsp.enable`, `lsp/` runtime dir). The installed version is 0.12.4 from Nix.
- Plugin manager: lazy.nvim only. Pin versions in specs (`version = "1.*"`, `branch = "main"`) when needed.
- System tools come from Nix (home-manager or a direnv flake). Don't add Mason, `:TSInstall`-style bootstrappers for binaries, or `npm`/`pip` install steps.
- Plugin dependencies on external tools:
  - treesitter parser builds: the `tree-sitter` CLI and a C compiler
  - telescope-fzf-native: `make`
  - `<leader>gg`: lazygit
  - REPLs: node and python3
- Commit messages use Conventional Commits with an optional scope, e.g. `fix(toggleterm): …`, `feat: …`, `docs: …`. Subjects are usually in Japanese, often `summary - detail`.

## Testing & QA

- There is no test suite, no CI, and no selene/luacheck/`.luarc.json`/`.editorconfig`. Coverage is not applicable.
- Validate changes by:
  1. running `nvim --headless +qa`, which must exit 0 with no errors on stderr;
  2. running the Lua parse check above;
  3. for LSP, formatting, or keymap changes, opening a relevant file interactively and checking `:checkhealth vim.lsp`, `:ConformInfo`, or `:map <lhs>`.
- VSCode-side behavior can't be tested headlessly. When you touch gating, reason explicitly about `vim.g.vscode`.
