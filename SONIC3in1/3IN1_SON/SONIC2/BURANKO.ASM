;;;	addsym
;;;	nolist
	include	equ.lib
	include macro.lib
;;;	list

	xdef	buranko,buranko0apat,buranko0fpat,buranko0bpat
	xref	frameout,frameout2,speedset2,sinset,ridechksub_h,emycol_r
	xref	actionsub,actwkchk2,dualmodesub,frameoutchk,actionsub3
	xref	soundsetf

direc_stk	equ	$2e
actwkadr	equ	$30
moveflag	equ	$34
movetimer	equ	$36
yposi_m		equ	$38
xposi_m		equ	$3a
length		equ	$3c
buranko_flag	equ	$3d
dirspeed	equ	$3e
kusarisuu	equ	userflag

rideactwkno	equ	$3d		;1: ride action work no
;------------------------------------------------------------------------------
buranko:
	btst.b	#af_manyspr,actflg(a0)
	bne.w	?jump
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	buranko_move_tbl(pc,d0.w),d1
	jmp	buranko_move_tbl(pc,d1.w)
?jump:
	move.w	#$400/2,d0
	bra.w	actionsub3
buranko_move_tbl:
	dc.w	burankoinit-buranko_move_tbl
	dc.w	burankomove-buranko_move_tbl
	dc.w	burankomove2-buranko_move_tbl
	dc.w	burankomove3-buranko_move_tbl
	dc.w	burankomove4-buranko_move_tbl
	dc.w	burankomove5-buranko_move_tbl
	dc.w	burankomove6-buranko_move_tbl
burankoinit:
	addq.b	#word,r_no0(a0)
	move.l	#buranko0apat,patbase(a0)
	move.w	#$43e3,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
	move.b	#$40/2,sprhsize(a0)
	move.b	#$20/2,sprvsize(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.w	xposi(a0),xposi_m(a0)
	cmpi.b	#$0b,stageno
	bne.b	?jump00
	move.l	#buranko0bpat,patbase(a0)
	move.w	#$0000,sproffset(a0)
	move.b	#$30/2,sprhsize(a0)
	move.b	#$10/2,sprvsize(a0)
?jump00:
	cmpi.b	#$0f,stageno
	bne.b	?jump01
	move.l	#buranko0fpat,patbase(a0)
	move.w	#$0000,sproffset(a0)
	move.b	#$40/2,sprhsize(a0)
	move.b	#$10/2,sprvsize(a0)
?jump01:
	bsr.w	dualmodesub

	moveq	#0,d1
	move.b	userflag(a0),d1
	bpl.b	?jump0
	addq.b	#word*2,r_no0(a0)
?jump0:
	move.b	d1,d4
	andi.b	#$70,d4
	andi.w	#$0f,d1
*	move.w	d1,d2
*	lsl.w	#4,d2
*	addi.b	#$08,d2
*	move.b	d2,length(a0)

	move.w	xposi(a0),d2
	move.w	yposi(a0),d3

	jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.w	?worknai		;z=0:ok	z=1:no

	move.b	actno(a0),actno(a1)
	move.l	patbase(a0),patbase(a1)
	move.w	sproffset(a0),sproffset(a1)
	move.b	#af_scra,actflg(a1)

	cmpi.b	#$20,d4
	bne.b	?jump
	move.b	#word*2,r_no0(a1)
	move.b	#4,sprpri(a1)
	move.b	#$20/2,sprhsize(a1)
	move.b	#$0a0/2,sprvsize(a1)
	bset.b	#af_sprvsize,actflg(a1)
	move.b	#3,patno(a1)
	move.w	d2,xposi(a1)
	addi.w	#$40,d3
	move.w	d3,yposi(a1)
	addi.w	#$48,d3
	move.w	d3,yposi(a0)
	bra.b	?jump3
?jump:
	bset.b	#af_manyspr,actflg(a1)

	move.b	#$090/2,sprhsize_ms(a1)

	move.b	d1,manysprcnt(a1)
	subq.b	#1,d1
	lea	sprpositbl(a1),a2
