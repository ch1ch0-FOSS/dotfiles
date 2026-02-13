"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
"
"               ██╗   ██╗██╗███╗   ███╗██████╗  ██████╗
"               ██║   ██║██║████╗ ████║██╔══██╗██╔════╝
"               ██║   ██║██║██╔████╔██║██████╔╝██║
"               ╚██╗ ██╔╝██║██║╚██╔╝██║██╔══██╗██║
"                ╚████╔╝ ██║██║ ╚═╝ ██║██║  ██║╚██████╗
"                 ╚═══╝  ╚═╝╚═╝     ╚═╝╚═╝  ╚═╝ ╚═════╝
"
"""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
" ~/.vimrc
" =====================================================================
" Vim Configuration - LPIC/RHCSA Safe Baseline (foot + tmux compatible)
" =====================================================================

" ---------------------------------------------------------------------
" 1. Essential settings (per :help initialization)
" ---------------------------------------------------------------------
set nocompatible
syntax on
filetype plugin indent on

set history=1000
set undolevels=1000
set backspace=indent,eol,start

" ---------------------------------------------------------------------
" 2. UI and appearance (terminal-safe)
" ---------------------------------------------------------------------
set number
set relativenumber
set showmode
set showcmd
set showmatch
set laststatus=2
set background=dark

" Basic colors that work everywhere
highlight Normal       ctermfg=7  ctermbg=0
highlight LineNr       ctermfg=8  ctermbg=0
highlight CursorLineNr ctermfg=7  ctermbg=0
highlight Search       ctermfg=0  ctermbg=3
highlight IncSearch    ctermfg=0  ctermbg=3
highlight Visual       ctermfg=0  ctermbg=2
highlight CursorLine   ctermfg=NONE ctermbg=NONE guibg=NONE guifg=NONE

" Cursor mode indication (insert vs normal)

" Insert mode cursor: blinking block
" Normal mode cursor: blinking block (default)
" Color differentiation via highlight groups
let &t_SI = "\e[6 q"      " Insert mode: steady bar cursor (some terminals)
let &t_SR = "\e[3 q"     " Replace mode: underline cursor
let &t_EI = "\e[2 q"     " Normal mode: block cursor

" NOTE: Cursor color by mode (DECSCUSR) disabled - causes escape code
" leakage in some terminals. Use cursor SHAPE only (above).

" ---------------------------------------------------------------------
" 3. Indentation (shell, YAML, configs)
" ---------------------------------------------------------------------
set tabstop=4
set shiftwidth=4
set softtabstop=4
set expandtab
set autoindent
set smartindent

" ---------------------------------------------------------------------
" 4. Search behavior
" ---------------------------------------------------------------------
set ignorecase
set smartcase
set hlsearch
set incsearch

" ---------------------------------------------------------------------
" 5. Convenience and navigation
" ---------------------------------------------------------------------
set wildmenu
set wildmode=longest,list,full
set scrolloff=3
set sidescrolloff=5

" Window navigation (matches tmux hjkl, but uses Ctrl+hjkl)
nnoremap <C-h> <C-w>h
nnoremap <C-j> <C-w>j
nnoremap <C-k> <C-w>k
nnoremap <C-l> <C-w>l

" ---------------------------------------------------------------------
" 6. Safety / security
" ---------------------------------------------------------------------
set nomodeline          " ignore modelines (RHEL hardening best practice)
set nomagic             " classic magic behavior per :help 'magic'
let mapleader = " "     " leader does not affect core vi keys

" ---------------------------------------------------------------------
" 7. Persistent info and statusline
" ---------------------------------------------------------------------
set viminfo='100,\"100,:100,/100,%50,n~/.viminfo

set statusline=
set statusline+=%f      " file path
set statusline+=%m      " modified flag
set statusline+=%r      " readonly flag
set statusline+=%h      " help flag
set statusline+=%w      " preview flag
set statusline+=%=
set statusline+=%l/%L   " current line/total
set statusline+=\ %c    " column
set statusline+=\ %p%%  " percent through file

" ---------------------------------------------------------------------
" 8. LPIC/RHCSA helper mappings (leader-based)
" ---------------------------------------------------------------------

" File permissions check (LPIC-1 104.5 / RHCSA)
nnoremap <leader>fp :!stat %<CR>

" Current user / group info
nnoremap <leader>ug :!id<CR>

" SELinux context for current file (RHCSA)
nnoremap <leader>se :!ls -Z %<CR>

" Quick cron list for current user
nnoremap <leader>cr :!crontab -l<CR>

" Network interfaces
nnoremap <leader>ni :!ip addr show<CR>

" Disk usage of current file's directory
nnoremap <leader>df :!df -h %:p:h<CR>

" ---------------------------------------------------------------------
" 9. Filetype-specific behavior (shell, YAML, gitcommit, markdown)
" ---------------------------------------------------------------------
augroup filetype_settings
    autocmd!
    autocmd FileType markdown  setlocal wrap linebreak textwidth=0
    autocmd FileType yaml      setlocal tabstop=2 shiftwidth=2 softtabstop=2
    autocmd FileType bash,sh   setlocal tabstop=4 shiftwidth=4
    autocmd FileType gitcommit setlocal spell textwidth=72
augroup END

" ---------------------------------------------------------------------
" 10. Performance ignore list
" ---------------------------------------------------------------------
set wildignore+=*.o,*.obj,*.pyc,*.so,*.swp,*.zip
set wildignore+=.git,node_modules,__pycache__,venv,dist

" ---------------------------------------------------------------------
" 11. Wayland clipboard integration (wl-clipboard)
" ---------------------------------------------------------------------

" Provider setup (optional / experimental under sway+tmux)
if executable('wl-copy') && executable('wl-paste')
  let g:clipboard = {
        \ 'name': 'wl-clipboard',
        \ 'copy': {
        \    '+': 'wl-copy',
        \    '*': 'wl-copy',
        \  },
        \ 'paste': {
        \    '+': 'wl-paste',
        \    '*': 'wl-paste',
        \  },
        \ 'cache_enabled': 1,
        \ }

  " NOTE: clipboard+=unnamedplus is commented out because it is
  " known to be fragile under sway + foot + tmux. Use explicit
  " mappings below as the primary workflow.
  " set clipboard+=unnamedplus
endif

" Explicit mappings (reliable under tmux + Wayland)
if executable('wl-copy') && executable('wl-paste')
  " Visual-mode: `<leader>y` yanks and copies to system clipboard
  xnoremap <silent> <leader>y y:call system('wl-copy --type text/plain --trim-newline', @")<CR>

  " Normal-mode: `<leader>Y` yanks current line and copies
  nnoremap <silent> <leader>Y yy:call system('wl-copy --type text/plain --trim-newline', @")<CR>
endif

" ---------------------------------------------------------------------
" Qwen LLMs on srv-m1m - Use as local agent worker
" ---------------------------------------------------------------------
vnoremap <leader>qc :<C-u>write !QWEN_PROJECT=iac-code qwen-session "Review this code and suggest improvements:"<CR>

" ---------------------------------------------------------------------
" 12. Notes
" ---------------------------------------------------------------------
" - Core vi keys are unchanged: h/j/k/l, i/a/o, dd/yy/p, :w/:q, ZZ etc.
" - This matches what LPIC and RHCSA expect you to know from \"vim\" man page.
" - tmux uses Ctrl-b prefix; Ctrl+hjkl here mirrors pane movement.
" - No terminal escape codes: safe for foot and tmux on T480 + Asahi.
" - Clipboard provider is optional; <leader>y/<leader>Y are the reliable path.

