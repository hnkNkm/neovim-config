if exists("current_compiler")
  finish
endif
let current_compiler = "c3c"
" c3c needs a subcommand: `:make` appends the file after `compile`.
CompilerSet makeprg=c3c\ compile

let s:cpo_save = &cpo
set cpo-=C

" c3c prints plain `path:line:col: error: msg` (ANSI colours only on a tty).
CompilerSet errorformat=%f:%l:%c:\ error:\ %m,%f:%l:%c:\ warning:\ %m,%f:%l:%c:\ note:\ %m,%f:%l:%c:\ %m,%-G%.%#

let &cpo = s:cpo_save
unlet s:cpo_save

" vim: ft=vim
