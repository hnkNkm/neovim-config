-- Memoized vim.fn.executable().
--
-- On WSL2 with Windows interop, looking up a *missing* binary walks every
-- /mnt/c/... PATH entry (75-300 ms per call), so hot paths (LSP gate, lint
-- filter) must not repeat the lookup. The cache is keyed on $PATH: a direnv
-- load/unload or any manual vim.env.PATH change invalidates it by itself.
local M = {}

local cache = {} ---@type table<string, boolean>
local cache_path ---@type string?

---@param cmd string executable name or path
---@return boolean
function M.has(cmd)
  local path = vim.env.PATH
  if path ~= cache_path then
    cache, cache_path = {}, path
  end
  local hit = cache[cmd]
  if hit == nil then
    hit = vim.fn.executable(cmd) == 1
    cache[cmd] = hit
  end
  return hit
end

return M
