	list	off
	include	equ.lib
	include macro.lib
	list	on

	.public	myogan,yogan,yoganpat,yogan2,yogan2pat,yoganc,yogancpat
	.extern	actionsub,frameout,speedset2,patchg
	.extern	soundset,actwkchk,actwkchk2,frameoutchk,atariridesub

yposi_m		equ	$30
yogan_timer	equ	$32
yogan_timer_m	equ	$34
yogan_flag	equ	$36
actwkadr	equ	$3c

*	globals	on
;------------------------------------------------------------------------------
myogan:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	myogan_move_tbl(pc,d0.w),d1
	jsr	myogan_move_tbl(pc,d1.w)
	bra.w	yoganfoutchk
myogan_move_tbl:
	dc.w	myoganinit-myogan_move_tbl
	dc.w	myoganmove-myogan_move_tbl
	dc.w	myoganmove1-myogan_move_tbl
	dc.w	myoganmove2-myogan_move_tbl
	dc.w	myoganmove3-myogan_move_tbl
	dc.w	myoganmove4-myogan_move_tbl
myoganinit:
	addq.b	#word,r_no0(a0)
	move.l	#yoganpat,patbase(a0)
	move.w	#$e3a8,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#1,sprpri(a0)
	move.b	#$70/2,sprhsize(a0)
	move.w	#02*60,yogan_timer_m(a0)
*	move.b	#0,userflag(a0)
myoganmove:
	subq.w	#1,yogan_timer(a0)
	bpl.b	?end
	move.w	yogan_timer_m(a0),yogan_timer(a0)
	move.w	playerwk+yposi,d0
	move.w	yposi(a0),d1
	cmp.w	d1,d0
	bcc.b	?end
	subi.w	#$170,d1
	cmp.w	d1,d0
	bcs.b	?end
	addq.b	#word,r_no0(a0)
?end:
	rts
myoganmove2:
	addq.b	#word,r_no0(a0)
	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#yogan_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	userflag(a0),userflag(a1)
	move.l	a0,actwkadr(a1)
?worknai:
	move.b	#1,mstno(a0)
	tst.b	userflag(a0)
	beq.b	?jump
	move.b	#4,mstno(a0)
	bra.b	myoganmove3
?jump:
	move.l	actwkadr(a0),a1
*	move.b	#word*2,r_no1(a1)
	bset.b	#cd_jump,cddat(a1)
	move.w	#-$0580,yspeed(a1)
	bra.b	myoganmove3
myoganmove1:
	tst.b	userflag(a0)
	beq.b	?jump
	addq.b	#word,r_no0(a0)
	rts
?jump:
myoganmove3:
	lea	yoganchg,a1
	bsr.w	patchg
	bsr.w	actionsub
	rts
myoganmove4:
	move.b	#0,mstno(a0)
	move.b	#word,r_no0(a0)
	tst.b	userflag(a0)
	beq.w	frameout
	rts
;------------------------------------------------------------------------------
yogan:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	yogan_move_tbl(pc,d0.w),d1
	jsr	yogan_move_tbl(pc,d1.w)
	bra.w	actionsub
yogan_move_tbl:
	dc.w	yoganinit-yogan_move_tbl
	dc.w	yoganmove-yogan_move_tbl
	dc.w	yoganmove2-yogan_move_tbl
	dc.w	yogandie-yogan_move_tbl
yogantbl:
	dc.w	-$500,$0
yoganinit:
	addq.b	#word,r_no0(a0)
	move.w	yposi(a0),yposi_m(a0)
	tst.b	userflag(a0)
	beq.b	?jump0
	subi.w	#$250,yposi(a0)
?jump0:
	moveq	#0,d0
	move.b	userflag(a0),d0
	add.w	d0,d0
	move.w	yogantbl(pc,d0.w),yspeed(a0)
	movea.l	a0,a1
	moveq	#2-1,d1
	bsr.b	?jump
	bra.b	?jump2
?loop:
	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
?jump:
	move.b	#yogan_act,actno(a1)
	move.l	#yoganpat,patbase(a1)
	move.w	#$63a8,sproffset(a1)
	move.b	#af_scra,actflg(a1)
	move.b	#$40/2,sprhsize(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	userflag(a0),userflag(a1)
	move.b	#1,sprpri(a1)
	move.b	#5,mstno(a1)
	tst.b	userflag(a0)
	beq.b	?jump1
	move.b	#2,mstno(a1)