?loop:
	move.w	d2,(a2)+
	move.w	d3,(a2)+
	move.w	#$0001,(a2)+
	addi.w	#$10,d3
	dbra	d1,?loop

	move.b	#2,sprpositbl+5(a1)
*	move.w	d2,xposi(a1)
*	move.w	d3,yposi(a1)
	move.w	sprpositbl+4*6+0(a1),xposi(a1)
	move.w	sprpositbl+4*6+2(a1),yposi(a1)
	move.w	d2,sprpositbl+4*6+0(a1)
	move.w	d3,sprpositbl+4*6+2(a1)

	move.b	#1,patno_ms(a1)
	addi.w	#$08,d3
	move.w	d3,yposi(a0)
	move.b	#$0a0/2,sprvsize_ms(a1)
	bset.b	#af_sprvsize,actflg(a1)
?jump3:
	move.l	a1,actwkadr(a0)
?worknai:
	move.w	#$8000,direc(a0)		;#$4080,direc(a0)
	move.w	#$0000,dirspeed(a0)		;#-$200,dirspeed(a0)

	move.b	userflag(a0),d1
	andi.w	#$70,d1
	move.b	d1,userflag(a0)
	cmpi.b	#$40,d1
	bne.b	?jump2
	move.l	#buranko0bpath,patbase(a0)
	move.b	#$80+39,colino(a0)
?jump2:
burankomove:
	move.w	xposi(a0),-(sp)
	bsr.w	burankoposiset1
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	moveq	#0,d3
	move.b	sprvsize(a0),d3
	addq.b	#1,d3
	move.w	(sp)+,d4
	jsr	ridechksub_h	;@@@	bsr.w	ridechksub_h
	bra.w	burankofoutchk

burankoposiset1:
	moveq	#0,d0
	moveq	#0,d1
	move.b	sysdirec6,d0
	move.b	userflag(a0),d1
	beq.b	?jump4
	cmpi.b	#$10,d1
	bne.b	?jump1
	cmpi.b	#$3f,d0
	beq.b	?jump0
	bcc.b	?jump4
	moveq	#$40,d0
	bra.b	?jump4
?jump0:
	move.w	#$d7,d0			;ki no hit se
	jsr	soundsetf
	moveq	#$40,d0
	bra.b	?jump4
?jump1:
	cmpi.b	#$20,d1
	beq.w	?end
*	bne.b	?jump2
*	moveq	#$40,d0
*	bra.b	?jump4
?jump2:
	cmpi.b	#$30,d1
	bne.b	?jump3
	cmpi.b	#$41,d0
	beq.b	?jump0
	bcs.b	?jump4
	moveq	#$40,d0
	bra.b	?jump4
?jump3:
	cmpi.b	#$40,d1
	bne.b	?jump4
	bsr.w	burankoposiset
?jump4:
	move.b	direc_stk(a0),d1
	cmp.b	d0,d1
	beq.w	?end
	move.b	d0,direc_stk(a0)
	move.w	#$80,d1
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump5
	neg.w	d0
	add.w	d1,d0
?jump5:
	jsr	sinset	;@@@	bsr.w	sinset
	move.w	yposi_m(a0),d2
	move.w	xposi_m(a0),d3
*	moveq	#0,d4
*	move.b	length(a0),d4
*	move.l	d4,d5
*	muls	d0,d4
*	asr.l	#8,d4
*	muls	d1,d5
*	asr.l	#8,d5
*	add.w	d2,d4
*	add.w	d3,d5
*	move.w	d4,yposi(a0)
*	move.w	d5,xposi(a0)

	moveq	#0,d6
	movea.l	actwkadr(a0),a1
	move.b	manysprcnt(a1),d6
	subq.w	#1,d6
	bcs.b	?end
	swap	d0
	swap	d1
	asr.l	#4,d0
	asr.l	#4,d1
	moveq	#0,d4
	moveq	#0,d5
