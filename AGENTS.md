# Repository Guidelines

## Project Overview

Personal Neovim 0.12 config (`~/.config/nvim`) for both standalone Neovim and the VSCode Neovim extension, on macOS and Linux (WSL2). Plugins come from lazy.nvim. LSP uses the native `vim.lsp.config()`/`vim.lsp.enable()` API: no Mason, no nvim-lspconfig. External binaries (LSP servers, formatters, linters, compilers) come from Nix: home-manager globally, plus per-project `flake.nix` + direnv. Nothing is installed from inside Neovim.

## Architecture & Data Flow

Boot sequence (`init.lua`):

1. Disable node/perl/ruby/python3 providers. Set leader/localleader to `<Space>`. VSCode-Neovim sets `g:vscode` itself; there is no normalization, and every consumer tests its truthiness (standalone: `nil`).
2. Bootstrap lazy.nvim, then `require("lazy").setup({ spec = { { import = "plugins" } }, rocks = { enabled = false } })`. **Non-lazy plugin `config`s run here, before the `config.*` modules.**
3. `require` `config.options` → `config.keymaps` → `config.filetypes` → `config.lsp`.
4. Outside VSCode: `pcall(vim.cmd.colorscheme, "tokyonight")`, falling back to `default` with a warning.

LSP flow:

```mermaid
flowchart LR
  A[FileType event] -->|servers_for ft, UserLspEnable| B[config.exe.has memoized gate]
  F[direnv.nvim loads .envrc / flake] -->|PATH updated, User DirenvLoaded| B
  B -->|vim.lsp.enable names| C[lsp/&lt;server&gt;.lua from runtimepath]
  C --> D[LspAttach: keymaps in config/keymaps.lua]
  G[blink.cmp] -->|vim.lsp.config wildcard: capabilities| C
```

- `lua/config/lsp.lua` returns immediately under VSCode.
- Servers are enabled lazily: a `FileType` autocmd maps the filetype to `server_cmds` entries and enables a server the first time a matching buffer appears, so startup never probes executables. `require("config.exe").has` memoizes the lookup, keyed on `$PATH`; `User DirenvLoaded` re-evaluates every loaded buffer's filetype after direnv updates PATH.
- A server is enabled only if its executable is on PATH. Without the direnv/Nix env, **zero servers attach, silently**.
- blink.cmp registers its LSP capabilities globally itself (`vim.lsp.config("*")` in its own `plugin/` dir); `config/lsp.lua` passes none. Neovim 0.12 supplies the default omnifunc; the config sets no omnifunc autocmd.
- `ts_ls` and `denols` both use a custom `root_dir`. The nearest marker wins (a deeper `deno.json`/`deno.jsonc`/`deno.lock` beats a Node root, a tie goes to Deno); `ts_ls` falls back to the `.git` root, then the cwd, so marker-less files get `ts_ls`. The two never double-attach.
- `lua_ls` sets `workspace.library` in `on_init` to `$VIMRUNTIME` for every workspace; only in this config repo (the workspace root is compared by real path with `stdpath("config")`) does it also add every `require("lazy").plugins()` dir plus the module search path `runtime.path = { "lua/?.lua", "lua/?/init.lua" }`. A project with its own `.luarc.json`/`.luarc.jsonc` keeps its settings (`on_init` returns early).

## Key Directories

| Path | Purpose |
|---|---|
| `lua/config/` | Core modules: options (plus the `LspStart/Stop/Restart/Info` user commands and the autoread autocmds), keymaps, filetypes (`vim.filetype.add`), lsp, `exe.lua` (memoized `executable()`), `search.lua` (pick-then-grep chain helper) |
| `lua/plugins/` | One lazy.nvim spec list per file, auto-imported via `{ import = "plugins" }` |
| `lsp/` | Per-server config `<server>.lua`, auto-loaded by Neovim from the runtimepath |
| `after/ftplugin/`, `syntax/`, `compiler/` | C3 support: `after/ftplugin/c3.vim` (sw/ts plus undo; commentstring comes from the runtime ftplugin), regex syntax used as the fallback while the treesitter parser is not installed (c3 is in `ensure_installed`), `:compiler c3c`. Neovim 0.12 detects `*.c3` natively, so there is no `ftdetect/`; `after/ftplugin/lua.lua` sets `keywordprg=:help` |

`lua/plugins/lsp.lua` contains only fidget.nvim. The actual LSP wiring is in `lua/config/lsp.lua`.

## Development Commands