?jump1:
?worknai:
	dbra	d1,?loop
	rts
?jump2:
	addi.w	#$60,yposi(a1)
	move.w	yposi_m(a0),yposi_m(a1)
	addi.w	#$60,yposi_m(a1)
	move.b	#$80+19,colino(a1)
	move.b	#$100/2,sprvsize(a1)
	bset.b	#af_sprvsize,actflg(a1)
	addq.b	#word*2,r_no0(a1)
	move.l	a0,actwkadr(a1)
	tst.b	userflag(a0)
	beq.b	?jump3
	moveq	#1-1,d1
	bsr.w	?loop
	addq.b	#word,r_no0(a1)
	bset.b	#4,sproffset(a1)
	addi.w	#$100,yposi(a1)
	move.b	#0,sprpri(a1)
	move.w	yposi_m(a0),yposi_m(a1)
	move.l	actwkadr(a0),actwkadr(a1)
	move.b	#0,userflag(a0)
?jump3:
	move.w	#$c8,d0
	jsr	soundset
yoganmove:
	moveq	#0,d0
	move.b	userflag(a0),d0
	add.w	d0,d0
	move.w	yogankindtbl(pc,d0.w),d1
	jsr	yogankindtbl(pc,d1.w)
	bsr.w	speedset2
	lea	yoganchg,a1
	bsr.w	patchg
yoganfoutchk:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	rts
yogankindtbl:
	dc.w	yogan_ud-yogankindtbl		;0
	dc.w	yogan_d-yogankindtbl		;1
yogan_ud:
	addi.w	#$0018,yspeed(a0)
	move.w	yposi_m(a0),d0
	cmp.w	yposi(a0),d0
	bcc.b	?jump2
	addq.b	#word*2,r_no0(a0)
	move.l	actwkadr(a0),a1
	move.b	#3,mstno(a1)
?jump2:
	rts
yogan_d:
	addi.w	#$0018,yspeed(a0)
	move.w	yposi_m(a0),d0
	cmp.w	yposi(a0),d0
	bcc.b	?jump2
	addq.b	#word*2,r_no0(a0)
	move.l	actwkadr(a0),a1
*	addq.b	#word,r_no0(a1)
	move.b	#1,mstno(a1)
?jump2:
	rts
yoganmove2:
	move.l	actwkadr(a0),a1
	cmpi.b	#word*3,r_no0(a1)
	beq.w	yogandie
	move.w	yposi(a1),d0
	addi.w	#$60,d0
	move.w	d0,yposi(a0)
	sub.w	yposi_m(a0),d0
	neg.w	d0
	moveq	#8,d1
	cmpi.w	#$40,d0
	bge.b	?jump
	moveq	#11,d1
?jump:
	cmpi.w	#$80,d0
	ble.b	?jump1
	moveq	#14,d1
?jump1:
	subq.b	#1,pattim(a0)
	bpl.b	?jump2
	move.b	#8-1,pattim(a0)
	addq.b	#1,patcnt(a0)
	cmpi.b	#2,patcnt(a0)
*	cmpi.b	#3,patcnt(a0)
	bcs.b	?jump2
	move.b	#0,patcnt(a0)
?jump2:
	move.b	patcnt(a0),d0
	add.b	d1,d0
	move.b	d0,patno(a0)
	bra.w	yoganfoutchk
yogandie:
	bra.w	frameout

;------------------------------------------------------------------------------
yogan2:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	yogan2_move_tbl(pc,d0.w),d1
	jmp	yogan2_move_tbl(pc,d1.w)
yogan2_move_tbl:
	dc.w	yogan2init-yogan2_move_tbl
	dc.w	yogan2move-yogan2_move_tbl
	dc.w	yogan2move2-yogan2_move_tbl
	dc.w	yogan2move3-yogan2_move_tbl
	dc.w	yogan2die-yogan2_move_tbl
yogan2init:
	addq.b	#word*2,r_no0(a0)
	movea.l	a0,a1
	moveq	#2-1,d1
	bra.b	?jump
?loop:
	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
?jump:
	move.b	#yogan2_act,actno(a1)
	move.l	#yogan2pat,patbase(a1)
	move.w	#$63a8,sproffset(a1)
	move.b	#af_scra,actflg(a1)
	move.b	#$a0/2,sprhsize(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	#1,sprpri(a1)
	move.b	#0,mstno(a1)
	move.b	#$80+20,colino(a1)
	move.l	a0,actwkadr(a1)
