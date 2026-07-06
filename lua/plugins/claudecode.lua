-- Claude Code integration for Neovim
-- This plugin provides WebSocket-based MCP integration with Claude Code

return {
  "coder/claudecode.nvim",
  enabled = not vim.g.vscode, -- Disable in VSCode
  config = function()
    -- Find claude CLI: check known install locations, fall back to PATH
    local function find_claude()
      local candidates = {
        vim.fn.expand("~/.claude/local/claude"), -- macOS local install
        vim.fn.expand("~/.local/bin/claude"),    -- Linux install
      }
      for _, path in ipairs(candidates) do
        if vim.fn.executable(path) == 1 then
          return path
        end
      end
      return "claude"
    end

    require("claudecode").setup({
      terminal_cmd = find_claude(),
      terminal = {
        provider = "native",
      },
      log_level = "info",
    })
  end,
  -- Keymaps are now centralized in lua/config/keymaps.lua
}