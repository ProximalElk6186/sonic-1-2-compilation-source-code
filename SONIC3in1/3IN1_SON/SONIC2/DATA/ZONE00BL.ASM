
	xdef	zone00blk,zone00cg,zonec00blk,zonec00cg	*,zone00pccg

*	include	"/edit/zone00/zone00.blk"
zone00blk:
	include	"blk/zone00.tbl"

*	include	"/edit/zone00/zone00.cmp"
zone00cg:
	include	"cg/zone00cg.tbl"

*c	set	$01fc
*	include	"/edit/zone00/zonec00.blk"
zonec00blk:
	include	"blk/zonec00.tbl"

*	include	"/edit/zone00/zonec00.cmp"
zonec00cg:
	include	"cg/zonec00cg.tbl"

*	include	"/edit/zone00/zone00pc.cmp"

