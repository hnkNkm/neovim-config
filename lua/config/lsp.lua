-- LSP Configuration for Neovim 0.12+
-- Uses native vim.lsp.config() and vim.lsp.enable() with lsp/*.lua files
-- LSP servers are provided by:
--   1. direnv project environment (flake.nix)
--   2. Global Nix packages (home-manager)

if vim.g.vscode then
  return
end

-- Diagnostic configuration
vim.diagnostic.config({
  virtual_text = true,
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  float = {
    border = "rounded",
    source = true,
  },
})

-- LSP server configurations (only enable if executable is found)
-- Configs are in lsp/*.lua, this just enables them
local server_cmds = {
  lua_ls = "lua-language-server",
  ts_ls = "typescript-language-server",
  pyright = "pyright-langserver",
  nil_ls = "nil",
  gopls = "gopls",
  zls = "zls",
  jsonls = "vscode-json-language-server",
  rust_analyzer = "rust-analyzer",
  denols = "deno", -- Deno LSP
  elixirls = "elixir-ls",
  c3_lsp = "c3-lsp",
}

-- Get capabilities from blink.cmp and apply to all servers
local ok, blink = pcall(require, "blink.cmp")
local capabilities = ok and blink.get_lsp_capabilities() or nil
local enabled_servers = {}

local function enable_available_servers()
  local servers_to_enable = {}

  for server, cmd in pairs(server_cmds) do
    if not enabled_servers[server] and vim.fn.executable(cmd) == 1 then
      if capabilities then
        vim.lsp.config(server, { capabilities = capabilities })
      end
      table.insert(servers_to_enable, server)
      enabled_servers[server] = true
    end
  end

  if #servers_to_enable > 0 then
    vim.lsp.enable(servers_to_enable)
  end
end

-- Enable servers available in the startup PATH.
enable_available_servers()

-- direnv.nvim loads project flake environments on VimEnter/DirChanged. Re-check
-- PATH afterwards so per-project LSP binaries become available without restart.
vim.api.nvim_create_autocmd("User", {
  group = vim.api.nvim_create_augroup("UserLspDirenv", { clear = true }),
  pattern = "DirenvLoaded",
  callback = enable_available_servers,
})

-- LspAttach autocmd for buffer-local settings
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
  callback = function(ev)
    vim.bo[ev.buf].omnifunc = "v:lua.vim.lsp.omnifunc"
  end,
})
