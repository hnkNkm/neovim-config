-- Set options
local opt = vim.opt

opt.number = true -- Show line numbers
opt.cursorline = true -- Highlight the current line
opt.termguicolors = true -- Enable true color support
opt.tabstop = 2 -- Number of spaces that a <Tab> in the file counts for
opt.shiftwidth = 2 -- Number of spaces to use for each step of (auto)indent
opt.expandtab = true -- Use spaces instead of tabs
opt.wrap = false -- Do not wrap lines
opt.ignorecase = true -- Ignore case in search patterns
opt.smartcase = true -- Override ignorecase if pattern contains uppercase letters
opt.scrolloff = 8 -- Minimum number of screen lines to keep above and below the cursor
opt.sidescrolloff = 8 -- Minimum number of screen columns to keep to the left and right of the cursor
opt.clipboard = "unnamedplus" -- Use system clipboard
opt.undofile = true -- Persist undo history across sessions
opt.splitright = true -- Open vertical splits to the right
opt.splitbelow = true -- Open horizontal splits below
opt.completeopt = "menuone,noselect" -- Set completion options
opt.updatetime = 300 -- Also drives CursorHold (auto-reload) and swap writes (default 4000)
opt.signcolumn = "yes" -- Always show the sign column
opt.inccommand = "split" -- Live preview of :s (e.g. <leader>sr) in a split
opt.confirm = true -- Ask to save instead of failing on :q/:e with unsaved changes
-- Session contents for persistence.nvim (no terminal buffers: restoring them
-- would re-spawn shells / Claude Code)
opt.sessionoptions = { "buffers", "curdir", "tabpages", "winsize", "help", "globals", "skiprtp" }

-- Auto reload files changed outside Neovim. checktime inspects every buffer,
-- so it also runs while a terminal window is current (Claude Code etc.);
-- only a modified buffer can still raise the normal W12 prompt.
local auto_reload_group = vim.api.nvim_create_augroup("UserAutoReload", { clear = true })

vim.api.nvim_create_autocmd({ "FocusGained", "CursorHold", "CursorHoldI" }, {
  group = auto_reload_group,
  callback = function()
    -- Skip the command-line window: checktime there can error/abort it.
    if vim.fn.mode() ~= "c" and vim.fn.getcmdwintype() == "" then
      vim.cmd.checktime()
    end
  end,
})

-- Notification when a file is reloaded (LSP sync is handled by Neovim 0.12).
vim.api.nvim_create_autocmd("FileChangedShellPost", {
  group = auto_reload_group,
  callback = function(ev)
    vim.notify("Reloaded " .. vim.fn.fnamemodify(ev.file, ":~:."), vim.log.levels.INFO)
  end,
})

-- Backwards compatible LSP commands for Neovim 0.12+: optional server names
-- are forwarded to :lsp restart|stop|enable. Not created under VSCode:
-- config.lsp no-ops there and the extension's Neovim may not ship :lsp.
if not vim.g.vscode then
  for name, sub in pairs({ LspRestart = "restart", LspStop = "stop", LspStart = "enable" }) do
    vim.api.nvim_create_user_command(name, function(o)
      -- :lsp raises E47x-style errors ("No clients attached to current
      -- buffer"); degrade quietly instead of surfacing the error.
      local ok, err = pcall(vim.cmd, "lsp " .. sub .. " " .. o.args)
      if not ok then
        -- pcall() wraps the message in Lua context; keep the Vim part
        vim.notify(tostring(err):match("Vim%b():.*") or tostring(err), vim.log.levels.WARN)
      end
    end, {
      nargs = "*",
      desc = "lsp " .. sub,
      complete = function(lead)
        return vim.fn.getcompletion("lsp " .. sub .. " " .. lead, "cmdline")
      end,
    })
  end

  vim.api.nvim_create_user_command("LspInfo", function()
    vim.cmd("checkhealth vim.lsp")
  end, { desc = "LSP Info" })
end

-- Help window settings
opt.helpheight = 12 -- Minimum height of help window
opt.helplang = "en" -- Set help language to English