?worknai:
	dbra	d1,?loop
	addq.b	#word*3,r_no0(a1)
*	subi.w	#$80,xposi(a1)
	move.b	#4,patno(a1)
yogan2move2:
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	bcc.b	?jump
	neg.w	d0
?jump:
	cmpi.w	#$c0,d0			*$e0,d0
	bcc.b	?end
	move.w	playerwk+yposi,d0
	sub.w	yposi(a0),d0
	bcc.b	?jump2
	neg.w	d0
?jump2:
	cmpi.w	#$60,d0
	bcc.b	?end
	move.b	#1,yogan_flag(a0)
	bra.b	?jump3
?end:
	tst.b	yogan_flag(a0)
	beq.b	?jump3
	move.w	#$180,xspeed(a0)
	subq.b	#word,r_no0(a0)
?jump3:
*	bra.w	yogan2movesub
yogan2move:
	move.w	#($40+22)/2,d1
	move.w	#$30/2,d2
	move.w	d2,d3
	addq.w	#1,d3
	move.w	xposi(a0),d4
	move.b	r_no0(a0),d0
	move.w	d0,-(sp)
	bsr.w	atariridesub
	move.w	(sp)+,d0
	move.b	d0,r_no0(a0)
	cmpi.w	#$6a0,xposi(a0)
	bne.b	?jump
	clr.w	xspeed(a0)
	clr.b	yogan_flag(a0)
?jump:
yogan2movesub:
	lea	yogan2chg,a1
	bsr.w	patchg
	cmpi.b	#word*2,playerwk+r_no0
	bcc.b	?end
	bsr.w	speedset2
?end:
	bsr.w	actionsub
yogan2foutchk:
	tst.b	yogan_flag(a0)
	bne.b	?end
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.b	?frameout
?end:
	rts
?frameout:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	bclr.b	#7,2(a2,d0.w)
	move.b	#word*4,r_no0(a0)
	rts
yogan2move3:
	move.l	actwkadr(a0),a1
	cmpi.b	#word*4,r_no0(a1)
	beq.b	yogan2die
	move.w	xposi(a1),xposi(a0)
	subi.w	#$80,xposi(a0)
	bra.w	actionsub
yogan2die:
	bra.w	frameout

;------------------------------------------------------------------------------
yoganc:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	yoganc_move_tbl(pc,d0.w),d1
	jmp	yoganc_move_tbl(pc,d1.w)
yoganc_move_tbl:
	dc.w	yogancinit-yoganc_move_tbl
	dc.w	yogancmove-yoganc_move_tbl
yogancinittbl:
	*	 40*40  80*40 100*40
	dc.b	$80+22,$80+20,$80+21
yogancinit:
	addq.b	#word,r_no0(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	move.b	yogancinittbl(pc,d0.w),colino(a0)

	move.l	#yogancpat,patbase(a0)
*	move.w	#$8680,sproffset(a0)
	move.b	#af_scra+$80,actflg(a0)
*	move.b	#$100/2,sprhsize(a0)
*	move.b	#4,sprpri(a0)
*	move.b	userflag(a0),patno(a0)
yogancmove:
*	tst.w	editmode
*	beq.b	?jump
*	bsr.w	actionsub
*?jump:
*	bset.b	#af_screen,actflg(a0)
*	ori.b	#$80,actflg(a0)
*	cmpi.b	#word*3,playerwk+r_no0
*	bcs.b	?plydie
*	bclr.b	#af_screen,actflg(a0)
*	andi.b	#$7f,actflg(a0)
*?plydie:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	bmi.w	frameout
	cmpi.w	#$280,d0
	bhi.w	frameout
	rts

yogancpat:
	dc.w	yogancsp0-yogancpat
yogancsp0	equ	$
	dc.b	$00

	comment				@
	dc.w	yogancsp0-yogancpat
	dc.w	yogancsp1-yogancpat
	dc.w	yogancsp2-yogancpat
yogancsp0	equ	$
	dc.b	$04
	dc.b	$e0,$05,$00,$18,$e0
	dc.b	$e0,$05,$00,$18,$10
	dc.b	$10,$05,$00,$18,$e0
	dc.b	$10,$05,$00,$18,$10
