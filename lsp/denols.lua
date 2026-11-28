return {
  cmd = { "deno", "lsp" },
  filetypes = { "javascript", "javascriptreact", "javascript.jsx", "typescript", "typescriptreact", "typescript.tsx" },
  -- Only attach to actual Deno projects, and only when the nearest marker is
  -- Deno's (a deno marker deeper than the Node root; a tie goes to Deno).
  -- Without this, denols starts on any TS/TSX file in Node projects and
  -- conflicts with ts_ls, producing spurious JSX/type errors.
  root_dir = function(bufnr, on_dir)
    local node = vim.fs.root(bufnr, { { "package.json", "tsconfig.json", "jsconfig.json" } })
    local deno = vim.fs.root(bufnr, { { "deno.json", "deno.jsonc", "deno.lock" } })
    if deno and (not node or #deno >= #node) then
      on_dir(deno)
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
