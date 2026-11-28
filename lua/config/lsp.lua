-- LSP Configuration for Neovim 0.12+
-- Uses native vim.lsp.config() and vim.lsp.enable() with lsp/*.lua files.
-- LSP servers are provided by direnv (project flake.nix) or home-manager.

if vim.g.vscode then
  return
end

-- Diagnostic configuration (only the values that differ from the defaults)
vim.diagnostic.config({
  virtual_text = true,
  severity_sort = true,
  float = {
    border = "rounded",
    source = true,
  },
  jump = {
    on_jump = function(_, bufnr)
      vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
    end,
  },
})

-- server name -> executable. A server is probed (memoized, see config.exe) and
-- enabled the first time a buffer with one of its filetypes appears, so
-- startup never pays for executable() lookups of missing binaries.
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

local exe = require("config.exe")
local enabled = {}
local by_filetype -- filetype -> server names, built from lsp/*.lua on first use

local function servers_for(ft)
  if not by_filetype then
    by_filetype = {}
    for name in pairs(server_cmds) do
      for _, f in ipairs(vim.lsp.config[name].filetypes or {}) do
        by_filetype[f] = by_filetype[f] or {}
        table.insert(by_filetype[f], name)
      end
    end
  end
  return by_filetype[ft] or {}
end

local function enable_for(ft)
  local names = {}
  for _, name in ipairs(servers_for(ft)) do
    if not enabled[name] and exe.has(server_cmds[name]) then
      enabled[name] = true
      names[#names + 1] = name
    end
  end
  if #names > 0 then
    vim.lsp.enable(names) -- also re-runs FileType for already-loaded buffers
  end
end

local group = vim.api.nvim_create_augroup("UserLspEnable", { clear = true })
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  callback = function(ev)
    enable_for(ev.match)
  end,
})

-- direnv.nvim updates PATH asynchronously (the exe cache is PATH-keyed, so it
-- is already invalid): re-evaluate the filetypes of every loaded buffer.
vim.api.nvim_create_autocmd("User", {
  group = group,
  pattern = "DirenvLoaded",
  callback = function()
    local seen = {}
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      local ft = vim.bo[buf].filetype
      if vim.api.nvim_buf_is_loaded(buf) and ft ~= "" and not seen[ft] then
        seen[ft] = true
        enable_for(ft)
      end
    end
  end,
})
