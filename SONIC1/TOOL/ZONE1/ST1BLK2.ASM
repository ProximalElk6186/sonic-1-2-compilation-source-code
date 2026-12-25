	org	$ffab46
;cgblock	;$24ba:(9402 byte) cg load work
	dc.w	$0480*$20
	include	zone1_pc.cmp

	org	$ffd000
;blocktbl	;$1800:(768 block) block table work
c	defl	$0100

	include	zone1.blk

*	org	$ffd000+($300-$27)*8
	org	$ffd000+$190*8
c	defl	$0480

	include	zone1_pc.blk

	org	$ffd000+($300-$27)*8
c	defl	$2480

	include	zone1_pc.blk

