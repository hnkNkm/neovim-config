return {
  cmd = { "typescript-language-server", "--stdio" },
  filetypes = { "javascript", "javascriptreact", "javascript.jsx", "typescript", "typescriptreact", "typescript.tsx" },
  root_markers = { "tsconfig.json", "jsconfig.json", "package.json", ".git" },
  -- Skip Node TS server when inside a Deno project (denols handles it instead).
  root_dir = function(bufnr, on_dir)
    local fname = vim.api.nvim_buf_get_name(bufnr)
    local deno_root = vim.fs.root(fname, { "deno.json", "deno.jsonc", "deno.lock" })
    if deno_root then
      return
    end
    local root = vim.fs.root(fname, { "tsconfig.json", "jsconfig.json", "package.json", ".git" })
    if root then
      on_dir(root)
    end
  end,
}
