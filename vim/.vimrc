" ============================================================================
"  ~/.vimrc — plain Vim, no plugins.
"  One file for macOS, Linux and Windows (Git Bash reads ~/.vimrc; native
"  gVim reads ~/_vimrc — copy it there). Needs Vim 8.2+, best on 9.1.
"  Keeps the LazyVim defaults worth having; everything else is stock Vim.
"  Anything unclear:  :help '<option>'   e.g.  :help 'smartcase'
" ============================================================================

set encoding=utf-8
scriptencoding utf-8

" Vim's own sensible defaults (syntax, filetype plugins, incsearch, wildmenu,
" scrolloff, mouse, matchit, restore cursor position, ...). It's skipped once
" a vimrc exists, so load it here.
unlet! skip_defaults_vim
source $VIMRUNTIME/defaults.vim

let mapleader = " "

" Optional packages bundled with Vim 9.1 (silently skipped on older Vims).
silent! packadd comment        " gcc / gc{motion} / visual gc — toggle comments
silent! packadd hlyank         " briefly highlight yanked text
silent! packadd editorconfig   " respect a project's .editorconfig
silent! packadd cfilter        " :Cfilter pat — narrow the quickfix list

" ---- Editing ---------------------------------------------------------------
set hidden                     " switch buffers without saving first
set confirm                    " ask to save instead of refusing to quit
set ignorecase smartcase       " case-insensitive unless the pattern has caps
set hlsearch                   " <leader>ur clears it (mapped below)
set expandtab shiftwidth=4 softtabstop=4 shiftround autoindent
set virtualedit=block          " visual-block can go past line ends
set undolevels=10000
set autoread                   " pick up files changed outside Vim
" Clipboard stays separate on purpose: y / d / p never touch it.
" ⌘C on a visual selection copies it (see "⌘C" below), as does "+y.

" ---- Look ------------------------------------------------------------------
set number relativenumber
set cursorline
set nowrap linebreak           " long lines (CSV, SQL) stay on one row;
set sidescroll=1 sidescrolloff=8   " if wrap is on, break at words
set splitright splitbelow
if exists('+splitkeep') | set splitkeep=screen | endif
if exists('+smoothscroll') | set smoothscroll | endif
set winminwidth=5
set pumheight=10               " completion menu at most 10 rows
set wildmode=longest:full,full
if has('patch-8.2.4325') | set wildoptions=pum | endif  " popup menu for :cmd<Tab>
set list listchars=tab:»\ ,trail:·,nbsp:␣
set fillchars=vert:│,eob:\     " solid split bars, no ~ past end of file
set laststatus=2
set statusline=\ %f\ %m%r%h%w%=%y\ \ %l:%c\ \ %p%%\

if has('termguicolors') && $COLORTERM =~# 'truecolor\|24bit'
  set termguicolors
endif
" Let the terminal's background (and its transparency) show through:
" clear the background the colorscheme paints, whichever scheme is loaded.
augroup transparent_bg
  autocmd!
  autocmd ColorScheme * for s:group in ['Normal', 'NonText', 'EndOfBuffer',
        \ 'LineNr', 'SignColumn', 'FoldColumn', 'Folded']
        \ | execute 'highlight' s:group 'guibg=NONE ctermbg=NONE'
        \ | endfor
augroup END
silent! colorscheme habamax    " ships with Vim 9; ignored if missing

" Cursor: bar in insert, underline in replace, block in normal (like Neovim).
if !has('gui_running')
  let &t_SI = "\e[6 q"
  let &t_SR = "\e[4 q"
  let &t_EI = "\e[2 q"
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

" ---- File tree: netrw (built in) -------------------------------------------
"  Inside netrw:  <CR> open   -  up a dir   %  new file   d  new dir
"                 R  rename   D  delete     gh toggle dotfiles   i  cycle view
let g:netrw_banner    = 0
let g:netrw_liststyle = 3      " tree view
let g:netrw_winsize   = 25     " sidebar width (%) for :Lexplore

" ---- Mappings (LazyVim's defaults that plain Vim can do) -------------------
" Files & search
nnoremap <leader>e :Lexplore<CR>
nnoremap - :Explore<CR>
nnoremap <leader>/ :Grep<Space>
nnoremap <leader>* :Grep <C-r><C-w><CR>
nnoremap ]q :cnext<CR>
nnoremap [q :cprevious<CR>
nnoremap <silent> <leader>ur :nohlsearch<CR>:redraw!<CR>

" ⌘C copies the visual selection to the macOS clipboard. iTerm2 keeps ⌘ keys
" to itself, so its "Vim" profile (iterm2/DynamicProfiles/vim.json) switches
" on while Vim runs and sends ESC[99;9u for ⌘C; Vim reads that as <F13>.
" Everywhere outside Vim, ⌘C is iTerm2's normal copy.
silent! execute "set <F13>=\e[99;9u"
xnoremap <F13> "+y
nnoremap <F13> <Nop>
inoremap <F13> <Nop>
cnoremap <F13> <Nop>

" Windows: <C-h/j/k/l> to move, <leader>- / <leader>| to split
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l
nnoremap <leader>- :split<CR>
nnoremap <leader>\| :vsplit<CR>

" Buffers: <S-h>/<S-l> or [b/]b to cycle, <leader>bd to close
nnoremap <S-h> :bprevious<CR>
nnoremap <S-l> :bnext<CR>
nnoremap [b :bprevious<CR>
nnoremap ]b :bnext<CR>
nnoremap <leader>bd :bdelete<CR>
nnoremap <leader>qq :qall<CR>

" Move by screen line when wrapped (unless a count is given)
nnoremap <expr> j v:count ? 'j' : 'gj'
nnoremap <expr> k v:count ? 'k' : 'gk'

" Keep the selection after indenting
xnoremap < <gv
xnoremap > >gv

" ---- Autocommands ----------------------------------------------------------
augroup vimrc
  autocmd!
  " Open the quickfix / location list after :grep, :make, ...
  autocmd QuickFixCmdPost [^l]* cwindow
  autocmd QuickFixCmdPost l*    lwindow
  " Reload files changed on disk when coming back to Vim
  autocmd FocusGained * silent! checktime
  " Keep splits equal when the terminal is resized
  autocmd VimResized * wincmd =
  " q closes help, quickfix and man pages
  autocmd FileType help,qf,man nnoremap <buffer> <silent> q :close<CR>
  " Prose: wrap and spell-check
  autocmd FileType markdown,gitcommit,text setlocal wrap spell
  " Create missing parent folders on :w
  autocmd BufWritePre * if expand('<afile>') !~# '^\w\+://'
        \ | call mkdir(expand('<afile>:p:h'), 'p') | endif
augroup END

" ---- Filetypes -------------------------------------------------------------
" The SQL ftplugin maps <C-c>… in insert mode, which makes <C-c> lag.
let g:omni_sql_no_default_maps = 1