*add.l	d0,d4
*add.l	d1,d5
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
	movem.l	d4-d5,-(sp)
	swap	d4
	swap	d5
	add.w	d2,d4
	add.w	d3,d5
	move.w	sprpositbl+4*6+0(a1),d2
	move.w	sprpositbl+4*6+2(a1),d3
	move.w	d5,sprpositbl+4*6+0(a1)
	move.w	d4,sprpositbl+4*6+2(a1)
	move.w	d2,xposi(a1)
	move.w	d3,yposi(a1)
	movem.l	(sp)+,d4-d5
	asr.l	#1,d0
	asr.l	#1,d1
	add.l	d0,d4
	add.l	d1,d5
	swap	d4
	swap	d5
	add.w	yposi_m(a0),d4
	add.w	xposi_m(a0),d5
	move.w	d4,yposi(a0)
	move.w	d5,xposi(a0)
?end:
	rts

burankoposiset:
	tst.w	movetimer(a0)
	beq.b	?jump0
	subq.w	#1,movetimer(a0)
	bra.w	?end
?jump0:
	tst.b	moveflag(a0)
	bne.b	?jump1
	move.w	playerwk+xposi,d0
	sub.w	xposi_m(a0),d0
	addi.w	#$20,d0
	cmpi.w	#$40,d0
	bcc.b	?end
	tst.w	editmode
	bne.w	?end
	move.b	#1,moveflag(a0)
?jump1:
	tst.b	buranko_flag(a0)
	beq.b	?jump
	move.w	dirspeed(a0),d0
	addi.w	#$0008,d0
	move.w	d0,dirspeed(a0)
	add.w	d0,direc(a0)
	cmpi.w	#$200,d0
	bne.b	?jump2
*	cmpi.b	#$40,direc(a0)
*	bcs.b	?jump2
	move.w	#0,dirspeed(a0)
	move.w	#$8000,direc(a0)
	move.b	#0,buranko_flag(a0)
	move.w	#1*60,movetimer(a0)
	bra.b	?jump2
?jump:
	move.w	dirspeed(a0),d0
	subi.w	#$0008,d0
	move.w	d0,dirspeed(a0)
	add.w	d0,direc(a0)
	cmpi.w	#-$200,d0
	bne.b	?jump2
*	cmpi.b	#$40,direc(a0)
*	bcc.b	?jump2
	move.w	#0,dirspeed(a0)
	move.w	#$4000,direc(a0)
	move.b	#1,buranko_flag(a0)
	move.w	#1*60,movetimer(a0)
?jump2:
?end:
	move.b	direc(a0),d0
	rts

burankofoutchk:
	tst.w	dualmode		; dual mode check
	beq.b	?frameoutd
	bra.w	actionsub
?frameoutd:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	?frameout
	bra.w	actionsub
?frameout:
	movea.l	actwkadr(a0),a1
	bsr.w	frameout2
	bra.w	frameout

burankomove2:
	bra.w	actionsub

burankomove3:
	move.w	xposi(a0),-(sp)
	bsr.w	burankoposiset1
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	moveq	#0,d3
	move.b	sprvsize(a0),d3
	addq.b	#1,d3
	move.w	(sp)+,d4
	jsr	ridechksub_h	;@@@	bsr.w	ridechksub_h
	move.b	cddat(a0),d0
	andi.b	#$18,d0
	beq.w	?jump2
	tst.b	sysdirec6
	bne.w	?jump2
	jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
	moveq	#0,d0
	move.w	#$40/4-1,d1
?loop:
	move.l	(a0,d0.w),(a1,d0.w)
	addq.w	#4,d0
	dbra	d1,?loop
	move.b	#word*5,r_no0(a1)
	cmpi.b	#$0f,stageno
	bne.b	?jump00
	addq.b	#word,r_no0(a1)
?jump00:
	move.w	#$200,xspeed(a1)
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump0
	neg.w	xspeed(a1)
?jump0:
	bset.b	#cd_jump,cddat(a1)

	move.w	a0,d0
	subi.w	#actwk&$ffff,d0
	lsr.w	#6,d0
	andi.w	#$007f,d0
	move.w	a1,d1
	subi.w	#actwk&$ffff,d1
	lsr.w	#6,d1
	andi.w	#$007f,d1
	lea	playerwk,a1
	cmp.b	rideactwkno(a1),d0
	bne.b	?jump
	move.b	d1,rideactwkno(a1)
