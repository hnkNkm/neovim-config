local map = vim.keymap.set

-- Detect if running in VSCode
local in_vscode = vim.g.vscode

-- Basic mappings

-- Save file with leader w
map("n", "<leader>w", ":w<CR>", { desc = "Save file" })

-- Buffer helpers shared by <leader>q, <leader>x, <leader>ba and <leader>bo
local function listed_bufs()
  return vim.tbl_filter(function(b)
    return vim.api.nvim_buf_is_loaded(b) and vim.bo[b].buflisted
  end, vim.api.nvim_list_bufs())
end

-- Non-floating windows of the current tabpage only: floats (notify, fidget,
-- blink docs, toggleterm float, oil float) must not look like a split, and
-- windows of other tabpages must not trigger :q here.
local function regular_wins()
  return vim.tbl_filter(function(w)
    return vim.api.nvim_win_get_config(w).relative == ""
  end, vim.api.nvim_tabpage_list_wins(0))
end

-- Switch to another listed buffer, then delete `buf`. nvim_buf_delete with
-- force=false honours 'confirm', so modified buffers prompt instead of erroring.
local function switch_away_and_delete(buf)
  local others = false
  for _, b in ipairs(listed_bufs()) do
    if b ~= buf then
      others = true
      break
    end
  end
  if others then
    vim.cmd.bnext()
    if vim.api.nvim_get_current_buf() == buf then
      vim.cmd.bprevious()
    end
  end
  if vim.api.nvim_get_current_buf() ~= buf then
    vim.api.nvim_buf_delete(buf, { force = false })
  end
end

-- Show a listed buffer in the current window: leaves views like oil, help and
-- terminals (unlisted buffers) without quitting and without deleting anything.
local function show_listed_buffer()
  local alt = vim.fn.bufnr("#")
  if alt > 0 and vim.bo[alt].buflisted then
    vim.cmd.buffer(alt)
  else
    vim.cmd.buffer(listed_bufs()[1])
  end
end

-- Quit file with leader q (smart quit with buffer switching)
map("n", "<leader>q", function()
  local current_buf = vim.api.nvim_get_current_buf()
  -- A floating window (toggleterm float, oil --float, notify, ...) is closed
  -- on its own; it never counts as a split of the layout below.
  if vim.api.nvim_win_get_config(0).relative ~= "" then
    vim.cmd.close()
  elseif #regular_wins() > 1 then
    vim.cmd("q")
  elseif not vim.bo[current_buf].buflisted then
    if #vim.api.nvim_list_tabpages() > 1 then
      vim.cmd("q") -- closes this tabpage
    elseif #listed_bufs() > 0 then
      show_listed_buffer()
    else
      vim.cmd("qa")
    end
  elseif #listed_bufs() <= 1 then
    vim.cmd("qa")
  else
    switch_away_and_delete(current_buf)
  end
end, { desc = "Smart quit: close window/buffer or quit all" })

-- Close the current buffer: leave unlisted views (oil/help/terminal) for a
-- listed buffer first, and always delete: the last listed buffer closes to an
-- empty buffer. nvim_buf_delete(force=false) still honours 'confirm'.
local function close_current_buffer()
  local buf = vim.api.nvim_get_current_buf()
  if not vim.bo[buf].buflisted then
    if #listed_bufs() > 0 then
      show_listed_buffer()
    end
  else
    for _, b in ipairs(listed_bufs()) do
      if b ~= buf then
        vim.cmd.bnext()
        if vim.api.nvim_get_current_buf() == buf then
          vim.cmd.bprevious()
        end
        break
      end
    end
  end
  vim.api.nvim_buf_delete(buf, { force = false })
end

-- Close current buffer (smart close - switch to next buffer first)
map("n", "<leader>x", close_current_buffer, { desc = "Close current buffer (smart)" })

-- Buffer management (available in all environments)
map("n", "<leader>bb", ":bp<CR>", { desc = "Go to previous buffer" })
map("n", "<leader>bn", ":bn<CR>", { desc = "Go to next buffer" })
map("n", "<leader>bl", ":ls<CR>", { desc = "List buffers" })
-- Alternative buffer navigation
map("n", "]b", ":bn<CR>", { desc = "Next buffer" })
map("n", "[b", ":bp<CR>", { desc = "Previous buffer" })

