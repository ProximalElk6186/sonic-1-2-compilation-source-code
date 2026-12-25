;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	shima,dai00pat,dai0fpat
	xref	frameout,frameout2,speedset2,sinset,ridechksub,dualmodesub
	xref	actionsub,actwkchk,atariridesub

yposi_m		equ	$2c
xposi_m		equ	$32
yposi_mm	equ	$34
dirspeed	equ	$36
rideon_time	equ	$38
shima_timer	equ	$3a
shima_flag	equ	$3c

*	globals	on

;------------------------------------------------------------------------------
shima:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	shima_move_tbl(pc,d0.w),d1
	jmp	shima_move_tbl(pc,d1.w)
shima_move_tbl:
	dc.w	shimainit-shima_move_tbl
	dc.w	shimamove-shima_move_tbl
	dc.w	shimadie-shima_move_tbl
	dc.w	shimamove2-shima_move_tbl
	dc.w	shimamove3-shima_move_tbl
shimainittbl:
	dc.b	$40/2,0
	dc.b	$40/2,1
	dc.b	$40/2,2
	dc.b	$80/2,3
	dc.b	$60/2,4
shimainit:
	addq.b	#word,r_no0(a0)

	moveq	#0,d0
	move.b	userflag(a0),d0
	lsr.w	#3,d0
	andi.w	#$0e,d0
	lea	shimainittbl(pc,d0.w),a2
	move.b	(a2)+,sprhsize(a0)
	move.b	(a2)+,patno(a0)

	move.l	#dai00pat,patbase(a0)
	move.w	#$4000,sproffset(a0)

	cmpi.b	#$0f,stageno
	bne.b	?jump
	move.l	#dai0fpat,patbase(a0)
	move.w	#$4000,sproffset(a0)
