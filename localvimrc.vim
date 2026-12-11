if exists('$TMUX')
	fu! g:Passthrough(seq)
		return "\ePtmux;" .. substitute(a:seq, "\e", "\e\e", 'g') .. "\e\\"
	endfu
else
	fu! g:Passthrough(seq)
		return a:seq
	endfu
endif

" Mintty
let &t_SI ..= g:Passthrough("\e[<r")
let &t_EI ..= g:Passthrough("\e[<s\e[<0t")
let &t_te ..= g:Passthrough("\e[<0t\e[<s")

if has('win32')
	se shell=pwsh
	se t_Co=256
	sil! vun <C-X>
endif

if has('gui_win32')
	se clipboard=unnamed
	se guicursor=a:blinkon0
	se guifont=Consolas:h11
	se guioptions=!Mr
	se lines=30 columns=86
	se nomousehide
	fu! g:CopyOSC52(list)
	endfu

	nno <silent> <M-Space> <Cmd>simalt ~<CR>
	cno <M-/> <C-\>e<SID>RegexRubout('\v[^/\\]*(/\|\\)? *$')<CR>
	cno <M-w> <C-\>e<SID>RegexRubout('\v[^ ]* *$')<CR>
	nno <M-m> <C-W>-
	nno <M-p> <C-W>+

	aug vimrc
		au ColorScheme * hi Cursor guifg=fg guibg=Red
		au ColorScheme * hi CursorIM guifg=Black guibg=Blue
		au ColorScheme * hi TabLineFill guibg=#808080
		au ColorScheme * hi TrailingWhiteSpace guibg=darkred
		au ColorScheme * hi IdeographicSpace guibg=DarkGreen
	aug END
endif

if has('win32unix')
	let g:ale_enabled = 0
endif
