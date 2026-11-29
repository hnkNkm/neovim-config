return {
  cmd = { "zls" },
  filetypes = { "zig", "zir" },
  root_markers = { "build.zig", "zls.json", ".git" },
  -- Keys checked against zls 0.17.0 schema.json:
  -- https://raw.githubusercontent.com/zigtools/zls/0.17.0/schema.json
  -- (enable_ast_check_diagnostics, enable_autofix and enable_inlay_hints no
  -- longer exist there; the replacements are force_autofix and inlay_hints_*).
  settings = {
    zls = {
      enable_snippets = true,
      enable_argument_placeholders = true,
      enable_build_on_save = false,
    },
  },
}
