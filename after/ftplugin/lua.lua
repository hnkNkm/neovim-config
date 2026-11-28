-- Lua has no 'keywordprg' of its own, so K would use the global default
-- (:Man). Prefer Neovim's help instead. This runs after the runtime ftplugin,
-- whose b:undo_ftplugin is extended so the option is reset on filetype change.
vim.bo[0].keywordprg = ":help"
vim.b.undo_ftplugin = (vim.b.undo_ftplugin or "") .. "|setlocal keywordprg<"
