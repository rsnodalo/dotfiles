" ============================================================================
"  github.vim — a GitHub-inspired colorscheme (Primer palette), dark + light.
"  Plain Vim 8.2+, no plugins. Lives in ~/.vim/colors/ (Windows gVim:
"  ~/vimfiles/colors/). Use:  set background=dark | light
"                             colorscheme github
"  Truecolor terminals get the exact hex values; others get the nearest
"  xterm-256 colour, computed below.
" ============================================================================

highlight clear
if exists('syntax_on')
  syntax reset
endif
let g:colors_name = 'github'

" ---- Palette ---------------------------------------------------------------
if &background ==# 'dark'
  let s:c = {
        \ 'bg':      '#0d1117', 'subtle':  '#161b22', 'overlay': '#21262d',
        \ 'border':  '#30363d', 'faint':   '#6e7681', 'muted':   '#8b949e',
        \ 'fg':      '#e6edf3', 'sel':     '#1e4273',
        \ 'blue':    '#58a6ff', 'green':   '#3fb950', 'red':     '#f85149',
        \ 'yellow':  '#d29922', 'purple':  '#bc8cff',
        \ 'keyword': '#ff7b72', 'func':    '#d2a8ff', 'const':   '#79c0ff',
        \ 'string':  '#a5d6ff', 'var':     '#ffa657', 'tag':     '#7ee787',
        \ 'search':  '#5a4a13', 'cursearch': '#d29922',
        \ 'add':     '#12261e', 'delete':  '#301b1e', 'change':  '#272215',
        \ 'text':    '#3d3417',
        \ }
else
  let s:c = {
        \ 'bg':      '#ffffff', 'subtle':  '#f6f8fa', 'overlay': '#eaeef2',
        \ 'border':  '#d0d7de', 'faint':   '#8c959f', 'muted':   '#656d76',
        \ 'fg':      '#1f2328', 'sel':     '#bbdfff',
        \ 'blue':    '#0969da', 'green':   '#1a7f37', 'red':     '#d1242f',
        \ 'yellow':  '#9a6700', 'purple':  '#8250df',
        \ 'keyword': '#cf222e', 'func':    '#8250df', 'const':   '#0550ae',
        \ 'string':  '#0a3069', 'var':     '#953800', 'tag':     '#116329',
        \ 'search':  '#fff8c5', 'cursearch': '#d4a72c',
        \ 'add':     '#dafbe1', 'delete':  '#ffebe9', 'change':  '#fff8c5',
        \ 'text':    '#f2e27d',
        \ }
endif

" ---- Helpers ---------------------------------------------------------------
" Nearest xterm-256 colour: best of the 6x6x6 cube and the 24-step grey ramp.
function! s:cterm(hex) abort
  let l:rgb = map([a:hex[1:2], a:hex[3:4], a:hex[5:6]], 'str2nr(v:val, 16)')
  let l:steps = [0, 95, 135, 175, 215, 255]
  let l:i = map(copy(l:rgb), 'v:val < 48 ? 0 : v:val < 115 ? 1 : (v:val - 35) / 40')
  let l:cube = map(copy(l:i), 'l:steps[v:val]')
  let l:avg = (l:rgb[0] + l:rgb[1] + l:rgb[2]) / 3
  let l:g = l:avg > 238 ? 23 : max([0, (l:avg - 3) / 10])
  let l:grey = 8 + 10 * l:g
  let l:dc = 0 | let l:dg = 0
  for l:k in range(3)
    let l:dc += (l:rgb[l:k] - l:cube[l:k]) * (l:rgb[l:k] - l:cube[l:k])
    let l:dg += (l:rgb[l:k] - l:grey) * (l:rgb[l:k] - l:grey)
  endfor
  return l:dg < l:dc ? 232 + l:g : 16 + 36 * l:i[0] + 6 * l:i[1] + l:i[2]
endfunction

