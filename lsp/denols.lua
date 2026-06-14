return {
  cmd = { "deno", "lsp" },
  filetypes = { "javascript", "javascriptreact", "javascript.jsx", "typescript", "typescriptreact", "typescript.tsx" },
  root_markers = { "deno.json", "deno.jsonc", "deno.lock" },
  -- Only attach to actual Deno projects. Without this, denols starts on any
  -- TS/TSX file in Node projects (which has tsconfig.json/package.json) and
  -- conflicts with ts_ls, producing spurious JSX/type errors.
  root_dir = function(bufnr, on_dir)
    local fname = vim.api.nvim_buf_get_name(bufnr)
    local root = vim.fs.root(fname, { "deno.json", "deno.jsonc", "deno.lock" })
    if root then
      on_dir(root)
    end
  end,
  settings = {
    deno = {
      enable = true,
      suggest = {
        imports = {
          hosts = {
            ["https://deno.land"] = true,
          },
        },
      },
    },
  },
}
