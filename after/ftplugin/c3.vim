setlocal tabstop=4 shiftwidth=4
let b:undo_ftplugin = get(b:, 'undo_ftplugin', '') . '|setl sw< ts<'
