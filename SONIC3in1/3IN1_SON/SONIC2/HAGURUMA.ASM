;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	haguruma,hagurumapat
	xref	frameout,frameout2,speedset2,sinset
	xref	actionsub,actwkchk2,dualmodesub2,atariridesub

yposi_m		equ	$30
xposi_m		equ	$32
hagurumano	equ	$34
hagurumacnt	equ	$36

fcolflag	equ	$38		;1: foot colition flag

;------------------------------------------------------------------------------
haguruma:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	haguruma_move_tbl(pc,d0.w),d1
	jmp	haguruma_move_tbl(pc,d1.w)
haguruma_move_tbl:
	dc.w	hagurumainit-haguruma_move_tbl
	dc.w	hagurumamove-haguruma_move_tbl
hagurumainit:
	moveq	#8-1,d1
	moveq	#0,d4
	lea	hagurumapositbl,a2
	movea.l	a0,a1
	move.w	xposi(a0),d2
	move.w	yposi(a0),d3
	bset.b	#7,cddat(a0)
	bra.b	?jump
?loop:
	jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
?jump:
	move.b	actno(a0),actno(a1)
	addq.b	#word,r_no0(a1)
	move.l	#hagurumapat,patbase(a1)
	move.w	#$6378,sproffset(a1)
	jsr	dualmodesub2	;@@@	bsr.w	dualmodesub2
	move.b	#af_scra,actflg(a1)
	move.b	#4,sprpri(a1)
	move.b	#$20/2,sprhsize(a1)
	move.w	d2,xposi_m(a1)
	move.w	d3,yposi_m(a1)
	move.b	(a2)+,d0
	ext.w	d0
	add.w	d2,d0
	move.w	d0,xposi(a1)
	move.b	(a2)+,d0
	ext.w	d0
	add.w	d3,d0
	move.w	d0,yposi(a1)
	move.b	(a2)+,patno(a1)
	move.w	d4,hagurumano(a1)
	addq.w	#3,d4
	move.b	cddat(a0),cddat(a1)
?worknai:
	dbra	d1,?loop
hagurumamove:
	move.w	xposi(a0),-(sp)
	move.b	gametimer+1,d0
	move.b	d0,d1
	andi.w	#$0f,d0
	bne.b	?jump

	move.w	hagurumacnt(a0),d1
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump0
	subi.w	#24,d1
	bcc.b	?jump1
	moveq	#24*3,d1
	subq.w	#3,hagurumano(a0)
	bcc.b	?jump1
	move.w	#7*3,hagurumano(a0)
	bra.b	?jump1
?jump0:
	addi.w	#24,d1
	cmpi.w	#24*4,d1
	bcs.b	?jump1
	moveq	#0,d1
	addq.w	#3,hagurumano(a0)
	cmpi.w	#8*3,hagurumano(a0)
	bcs.b	?jump1
	move.w	#0,hagurumano(a0)
?jump1:
	move.w	d1,hagurumacnt(a0)
	add.w	hagurumano(a0),d1
	lea	hagurumapositbl(pc,d1.w),a1
	move.b	(a1)+,d0
	ext.w	d0
	add.w	xposi_m(a0),d0
	move.w	d0,xposi(a0)
	move.b	(a1)+,d0
	ext.w	d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
	move.b	(a1)+,patno(a0)
?jump:
*	move.w	#$20/2,d1
*	move.w	#$18/2,d2
*	move.w	#$11,d3

	move.b	patno(a0),d0
	add.w	d0,d0
	andi.w	#$1e,d0
	moveq	#0,d1
	moveq	#0,d2
	move.b	hagurumasizetbl(pc,d0.w),d1
	move.b	hagurumasizetbl+1(pc,d0.w),d2
	move.w	d2,d3
	move.w	(sp)+,d4
	jsr	atariridesub	;@@@	bsr.w	atariridesub
hagurumafoutchk:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.b	?frameout
	jmp	actionsub
?frameout:
	jmp	frameout
hagurumasizetbl:
	dc.b	$20/2,$20/2,$20/2,$20/2,$20/2,$20/2,$20/2,$20/2
	dc.b	$20/2,$20/2,$20/2,$20/2,$20/2,$20/2,$20/2,$18/2
	dc.b	$20/2,$10/2,$20/2,$18/2,$20/2,$20/2,$20/2,$20/2
	dc.b	$20/2,$20/2,$20/2,$20/2,$20/2,$20/2,$20/2,$20/2

