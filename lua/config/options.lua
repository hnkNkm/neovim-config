-- Set options
local opt = vim.opt

opt.number = true -- Show line numbers
opt.relativenumber = false -- Show only absolute line numbers
opt.cursorline = true -- Highlight the current line
opt.termguicolors = true -- Enable true color support
opt.tabstop = 2 -- Number of spaces that a <Tab> in the file counts for
opt.shiftwidth = 2 -- Number of spaces to use for each step of (auto)indent
opt.expandtab = true -- Use spaces instead of tabs
opt.autoindent = true -- Copy indent from current line when starting a new line
opt.wrap = false -- Do not wrap lines
opt.ignorecase = true -- Ignore case in search patterns
opt.smartcase = true -- Override ignorecase if pattern contains uppercase letters
opt.hlsearch = true -- Highlight all matches on search
opt.incsearch = true -- Show search results incrementally
opt.scrolloff = 8 -- Minimum number of screen lines to keep above and below the cursor
opt.sidescrolloff = 8 -- Minimum number of screen columns to keep to the left and right of the cursor
opt.clipboard = "unnamedplus" -- Use system clipboard
opt.undofile = true -- Persist undo history across sessions
opt.splitright = true -- Open vertical splits to the right
opt.splitbelow = true -- Open horizontal splits below
opt.completeopt = "menuone,noselect" -- Set completion options
opt.updatetime = 300 -- Faster completion (default is 4000ms)
opt.signcolumn = "yes" -- Always show the sign column
opt.inccommand = "split" -- Live preview of :s (e.g. <leader>sr) in a split
opt.confirm = true -- Ask to save instead of failing on :q/:e with unsaved changes
-- Session contents for persistence.nvim (no terminal buffers: restoring them
-- would re-spawn shells / Claude Code)
opt.sessionoptions = { "buffers", "curdir", "tabpages", "winsize", "help", "globals", "skiprtp" }

-- Auto reload files when changed outside of Neovim
opt.autoread = true -- Automatically read file when changed outside of Neovim

local auto_reload_group = vim.api.nvim_create_augroup("UserAutoReload", { clear = true })

-- Auto reload trigger on focus/buffer switch (less aggressive)
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter" }, {
  group = auto_reload_group,
  pattern = "*",
  callback = function()
    -- Only check if not in command mode and not in special buffers
    local buftype = vim.bo.buftype
    if vim.fn.mode() ~= "c" and buftype == "" then
      vim.cmd("checktime")
    end
  end,
})

-- Notification when file changes (LSP sync is handled by Neovim 0.12 automatically)
vim.api.nvim_create_autocmd("FileChangedShellPost", {
  group = auto_reload_group,
  pattern = "*",
  callback = function()
    if vim.bo.buftype == "" then
      vim.notify("File reloaded from disk", vim.log.levels.INFO)
    end
  end,
})

-- More aggressive checktime for external tools (Claude Code, etc.)
vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
  group = auto_reload_group,
  pattern = "*",
  callback = function()
    if vim.bo.buftype == "" and vim.fn.mode() ~= "c" then
      vim.cmd("checktime")
    end
  end,
})

-- Backwards compatible LSP commands for Neovim 0.12+: optional server names
-- are forwarded to :lsp restart|stop|enable.
for name, sub in pairs({ LspRestart = "restart", LspStop = "stop", LspStart = "enable" }) do
  vim.api.nvim_create_user_command(name, function(o)
    vim.cmd("lsp " .. sub .. " " .. o.args)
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

-- Help window settings
opt.helpheight = 12 -- Minimum height of help window
opt.helplang = "en" -- Set help language to English