yogancsp1	equ	$
	dc.b	$04
	dc.b	$e0,$05,$00,$18,$c0
	dc.b	$e0,$05,$00,$18,$30
	dc.b	$10,$05,$00,$18,$c0
	dc.b	$10,$05,$00,$18,$30
yogancsp2	equ	$
	dc.b	$04
	dc.b	$e0,$05,$00,$18,$80
	dc.b	$e0,$05,$00,$18,$70
	dc.b	$10,$05,$00,$18,$80
	dc.b	$10,$05,$00,$18,$70
					@
;------------------------------------------------------------------------------
yoganchg:
	dc.w	yoganchg0-yoganchg
	dc.w	yoganchg1-yoganchg
	dc.w	yoganchg2-yoganchg
	dc.w	yoganchg3-yoganchg
	dc.w	yoganchg4-yoganchg
	dc.w	yoganchg5-yoganchg
yoganchg0:
	dc.b	03-1	;timer
	dc.b	00,01,00,01,04,05,04,05,-4
yoganchg1:
	dc.b	03-1	;timer
	dc.b	02,03,-1
yoganchg2:
	dc.b	03-1	;timer
	dc.b	06,07,-1
yoganchg3:
	dc.b	03-1	;timer
	dc.b	02,03,00,01,00,01,-4
yoganchg4:
	dc.b	16-1	;timer
	dc.b	19,-1
yoganchg5:
	dc.b	03-1	;timer
	dc.b	17,18,-1
;------------------------------------------------------------------------------
yogan2chg:
	dc.w	yogan2chg0-yogan2chg
yogan2chg0:
	dc.b	10-1	;timer
	dc.b	00,01,02,03,-1
;------------------------------------------------------------------------------
yoganpat:
	dc.w	yogansp0-yoganpat
	dc.w	yogansp1-yoganpat
	dc.w	yogansp2-yoganpat
	dc.w	yogansp3-yoganpat
	dc.w	yogansp4-yoganpat
	dc.w	yogansp5-yoganpat
	dc.w	yogansp6-yoganpat
	dc.w	yogansp7-yoganpat

	dc.w	yogansp8-yoganpat
	dc.w	yogansp9-yoganpat
	dc.w	yogansp10-yoganpat

	dc.w	yogansp11-yoganpat
	dc.w	yogansp12-yoganpat
	dc.w	yogansp13-yoganpat

	dc.w	yogansp14-yoganpat
	dc.w	yogansp15-yoganpat
	dc.w	yogansp16-yoganpat

	dc.w	yogansp17-yoganpat
	dc.w	yogansp18-yoganpat

	dc.w	yogansp19-yoganpat

yogansp0	equ	$
; Y_A1-s           Ｈサイズ 112 Ｖサイズ 032
	dc.b	$02

	dc.b	$f0-4,$0b,$00,$00,$e8
	dc.b	$f0-4,$0b,$08,$00,$00

yogansp1	equ	$
; Y_A2             Ｈサイズ 112 Ｖサイズ 032
	dc.b	$02

	dc.b	$f0-4,$0b,$00,$18,$e8
	dc.b	$f0-4,$0b,$08,$18,$00

yogansp2	equ	$
; Y_A1             Ｈサイズ 112 Ｖサイズ 032
	dc.b	$04

	dc.b	$f0-4,$0b,$00,$00,$c8
	dc.b	$f8-4,$0e,$00,$0c,$e0
	dc.b	$f8-4,$0e,$08,$0c,$00
	dc.b	$f0-4,$0b,$08,$00,$20

yogansp3	equ	$
; Y_A2             Ｈサイズ 112 Ｖサイズ 032
	dc.b	$04

	dc.b	$f0-4,$0b,$00,$18,$c8
	dc.b	$f8-4,$0e,$00,$24,$e0
	dc.b	$f8-4,$0e,$08,$24,$00
	dc.b	$f0-4,$0b,$08,$18,$20

yogansp4	equ	$
; Y_A1             Ｈサイズ 112 Ｖサイズ 032
	dc.b	$04+2

	dc.b	$f0-4,$0b,$00,$00,$c8
	dc.b	$f8-4,$0e,$00,$0c,$e0
	dc.b	$f8-4,$0e,$08,$0c,$00
	dc.b	$f0-4,$0b,$08,$00,$20
