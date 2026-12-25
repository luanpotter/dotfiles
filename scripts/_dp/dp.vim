syntax on
set nofoldenable laststatus=2 showtabline=2
highlight StatusLine  ctermbg=blue ctermfg=white cterm=bold
highlight TabLineFill ctermbg=blue ctermfg=white cterm=bold
highlight TabLineSel  ctermbg=blue ctermfg=white cterm=bold
highlight TabLine     ctermbg=blue ctermfg=white cterm=bold

let g:dp_diff = $DP_DIFF
let g:dp_file = $DP_FILE
let g:dp_left = str2nr($DP_LEFT)
let g:dp_word_diff = $DP_WORD_DIFF ==# '1'

function! DpUpdateBars()
  let mode = &filetype ==# 'diff' ? 'diff' : 'file'
  let &tabline    = ' ' . g:dp_file . '  (' . g:dp_left . ' left)  [' . mode . '] '
  let &statusline = ' [Enter] add    [S-Enter] back    [BS] skip    [Tab] defer    [Space] view    [q] quit '
endfunction

" color the [-removed-] and {+added+} words instead of whole +/- lines
function! DpWordDiffSyntax()
  if !g:dp_word_diff | return | endif
  silent! syntax clear diffRemoved diffAdded
  syntax match diffRemoved "\[-.\{-}-\]"
  syntax match diffAdded "{+.\{-}+}"
endfunction

function! DpBuildLineMap()
  let lines = readfile(g:dp_diff)
  let map = []
  let new_line = 0
  let in_hunk = 0
  let i = 0
  while i < len(lines)
    let l = lines[i]
    let lnum = i + 1
    if l =~# '^@@'
      let m = matchlist(l, '^@@ -\d\+\(,\d\+\)\? +\(\d\+\)')
      if !empty(m)
        let new_line = str2nr(m[2])
        let in_hunk = 1
        call add(map, [lnum, new_line])
      else
        call add(map, [lnum, 0])
      endif
    elseif in_hunk && g:dp_word_diff
      call add(map, [lnum, new_line])
      " a line that is a single [-removed-] block isn't in the new file
      if l !~# '^\[-\%(\%(-\]\)\@!.\)*-\]$'
        let new_line += 1
      endif
    elseif in_hunk && l =~# '^[ +]'
      call add(map, [lnum, new_line])
      let new_line += 1
    elseif in_hunk && l =~# '^-'
      call add(map, [lnum, new_line])
    else
      call add(map, [lnum, 0])
    endif
    let i += 1
  endwhile
  return map
endfunction

function! DpDiffToFile(diff_lnum)
  for e in DpBuildLineMap()
    if e[0] == a:diff_lnum
      return e[1] > 0 ? e[1] : 1
    endif
  endfor
  return 1
endfunction

function! DpFileToDiff(file_lnum)
  let best = 1
  let best_dist = 999999999
  " on ties the last one wins: @@ and - lines share the number of the + or
  " context line that follows them
  for e in DpBuildLineMap()
    if e[1] == 0 | continue | endif
    let d = abs(e[1] - a:file_lnum)
    if d <= best_dist | let best_dist = d | let best = e[0] | endif
  endfor
  return best
endfunction

function! DpToggle()
  let cur = line('.')
  let col = col('.')
  if &filetype ==# 'diff'
    let target = DpDiffToFile(cur)
    " diff lines have a one-char prefix; headers have no matching column
    " (word diffs have no prefix, so the column is only off by any markers)
    if !g:dp_word_diff
      let col = getline('.') =~# '^[ +-]' ? max([col - 1, 1]) : 1
    endif
    execute 'edit ' . fnameescape(g:dp_file)
  else
    let target = DpFileToDiff(cur)
    let col += g:dp_word_diff ? 0 : 1
    execute 'edit ' . fnameescape(g:dp_diff)
    setlocal filetype=diff
  endif
  call cursor(target, col)
  normal! zz
  call DpUpdateBars()
endfunction

function! DpExit(code)
  let dirty = filter(getbufinfo({'bufmodified': 1}), 'v:val.name !=# fnamemodify(g:dp_diff, ":p")')
  if !empty(dirty)
    let choice = confirm('Unsaved changes in ' . g:dp_file . '. Save?', "&Yes\n&No\n&Cancel", 3)
    if choice == 1
      wall
    elseif choice != 2
      return
    endif
  endif
  execute 'cq ' . a:code
endfunction

set hidden

" inside tmux vim doesn't ask for modified keys on its own, so shift+enter
" would arrive as a plain enter; t_TE turns it back off on exit
if !empty($TMUX)
  let &t_TI = "\<Esc>[>4;2m"
  let &t_TE = "\<Esc>[>4;m"
  call echoraw(&t_TI)
endif

augroup dp
  autocmd!
  autocmd BufEnter * if expand('%') ==# g:dp_diff | setlocal readonly nomodifiable | else | setlocal noreadonly modifiable | endif | call DpUpdateBars()
  autocmd FileType * call DpUpdateBars()
  autocmd FileType diff call DpWordDiffSyntax()
augroup END

setlocal filetype=diff readonly nomodifiable
call DpUpdateBars()

nnoremap <silent> <CR>    :call DpExit(10)<CR>
nnoremap <silent> <S-CR>  :call DpExit(50)<CR>
nnoremap <silent> <BS>    :call DpExit(20)<CR>
nnoremap <silent> <Tab>   :call DpExit(30)<CR>
nnoremap <silent> q       :call DpExit(40)<CR>
nnoremap <silent> <Space> :call DpToggle()<CR>

" mappings shared with the vimrc
source ~/projects/dotfiles/config/vim/mappings.vim