-- Buffer reload (:edit refuses to drop unsaved changes; use :e! explicitly for that)
map("n", "<leader>br", "<cmd>edit<CR>", { desc = "Reload current buffer" })
map("n", "<leader>bR", ":checktime<CR>", { desc = "Check all buffers for changes" })
map("n", "<F5>", "<cmd>edit<CR>", { desc = "Reload buffer (F5)" })

-- Close listed normal buffers only: no terminals/special buffers, and the
-- kept buffer is never unloaded/re-read. nvim_buf_delete(force=false) honours
-- 'confirm' for modified buffers.
local function delete_listed_buffers(keep)
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if buf ~= keep and vim.bo[buf].buflisted and vim.bo[buf].buftype == "" then
      pcall(vim.api.nvim_buf_delete, buf, { force = false })
    end
  end
end

map("n", "<leader>ba", function()
  delete_listed_buffers(nil)
end, { desc = "Close all buffers" })
map("n", "<leader>bo", function()
  delete_listed_buffers(vim.api.nvim_get_current_buf())
end, { desc = "Close other buffers (keep current)" })

-- Clear search highlights
map("n", "<leader>nh", ":nohl<CR>", { desc = "Clear search highlights" })
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlights" })

-- Consistent search navigation (n always forward, N always backward)
map("n", "n", function()
  return (vim.v.searchforward == 1 and "n" or "N") .. "zzzv"
end, { expr = true, desc = "Next search result centered" })
map("n", "N", function()
  return (vim.v.searchforward == 1 and "N" or "n") .. "zzzv"
end, { expr = true, desc = "Previous search result centered" })

