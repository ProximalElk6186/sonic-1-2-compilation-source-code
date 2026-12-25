;	addsym
	objfile	"data2.exe"

	org	$fd0000

c	set	$0000
	include	"zone08blk.asm"
	include	"zone08map.asm"