; Y_E1             Ｈサイズ 064 Ｖサイズ 024
	dc.b	$e8,$0e,$00,$a0-$10,$e0
	dc.b	$e8,$0e,$08,$a0-$10,$00

yogansp5	equ	$
; Y_A2             Ｈサイズ 112 Ｖサイズ 032
	dc.b	$04+2

	dc.b	$f0-4,$0b,$00,$18,$c8
	dc.b	$f8-4,$0e,$00,$24,$e0
	dc.b	$f8-4,$0e,$08,$24,$00
	dc.b	$f0-4,$0b,$08,$18,$20
; Y_E2             Ｈサイズ 064 Ｖサイズ 024
	dc.b	$e8,$0e,$08,$a0-$10,$e0
	dc.b	$e8,$0e,$00,$a0-$10,$00

yogansp6	equ	$
; Y_B1             Ｈサイズ 064 Ｖサイズ 032
	dc.b	$02

	dc.b	$e0,$0f,$00,$30,$e0
	dc.b	$e0,$0f,$08,$30,$00

yogansp7	equ	$
; Y_B2             Ｈサイズ 064 Ｖサイズ 032
	dc.b	$02

	dc.b	$e0,$0f,$08,$30,$e0
	dc.b	$e0,$0f,$00,$30,$00

yogansp8	equ	$
; Y_C1             Ｈサイズ 032 Ｖサイズ 032
	dc.b	$0a

	dc.b	$90,$0f,$00,$40,$e0
	dc.b	$90,$0f,$08,$40,$00
	dc.b	$b0,$0f,$00,$40,$e0
	dc.b	$b0,$0f,$08,$40,$00
	dc.b	$d0,$0f,$00,$40,$e0
	dc.b	$d0,$0f,$08,$40,$00
	dc.b	$f0,$0f,$00,$40,$e0
	dc.b	$f0,$0f,$08,$40,$00
	dc.b	$10,$0f,$00,$40,$e0
	dc.b	$10,$0f,$08,$40,$00

yogansp9	equ	$
; Y_C2             Ｈサイズ 032 Ｖサイズ 032
	dc.b	$0a

	dc.b	$90,$0f,$00,$50,$e0
	dc.b	$90,$0f,$08,$50,$00
	dc.b	$b0,$0f,$00,$50,$e0
	dc.b	$b0,$0f,$08,$50,$00
	dc.b	$d0,$0f,$00,$50,$e0
	dc.b	$d0,$0f,$08,$50,$00
	dc.b	$f0,$0f,$00,$50,$e0
	dc.b	$f0,$0f,$08,$50,$00
	dc.b	$10,$0f,$00,$50,$e0
	dc.b	$10,$0f,$08,$50,$00

yogansp10	equ	$
; Y_C3             Ｈサイズ 032 Ｖサイズ 032
	dc.b	$0a

	dc.b	$90,$0f,$00,$60,$e0
	dc.b	$90,$0f,$08,$60,$00
	dc.b	$b0,$0f,$00,$60,$e0
	dc.b	$b0,$0f,$08,$60,$00
	dc.b	$d0,$0f,$00,$60,$e0
	dc.b	$d0,$0f,$08,$60,$00
	dc.b	$f0,$0f,$00,$60,$e0
	dc.b	$f0,$0f,$08,$60,$00
	dc.b	$10,$0f,$00,$60,$e0
	dc.b	$10,$0f,$08,$60,$00

yogansp11	equ	$
; Y_C1             Ｈサイズ 032 Ｖサイズ 032
	dc.b	$06

	dc.b	$90,$0f,$00,$40,$e0
	dc.b	$90,$0f,$08,$40,$00
	dc.b	$b0,$0f,$00,$40,$e0
	dc.b	$b0,$0f,$08,$40,$00
	dc.b	$d0,$0f,$00,$40,$e0
	dc.b	$d0,$0f,$08,$40,$00

yogansp12	equ	$
; Y_C2             Ｈサイズ 032 Ｖサイズ 032
	dc.b	$06

	dc.b	$90,$0f,$00,$50,$e0
	dc.b	$90,$0f,$08,$50,$00
	dc.b	$b0,$0f,$00,$50,$e0
	dc.b	$b0,$0f,$08,$50,$00
	dc.b	$d0,$0f,$00,$50,$e0
	dc.b	$d0,$0f,$08,$50,$00