?jump:
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.w	yposi(a0),yposi_mm(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	#$0080,direc(a0)

	tst.b	userflag(a0)
	bpl.b	?jump3
	addq.b	#word*3,r_no0(a0)
	andi.b	#$0f,userflag(a0)
	move.b	#$60/2,sprvsize(a0)
	cmpi.b	#$0f,stageno
	bne.b	?jump2
	move.b	#$50/2,sprvsize(a0)
?jump2:
	bset.b	#af_sprvsize,actflg(a0)
	bra.w	shimamove3
?jump3:
	andi.b	#$0f,userflag(a0)
shimamove:
	move.b	cddat(a0),d0
	andi.b	#$18,d0
	bne.b	?rideon
	tst.b	rideon_time(a0)
	beq.b	?jump
	subq.b	#4,rideon_time(a0)
	bra.b	?jump
?rideon:
	cmpi.b	#$40,rideon_time(a0)
	beq.b	?jump
	addq.b	#4,rideon_time(a0)
?jump:
	move.w	xposi(a0),-(sp)
	bsr.w	shimakind
	bsr.w	shimaposiset
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	moveq	#8,d3
	move.w	(sp)+,d4
	jsr	ridechksub	;@@@	bsr.w	ridechksub
	bra.b	shimafoutchk

shimamove2:
	bsr.w	shimakind
	bsr.w	shimaposiset
shimafoutchk:
	tst.w	dualmode		; dual mode check
	beq.b	?frameoutd
	bra.w	actionsub
?frameoutd:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.b	?frameout
	bra.w	actionsub
?frameout:
shimadie:
	bra.w	frameout

shimamove3:
	move.b	cddat(a0),d0
	andi.b	#$18,d0
	bne.b	?rideon
	tst.b	rideon_time(a0)
	beq.b	?jump
	subq.b	#4,rideon_time(a0)
	bra.b	?jump
?rideon:
	cmpi.b	#$40,rideon_time(a0)
	beq.b	?jump
	addq.b	#4,rideon_time(a0)
?jump:
	move.w	xposi(a0),-(sp)
	bsr.w	shimakind
	bsr.w	shimaposiset
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	addi.w	#22/2,d1
	moveq	#0,d2
	move.b	sprvsize(a0),d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	(sp)+,d4
	jsr	atariridesub	;@@@	bsr.w	atariridesub
	bra.b	shimafoutchk


shimaposiset:
	move.b	rideon_time(a0),d0
	jsr	sinset	;@@@	bsr.w	sinset
	move.w	#$0400,d1
	muls	d1,d0
	swap	d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
	rts

shimakind:
	moveq	#0,d0
	move.b	userflag(a0),d0
	andi.w	#15,d0
	add.w	d0,d0
	move.w	shimakindtbl(pc,d0.w),d1
	jmp	shimakindtbl(pc,d1.w)
shimakindtbl:
	dc.w	shima_n-shimakindtbl		;0
	dc.w	shima_lr-shimakindtbl		;1
	dc.w	shima_ud-shimakindtbl		;2
	dc.w	shima_d-shimakindtbl		;3
	dc.w	shima_d2-shimakindtbl		;4
	dc.w	shima_lr2-shimakindtbl		;5
	dc.w	shima_ud2-shimakindtbl		;6
	dc.w	shima_wt-shimakindtbl		;7
	dc.w	shima_up-shimakindtbl		;8
	dc.w	shima_n-shimakindtbl		;9
	dc.w	shima2_ud-shimakindtbl		;10
	dc.w	shima2_ud2-shimakindtbl		;11
	dc.w	shima_ud3-shimakindtbl		;12
	dc.w	shima_ud4-shimakindtbl		;13
shima_n:
	rts
shima_lr2:
	move.w	xposi_m(a0),d0
	move.b	direc(a0),d1
	neg.b	d1
	addi.b	#$80-$40,d1
	bra.b	shima_lrs
shima_lr:
	move.w	xposi_m(a0),d0
	move.b	direc(a0),d1
	subi.b	#$40,d1
shima_lrs:
	ext.w	d1
	add.w	d1,d0
	move.w	d0,xposi(a0)
	bra.w	shimakindsub
shima_ud4:
	move.w	yposi_mm(a0),d0
	move.b	sysdirec3,d1
	neg.b	d1
	addi.b	#$60-$30,d1
	bra.b	shima_uds
shima_ud3:
	move.w	yposi_mm(a0),d0
	move.b	sysdirec3,d1
	subi.b	#$30,d1
	bra.b	shima_uds
shima_ud2:
	move.w	yposi_mm(a0),d0
	move.b	direc(a0),d1
	neg.b	d1
	addi.b	#$80-$40,d1
	bra.b	shima_uds

shima_ud:
	move.w	yposi_mm(a0),d0
	move.b	direc(a0),d1
	subi.b	#$40,d1
shima_uds:
	ext.w	d1
	add.w	d1,d0
	move.w	d0,yposi_m(a0)
	bra.w	shimakindsub
shima_d:
	tst.w	shima_timer(a0)
	bne.b	?jump2
	move.b	cddat(a0),d0
	andi.b	#$18,d0
	beq.b	?end
	move.w	#30,shima_timer(a0)
?end:
	rts
?jump2:
	subq.w	#1,shima_timer(a0)
	bne.b	?end
	move.w	#32,shima_timer(a0)
	addq.b	#1,userflag(a0)
	rts
shima_d2:
	tst.w	shima_timer(a0)
	beq.b	?jump2
	subq.w	#1,shima_timer(a0)
	bne.b	?jump2
	bclr.b	#cd_rideon,cddat(a0)
	beq.b	?jump
	lea	playerwk,a1
	bsr.b	?sub
?jump:
	bclr.b	#cd_rideon2,cddat(a0)
	beq.b	?jump1
	lea	playerwk2,a1
	bsr.b	?sub
?jump1:
	move.b	#word*3,r_no0(a0)
?jump2:
	move.l	yposi_m(a0),d3
	move.w	yspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d3
	move.l	d3,yposi_m(a0)
	addi.w	#$0038,yspeed(a0)
	move.w	scralim_down,d0
	addi.w	#$00e0+$40,d0
	cmp.w	yposi_m(a0),d0
	bcc.b	?end
	move.b	#word*2,r_no0(a0)
?end:
	rts
?sub:
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a1)
	move.b	#word,r_no0(a1)
	move.w	yspeed(a0),yspeed(a1)
	rts
