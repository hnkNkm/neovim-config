return {
  cmd = { "lua-language-server" },
  filetypes = { "lua" },
  root_markers = { ".luarc.json", ".luarc.jsonc", ".git" },
  -- VIMRUNTIME for every workspace. The plugin dirs (and the module search path
  -- they need) only for this config repo, where `require("plugin")` must
  -- resolve; a project with its own .luarc.json/.luarc.jsonc keeps it.
  on_init = function(client)
    local folders = client.workspace_folders
    local root = folders and folders[1] and folders[1].name
    local config_root = vim.uv.fs_realpath(vim.fn.stdpath("config")) or vim.fn.stdpath("config")
    local is_config = root ~= nil and (vim.uv.fs_realpath(root) or root) == config_root
    if
      root
      and not is_config
      and (vim.uv.fs_stat(root .. "/.luarc.json") or vim.uv.fs_stat(root .. "/.luarc.jsonc"))
    then
      return
    end

    local library = { vim.env.VIMRUNTIME }
    local settings = { workspace = { library = library } }
    if is_config then
      local ok, lazy = pcall(require, "lazy")
      if ok then
        for _, plugin in ipairs(lazy.plugins()) do
          library[#library + 1] = plugin.dir
        end
      end
      settings.runtime = { path = { "lua/?.lua", "lua/?/init.lua" } }
    end
    client.settings.Lua = vim.tbl_deep_extend("force", client.settings.Lua, settings)
  end,
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      diagnostics = { globals = { "vim" } },
      workspace = { checkThirdParty = false },
      telemetry = { enable = false },
    },
  },
}