" s:hi(group, fg, [bg], [attrs], [undercurl colour]). Palette keys; '' = none,
" so Vim's built-in defaults never bleed through.
function! s:hi(group, fg, ...) abort
  let l:bg   = get(a:, 1, '')
  let l:attr = get(a:, 2, '')
  let l:sp   = get(a:, 3, '')
  let l:cmd  = 'highlight ' . a:group
  for [l:kind, l:key] in [['fg', a:fg], ['bg', l:bg]]
    if l:key ==# ''
      let l:cmd .= printf(' gui%s=NONE cterm%s=NONE', l:kind, l:kind)
    else
      let l:cmd .= printf(' gui%s=%s cterm%s=%d', l:kind, s:c[l:key], l:kind, s:cterm(s:c[l:key]))
    endif
  endfor
  let l:attr = l:attr ==# '' ? 'NONE' : l:attr
  " Terminals without undercurl get a plain underline.
  let l:cattr = substitute(l:attr, 'undercurl', 'underline', '')
  let l:cmd .= printf(' gui=%s cterm=%s', l:attr, l:cattr)
  let l:cmd .= ' guisp=' . (l:sp ==# '' ? 'NONE' : s:c[l:sp])
  execute 'highlight clear' a:group
  execute l:cmd
endfunction

" ---- Editor UI -------------------------------------------------------------
call s:hi('Normal',       'fg',     'bg')
call s:hi('NonText',      'border')
call s:hi('EndOfBuffer',  'border')
call s:hi('SpecialKey',   'border')
call s:hi('LineNr',       'faint')
call s:hi('CursorLineNr', 'fg',     '',        'bold')
call s:hi('CursorLine',   '',       'subtle')
call s:hi('CursorColumn', '',       'subtle')
call s:hi('ColorColumn',  '',       'subtle')
call s:hi('SignColumn',   'faint')
call s:hi('FoldColumn',   'faint')
call s:hi('Folded',       'muted',  'subtle')
call s:hi('VertSplit',    'border')
call s:hi('StatusLine',   'fg',     'overlay')
call s:hi('StatusLineNC', 'muted',  'subtle')
call s:hi('TabLine',      'muted',  'subtle')
call s:hi('TabLineFill',  '',       'subtle')
call s:hi('TabLineSel',   'fg',     'bg',      'bold')
call s:hi('Pmenu',        'fg',     'overlay')
call s:hi('PmenuSel',     'fg',     'sel',     'bold')
call s:hi('PmenuSbar',    '',       'overlay')
call s:hi('PmenuThumb',   '',       'border')
call s:hi('WildMenu',     'fg',     'sel',     'bold')
call s:hi('Visual',       '',       'sel')
call s:hi('Search',       'fg',     'search')
call s:hi('IncSearch',    'bg',     'cursearch')
call s:hi('CurSearch',    'bg',     'cursearch')
call s:hi('MatchParen',   'fg',     'border',  'bold')
call s:hi('QuickFixLine', '',       'sel')
call s:hi('Directory',    'blue',   '',        'bold')
call s:hi('Title',        'blue',   '',        'bold')
call s:hi('ErrorMsg',     'red',    '',        'bold')
call s:hi('WarningMsg',   'yellow')
call s:hi('MoreMsg',      'green')
call s:hi('ModeMsg',      'fg',     '',        'bold')
call s:hi('Question',     'green')
call s:hi('Cursor',       'bg',     'fg')
call s:hi('Conceal',      'faint')
call s:hi('SpellBad',     '',       '',        'undercurl', 'red')
call s:hi('SpellCap',     '',       '',        'undercurl', 'yellow')
call s:hi('SpellRare',    '',       '',        'undercurl', 'purple')
call s:hi('SpellLocal',   '',       '',        'undercurl', 'blue')
call s:hi('DiffAdd',      '',       'add')
call s:hi('DiffDelete',   'red',    'delete')
call s:hi('DiffChange',   '',       'change')
call s:hi('DiffText',     '',       'text',    'bold')

" ---- Syntax (GitHub's code colours) ----------------------------------------
call s:hi('Comment',      'muted',  '',        'italic')
call s:hi('Constant',     'const')
call s:hi('String',       'string')
call s:hi('Character',    'string')
call s:hi('Identifier',   'var')
call s:hi('Function',     'func')
call s:hi('Statement',    'keyword')
call s:hi('Operator',     'keyword')
call s:hi('PreProc',      'keyword')
call s:hi('Type',         'const')
call s:hi('StorageClass', 'keyword')
call s:hi('Structure',    'keyword')
call s:hi('Special',      'const')
call s:hi('Tag',          'tag')
call s:hi('Delimiter',    'fg')
call s:hi('Underlined',   'blue',   '',        'underline')
call s:hi('Error',        'red',    '',        'bold,underline')
call s:hi('Todo',         'yellow', '',        'bold')
call s:hi('Added',        'green')
call s:hi('Changed',      'yellow')
call s:hi('Removed',      'red')

" Filetypes that read better with a nudge.
highlight! link diffAdded         Added
highlight! link diffRemoved       Removed
highlight! link diffChanged       Changed
highlight! link diffLine          Function
highlight! link gitcommitSummary  Title
highlight! link htmlTag           Delimiter
highlight! link htmlTagName       Tag
highlight! link markdownCode      String
highlight! link markdownCodeBlock String
highlight! link markdownUrl       Underlined
highlight! link netrwDir          Directory
highlight! link netrwExe          Function
highlight! link sqlKeyword        Statement
highlight! link yamlKey           Tag
highlight! link pythonBuiltin     Constant