```sh
direnv allow                                   # once: devShell provides lua-language-server + stylua
nvim --headless +qa                            # startup smoke test; exit 0 and empty stderr
nvim --headless -c 'lua for _,f in ipairs(vim.fn.glob("lua/**/*.lua",0,1)) do local ok,e=loadfile(f); if not ok then print(e) end end' -c qa   # Lua parse check
nvim --headless -c 'lua require("config.lsp")' -c qa   # module load probe
stylua --check .                               # style check (stylua.toml at the repo root)
nvim --headless "+Lazy! sync" +qa              # updates plugins: mutates lazy state, needs network
lua-language-server --check lua --checklevel=Warning   # no .luarc.json → ~150 "undefined global vim" noise; diff counts, don't chase
```

Useful commands inside Neovim:

- `:Lazy sync`, `:Lazy reload <name>`, `:messages`
- `:checkhealth vim.lsp`. The custom `:LspInfo` is an alias for this.
- `:LspRestart [server]`, `:LspStop [server]`, `:LspStart [server]`: thin wrappers over `:lsp restart|stop|enable` that take optional server names (with completion). A failing `:lsp` call is reported as a WARN notification instead of an error, and the commands (like `:LspInfo`) are not created under VSCode. `:LspStart` bypasses the executable gate, like `:lsp enable`, but a missing binary still cannot start.
- `:ConformInfo`, `:TSUpdate`
- `:LspLog` does **not** exist in this config, even though older docs mention it.

## Code Conventions & Common Patterns

- **Style:** Lua, 2-space indent, double quotes. `stylua.toml` at the repo root (Spaces, width 2, `AutoPreferDouble`) is the single source of truth; conform's `format_on_save` runs the same stylua, so saving keeps spaces. The tree already conforms: check with `stylua --check .` from the repo root (it also covers `after/ftplugin/lua.lua`; `.direnv/` is gitignored).
- **VSCode gating:**
  - Plugin specs: `enabled = not vim.g.vscode`, usually as the first key with a comment above it.
  - Keymaps: wrapped in `if not in_vscode then … end` blocks in `lua/config/keymaps.lua`.
  - Intentionally ungated, so they also load in VSCode: tokyonight (`core.lua`), telescope (only its keymaps are gated, except the intentionally ungated `<leader>h/` → `help_tags`; nvim-web-devicons stays gated by its single spec in `ui-enhancements.lua`, so telescope degrades to no icons in VSCode), autopairs/todo-comments/flash (`editor.lua`), and the plain `:help` maps. Everything else (which-key, treesitter, LSP UI, gitsigns, terminal, …) is disabled.
- **Keymap placement:** all maps go in `lua/config/keymaps.lua` with `local map = vim.keymap.set` and a `desc`. That includes plugin maps for bufferline, gitsigns, telescope, toggleterm, persistence, and diffview.
  - Exceptions: direnv's `<leader>d*` keybindings in `lua/plugins/direnv.lua`, which-key `<leader>?`, flash `s`/`r`, toggleterm `open_mapping = <C-\>`.
  - LSP maps are buffer-local in the `LspAttach` autocmd (`UserLspKeymaps`) using `buf = ev.buf` (the 0.12 option name; `buffer =` is deprecated), with `desc` prefixed `"LSP: "`.
  - Gitsigns maps go through `with_gitsigns(fn)`, a lazy `pcall(require, "gitsigns")` wrapper.
  - Prefer Neovim 0.11+/0.12 LSP defaults (`grr`, `grn`, `gra`, `gri`, `grt`) over custom maps; don't shadow native `gi`/`go` or `K`.
    - `K` has no global map. The `LspAttach` callback adds the buffer-local hover map; everywhere else `K` uses the buffer's `'keywordprg'` (`:help` for Lua via `after/ftplugin/lua.lua`, man for sh, …). Visual-mode `K` moves the selection up.
    - `]b`/`[b` are the count-aware Neovim 0.12 defaults (no custom map). `]d`/`[d` are the native diagnostics moves (count-aware, every buffer); the float comes from `vim.diagnostic.config`'s `jump.on_jump`.
    - `]t`/`[t` deliberately shadow the native tag-stack defaults (`:tnext`/`:tprevious`) with todo-comments. `]h`/`[h` (gitsigns) fall back to native `]c`/`[c` in diff mode and honour counts outside it.
  - `<leader>q` closes a floating window alone; with several regular windows it closes the window; on an unlisted view (oil/help/terminal) it switches to a listed buffer instead of quitting; otherwise it switches away and deletes the current buffer, quitting only when it is the last listed one.
  - `<leader>x` deletes the current buffer, including when it is the only listed buffer (which leaves an empty buffer); from an unlisted view (oil/help/terminal) it first switches to a listed buffer, then deletes the view. `<leader>ba`/`<leader>bo` delete listed normal buffers only (`buftype == ""`); `<leader>bo` keeps the current buffer. All use `nvim_buf_delete(force = false)`, so `'confirm'` prompts for modified buffers.
  - Before adding a map, check prefix collisions: a map on `<leader>x` plus any `<leader>x…` map makes `<leader>x` wait `timeoutlen` (1000ms). Kept collision-free on purpose:
    - `<leader>q` (smart quit) vs sessions → sessions live at `<leader>S*`
    - `<leader>w` (save) vs LSP workspace folders → `<leader>lw*`
    - `<leader>e` (oil) vs float oil → `<leader>E`
    - `<leader>d*` is direnv only; line diagnostics use the Neovim default `<C-w>d`
  - Terminal-mode maps (`_G.set_terminal_keymaps`, set per buffer on `TermOpen`): `<Esc>` leaves terminal mode except in lazygit/Claude Code, which need a raw `<Esc>` (detected from the executable in the buffer name `term://{cwd}//{pid}:{cmd}`, never from the cwd); `<C-]>` always works. `<C-h/j/k/l>` map to window navigation except in Claude Code, and `<C-w>` stays with the shell. `<C-q>`/`<S-CR>`/`<M-CR>` send ESC/newline to the terminal job.
  - Update the which-key groups in `lua/plugins/editor.lua` and `neovim-cheatsheet.md` when you add maps.
