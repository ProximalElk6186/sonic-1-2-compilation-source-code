	list off
	include	equ.lib
	include macro.lib
	list on

	.public	haguruma,hagurumapat
	.extern	frameout,frameout2,speedset2,sinset
	.extern	actionsub,actwkchk

yposi_m		equ	$30
xposi_m		equ	$32
length		equ	$34
dirspeed	equ	$36
colisize	equ	$38
hagurumaflag	equ	$3a

fcolflag	equ	$38		;1: foot colition flag
falltimer	equ	$3e		;2: fall timer

*	globals	on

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
	addq.b	#word,r_no0(a0)
	move.l	#hagurumapat,patbase(a0)
	move.w	#$c344,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#$10/2,sprhsize(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.b	#$18,length(a0)
	move.b	#$48,colisize(a0)
	move.b	userflag(a0),d1
	andi.b	#$0f,d1
	beq.b	?jump
	move.b	#$10,length(a0)
	move.b	#$38,colisize(a0)
?jump:
	move.b	userflag(a0),d1
	andi.b	#$f0,d1
	ext.w	d1
	asl.w	#3,d1
	move.w	d1,dirspeed(a0)
	move.b	cddat(a0),d0
	ror.b	#2,d0
	andi.b	#$c0,d0
	move.b	d0,direc(a0)
hagurumamove:
	bsr.w	hagurumasub
	bsr.w	hagurumaposiset
	bra.w	hagurumafoutchk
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
	rts

hagurumafoutchk:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.b	?frameout
	jmp	actionsub
?frameout:
	jmp	frameout
;------------------------------------------------------------------------------
	comment				@
hagurumaposi:
	dc.b	$00,$18,$01,$17,$02,$17,$03,$17,$04,$17,$05,$17,$06,$16,$08,$16
	dc.b	$09,$16,$0A,$15,$0B,$15,$0C,$14,$0D,$13,$0E,$13,$0F,$12,$10,$11
	dc.b	$10,$10,$11,$10,$12,$0F,$13,$0E,$13,$0D,$14,$0C,$15,$0B,$15,$0A
	dc.b	$16,$09,$16,$08,$16,$06,$17,$05,$17,$04,$17,$03,$17,$02,$17,$01
	dc.b	$18,$00,$17,$FE,$17,$FD,$17,$FC,$17,$FB,$17,$FA,$16,$F9,$16,$F7
	dc.b	$16,$F6,$15,$F5,$15,$F4,$14,$F3,$13,$F2,$13,$F1,$12,$F0,$11,$EF
	dc.b	$10,$EF,$10,$EE,$0F,$ED,$0E,$EC,$0D,$EC,$0C,$EB,$0B,$EA,$0A,$EA
	dc.b	$09,$E9,$08,$E9,$06,$E9,$05,$E8,$04,$E8,$03,$E8,$02,$E8,$01,$E8
	dc.b	$00,$E8,$FE,$E8,$FD,$E8,$FC,$E8,$FB,$E8,$FA,$E8,$F9,$E9,$F7,$E9
	dc.b	$F6,$E9,$F5,$EA,$F4,$EA,$F3,$EB,$F2,$EC,$F1,$EC,$F0,$ED,$EF,$EE
	dc.b	$EF,$EF,$EE,$EF,$ED,$F0,$EC,$F1,$EC,$F2,$EB,$F3,$EA,$F4,$EA,$F5
	dc.b	$E9,$F6,$E9,$F7,$E9,$F9,$E8,$FA,$E8,$FB,$E8,$FC,$E8,$FD,$E8,$FE
	dc.b	$E8,$00,$E8,$01,$E8,$02,$E8,$03,$E8,$04,$E8,$05,$E9,$06,$E9,$08
	dc.b	$E9,$09,$EA,$0A,$EA,$0B,$EB,$0C,$EC,$0D,$EC,$0E,$ED,$0F,$EE,$10
	dc.b	$EF,$10,$EF,$11,$F0,$12,$F1,$13,$F2,$13,$F3,$14,$F4,$15,$F5,$15
	dc.b	$F6,$16,$F7,$16,$F9,$16,$FA,$17,$FB,$17,$FC,$17,$FD,$17,$FE,$17
					@
;------------------------------------------------------------------------------
hagurumapat:
	dc.w	hagurumasp0-hagurumapat

hagurumasp0	equ	$
; KAGE             Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$00,$f8

;------------------------------------------------------------------------------
	end
