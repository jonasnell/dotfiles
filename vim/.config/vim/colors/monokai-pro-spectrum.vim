" Monokai Pro (Filter Spectrum) colorscheme for Vim

set background=dark
highlight clear

if exists('syntax_on')
  syntax reset
endif

let g:colors_name = 'monokai-pro-spectrum'

" Helper: [guifg, guibg, ctermfg, ctermbg, attr]
function! s:hi(group, fg, bg, cfg, cbg, attr) abort
  let l:cmd = 'highlight ' . a:group
  if !empty(a:fg)   | let l:cmd .= ' guifg='   . a:fg   | endif
  if !empty(a:bg)   | let l:cmd .= ' guibg='   . a:bg   | endif
  if !empty(a:cfg)  | let l:cmd .= ' ctermfg=' . a:cfg  | endif
  if !empty(a:cbg)  | let l:cmd .= ' ctermbg=' . a:cbg  | endif
  if !empty(a:attr) | let l:cmd .= ' gui=' . a:attr . ' cterm=' . a:attr | endif
  execute l:cmd
endfunction

" Editor UI
call s:hi('Normal',       '#f7f1ff', '#262626', '7',   'NONE', 'NONE')
call s:hi('EndOfBuffer',  '#262626', '#262626', '0',   'NONE', 'NONE')
call s:hi('NonText',      '#525053', 'NONE',    '8',   'NONE', 'NONE')
call s:hi('SpecialKey',   '#525053', 'NONE',    '8',   'NONE', 'NONE')
call s:hi('Cursor',       '#222222', '#f7f1ff', '0',   '7',    'NONE')
call s:hi('CursorLine',   'NONE',    '#303031', 'NONE','236',  'NONE')
call s:hi('CursorColumn', 'NONE',    '#303031', 'NONE','236',  'NONE')
call s:hi('ColorColumn',  'NONE',    '#363537', 'NONE','237',  'NONE')
call s:hi('LineNr',       '#525053', '#262626', '8',   'NONE', 'NONE')
call s:hi('CursorLineNr', '#7bd88f', '#262626', '2',   'NONE', 'bold')
call s:hi('SignColumn',   '#8b888f', '#262626', '8',   'NONE', 'NONE')
call s:hi('VertSplit',    '#363537', '#262626', '8',   'NONE', 'NONE')
call s:hi('Visual',       'NONE',    '#3c3c3d', 'NONE','238',  'NONE')
call s:hi('Search',       'NONE',    '#454447', 'NONE','239',  'NONE')
call s:hi('IncSearch',    '#222222', '#fce566', '0',   '3',    'bold')
call s:hi('CurSearch',    '#222222', '#fce566', '0',   '3',    'bold')
call s:hi('MatchParen',   '#fce566', 'NONE',    '3',   'NONE', 'bold,underline')
call s:hi('Folded',       '#8b888f', '#3b3a3c', '8',   '237',  'NONE')
call s:hi('FoldColumn',   '#69676c', '#262626', '8',   'NONE', 'NONE')
call s:hi('Pmenu',        '#bab6c0', '#363537', '7',   '237',  'NONE')
call s:hi('PmenuSel',     '#f7f1ff', '#69676c', '0',   '3',    'bold')
call s:hi('PmenuSbar',    'NONE',    '#2c2b2d', 'NONE','0',    'NONE')
call s:hi('PmenuThumb',   'NONE',    '#69676c', 'NONE','8',    'NONE')
call s:hi('WildMenu',     '#222222', '#fce566', '0',   '3',    'bold')
call s:hi('TabLine',      '#8b888f', '#222222', '8',   '0',    'NONE')
call s:hi('TabLineFill',  'NONE',    '#222222', 'NONE','0',    'NONE')
call s:hi('TabLineSel',   '#fce566', '#262626', '3',   'NONE', 'bold')
call s:hi('Directory',    '#5ad4e6', 'NONE',    '4',   'NONE', 'NONE')
call s:hi('Title',        '#fce566', 'NONE',    '3',   'NONE', 'bold')
call s:hi('ErrorMsg',     '#fc618d', '#262626', '1',   'NONE', 'NONE')
call s:hi('WarningMsg',   '#fd9353', 'NONE',    '6',   'NONE', 'NONE')
call s:hi('MoreMsg',      '#fce566', 'NONE',    '3',   'NONE', 'NONE')
call s:hi('Question',     '#7bd88f', 'NONE',    '2',   'NONE', 'NONE')
call s:hi('ModeMsg',      '#f7f1ff', 'NONE',    '7',   'NONE', 'NONE')
call s:hi('Conceal',      '#69676c', '#262626', '8',   'NONE', 'NONE')

" Diff
call s:hi('DiffAdd',      '#5f9f6d', '#2b342d', '2',   '236',  'NONE')
call s:hi('DiffChange',   '#b86f44', '#382d27', '6',   '236',  'NONE')
call s:hi('DiffDelete',   '#b74d6b', '#38282d', '1',   '236',  'NONE')
call s:hi('DiffText',     '#f7f1ff', '#4a3b30', '7',   '238',  'bold')
call s:hi('diffAdded',    '#7bd88f', 'NONE',    '2',   'NONE', 'NONE')
call s:hi('diffChanged',  '#fce566', 'NONE',    '3',   'NONE', 'NONE')
call s:hi('diffRemoved',  '#fc618d', 'NONE',    '1',   'NONE', 'NONE')
call s:hi('diffFile',     '#fce566', 'NONE',    '3',   'NONE', 'NONE')
call s:hi('diffLine',     '#5ad4e6', 'NONE',    '4',   'NONE', 'NONE')

