;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	wfish2,wfish2pat
	xref	actionsub,frameout,speedset,speedset2,fcol,patchg,jumpcolchk
	xref	actwkchk,emycol_d,soundset,frameoutchk,dualmodesub

yposi_m		equ	$30


wfish2:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	wfish_move_tbl(pc,d0.w),d1
	jsr	wfish_move_tbl(pc,d1.w)
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
wfish_move_tbl:
	dc.w	wfishinit-wfish_move_tbl
	dc.w	wfishmove-wfish_move_tbl
wfishinit:
	addq.b	#word,r_no0(a0)
	move.l	#wfish2pat,patbase(a0)
	move.w	#$0414,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#9,colino(a0)
	move.b	#$20/2,sprhsize(a0)
	move.w	#-$400,yspeed(a0)
	move.w	yposi(a0),yposi_m(a0)
wfishmove:
	lea	wfishchg,a1
	jsr	patchg	;@@@	bsr.w	patchg
	jsr	speedset2	;@@@	bsr.w	speedset2
	addi.w	#$0018,yspeed(a0)
	move.w	yposi_m(a0),d0
	cmp.w	yposi(a0),d0
	bcc.b	?jump
	move.w	d0,yposi(a0)
	move.w	#-$500,yspeed(a0)
?jump:
	move.b	#1,mstno(a0)
	subi.w	#$0c0,d0
	cmp.w	yposi(a0),d0
	bcc.b	?jump2
	move.b	#0,mstno(a0)
	tst.w	yspeed(a0)
	bmi.b	?jump2
	move.b	#2,mstno(a0)
?jump2:
	rts

wfishchg:
	dc.w	wfishchg0-wfishchg,wfishchg1-wfishchg,wfishchg2-wfishchg

wfishchg0:
	dc.b	08-1	;timer
	dc.b	00,01,-1
wfishchg1:
	dc.b	04-1	;timer
	dc.b	00,01,-1
wfishchg2:
	dc.b	08-1	;timer
	dc.b	00,-1
;;;	even

wfish2pat:
	dc.w	fishsp0-wfish2pat
	dc.w	fishsp1-wfish2pat

fishsp0:
	dc.b	$00,$03
	spno	$f0,$05,$0000,$f4
	spno	$f0,$01,$0004,$04
	spno	$00,$09,$000a,$f4

fishsp1:
	dc.b	$00,$03
	spno	$f0,$05,$0000,$f4
	spno	$f0,$05,$0006,$02
	spno	$00,$09,$0010,$f4

 IFNZ 0	
;
;	Map table
;
fishsp0:
; HEAD             Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$00,$05,$0000,$00

fishsp1:
; JAW?1            Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$00,$01,$0004,$00

fishsp2:
; JAW?2            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$00,$05,$0006,$00

fishsp3:
; TAIL?1           Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$00,$09,$000a,$00

fishsp4:
; TAIL?2           Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$00,$09,$0010,$00
 ENDIF