-- Visual line movement (move selected lines up/down)
map("x", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("x", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- Quick word replacement under cursor
-- (<leader>sr, not <leader>s: a map on the bare prefix would add a timeoutlen
-- delay to the <leader>sv/sh/se/sx split maps)
map("n", "<leader>sr", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = "Replace word under cursor" })

-- Center screen after navigation
map("n", "<C-d>", "<C-d>zz", { desc = "Scroll down and center" })
map("n", "<C-u>", "<C-u>zz", { desc = "Scroll up and center" })

-- Window management (only in regular Neovim)
if not in_vscode then
  map("n", "<leader>sv", "<C-w>v", { desc = "Split window vertically" }) -- split window vertically
  map("n", "<leader>sh", "<C-w>s", { desc = "Split window horizontally" }) -- split window horizontally
  map("n", "<leader>se", "<C-w>=", { desc = "Make splits equal size" }) -- make split windows equal width & height
  map("n", "<leader>sx", ":close<CR>", { desc = "Close current split" }) -- close current split window

  -- Tab management
  map("n", "<leader>to", ":tabnew<CR>", { desc = "Open new tab" }) -- open new tab
  map("n", "<leader>tx", ":tabclose<CR>", { desc = "Close current tab" }) -- close current tab
  -- Window navigation (Normal mode)
  map("n", "<C-h>", "<C-w>h", { desc = "Navigate to the left window" })
  map("n", "<C-j>", "<C-w>j", { desc = "Navigate to the bottom window" })
  map("n", "<C-k>", "<C-w>k", { desc = "Navigate to the top window" })
  map("n", "<C-l>", "<C-w>l", { desc = "Navigate to the right window" })

  -- Window resizing (leader + r prefix)
  map("n", "<leader>rh", ":vertical resize -5<CR>", { desc = "Decrease window width" })
  map("n", "<leader>rl", ":vertical resize +5<CR>", { desc = "Increase window width" })
  map("n", "<leader>rk", ":resize +5<CR>", { desc = "Increase window height" })
  map("n", "<leader>rj", ":resize -5<CR>", { desc = "Decrease window height" })

  -- Alternative: Use +/- for quick resizing (<leader>se equalizes)
  map("n", "<leader>r+", ":vertical resize +10<CR>", { desc = "Increase width by 10" })
  map("n", "<leader>r-", ":vertical resize -10<CR>", { desc = "Decrease width by 10" })

  -- Option to maximize current window
  map("n", "<leader>rm", "<C-w>|<C-w>_", { desc = "Maximize current window" })

  -- Git integration
  map("n", "<leader>gg", "<cmd>lua toggle_lazygit()<CR>", { desc = "Open lazygit" })
  -- Alternative: open lazygit in a new tab
  map("n", "<leader>gG", ":tabnew | terminal lazygit<CR>", { desc = "Open lazygit in new tab" })
end

-- Plugin Keymaps (only in regular Neovim)
if not in_vscode then
  -- Telescope (Fuzzy Finder) - 2025 best practices
  map("n", "<leader>ff", function()
    local builtin = require("telescope.builtin")
    local ok = pcall(builtin.git_files, {})
    if not ok then
      builtin.find_files({})
    end
  end, { desc = "Find files (git-aware)" })
  map(
    "n",
    "<leader>fa",
    "<cmd>Telescope find_files follow=true no_ignore=true hidden=true<CR>",
    { desc = "Find all files" }
  )
  map("n", "<leader>fo", "<cmd>Telescope oldfiles<CR>", { desc = "Find old files" })
  map("n", "<leader>fb", "<cmd>Telescope buffers<CR>", { desc = "Find buffers" })
  map("n", "<leader>fh", "<cmd>Telescope help_tags<CR>", { desc = "Find help tags" })
  map("n", "<leader>fg", "<cmd>Telescope live_grep<CR>", { desc = "Live grep" })
  map("n", "<leader>fw", "<cmd>Telescope grep_string<CR>", { desc = "Find word under cursor" })
  map("n", "<leader>fc", "<cmd>Telescope colorscheme enable_preview=true<CR>", { desc = "Find colorscheme" })
  map("n", "<leader>ft", "<cmd>TodoTelescope<CR>", { desc = "Find todos in project" })

  -- Git (Telescope)
  map("n", "<leader>gc", "<cmd>Telescope git_commits<CR>", { desc = "Git commits" })
  map("n", "<leader>gs", "<cmd>Telescope git_status<CR>", { desc = "Git status" })

  -- LSP (Telescope)
  map("n", "<leader>ls", "<cmd>Telescope lsp_document_symbols<CR>", { desc = "Document symbols" })
  map("n", "<leader>lr", "<cmd>Telescope lsp_references<CR>", { desc = "References" })
  map("n", "<leader>ld", "<cmd>Telescope diagnostics bufnr=0<CR>", { desc = "Document diagnostics" })
  map("n", "<leader>lD", "<cmd>Telescope diagnostics<CR>", { desc = "Workspace diagnostics" })

  -- Oil (File Explorer - edit filesystem like a buffer)
  map("n", "<leader>e", "<cmd>Oil<CR>", { desc = "Open file explorer" })
  map("n", "-", "<cmd>Oil<CR>", { desc = "Open parent directory" })
  map("n", "<leader>E", "<cmd>Oil --float<CR>", { desc = "Open file explorer (float)" })

  -- ToggleTerm (Terminal) - Exclusive toggle: closes any other open toggleterm
  -- before opening the target, so only one terminal is on screen at a time.
  map("n", "<leader>tt", "<cmd>lua toggle_term_default()<CR>", { desc = "Toggle terminal (floating)" })
  map("n", "<leader>tf", "<cmd>lua toggle_term_float()<CR>", { desc = "Toggle floating terminal" })
  map("n", "<leader>th", "<cmd>lua toggle_term_horizontal()<CR>", { desc = "Toggle horizontal terminal" })
  map("n", "<leader>tv", "<cmd>lua toggle_term_vertical()<CR>", { desc = "Toggle vertical terminal" })
  map("n", "<leader>tT", "<cmd>lua toggle_term_tab()<CR>", { desc = "Toggle terminal in new tab" })

  -- REPL keymaps (lazygit lives at <leader>gg)
  map("n", "<leader>tN", "<cmd>lua toggle_node()<CR>", { desc = "Toggle Node REPL" })
  map("n", "<leader>tP", "<cmd>lua toggle_python()<CR>", { desc = "Toggle Python REPL" })

  -- Formatting (same conform pipeline as format-on-save)
  map("n", "<leader>lf", function()
    require("conform").format({ async = true, lsp_format = "fallback" })
  end, { desc = "Format document" })

  -- Todo Comments Navigation
  map("n", "]t", function()
    require("todo-comments").jump_next()
  end, { desc = "Next todo comment" })
  map("n", "[t", function()
    require("todo-comments").jump_prev()
  end, { desc = "Previous todo comment" })

  -- Notify (nvim-notify)
  map("n", "<leader>nd", function()
    require("notify").dismiss({ silent = true, pending = true })
  end, { desc = "Dismiss all notifications" })

  -- Bufferline
  map("n", "<leader>bp", "<cmd>BufferLinePick<CR>", { desc = "Pick buffer" })
  map("n", "<leader>bc", "<cmd>BufferLinePickClose<CR>", { desc = "Pick buffer to close" })
  map("n", "<leader>bP", "<cmd>BufferLineTogglePin<CR>", { desc = "Toggle buffer pin" })
  map("n", "<S-h>", "<cmd>BufferLineCyclePrev<CR>", { desc = "Previous buffer" })
  map("n", "<S-l>", "<cmd>BufferLineCycleNext<CR>", { desc = "Next buffer" })
  map("n", "<leader>bC", "<cmd>BufferLineCloseRight<CR>", { desc = "Close buffers to the right" })
  map("n", "<leader>bL", "<cmd>BufferLineCloseLeft<CR>", { desc = "Close buffers to the left" })

  -- Session Management (persistence.nvim). <leader>S, not <leader>q: a map on
  -- the bare <leader>q prefix would add a timeoutlen delay to smart quit.
  map("n", "<leader>Ss", function()
    require("persistence").load()
  end, { desc = "Restore session for current directory" })
  map("n", "<leader>Sl", function()
    require("persistence").load({ last = true })
  end, { desc = "Restore last session" })
  map("n", "<leader>Sd", function()
    require("persistence").stop()
  end, { desc = "Stop session persistence" })

  -- Claude Code Integration
  map("n", "<leader>ac", "<cmd>ClaudeCode<cr>", { desc = "Toggle Claude Code" })
  map("n", "<leader>af", "<cmd>ClaudeCodeFocus<cr>", { desc = "Focus/Toggle Claude Code" })
  map("x", "<leader>as", "<cmd>ClaudeCodeSend<cr>", { desc = "Send selection to Claude" })
  map("n", "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", { desc = "Accept Claude's changes" })
  map("n", "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", { desc = "Reject Claude's changes" })

  -- Gitsigns
  local function with_gitsigns(action)
    return function(...)
      local ok, gs = pcall(require, "gitsigns")
      if ok then
        return gs[action](...)
      end
    end
  end

  -- Navigation
  map("n", "]h", function()
    if vim.wo.diff then
      return "]h"
    end
    vim.schedule(function()
      local ok, gs = pcall(require, "gitsigns")
      if ok then
        gs.nav_hunk("next")
      end
    end)
    return "<Ignore>"
  end, { expr = true, desc = "Next Hunk" })

  map("n", "[h", function()
    if vim.wo.diff then
      return "[h"
    end
    vim.schedule(function()
      local ok, gs = pcall(require, "gitsigns")
      if ok then
        gs.nav_hunk("prev")
      end
    end)
    return "<Ignore>"
  end, { expr = true, desc = "Prev Hunk" })

  -- Alternative navigation (vim-gitgutter compatible); keeps native ]c/[c in diff mode
  map("n", "]c", function()
    if vim.wo.diff then
      return "]c"
    end
    vim.schedule(function()
      local ok, gs = pcall(require, "gitsigns")
      if ok then
        gs.nav_hunk("next")
      end
    end)
    return "<Ignore>"
  end, { expr = true, desc = "Next Hunk (gitgutter)" })
  map("n", "[c", function()
    if vim.wo.diff then
      return "[c"
    end
    vim.schedule(function()
      local ok, gs = pcall(require, "gitsigns")
      if ok then
        gs.nav_hunk("prev")
      end
    end)
    return "<Ignore>"
  end, { expr = true, desc = "Prev Hunk (gitgutter)" })

  -- Actions
  map("n", "<leader>hs", with_gitsigns("stage_hunk"), { desc = "Stage Hunk" })
  map("n", "<leader>hr", with_gitsigns("reset_hunk"), { desc = "Reset Hunk" })
  map("x", "<leader>hs", function()
    local ok, gs = pcall(require, "gitsigns")
    if ok then
      gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end
  end, { desc = "Stage Hunk" })
  map("x", "<leader>hr", function()
    local ok, gs = pcall(require, "gitsigns")
    if ok then
      gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
    end
  end, { desc = "Reset Hunk" })
  map("n", "<leader>hS", with_gitsigns("stage_buffer"), { desc = "Stage Buffer" })
  map("n", "<leader>hR", with_gitsigns("reset_buffer"), { desc = "Reset Buffer" })
  map("n", "<leader>hp", with_gitsigns("preview_hunk"), { desc = "Preview Hunk" })
  map("n", "<leader>hi", with_gitsigns("preview_hunk_inline"), { desc = "Preview Hunk Inline" })
  map("n", "<leader>hb", function()
    local ok, gs = pcall(require, "gitsigns")
    if ok then
      gs.blame_line({ full = true })
    end
  end, { desc = "Blame Line" })
  map("n", "<leader>hd", with_gitsigns("diffthis"), { desc = "Diff This" })
  map("n", "<leader>hD", function()
    local ok, gs = pcall(require, "gitsigns")
    if ok then
      gs.diffthis("~")
    end
  end, { desc = "Diff This ~" })

  -- Toggles (under <leader>u = UI Toggles, keeping <leader>t for tabs/terminal)
  map("n", "<leader>ub", with_gitsigns("toggle_current_line_blame"), { desc = "Toggle Blame Line" })
  map("n", "<leader>uw", with_gitsigns("toggle_word_diff"), { desc = "Toggle Word Diff" })
  map("n", "<leader>uG", with_gitsigns("toggle_signs"), { desc = "Toggle Git Signs" })

  -- Text object
  map({ "o", "x" }, "ih", ":<C-U>Gitsigns select_hunk<CR>", { desc = "Select Hunk" })
end

-- Help (available in both VSCode and regular Neovim)
map("n", "<leader>hh", ":help<CR>", { desc = "Open help" })
map("n", "<leader>hm", ":help index<CR>", { desc = "Help index (all commands)" })
map("n", "<leader>hk", ":help keycodes<CR>", { desc = "Help keycodes" })
map("n", "<leader>ht", ":help tips<CR>", { desc = "Vim tips" })
map("n", "<leader>ho", ":help options<CR>", { desc = "Vim options" })
map("n", "<leader>ha", ":help autocmd-events<CR>", { desc = "Autocmd events" })
map("n", "<leader>hf", ":help function-list<CR>", { desc = "Vim functions" })
map("n", "<leader>h/", ":Telescope help_tags<CR>", { desc = "Search help tags" })

-- Visual feedback when yanking text (2025 best practice)
vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Highlights text when yanking",
  group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
  callback = function()
    vim.hl.on_yank({ higroup = "IncSearch", timeout = 200 })
  end,
})