" Spelling
call s:hi('SpellBad',     '#fc618d', 'NONE',    '1',   'NONE', 'undercurl')
call s:hi('SpellCap',     '#fce566', 'NONE',    '3',   'NONE', 'undercurl')
call s:hi('SpellLocal',   '#5ad4e6', 'NONE',    '4',   'NONE', 'undercurl')
call s:hi('SpellRare',    '#948ae3', 'NONE',    '5',   'NONE', 'undercurl')
highlight SpellBad   guisp=#fc618d
highlight SpellCap   guisp=#fce566
highlight SpellLocal guisp=#5ad4e6
highlight SpellRare  guisp=#948ae3

" Syntax
call s:hi('Comment',      '#69676c', 'NONE',    '8',   'NONE', 'italic')
call s:hi('Constant',     '#948ae3', 'NONE',    '5',   'NONE', 'NONE')
call s:hi('String',       '#fce566', 'NONE',    '3',   'NONE', 'NONE')
call s:hi('Character',    '#948ae3', 'NONE',    '5',   'NONE', 'NONE')
call s:hi('Number',       '#948ae3', 'NONE',    '5',   'NONE', 'NONE')
call s:hi('Boolean',      '#948ae3', 'NONE',    '5',   'NONE', 'NONE')
call s:hi('Float',        '#948ae3', 'NONE',    '5',   'NONE', 'NONE')
call s:hi('Identifier',   '#f7f1ff', 'NONE',    '7',   'NONE', 'NONE')
call s:hi('Function',     '#7bd88f', 'NONE',    '2',   'NONE', 'NONE')
call s:hi('Statement',    '#fc618d', 'NONE',    '1',   'NONE', 'NONE')
call s:hi('Conditional',  '#fc618d', 'NONE',    '1',   'NONE', 'NONE')
call s:hi('Repeat',       '#fc618d', 'NONE',    '1',   'NONE', 'NONE')
call s:hi('Label',        '#fc618d', 'NONE',    '1',   'NONE', 'NONE')
call s:hi('Operator',     '#fc618d', 'NONE',    '1',   'NONE', 'NONE')
call s:hi('Keyword',      '#fc618d', 'NONE',    '1',   'NONE', 'italic')
call s:hi('Exception',    '#fc618d', 'NONE',    '1',   'NONE', 'NONE')
call s:hi('PreProc',      '#fce566', 'NONE',    '3',   'NONE', 'NONE')
call s:hi('Include',      '#fc618d', 'NONE',    '1',   'NONE', 'NONE')
call s:hi('Define',       '#fc618d', 'NONE',    '1',   'NONE', 'NONE')
call s:hi('Macro',        '#fc618d', 'NONE',    '1',   'NONE', 'NONE')
call s:hi('PreCondit',    '#fc618d', 'NONE',    '1',   'NONE', 'NONE')
call s:hi('Type',         '#5ad4e6', 'NONE',    '4',   'NONE', 'italic')
call s:hi('StorageClass', '#fc618d', 'NONE',    '1',   'NONE', 'italic')
call s:hi('Structure',    '#5ad4e6', 'NONE',    '4',   'NONE', 'italic')
call s:hi('Typedef',      '#fc618d', 'NONE',    '1',   'NONE', 'NONE')
call s:hi('Special',      '#fd9353', 'NONE',    '6',   'NONE', 'NONE')
call s:hi('SpecialChar',  '#fd9353', 'NONE',    '6',   'NONE', 'NONE')
call s:hi('Delimiter',    '#bab6c0', 'NONE',    '7',   'NONE', 'NONE')
call s:hi('SpecialComment','#69676c','NONE',    '8',   'NONE', 'italic')
call s:hi('Tag',          '#fc618d', 'NONE',    '1',   'NONE', 'NONE')
call s:hi('Underlined',   '#5ad4e6', 'NONE',    '4',   'NONE', 'underline')
call s:hi('Ignore',       '#69676c', 'NONE',    '8',   'NONE', 'NONE')
call s:hi('Error',        '#fc618d', '#262626', '1',   'NONE', 'bold')
call s:hi('Todo',         '#948ae3', '#262626', '5',   'NONE', 'bold')

" Statusline highlights
call s:hi('StatusLine',        '#f7f1ff', '#262626', '7', 'NONE', 'NONE')
call s:hi('StatusLineNC',      '#69676c', '#262626', '8', 'NONE', 'NONE')
call s:hi('StatusLineTerm',    '#f7f1ff', '#262626', '7', 'NONE', 'NONE')
call s:hi('StatusLineTermNC',  '#69676c', '#262626', '8', 'NONE', 'NONE')
call s:hi('StatusModeNormal',  '#222222', '#7bd88f', '0', '2',    'bold')
call s:hi('StatusModeInsert',  '#222222', '#5ad4e6', '0', '4',    'bold')
call s:hi('StatusModeVisual',  '#222222', '#948ae3', '0', '5',    'bold')
call s:hi('StatusModeReplace', '#222222', '#fc618d', '0', '1',    'bold')
call s:hi('StatusModeCommand', '#222222', '#fce566', '0', '3',    'bold')
call s:hi('StatusModeOther',   '#222222', '#fd9353', '0', '6',    'bold')
call s:hi('StatusModified',    '#fce566', '#262626', '3', 'NONE', 'bold')
call s:hi('StatusReadOnly',    '#fc618d', '#262626', '1', 'NONE', 'bold')
call s:hi('StatusDim',         '#bab6c0', '#363537', '7', '237',  'NONE')
call s:hi('StatusPos',         '#fd9353', '#363537', '6', '237',  'bold')

delfunction s:hi