- **Augroups:** `vim.api.nvim_create_augroup("User<Name>", { clear = true })`, e.g. `UserLspEnable`, `UserLspKeymaps`, `UserLint`, `UserTreesitter`, `UserAutoReload`, `UserHighlightYank`, `UserOilGitRefresh`. Every new autocmd needs a group.
- **Error handling:**
  - Optional modules: `pcall(require, "x")`.
  - Risky calls: `pcall(vim.treesitter.start)`, `pcall(vim.cmd.colorscheme, …)`.
  - External tools: on hot paths (startup, buffer events) use `require("config.exe").has(cmd)`, a memoized `executable()` keyed on `$PATH` (e.g. the LSP gate, nvim-lint's `available` filter). Cold paths use plain `vim.fn.executable` (the direnv `cond`); the fzf-native `cond` checks `build/libfzf.so` first and only falls back to `executable("make")`. Degrade silently instead of erroring when a tool is missing.
  - WSL2: the Windows-interop PATH (`/mnt/c/...`, ~50 entries) makes every lookup of a **missing** binary cost 75–300 ms. The config avoids such lookups on its hot paths, but PATH itself is untouched: saving with a missing conform formatter and the first clipboard use still pay for it. Not appending the Windows PATH (`[interop]` `appendWindowsPath = false` in `/etc/wsl.conf`, then `wsl --shutdown`) removes that cost; Windows programs still run, but only by full path or via an explicit PATH entry. That is the user's environment decision.
- **Globals:** REPL and terminal helpers are `_G.toggle_*` in `lua/plugins/terminal.lua`. Maps call them as `<cmd>lua toggle_python()<CR>`.
  - Persistent terminals are counts 91–93: lazygit, node, python3.
  - Numbered terminals (1 default float, 2 float, 3 horizontal, 4 vertical, 6 tab) go through `toggle_exclusive`, a workaround for toggleterm #428.
- **Treesitter** uses the `main` branch API: the spec diffs `get_installed("parsers")` against `ensure_installed` and only when something is missing probes for the `tree-sitter` CLI off the main thread (`vim.system({"sh","-c","command -v tree-sitter"})`), then calls `install(missing)` via `vim.schedule`. A per-buffer `FileType` autocmd (`UserTreesitter`) calls `vim.treesitter.start` and sets `indentexpr` only when nvim-treesitter ships an `indents` query. Never use `nvim-treesitter.configs`. Add a parser to `ensure_installed` whenever you wire a new LSP language.
- **Formatting/linting** (`lua/plugins/formatting.lua`):
  - conform formatters: stylua, black, prettier, shfmt (`json` and `jsonc` both use prettier; zsh is intentionally omitted because shfmt cannot parse it). `format_on_save` with `timeout_ms = 1500`, `lsp_format = "fallback"` and `notify_no_formatters = false`, so missing Nix formatters degrade silently.
  - nvim-lint linters: eslint_d, ruff; its `available` filter uses `config.exe`.
  - `<leader>lf` calls `require("conform").format({ async = true, lsp_format = "fallback" })`, the same pipeline as save.
- **Completion** (blink.cmp): `preselect = false`, so `<CR>` only accepts an explicitly selected item and otherwise inserts a newline; `<C-y>` selects and accepts the first item.
- **Filetypes:** `lua/config/filetypes.lua` only adds `mdx` (`markdown.mdx`) and `template`; everything else, including `.env`/`.env.*` (native `env`, so shfmt never touches them) and `.eslintrc` (native `jsonc`), uses built-in detection.

### Adding an LSP server

1. Add `name = "executable"` to `server_cmds` in `lua/config/lsp.lua`.
2. Create `lsp/<name>.lua` returning `{ cmd = {...}, filetypes = {...}, root_markers = {...} }`, with optional `settings`/`init_options` (7 of the 11 current servers omit `settings`). Where markers cannot decide, use a custom `root_dir` function instead: `ts_ls` and `denols` pick the nearest Node/Deno marker so the two never double-attach.
3. Provide the binary via Nix: a project `flake.nix` or home-manager. Never Mason.

Currently wired (11): lua_ls, ts_ls, pyright, nil_ls, gopls, zls, jsonls, rust_analyzer, denols (`deno`), elixirls (`elixir-ls`), c3_lsp (`c3-lsp`).

## Important Files

- `init.lua`: entry point and lazy bootstrap.
- `lua/config/keymaps.lua`: every keymap (~470 lines), the `LspAttach` maps, and terminal-mode maps (`_G.set_terminal_keymaps` on `TermOpen`).
- `lua/config/lsp.lua`: `server_cmds`, the lazy per-filetype enable path, and the `User DirenvLoaded` re-evaluation.
- `lua/config/exe.lua`: `has(cmd)`, the memoized `executable()` used on hot paths (`$PATH`-keyed).
- `lua/plugins/terminal.lua`: toggleterm setup and the REPL/lazygit helpers.
- `lua/plugins/direnv.lua`: direnv.nvim (`lazy = false`, `priority = 1000`, `autoload_direnv = true`, disabled via `cond` when the binary is missing).
- `flake.nix` / `.envrc`: devShell for editing this repo (lua-language-server, stylua only), loaded with `use flake`.
- `stylua.toml`: formatter config (Spaces, width 2, `AutoPreferDouble`); conform and manual checks both use it.
- `README.md` (English) and `neovim-cheatsheet.md` (Japanese keymap reference): keep both in sync with keymap or plugin changes.
- `lazy-lock.json`: plugin lockfile, now **tracked** in git. `:Lazy update` rewrites it; commit it together with the spec change, and `:Lazy restore` rolls every plugin back to the committed versions.

## Runtime/Tooling Preferences

- Neovim **0.12+** is required (native `vim.lsp.config`/`vim.lsp.enable`, `lsp/` runtime dir). The installed version is 0.12.4 from Nix.
- Plugin manager: lazy.nvim only. Pin versions in specs when needed: semver tags via `version` (`"1.*"`, telescope's `"*"` = v0.2.x) or `branch = "main"`. After pulling the telescope pin change, an existing install needs `:Lazy update telescope.nvim` once.
- System tools come from Nix (home-manager or a direnv flake). Don't add Mason, `:TSInstall`-style bootstrappers for binaries, or `npm`/`pip` install steps.
- Plugin dependencies on external tools:
  - treesitter parser builds: the `tree-sitter` CLI and a C compiler, only needed to install parsers missing from `ensure_installed` (nothing is probed when all are present)
  - telescope-fzf-native: `make` only to build `build/libfzf.so`; the built extension is reused without `make`
  - direnv: optional; without the binary the plugin is disabled (`cond`) and no LSP server gets a direnv PATH
  - `<leader>gg`: lazygit
  - `<leader>fi`: fd optional (directory scoping; without fd it degrades to files-only `rg --files`)
  - REPLs: node and python3
- Commit messages use Conventional Commits with an optional scope, e.g. `fix(toggleterm): …`, `feat: …`, `docs: …`. Subjects are usually in Japanese, often `summary - detail`.

## Testing & QA

- There is no test suite, no CI, and no selene/luacheck/`.luarc.json`/`.editorconfig`. Coverage is not applicable.
- Validate changes by:
  1. running `nvim --headless +qa`, which must exit 0 with no errors on stderr;
  2. running the Lua parse check and `stylua --check .` above (both must be clean);
  3. for LSP, formatting, or keymap changes, opening a relevant file interactively and checking `:checkhealth vim.lsp`, `:ConformInfo`, or `:map <lhs>`.
- VSCode-side behavior can't be tested headlessly. When you touch gating, reason explicitly about `vim.g.vscode`.