-- LSP Keymaps (attached when LSP is active)
-- Set up via autocmd to apply only to buffers with LSP attached
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspKeymaps", { clear = true }),
  callback = function(ev)
    local function opts(desc)
      return { buffer = ev.buf, desc = "LSP: " .. desc }
    end

    -- Navigation. Implementation/type definition use the Neovim defaults
    -- gri/grt, so native gi (resume insert) and go (goto byte) stay intact.
    map("n", "gD", vim.lsp.buf.declaration, opts("Go to Declaration"))
    map("n", "gd", vim.lsp.buf.definition, opts("Go to Definition"))
    -- References: use the built-in grr (Neovim 0.11+ default). A map on bare
    -- gr would add a timeoutlen delay to grr/grn/gra/gri.

    -- Documentation and Info
    map("n", "K", vim.lsp.buf.hover, opts("Hover Documentation"))
    map("n", "<leader>K", vim.lsp.buf.signature_help, opts("Signature Help"))

    -- Code Actions and Refactoring (grn/gra are Neovim defaults as well)
    map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, opts("Code Action"))
    map("n", "<leader>cr", vim.lsp.buf.rename, opts("Rename Symbol"))

    -- Workspace folders (under <leader>lw: a bare <leader>w prefix would delay save)
    map("n", "<leader>lwa", vim.lsp.buf.add_workspace_folder, opts("Add Workspace Folder"))
    map("n", "<leader>lwr", vim.lsp.buf.remove_workspace_folder, opts("Remove Workspace Folder"))
    map("n", "<leader>lwl", function()
      print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
    end, opts("List Workspace Folders"))

    -- Diagnostics navigation. Line diagnostics float: Neovim default <C-w>d
    -- (<leader>d is the direnv prefix).
    map("n", "[d", function()
      vim.diagnostic.jump({ count = -1, float = true })
    end, opts("Previous Diagnostic"))
    map("n", "]d", function()
      vim.diagnostic.jump({ count = 1, float = true })
    end, opts("Next Diagnostic"))
    map("n", "<leader>lq", vim.diagnostic.setloclist, opts("Diagnostics to Location List"))
  end,
})

