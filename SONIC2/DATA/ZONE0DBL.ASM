
	xdef	zone0dblk,zone0dcg	*,zone0dpccg

*d	set	$3d0
*	include	"/edit/zone0d/zone0d.blk"
zone0dblk:
	include	"blk/zone0d.tbl"

*	include	"/edit/zone0d/zone0d.cmp"
zone0dcg:
	include	"cg/zone0dcg.tbl"
*	include	"/edit/zone0d/zone0dpc.cmp"