;------------------------------------------------------------------------------
hagurumapositbl:
	dc.b	$00,$b8,00,$32,$ce,04,$48,$00,08,$32,$32,12
	dc.b	$00,$48,16,$ce,$32,20,$b8,$00,24,$ce,$ce,28

	dc.b	$0d,$b8,01,$3f,$da,05,$48,$0c,09,$27,$3c,13
	dc.b	$f3,$48,17,$c1,$26,21,$b8,$f4,25,$d9,$c4,29

	dc.b	$19,$bc,02,$46,$e9,06,$46,$17,10,$19,$44,14
	dc.b	$e7,$44,18,$ba,$17,22,$ba,$e9,26,$e7,$bc,30

	dc.b	$27,$c4,03,$48,$f4,07,$3f,$26,11,$0d,$48,15
	dc.b	$d9,$3c,19,$b8,$0c,23,$c1,$da,27,$f3,$b8,31

;------------------------------------------------------------------------------
hagurumapat:
	dc.w	hagurumasp00-hagurumapat
	dc.w	hagurumasp01-hagurumapat
	dc.w	hagurumasp02-hagurumapat
	dc.w	hagurumasp03-hagurumapat
	dc.w	hagurumasp04-hagurumapat
	dc.w	hagurumasp05-hagurumapat
	dc.w	hagurumasp06-hagurumapat
	dc.w	hagurumasp07-hagurumapat
	dc.w	hagurumasp08-hagurumapat
	dc.w	hagurumasp09-hagurumapat

	dc.w	hagurumasp10-hagurumapat
	dc.w	hagurumasp11-hagurumapat
	dc.w	hagurumasp12-hagurumapat
	dc.w	hagurumasp13-hagurumapat
	dc.w	hagurumasp14-hagurumapat
	dc.w	hagurumasp15-hagurumapat
	dc.w	hagurumasp16-hagurumapat
	dc.w	hagurumasp17-hagurumapat
	dc.w	hagurumasp18-hagurumapat
	dc.w	hagurumasp19-hagurumapat

	dc.w	hagurumasp20-hagurumapat
	dc.w	hagurumasp21-hagurumapat
	dc.w	hagurumasp22-hagurumapat
	dc.w	hagurumasp23-hagurumapat
	dc.w	hagurumasp24-hagurumapat
	dc.w	hagurumasp25-hagurumapat
	dc.w	hagurumasp26-hagurumapat
	dc.w	hagurumasp27-hagurumapat
	dc.w	hagurumasp28-hagurumapat
	dc.w	hagurumasp29-hagurumapat

	dc.w	hagurumasp30-hagurumapat
	dc.w	hagurumasp31-hagurumapat

hagurumasp00:
; T1               Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$07,$0000,$f0
	spno	$f0,$07,$0800,$00

hagurumasp01:
; T2               Hsize 024 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0b,$0808,$f4

hagurumasp02:
; T3               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0814,$f0

hagurumasp03:
; T4               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0824,$f0

hagurumasp04:
; T5               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0834,$f0

hagurumasp05:
; T6               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0844,$f0

hagurumasp06:
; T7               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0854,$f0

hagurumasp07:
; T8               Hsize 032 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0e,$0864,$f0

hagurumasp08:
; T9               Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$0d,$0870,$f0
	spno	$00,$0d,$1870,$f0

hagurumasp09:
; T8               Hsize 032 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0e,$1864,$f0

hagurumasp10:
; T7               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$1854,$f0

hagurumasp11:
; T6               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$1844,$f0

hagurumasp12:
; T5               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$1834,$f0

hagurumasp13:
; T4               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$1824,$f0

hagurumasp14:
; T3               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$1814,$f0

hagurumasp15:
; T2               Hsize 024 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0b,$1808,$f4

hagurumasp16:
; T1               Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$07,$1000,$f0
	spno	$f0,$07,$1800,$00

hagurumasp17:
; T2               Hsize 024 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0b,$1008,$f4