-- K shows help for word under cursor only when LSP is not attached
-- In VSCode, let VSCode handle hover
if not in_vscode then
  map("n", "K", function()
    local clients = vim.lsp.get_clients({ bufnr = 0 })
    if #clients == 0 then
      local word = vim.fn.expand("<cword>")
      if word ~= "" and not pcall(vim.cmd.help, word) then
        vim.notify("No help for " .. word, vim.log.levels.INFO)
      end
    else
      vim.lsp.buf.hover()
    end
  end, { desc = "Show hover info or help for word under cursor" })
end

-- ToggleTerm Terminal Mode Keymaps (2025 recommended)
-- Set up terminal-specific keymaps when a terminal opens
function _G.set_terminal_keymaps()
  local opts = { buffer = 0 }

  -- Get the current buffer name to detect TUI apps that need raw <Esc>
  local bufname = vim.api.nvim_buf_get_name(0)
  local is_claude = bufname:match("claude") ~= nil
  local is_lazygit = bufname:match("lazygit") ~= nil

  -- Terminal escape keymaps. lazygit (cancel/back) and Claude Code (interrupt)
  -- need <Esc> themselves, so there only <C-]> leaves terminal mode.
  if not (is_claude or is_lazygit) then
    vim.keymap.set("t", "<esc>", [[<C-\><C-n>]], opts)
  end
  vim.keymap.set("t", "<C-]>", [[<C-\><C-n>]], opts)

  -- Claude Code interruption keybinding
  -- Use Ctrl+Q to send raw Escape to the terminal (interrupts Claude Code)
  vim.keymap.set("t", "<C-q>", function()
    local chan = vim.b.terminal_job_id
    if chan then
      vim.fn.chansend(chan, "\27") -- Send ESC character (ASCII 27)
    end
  end, { buffer = 0, desc = "Interrupt Claude Code (Ctrl+Q)" })

  -- Shift+Enter and Option+Enter for newline (multi-line input)
  vim.keymap.set("t", "<S-CR>", function()
    local chan = vim.b.terminal_job_id
    if chan then
      vim.fn.chansend(chan, "\n")
    end
  end, { buffer = 0, desc = "Insert newline (Shift+Enter)" })

  vim.keymap.set("t", "<M-CR>", function()
    local chan = vim.b.terminal_job_id
    if chan then
      vim.fn.chansend(chan, "\n")
    end
  end, { buffer = 0, desc = "Insert newline (Option+Enter)" })

  -- Only set navigation keymaps if not in Claude Code terminal
  -- This prevents conflicts with Claude's input handling. <C-w> is left to the
  -- shell (delete word); use <C-]> then <C-w> for window commands.
  if not is_claude then
    vim.keymap.set("t", "<C-h>", [[<Cmd>wincmd h<CR>]], opts)
    vim.keymap.set("t", "<C-j>", [[<Cmd>wincmd j<CR>]], opts)
    vim.keymap.set("t", "<C-k>", [[<Cmd>wincmd k<CR>]], opts)
    vim.keymap.set("t", "<C-l>", [[<Cmd>wincmd l<CR>]], opts)
  end
end

-- Auto-set keymaps when terminal opens
vim.api.nvim_create_autocmd("TermOpen", {
  group = vim.api.nvim_create_augroup("UserToggleTermKeymaps", { clear = true }),
  pattern = "term://*",
  callback = _G.set_terminal_keymaps,
})