?jump:
	lea	playerwk2,a1
	cmp.b	rideactwkno(a1),d0
	bne.b	?jump1
	move.b	d1,rideactwkno(a1)
?jump1:
?worknai:
	move.b	#3,patno(a0)
	addq.b	#word,r_no0(a0)
	andi.b	#$e7,cddat(a0)
?jump2:
	bra.w	burankofoutchk

burankomove4:
	bsr.w	burankoposiset1
	bra.w	burankofoutchk
burankomove5:
	move.w	xposi(a0),-(sp)
	btst.b	#cd_jump,cddat(a0)
	beq.b	?jump
	bsr.w	speedset2
	addi.w	#$0018,yspeed(a0)
	cmpi.w	#$720,yposi(a0)
	bcs.b	?jump2
	move.w	#$720,yposi(a0)
	bclr.b	#cd_jump,cddat(a0)
	move.w	#0,xspeed(a0)
	move.w	#0,yspeed(a0)
	move.w	yposi(a0),yposi_m(a0)
	bra.b	?jump2
?jump:
	moveq	#0,d0
	move.b	sysdirec5,d0
	lsr.w	#1,d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
?jump2:
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	moveq	#0,d3
	move.b	sprvsize(a0),d3
	addq.b	#1,d3
	move.w	(sp)+,d4
	jsr	ridechksub_h	;@@@	bsr.w	ridechksub_h
	bra.w	frameoutchk

burankomove6:
	move.w	xposi(a0),-(sp)
	bsr.w	speedset2
	btst.b	#cd_jump,cddat(a0)
	beq.b	?jump
	addi.w	#$0018,yspeed(a0)
	move.w	waterposi_m,d0
	cmp.w	yposi(a0),d0
	bhi.b	?jump2
	move.w	d0,yposi(a0)
	move.w	d0,yposi_m(a0)
	bclr.b	#cd_jump,cddat(a0)
	move.w	#$100,xspeed(a0)
	move.w	#0,yspeed(a0)
	bra.b	?jump2
?jump:
	moveq	#0,d0
	move.b	sysdirec5,d0
	lsr.w	#1,d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)

	tst.w	xspeed(a0)
	beq.b	?jump2
	moveq	#0,d3
	move.b	sprhsize(a0),d3
	jsr	emycol_r	;@@@	bsr.w	emycol_r
	tst.w	d1
	bpl.b	?jump2
	add.w	d1,xposi(a0)
	move.w	#0,xspeed(a0)
?jump2:
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	moveq	#0,d3
	move.b	sprvsize(a0),d3
	addq.b	#1,d3
	move.w	(sp)+,d4
	jsr	ridechksub_h	;@@@	bsr.w	ridechksub_h
	bra.w	frameoutchk

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
buranko0apat:
	dc.w	buranko0asp00-buranko0apat
	dc.w	buranko0asp01-buranko0apat
	dc.w	buranko0asp01-buranko0apat
	dc.w	buranko0asp02-buranko0apat

buranko0asp00:
; PLAT             Hsize 064 Vsize 016
	dc.b	$00,$04

	spno	$f0,$0d,$2004,$e0
	spno	$f0,$0d,$200c,$00
	spno	$00,$0d,$2014,$e0
	spno	$00,$0d,$2814,$00

buranko0asp01:
; RING1            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0000,$f8

buranko0asp02:
	dc.b	$00,$00

;------------------------------------------------------------------------------
buranko0fpat:
	dc.w	buranko0fsp00-buranko0fpat
	dc.w	buranko0fsp01-buranko0fpat
	dc.w	buranko0fsp02-buranko0fpat
	dc.w	buranko0fsp03-buranko0fpat
buranko0fsp00:
; BURANKO          Hsize 064 Vsize 016
	dc.b	$00,$02

	spno	$f8,$0d,$6055,$e0
	spno	$f8,$0d,$6055,$00

buranko0fsp01:
; WA               Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$2051,$f8

buranko0fsp02:
; MOTO             Hsize 032 Vsize 024
	dc.b	$00,$02

	spno	$f0,$0e,$4045,$f0
