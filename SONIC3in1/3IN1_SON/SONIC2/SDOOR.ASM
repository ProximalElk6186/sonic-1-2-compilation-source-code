;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	sdoor,sdoorpat
	xref	frameout,frameout2,speedset2,sinset,atariridesub,frameoutchk
	xref	actionsub,actwkchk2,dualmodesub,actionsub3,soundset,soundset2

xposi_m		equ	$30
yposi_m		equ	$32
dirspeed	equ	$34
sdoorflag	equ	$36
xposi_mm	equ	$38
actwkadr	equ	$3c

;------------------------------------------------------------------------------
sdoor:
	btst.b	#af_manyspr,actflg(a0)
	bne.w	?jump
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	sdoor_move_tbl(pc,d0.w),d1
	jmp	sdoor_move_tbl(pc,d1.w)
?jump:
	move.w	#$500/2,d0
	jmp	actionsub3	;@@@	bra.w	actionsub3
sdoor_move_tbl:
	dc.w	sdoorinit-sdoor_move_tbl
	dc.w	sdoormove-sdoor_move_tbl
	dc.w	sdoormove2-sdoor_move_tbl
sdoorinit:
	addq.b	#word,r_no0(a0)
	move.l	#sdoorpat,patbase(a0)
	move.w	#$643c,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#5,sprpri(a0)
	move.b	#$10/2,sprhsize(a0)
	ori.b	#$80,cddat(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
	subi.w	#$48,yposi(a0)
	move.b	#$c0,direc(a0)
	moveq	#-$10,d4
	btst.b	#cd_up,cddat(a0)
	beq.b	?jump
	addi.w	#$48*2,yposi(a0)
	move.b	#$40,direc(a0)
	neg.w	d4
?jump:
	move.w	#$100,d1
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump2
	neg.w	d1
?jump2:
	move.w	d1,dirspeed(a0)

	jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no

	move.b	actno(a0),actno(a1)
	move.l	patbase(a0),patbase(a1)
	move.w	sproffset(a0),sproffset(a1)
	move.b	#af_scra,actflg(a1)
	bset.b	#af_manyspr,actflg(a1)

	move.b	#$080/2,sprhsize_ms(a1)

	move.w	xposi_m(a0),d2
	move.w	yposi_m(a0),d3

	moveq	#8,d1
	move.b	d1,manysprcnt(a1)
	subq.w	#1,d1
	lea	sprpositbl(a1),a2
?loop:
	add.w	d4,d3
	move.w	d2,(a2)+
	move.w	d3,(a2)+
	move.w	#$0001,(a2)+
	dbra	d1,?loop

	move.w	sprpositbl+4*6+0(a1),xposi(a1)
	move.w	sprpositbl+4*6+2(a1),yposi(a1)
*	move.b	#0,patno_ms(a1)
	move.l	a1,actwkadr(a0)

	move.b	#$080/2,sprvsize_ms(a1)
	bset.b	#af_sprvsize,actflg(a1)
?worknai:
?end:
sdoormove:
	lea	switchflag,a2
	moveq	#0,d0
	move.b	userflag(a0),d0
	btst.b	#0,(a2,d0.w)
	beq.b	?jump2
	tst.b	sdoorflag(a0)
	bne.b	?jump2
	move.b	#1,sdoorflag(a0)
	move.w	#$e7,d0			; ki no kishimu se
	jsr	soundset2
	cmpi.b	#$81,cddat(a0)
	bne.b	?jump2
	move.w	xposi_m(a0),xposi(a0)
	sub.w	#$48,xposi(a0)
?jump2:
	tst.b	sdoorflag(a0)
	beq.b	?jump5
	move.w	#$48,d1
	tst.b	direc(a0)
	beq.b	?jump3
	cmpi.b	#$80,direc(a0)
	bne.b	?jump4
	neg.w	d1
?jump3:
	move.w	yposi_m(a0),yposi(a0)
	move.w	xposi_m(a0),xposi(a0)
	add.w	d1,xposi(a0)
	move.b	#$80/2,sprhsize(a0)
	move.b	#0,sdoorflag(a0)
	move.w	#$e9,d0			; tobira no taoreru se
	jsr	soundset
	addq.b	#word,r_no0(a0)
	bra.b	?jump5
?jump4:
	move.w	dirspeed(a0),d0
	add.w	d0,direc(a0)