yogansp13	equ	$
; Y_C3             Ｈサイズ 032 Ｖサイズ 032
	dc.b	$06

	dc.b	$90,$0f,$00,$60,$e0
	dc.b	$90,$0f,$08,$60,$00
	dc.b	$b0,$0f,$00,$60,$e0
	dc.b	$b0,$0f,$08,$60,$00
	dc.b	$d0,$0f,$00,$60,$e0
	dc.b	$d0,$0f,$08,$60,$00

yogansp14	equ	$
; Y_C1             Ｈサイズ 032 Ｖサイズ 032
	dc.b	$10

	dc.b	$90,$0f,$00,$40,$e0
	dc.b	$90,$0f,$08,$40,$00
	dc.b	$b0,$0f,$00,$40,$e0
	dc.b	$b0,$0f,$08,$40,$00
	dc.b	$d0,$0f,$00,$40,$e0
	dc.b	$d0,$0f,$08,$40,$00
	dc.b	$f0,$0f,$00,$40,$e0
	dc.b	$f0,$0f,$08,$40,$00
	dc.b	$10,$0f,$00,$40,$e0
	dc.b	$10,$0f,$08,$40,$00
	dc.b	$30,$0f,$00,$40,$e0
	dc.b	$30,$0f,$08,$40,$00
	dc.b	$50,$0f,$00,$40,$e0
	dc.b	$50,$0f,$08,$40,$00
	dc.b	$70,$0f,$00,$40,$e0
	dc.b	$70,$0f,$08,$40,$00

yogansp15	equ	$
; Y_C2             Ｈサイズ 032 Ｖサイズ 032
	dc.b	$10

	dc.b	$90,$0f,$00,$50,$e0
	dc.b	$90,$0f,$08,$50,$00
	dc.b	$b0,$0f,$00,$50,$e0
	dc.b	$b0,$0f,$08,$50,$00
	dc.b	$d0,$0f,$00,$50,$e0
	dc.b	$d0,$0f,$08,$50,$00
	dc.b	$f0,$0f,$00,$50,$e0
	dc.b	$f0,$0f,$08,$50,$00
	dc.b	$10,$0f,$00,$50,$e0
	dc.b	$10,$0f,$08,$50,$00
	dc.b	$30,$0f,$00,$50,$e0
	dc.b	$30,$0f,$08,$50,$00
	dc.b	$50,$0f,$00,$50,$e0
	dc.b	$50,$0f,$08,$50,$00
	dc.b	$70,$0f,$00,$50,$e0
	dc.b	$70,$0f,$08,$50,$00

yogansp16	equ	$
; Y_C3             Ｈサイズ 032 Ｖサイズ 032
	dc.b	$10

	dc.b	$90,$0f,$00,$60,$e0
	dc.b	$90,$0f,$08,$60,$00
	dc.b	$b0,$0f,$00,$60,$e0
	dc.b	$b0,$0f,$08,$60,$00
	dc.b	$d0,$0f,$00,$60,$e0
	dc.b	$d0,$0f,$08,$60,$00
	dc.b	$f0,$0f,$00,$60,$e0
	dc.b	$f0,$0f,$08,$60,$00
	dc.b	$10,$0f,$00,$60,$e0
	dc.b	$10,$0f,$08,$60,$00
	dc.b	$30,$0f,$00,$60,$e0
	dc.b	$30,$0f,$08,$60,$00
	dc.b	$50,$0f,$00,$60,$e0
	dc.b	$50,$0f,$08,$60,$00
	dc.b	$70,$0f,$00,$60,$e0
	dc.b	$70,$0f,$08,$60,$00

yogansp17	equ	$
; Y_A1             Ｈサイズ 112 Ｖサイズ 032
	dc.b	$04+2

	dc.b	$e0,$0b,$00,$00,$c8
	dc.b	$e8,$0e,$00,$0c,$e0
	dc.b	$e8,$0e,$08,$0c,$00
	dc.b	$e0,$0b,$08,$00,$20
; Y_E1             Ｈサイズ 064 Ｖサイズ 024
	dc.b	$d8,$0e,$00,$a0-$10,$e0
	dc.b	$d8,$0e,$08,$a0-$10,$00

