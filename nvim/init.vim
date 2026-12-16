" Neovim config: reuse the Vim setup (~/.vimrc, ~/.vim plugins via Vundle).
" Symlinked to ~/.config/nvim/init.vim. Neovim-only bits go in ~/.vimrc
" behind `if has('nvim')`; Vim-only bits behind `if !has('nvim')`.
set runtimepath^=~/.vim runtimepath+=~/.vim/after
let &packpath = &runtimepath
source ~/.vimrc

" ---- Neovim-only setup (plugins are declared in ~/.vimrc under has('nvim')) ----

" render-markdown: renders headings, lists, tables, code blocks in the buffer;
" raw markdown comes back on the cursor line and in insert mode.
" Plain symbols instead of Nerd Font icons (Windows Terminal has no Nerd Font set).
lua << LUA
require('render-markdown').setup({
  heading  = { sign = false, icons = { '# ', '## ', '### ', '#### ', '##### ', '###### ' } },
  code     = { sign = false, language_icon = false },
  checkbox = { unchecked = { icon = '[ ] ' }, checked = { icon = '[x] ' } },
  link     = { enabled = false },
  sign     = { enabled = false },
  latex    = { enabled = false },   -- no LaTeX converter installed
})
LUA

" tree-sitter highlighting for markdown buffers (render-markdown's checkhealth asks for it)
autocmd FileType markdown lua pcall(vim.treesitter.start)

" ,rm  toggle rendered / raw markdown for this buffer
nnoremap <silent> <leader>rm :RenderMarkdown buf_toggle<CR>
