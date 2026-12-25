	ADDSYM
	DEBUG
	EXEOBJ
	OBJFILE	"sound.exe"

	xdef	sound
	xdef	pcm_end
	xdef	pcm_top

sound	equ	$0071b4c
pcm_end	equ	$00745dc
pcm_top	equ	$0072e7c

	org	$71990

	incbin	"sound.bin"

