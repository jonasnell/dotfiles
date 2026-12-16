" Minimal statusline & mode-colored CursorLineNr

let s:modes = {
      \ 'n':      ['NORMAL',    'StatusModeNormal',  '#7bd88f', '2'],
      \ 'no':     ['NORMAL',    'StatusModeNormal',  '#7bd88f', '2'],
      \ 'v':      ['VISUAL',    'StatusModeVisual',  '#948ae3', '5'],
      \ 'V':      ['V-LINE',    'StatusModeVisual',  '#948ae3', '5'],
      \ "\<C-v>": ['V-BLOCK',   'StatusModeVisual',  '#948ae3', '5'],
      \ 's':      ['SELECT',    'StatusModeVisual',  '#948ae3', '5'],
      \ 'S':      ['S-LINE',    'StatusModeVisual',  '#948ae3', '5'],
      \ "\<C-s>": ['S-BLOCK',   'StatusModeVisual',  '#948ae3', '5'],
      \ 'i':      ['INSERT',    'StatusModeInsert',  '#5ad4e6', '4'],
      \ 'R':      ['REPLACE',   'StatusModeReplace', '#fc618d', '1'],
      \ 'Rv':     ['V-REPLACE', 'StatusModeReplace', '#fc618d', '1'],
      \ 'c':      ['COMMAND',   'StatusModeCommand', '#fce566', '3'],
      \ 't':      ['TERMINAL',  'StatusModeOther',   '#fd9353', '6'],
      \ }

function! s:mode_spec() abort
  let l:m = mode()
  return get(s:modes, l:m, get(s:modes, l:m[0], ['OTHER', 'StatusModeOther', '#fd9353', '6']))
endfunction

function! s:update_cursorlinenr() abort
  let [l:_, l:__, l:gui, l:cterm] = s:mode_spec()
  execute 'highlight CursorLineNr guifg=' . l:gui . ' guibg=#262626 ctermfg=' . l:cterm . ' ctermbg=NONE gui=bold cterm=bold'
endfunction

function! StatusLine() abort
  if g:statusline_winid != win_getid()
    return '%#StatusLineNC# %<%f%m%r%='
  endif

  let [l:label, l:hl, l:_, l:__] = s:mode_spec()

  let l:stl = '%#' . l:hl . '# ' . l:label . ' %#StatusLine# %<%f '
  if &modified
    let l:stl .= '%#StatusModified#[+]%#StatusLine# '
  endif
  if &readonly
    let l:stl .= '%#StatusReadOnly#[RO]%#StatusLine# '
  endif

  let l:stl .= '%='

  " Only show encoding/format when non-default to keep the bar uncluttered
  let l:enc = empty(&fileencoding) ? &encoding : &fileencoding
  let l:meta = []
  if l:enc !=# 'utf-8'
    call add(l:meta, l:enc)
  endif
  if &fileformat !=# 'unix'
    call add(l:meta, &fileformat)
  endif
  if !empty(l:meta)
    let l:stl .= '%#StatusDim# ' . join(l:meta, ' ') . ' %#StatusLine# '
  endif

  if !empty(&filetype)
    let l:stl .= '%#StatusDim# ' . &filetype . ' %#StatusLine# '
  endif

  let l:stl .= '%#StatusPos# %l:%v %#StatusLine#'
  return l:stl
endfunction

set statusline=%!StatusLine()

augroup vimrc_statusline
  autocmd!
  autocmd ModeChanged *:* call s:update_cursorlinenr() | redrawstatus
  autocmd CmdlineEnter,CmdlineLeave * call s:update_cursorlinenr() | redrawstatus
  autocmd ColorScheme * call s:update_cursorlinenr()
augroup END
