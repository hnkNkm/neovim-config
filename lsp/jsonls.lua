return {
  cmd = { "vscode-json-language-server", "--stdio" },
  filetypes = { "json", "jsonc" },
  root_markers = { ".git" },
  -- Advertise documentFormattingProvider: the server only enables formatting
  -- when this is a boolean true (or via settings.json.format.enable).
  init_options = { provideFormatter = true },
}
