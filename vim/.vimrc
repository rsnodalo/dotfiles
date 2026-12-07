" ============================================================================
"  ~/.vimrc — plain Vim, no plugins.
"  One file for macOS, Linux and Windows (Git Bash reads ~/.vimrc; native
"  gVim reads ~/_vimrc — copy it there). Needs Vim 8.2+, best on 9.x.
"  Anything unclear:  :help '<option>'   e.g.  :help 'smartcase'
" ============================================================================

set encoding=utf-8
scriptencoding utf-8

" Vim's own sensible defaults (syntax, filetype plugins, incsearch, wildmenu,
" scrolloff, mouse, ...). It's skipped once a vimrc exists, so load it here.
unlet! skip_defaults_vim
source $VIMRUNTIME/defaults.vim

let mapleader = " "

" ---- Editing ---------------------------------------------------------------
set hidden                     " switch buffers without saving first
set number relativenumber
set ignorecase smartcase       " case-insensitive unless the pattern has caps
set hlsearch                   " <C-l> clears it (mapped below)
set expandtab shiftwidth=4 softtabstop=4 autoindent
set nowrap                     " long lines (CSV, SQL) stay on one row
set splitright splitbelow
set laststatus=2               " always show the status line (file name)
set list listchars=tab:»\ ,trail:·,nbsp:␣

if has('clipboard')
  set clipboard=unnamed        " y / p use the system clipboard
endif

" ---- Files: swap + persistent undo, kept out of project folders ------------
let s:dir = expand(has('win32') ? '~/vimfiles' : '~/.vim')
for s:sub in ['undo', 'swap']
  if !isdirectory(s:dir . '/' . s:sub)
    call mkdir(s:dir . '/' . s:sub, 'p')
  endif
endfor
let &undodir   = s:dir . '/undo//'
let &directory = s:dir . '/swap//'
set undofile

" ---- Finding files: :find *part<Tab>  (searches below the current dir) ----
set path+=**
set wildmode=longest:full,full
set wildignore+=*/.git/*,*/node_modules/*,*/__pycache__/*,*/.venv/*

" ---- Project search: <leader>/ pattern  ->  results in the quickfix list ---
"  :copen / :cclose     show / hide results      ]q  [q   next / prev hit
if executable('rg')
  set grepprg=rg\ --vimgrep\ --smart-case\ --hidden\ --glob=!.git
  set grepformat=%f:%l:%c:%m
elseif !has('win32')
  set grepprg=grep\ -rnI\ --exclude-dir=.git\ $*\ .
endif
command! -nargs=+ -complete=file Grep execute 'silent grep! <args>' | redraw!
augroup quickfix_auto_open
  autocmd!
  autocmd QuickFixCmdPost [^l]* cwindow
  autocmd QuickFixCmdPost l*    lwindow
augroup END

" ---- File tree: netrw (built in) -------------------------------------------
"  Inside netrw:  <CR> open   -  up a dir   %  new file   d  new dir
"                 R  rename   D  delete     gh toggle dotfiles   i  cycle view
let g:netrw_banner    = 0
let g:netrw_liststyle = 3      " tree view
let g:netrw_winsize   = 25     " sidebar width (%) for :Lexplore

" ---- Mappings (kept few, so plain Vim elsewhere still feels like home) -----
nnoremap <leader>e :Lexplore<CR>
nnoremap - :Explore<CR>
nnoremap <leader>/ :Grep<Space>
nnoremap <leader>* :Grep <C-r><C-w><CR>
nnoremap ]q :cnext<CR>
nnoremap [q :cprevious<CR>
nnoremap <silent> <C-l> :nohlsearch<CR><C-l>

" ---- Filetypes -------------------------------------------------------------
" The SQL ftplugin maps <C-c>… in insert mode, which makes <C-c> lag.
let g:omni_sql_no_default_maps = 1

" ---- Look ------------------------------------------------------------------
if has('termguicolors') && $COLORTERM =~# 'truecolor\|24bit'
  set termguicolors
endif
silent! colorscheme habamax    " ships with Vim 9; ignored if missing