yogansp18	equ	$
; Y_A2             Ｈサイズ 112 Ｖサイズ 032
	dc.b	$04+2

	dc.b	$e0,$0b,$00,$18,$c8
	dc.b	$e8,$0e,$00,$24,$e0
	dc.b	$e8,$0e,$08,$24,$00
	dc.b	$e0,$0b,$08,$18,$20
; Y_E2             Ｈサイズ 064 Ｖサイズ 024
	dc.b	$d8,$0e,$08,$a0-$10,$e0
	dc.b	$d8,$0e,$00,$a0-$10,$00

yogansp19	equ	$
	dc.b	$00

;------------------------------------------------------------------------------
*$e2d2-$e3ab=$ff27
*$e2d2-$e3a8=$ff2a
yogan2pat:
	dc.w	yogan2sp0-yogan2pat
	dc.w	yogan2sp1-yogan2pat
	dc.w	yogan2sp2-yogan2pat
	dc.w	yogan2sp3-yogan2pat
	dc.w	yogan2sp4-yogan2pat
yogan2sp0	equ	$
; Y_D1             Ｈサイズ 032 Ｖサイズ 032
	dc.b	$09

	dc.b	$e0,$0f,$00,$70-$10,$20
	dc.b	$00,$0f,$00,$80-$10,$3c

	dc.b	$00,$0f,$ff,$2a,$20
	dc.b	$e0,$0f,$ff,$2a,$00
	dc.b	$00,$0f,$ff,$2a,$00
	dc.b	$e0,$0f,$ff,$2a,$e0
	dc.b	$00,$0f,$ff,$2a,$e0
	dc.b	$e0,$0f,$ff,$2a,$c0
	dc.b	$00,$0f,$ff,$2a,$c0

yogan2sp1	equ	$
; Y_D2             Ｈサイズ 032 Ｖサイズ 032
	dc.b	$09

	dc.b	$e0,$0f,$00,$80-$10,$20
	dc.b	$00,$0f,$00,$90-$10,$3c

	dc.b	$00,$0f,$ff,$2a,$20
	dc.b	$e0,$0f,$ff,$2a,$00
	dc.b	$00,$0f,$ff,$2a,$00
	dc.b	$e0,$0f,$ff,$2a,$e0
	dc.b	$00,$0f,$ff,$2a,$e0
	dc.b	$e0,$0f,$ff,$2a,$c0
	dc.b	$00,$0f,$ff,$2a,$c0

yogan2sp2	equ	$
; Y_D3             Ｈサイズ 032 Ｖサイズ 032
	dc.b	$09

	dc.b	$e0,$0f,$00,$90-$10,$20
	dc.b	$00,$0f,$00,$80-$10,$3c

	dc.b	$00,$0f,$ff,$2a,$20
	dc.b	$e0,$0f,$ff,$2a,$00
	dc.b	$00,$0f,$ff,$2a,$00
	dc.b	$e0,$0f,$ff,$2a,$e0
	dc.b	$00,$0f,$ff,$2a,$e0
	dc.b	$e0,$0f,$ff,$2a,$c0
	dc.b	$00,$0f,$ff,$2a,$c0

yogan2sp3	equ	$
; Y_D2             Ｈサイズ 032 Ｖサイズ 032
	dc.b	$09

	dc.b	$e0,$0f,$00,$80-$10,$20
	dc.b	$00,$0f,$00,$70-$10,$3c

	dc.b	$00,$0f,$ff,$2a,$20
	dc.b	$e0,$0f,$ff,$2a,$00
	dc.b	$00,$0f,$ff,$2a,$00
	dc.b	$e0,$0f,$ff,$2a,$e0
	dc.b	$00,$0f,$ff,$2a,$e0
	dc.b	$e0,$0f,$ff,$2a,$c0
	dc.b	$00,$0f,$ff,$2a,$c0

yogan2sp4	equ	$
; Y_D2             Ｈサイズ 032 Ｖサイズ 032
	dc.b	$08

	dc.b	$e0,$0f,$ff,$2a,$20
	dc.b	$00,$0f,$ff,$2a,$20
	dc.b	$e0,$0f,$ff,$2a,$00
	dc.b	$00,$0f,$ff,$2a,$00
	dc.b	$e0,$0f,$ff,$2a,$e0
	dc.b	$00,$0f,$ff,$2a,$e0
	dc.b	$e0,$0f,$ff,$2a,$c0
	dc.b	$00,$0f,$ff,$2a,$c0

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
	end