; WA               Hsize 016 Vsize 016
	spno	$f8,$05,$2051,$f8


buranko0fsp03:
	dc.b	$00,$00

;------------------------------------------------------------------------------
buranko0bpat:
	dc.w	buranko0bsp00-buranko0bpat
	dc.w	buranko0bsp01-buranko0bpat
	dc.w	buranko0bsp02-buranko0bpat
	dc.w	buranko0bsp03-buranko0bpat
buranko0bsp00:
; BURA             Hsize 048 Vsize 016
	dc.b	$00,$02

	spno	$f8,$09,$6060,$e8
	spno	$f8,$09,$6860,$00

buranko0bsp01:
; WA               Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$6066,$f8

buranko0bsp02:
; NEMOTO           Hsize 024 Vsize 048
	dc.b	$00,$02

	spno	$e8,$05,$406a,$f4
	spno	$f8,$0b,$406e,$f4

buranko0bsp03:
	dc.b	$00,$0a
; NEMOTO           Hsize 024 Vsize 048
	spno	$e8-$40,$05,$406a,$f4
	spno	$f8-$40,$0b,$406e,$f4
; WA               Hsize 016 Vsize 016
	spno	$08-$40,$05,$6066,$f8
	spno	$18-$40,$05,$6066,$f8
	spno	$28-$40,$05,$6066,$f8
	spno	$38-$40,$05,$6066,$f8
	spno	$48-$40,$05,$6066,$f8
	spno	$58-$40,$05,$6066,$f8
	spno	$68-$40,$05,$6066,$f8
	spno	$78-$40,$05,$6066,$f8


buranko0bpath:
	dc.w	buranko0bsp04-buranko0bpath
	dc.w	buranko0bsp01-buranko0bpath
	dc.w	buranko0bsp02-buranko0bpath
buranko0bsp04:
; BURU_H           Hsize 064 Vsize 016
	dc.b	$00,$02

	spno	$f8,$0d,$6058,$e0
	spno	$f8,$0d,$6858,$00

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end

*	move.w	(sp)+,d1
*	btst.l	#4,d1			;kusarisuu(a0)
*	beq.b	?jump0
*	move.l	#ballpat,patbase(a0)
*	move.w	#$43aa,sproffset(a0)
*	bsr.w	dualmodesub
*	move.b	#1,patno(a0)
*	move.b	#2,sprpri(a0)
*	move.b	#$81,colino(a0)
*?jump0:


burankoposiset:
	tst.b	buranko_flag(a0)
	bne.b	?jump
	move.w	dirspeed(a0),d0
	addi.w	#$0008,d0
	move.w	d0,dirspeed(a0)
	add.w	d0,direc(a0)
	cmpi.w	#$200,d0
	bne.b	?jump2
*	cmpi.b	#$40,direc(a0)
*	bcs.b	?jump2
	move.b	#1,buranko_flag(a0)
	bra.b	?jump2
?jump:
	move.w	dirspeed(a0),d0
	subi.w	#$0008,d0
	move.w	d0,dirspeed(a0)
	add.w	d0,direc(a0)
	cmpi.w	#-$200,d0
	bne.b	?jump2
*	cmpi.b	#$40,direc(a0)
*	bcc.b	?jump2
	move.b	#0,buranko_flag(a0)
?jump2:
	move.b	direc(a0),d0

burankoposiset2:
	jsr	sinset	;@@@	bsr.w	sinset
	move.w	yposi_m(a0),d2
	move.w	xposi_m(a0),d3
	lea	kusarisuu(a0),a2
	moveq	#0,d6
	move.b	(a2)+,d6
?loop:
	moveq	#0,d4
	move.b	(a2)+,d4
	lsl.w	#6,d4
	addi.l	#actwk,d4
	movea.l	d4,a1
	moveq	#0,d4
	move.b	length(a1),d4
	move.l	d4,d5
	muls	d0,d4
	asr.l	#8,d4
	muls	d1,d5
	asr.l	#8,d5
	add.w	d2,d4
	add.w	d3,d5
	move.w	d4,yposi(a1)
	move.w	d5,xposi(a1)
	dbra	d6,?loop
?end:
	rts