?jump5:
	bsr.b	sdoorposiset
sdoormove2:
	move.w	#($10+22)/2,d1
	move.w	#$80/2,d2
	move.w	#$41,d3
	move.b	direc(a0),d0
	beq.b	?jump6
	cmpi.b	#$40,d0
	beq.b	?jump7
	cmpi.b	#$c0,d0
	bcc.b	?jump7
?jump6:
	move.w	#($80+22)/2,d1
	move.w	#$10/2,d2
	move.w	#$09,d3
?jump7:
	move.w	xposi(a0),d4
	jsr	atariridesub	;@@@	bsr.w	atariridesub
sdoorfoutchk:
	tst.w	dualmode		; dual mode check
	beq.b	?frameoutd
	jmp	actionsub	;@@@	bra.w	actionsub
?frameoutd:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	?frameout
	jmp	actionsub	;@@@	bra.w	actionsub
?frameout:
	movea.l	actwkadr(a0),a1
	jsr	frameout2	;@@@	bsr.w	frameout2
	jmp	frameout	;@@@	bra.w	frameout

sdoorposiset:
	tst.b	sdoorflag(a0)
	beq.b	?end
	moveq	#0,d0
	moveq	#0,d1
	move.b	direc(a0),d0
	jsr	sinset	;@@@	bsr.w	sinset
	move.w	yposi_m(a0),d2
	move.w	xposi_m(a0),d3

	moveq	#0,d6
	movea.l	actwkadr(a0),a1
	move.b	manysprcnt(a1),d6
	subq.w	#1,d6
	bcs.b	?end
	swap	d0
	swap	d1
	asr.l	#4,d0
	asr.l	#4,d1
	move.l	d0,d4
	move.l	d1,d5

	lea	sprpositbl(a1),a2
?loop:
	movem.l	d4-d5,-(sp)
	swap	d4
	swap	d5
	add.w	d2,d4
	add.w	d3,d5
	move.w	d5,(a2)+	;xposi(a1)
	move.w	d4,(a2)+	;yposi(a1)
	movem.l	(sp)+,d4-d5
	add.l	d0,d4
	add.l	d1,d5
	addq.w	#2,a2
	dbra	d6,?loop

*	swap	d4
*	swap	d5
*	add.w	d2,d4
*	add.w	d3,d5
*	move.w	d5,xposi(a0)
*	move.w	d4,yposi(a0)

	move.w	sprpositbl+4*6+0(a1),xposi(a1)
	move.w	sprpositbl+4*6+2(a1),yposi(a1)
?end:
	rts
;------------------------------------------------------------------------------
sdoorpat:
	dc.w	sdoorsp00-sdoorpat
	dc.w	sdoorsp01-sdoorpat
sdoorsp00:
	dc.b	$00,$00
sdoorsp01:
; YUKA             Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0000,$f8

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
	ifnz	0
	tst.b	sdoorflag(a0)
	beq.b	?jump3
	addq.b	#1,direc(a0)
	tst.b	direc(a0)
	bne.b	?jump5
	clr.b	sdoorflag(a0)
	bra.b	?jump5
?jump3:
	cmpi.b	#$c0,direc(a0)
	beq.b	?jump4
	subq.b	#1,direc(a0)
	bra.b	?jump5
?jump4:
	move.b	#1,sdoorflag(a0)
?jump5:
	endif


atariridechk_t:


	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	add.w	d1,d0
	bmi.w	atariridechk_e
	move.w	d1,d3
	add.w	d3,d3
	cmp.w	d3,d0
	bhi.w	atariridechk_e
	move.w	d0,d5
	btst.b	#af_lrrev,actflg(a0)
	beq.b	?jump
	not.w	d5
	add.w	d3,d5
?jump:
	lsr.w	#1,d5
	move.b	(a2,d5.w),d3
	sub.b	(a2),d3
	ext.w	d3
	move.w	yposi(a0),d5
	sub.w	d3,d5

	move.b	sprvs(a1),d3
	ext.w	d3
	add.w	d3,d2	*
	move.w	yposi(a1),d3
	sub.w	d5,d3
	addq.w	#4,d3
	add.w	d2,d3	*
	bmi.w	atariridechk_e
	move.w	d2,d4
	add.w	d4,d4
	cmp.w	d4,d3
	bcc.w	atariridechk_e
	bra.w	atari_ridechk
