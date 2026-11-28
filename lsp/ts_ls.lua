return {
  cmd = { "typescript-language-server", "--stdio" },
  filetypes = { "javascript", "javascriptreact", "javascript.jsx", "typescript", "typescriptreact", "typescript.tsx" },
  -- Nearest project marker wins: a stray ancestor deno.lock must not disable
  -- ts_ls for a nested Node project, and a tie between markers goes to Deno.
  -- Marker-less files fall back to the .git root, then to the cwd.
  root_dir = function(bufnr, on_dir)
    local node = vim.fs.root(bufnr, { { "package.json", "tsconfig.json", "jsconfig.json" } })
    local deno = vim.fs.root(bufnr, { { "deno.json", "deno.jsonc", "deno.lock" } })
    if deno and (not node or #deno >= #node) then
      return
    end
    on_dir(node or vim.fs.root(bufnr, ".git") or vim.fn.getcwd())
  end,
}