shima_wt:
	tst.w	shima_timer(a0)
	bne.b	?jump2
	lea	switchflag,a2
	moveq	#0,d0
	move.b	userflag(a0),d0
	lsr.w	#4,d0
	tst.b	(a2,d0.w)
	beq.b	?end
	move.w	#60,shima_timer(a0)
?end:
	rts
?jump2:
	subq.w	#1,shima_timer(a0)
	bne.b	?end
	addq.b	#1,userflag(a0)
	rts
shima_up:
	subq.w	#2,yposi_m(a0)
	move.w	yposi_mm(a0),d0
	subi.w	#$200,d0
	cmp.w	yposi_m(a0),d0
	bne.b	?end
	clr.b	userflag(a0)
?end:
	rts

shima2_ud:
	move.w	yposi_mm(a0),d0
	move.b	direc(a0),d1
	subi.b	#$40,d1
	ext.w	d1
	asr.w	#1,d1
	add.w	d1,d0
	move.w	d0,yposi_m(a0)
	bra.w	shimakindsub
shima2_ud2:
	move.w	yposi_mm(a0),d0
	move.b	direc(a0),d1
	neg.b	d1
	addi.b	#$80-$40,d1
	ext.w	d1
	asr.w	#1,d1
	add.w	d1,d0
	move.w	d0,yposi_m(a0)
*	bra.w	shimakindsub

shimakindsub:
	move.b	sysdirec6,direc(a0)
	rts

;------------------------------------------------------------------------------
dai00pat:
	dc.w	dai00sp00-dai00pat
	dc.w	dai00sp01-dai00pat
dai00sp00:
; MOVE             Hsize 064 Vsize 032
	dc.b	$00,$02

	spno	$f4,$0f,$0056,$e0
	spno	$f4,$0f,$0856,$00

dai00sp01:
; DAI              Hsize 064 Vsize 096
	dc.b	$00,$08

	spno	$d0-4,$07,$000a,$e0
	spno	$d0-4,$0d,$0012,$f0
	spno	$e0-4,$0d,$001a,$f0
	spno	$d0-4,$07,$0022,$10
	spno	$f0-4,$0f,$002a,$e0
	spno	$f0-4,$0f,$082a,$00
	spno	$10-4,$0f,$003a,$e0
	spno	$10-4,$0f,$083a,$00

; DAI              Hsize 064 Vsize 096
;	dc.b	$00,$08

;	spno	$f4,$07,$000a,$e0
;	spno	$f4,$0d,$0012,$f0
;	spno	$04,$0d,$001a,$f0
;	spno	$f4,$07,$0022,$10
;	spno	$14,$0f,$002a,$e0
;	spno	$14,$0f,$082a,$00
;	spno	$34,$0f,$003a,$e0
;	spno	$34,$0f,$083a,$00

;------------------------------------------------------------------------------
dai0fpat:
	dc.w	dai0fsp00-dai0fpat
	dc.w	dai0fsp01-dai0fpat
dai0fsp00:
; UKI_DAI          Hsize 064 Vsize 048
	dc.b	$00,$04

	spno	$f0,$0e,$0001,$e0
	spno	$f0,$0e,$0801,$00
	spno	$08,$0e,$002d,$e0
	spno	$08,$0e,$0039,$00

dai0fsp01:
; DAI              Hsize 064 Vsize 088
	dc.b	$00,$06

	spno	$d0,$0e,$0001,$e0
	spno	$d0,$0e,$0801,$00
	spno	$e8,$0f,$000d,$e0
	spno	$e8,$0f,$001d,$00
	spno	$08,$0f,$000d,$e0
	spno	$08,$0f,$001d,$00

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
