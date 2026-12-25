	list off
	include	equ.lib
	include macro.lib
	list on

	.public	gole,golepat,goleset
	.extern	frameout,patchg,divdevset,divdevset2,actwkchk
	.extern	actionsub,soundset,ringpat,bgmset

*	globals	on

goletimer	equ	$30
goletimer2	equ	$32
golecnt		equ	$34
;------------------------------------------------------------------------------
gole:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	gole_move_tbl(pc,d0.w),d1
	jsr	gole_move_tbl(pc,d1.w)
	lea	golechg,a1
	bsr.w	patchg
	bsr.w	actionsub
golefoutchk:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	rts
gole_move_tbl:
	dc.w	goleinit-gole_move_tbl
	dc.w	golemove-gole_move_tbl
	dc.w	golemove2-gole_move_tbl
	dc.w	golemove3-gole_move_tbl
	dc.w	golemove4-gole_move_tbl
goleinit:
	addq.b	#word,r_no0(a0)
	move.l	#golepat,patbase(a0)
	move.w	#$0680,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#$30/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
golemove:
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	bcs.b	?end
	cmpi.w	#$20,d0
	bcc.b	?end
	move.w	#$cf,d0
	jsr	bgmset
	clr.b	pltime_f
*	move.b	#$80,playerflag
	move.w	scralim_right,scralim_left
	addq.b	#word,r_no0(a0)
?end:
	rts
golemove2:
	subq.w	#1,goletimer(a0)
	bpl.b	?jump
	move.w	#1*60,goletimer(a0)
	addq.b	#1,mstno(a0)
	cmpi.b	#3,mstno(a0)
	bne.b	?jump
	addq.b	#word,r_no0(a0)
?jump:
	subq.w	#1,goletimer2(a0)
	bpl.b	?jump2
	move.w	#12-1,goletimer2(a0)
	moveq	#0,d0
	move.b	golecnt(a0),d0
	addq.b	#2,golecnt(a0)
	andi.b	#$0e,golecnt(a0)
	lea	golepositbl(pc,d0.w),a2
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#ring_act,actno(a1)
	move.b	#word*3,r_no0(a1)
	move.b	(a2)+,d0
	ext.w	d0
	add.w	xposi(a0),d0
	move.w	d0,xposi(a1)
	move.b	(a2)+,d0
	ext.w	d0
	add.w	yposi(a0),d0
	move.w	d0,yposi(a1)
	move.l	#ringpat,patbase(a1)
	move.w	#$27b2,sproffset(a1)
	move.b	#af_scra,actflg(a1)
	move.b	#2,sprpri(a1)
	move.b	#$10/2,sprhsize(a1)
?worknai:
?jump2:
	rts
golepositbl:
	dc.b	-$18,-$10,$008,$008,-$10,$000,$018,-$08
	dc.b	$000,-$08,$010,$000,-$18,$008,$018,$010	*,-$08,$008

golemove3:
	tst.w	editmode
	bne.w	goleend
	btst.b	#cd_walk,playerwk+cddat
	bne.b	?jump
*	move.w	playerwk+xposi,d0
*	sub.w	xposi(a0),d0
*	bcs.b	?jump
	move.b	#1,plautoflag
	move.w	#$0800,swdata
?jump:
	tst.b	playerwk+actno
	beq.b	?jump2
	move.w	playerwk+xposi,d0
	move.w	scralim_right,d1
	addi.w	#$128,d1
	cmp.w	d1,d0
	bcs.b	goleend
?jump2:
	addq.b	#word,r_no0(a0)
goleset:
	tst.b	actwk17
	bne.b	?jump2
	move.w	scralim_right,scralim_left
	clr.b	plpower_m		************TEST
	clr.b	pltime_f
	move.b	#stclear_act,actwk17
	moveq	#16,d0
	jsr	divdevset2
	move.b	#1,bonus_f
	moveq	#0,d0
	move.b	pltime+1,d0
	mulu	#60,d0
	moveq	#0,d1
	move.b	pltime+2,d1
	add.w	d1,d0
	divu	#15,d0
	moveq	#20,d1
	cmp.w	d1,d0
	bcs.b	?jump
	move.w	d1,d0
?jump:
	add.w	d0,d0
	move.w	timebonustbl(pc,d0.w),timebonus
	move.w	plring,d0
	mulu	#10,d0
	move.w	d0,ringbonus
	move.w	#$8e,d0			; zone clear bgm set
	jsr	soundset		; sound set
?jump2:
goleend:
	rts
timebonustbl:
	dc.w	5000,5000,1000,500,400,400,300,300,200,200,200,200
	dc.w	100,100,100,100,50,50,50,50,0
*	dc.w	5000,1000,500,400,300,300,200,200,100,100,100,100
*	dc.w	50,50,50,50,10,10,10,10,0
golemove4:
	rts
;------------------------------------------------------------------------------
golechg:
	dc.w	golechg0-golechg,golechg1-golechg
	dc.w	golechg2-golechg,golechg3-golechg
golechg0:
	dc.b	16-1	;timer
	dc.b	00,-1
golechg1:
	dc.b	02-1	;timer
	dc.b	00,01,02,03,-1
golechg2:
	dc.b	02-1	;timer
	dc.b	04,01,02,03,-1
golechg3:
	dc.b	16-1	;timer
	dc.b	04,-1

;------------------------------------------------------------------------------
golepat:
	dc.w	golesp0-golepat
	dc.w	golesp1-golepat
	dc.w	golesp2-golepat
	dc.w	golesp3-golepat

	dc.w	golesp4-golepat

golesp0	equ	$
; K01              Ｈサイズ 048 Ｖサイズ 032
	dc.b	$02+1

	dc.b	$f0,$0b,$00,$00,$e8
	dc.b	$f0,$0b,$08,$00,$00
; K05              Ｈサイズ 008 Ｖサイズ 016
	dc.b	$10,$01,$00,$38,$fc

golesp1	equ	$
; K02              Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01+1

	dc.b	$f0,$0f,$00,$0c,$f0
; K05              Ｈサイズ 008 Ｖサイズ 016
	dc.b	$10,$01,$00,$38,$fc

golesp2	equ	$
; K03              Ｈサイズ 008 Ｖサイズ 032
	dc.b	$01+1

	dc.b	$f0,$03,$00,$1c,$fc
; K05              Ｈサイズ 008 Ｖサイズ 016
	dc.b	$10,$01,$08,$38,$fc

golesp3	equ	$
; K02              Ｈサイズ 032 Ｖサイズ 032
	dc.b	$01+1

	dc.b	$f0,$0f,$08,$0c,$f0
; K05              Ｈサイズ 008 Ｖサイズ 016
	dc.b	$10,$01,$08,$38,$fc

golesp4	equ	$
; K04              Ｈサイズ 048 Ｖサイズ 032
	dc.b	$02+1

	dc.b	$f0,$0b,$00,$20,$e8
	dc.b	$f0,$0b,$00,$2c,$00
; K05              Ｈサイズ 008 Ｖサイズ 016
	dc.b	$10,$01,$00,$38,$fc

;------------------------------------------------------------------------------
	end