hagurumasp18:
; T3               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$1014,$f0

hagurumasp19:
; T4               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$1024,$f0

hagurumasp20:
; T5               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$1034,$f0

hagurumasp21:
; T6               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$1044,$f0

hagurumasp22:
; T7               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$1054,$f0

hagurumasp23:
; T8               Hsize 032 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0e,$1064,$f0

hagurumasp24:
; T9               Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$0d,$0070,$f0
	spno	$00,$0d,$1070,$f0

hagurumasp25:
; T8               Hsize 032 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0e,$0064,$f0

hagurumasp26:
; T7               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0054,$f0

hagurumasp27:
; T6               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0044,$f0

hagurumasp28:
; T5               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0034,$f0

hagurumasp29:
; T4               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0024,$f0

hagurumasp30:
; T3               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0014,$f0

hagurumasp31:
; T2               Hsize 024 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0b,$0008,$f4

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end


	ifnz	0
	move.b	#$48,length(a0)

	move.b	userflag(a0),d1
	andi.b	#$f0,d1
	ext.w	d1
	asl.w	#3,d1
	move.w	d1,dirspeed(a0)
	move.b	cddat(a0),d0
	ror.b	#2,d0
	andi.b	#$c0,d0
	move.b	d0,direc(a0)
	endif


	bsr.w	hagurumasub

hagurumasub:
*$730-$6ed=$043
	moveq	#0,d2
	move.b	colisize(a0),d2
	move.w	d2,d3
	add.w	d3,d3
	lea	playerwk,a1
	move.w	xposi(a1),d0
	sub.w	xposi_m(a0),d0
	add.w	d2,d0
	cmp.w	d3,d0
	bcc.b	?end
	move.w	yposi(a1),d1
	sub.w	yposi_m(a0),d1
	add.w	d2,d1
	cmp.w	d3,d1
	bcc.b	?end
	btst.b	#cd_walk,cddat(a1)
	beq.b	?jump0
	clr.b	hagurumaflag(a0)
	rts
?end:
	tst.b	hagurumaflag(a0)
	beq.b	?end2
	clr.b	fcolflag(a1)
	clr.b	hagurumaflag(a0)
?end2:
	rts
?jump0:
	tst.b	hagurumaflag(a0)
	bne.b	?jump1
	move.b	#1,hagurumaflag(a0)
	btst.b	#cd_ball,cddat(a1)
	bne.b	?jump
	clr.b	mstno(a1)
?jump:
	bclr.b	#cd_push,cddat(a1)
	move.b	#1,mstno+1(a1)
	move.b	#1,fcolflag(a1)
?jump1:
	move.w	mspeed(a1),d0
	tst.w	dirspeed(a0)
	bpl.b	?jump4
*	btst.b	#cd_right,cddat(a0)
*	beq.b	?jump4
	cmpi.w	#-$400,d0
	ble.b	?jump2
	move.w	#-$400,mspeed(a1)
	rts
?jump2:
	cmpi.w	#-$f00,d0
	bge.b	?jump3
	move.w	#-$f00,mspeed(a1)
?jump3:
	rts
?jump4:
	cmpi.w	#$400,d0
	bge.b	?jump5
	move.w	#$400,mspeed(a1)
	rts
?jump5:
	cmpi.w	#$f00,d0
	ble.b	?jump6
	move.w	#$f00,mspeed(a1)
?jump6:
	rts



hagurumaposiset:
	move.w	dirspeed(a0),d0
	add.w	d0,direc(a0)
	move.b	direc(a0),d0
	move.b	d0,d1
	andi.b	#07,d1
	bne.b	?end

	jsr	sinset
	move.w	yposi_m(a0),d2
	move.w	xposi_m(a0),d3
	moveq	#0,d4
	move.b	length(a0),d4
	lsl.w	#8,d4
	move.l	d4,d5
	muls	d0,d4
	swap	d4
	muls	d1,d5
	swap	d5
	add.w	d2,d4
	add.w	d3,d5
	move.w	d4,yposi(a0)
	move.w	d5,xposi(a0)

	move.b	direc(a0),d0
	addq.w	#4,d0
	lsr.w	#3,d0
	andi.w	#31,d0
	move.b	d0,patno(a0)
?end:
	rts
