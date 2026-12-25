	list off
	include	equ.lib
	include macro.lib
	list on

	.public	pcol,pcole,playdieset,playdamageset		*,scol
	.extern	scoreup,soundset,jumpcolsub,actwkchk

nocolitimer	equ	$30
mutekitimer	equ	$32
speeduptimer	equ	$34

;------------------------------------------------------------------------------
;	player colition
;
pcol:
	nop
	move.w	xposi(a0),d2
	move.w	yposi(a0),d3
	subi.w	#$08,d2
	moveq	#0,d5
	move.b	sprvs(a0),d5
	subq.b	#3,d5
	sub.w	d5,d3
	cmpi.b	#57,patno(a0)		*しゃがみパターン
	bne.b	?jump0
	addi.w	#12,d3
	moveq	#10,d5
?jump0:
*	subi.w	#$10,d3		*$14,d3
	move.w	#$10,d4
*	move.w	#$20,d5		*$28,d5
	add.w	d5,d5
	lea	actwk20,a1
	move.w	#96-1,d6
?loop:
*	tst.b	(a1)			;actno check
*	beq.b	?jump
	tst.b	actflg(a1)
	bpl.b	?jump
	move.b	colino(a1),d0
	bne.b	?jump2
?jump:
	lea	actwide(a1),a1
	dbra	d6,?loop
	moveq	#0,d0
	rts

?colitbl:
	dc.b	$28/2,$28/2			;1: ball
	dc.b	$18/2,$28/2			;2: toge yoko & usa
	dc.b	$28/2,$18/2			;3: toge tate
	dc.b	$08/2,$20/2			;4: toge hashi
	dc.b	$18/2,$24/2			;5: buta & mogura
	dc.b	$20/2,$20/2			;6: kani & item & boss center
	dc.b	$0c/2,$0c/2			;7: bbomb & htama & ring
	dc.b	$30/2,$18/2			;8: hachi
	dc.b	$18/2,$20/2			;9: fish
	dc.b	$20/2,$18/2			;10: fish2
	dc.b	$10/2,$10/2			;11: yfire & fire & bat & sball
	dc.b	$28/2,$20/2			;12: musi & kamere & yado
	dc.b	$28/2,$10/2			;13: kamere
	dc.b	$1c/2,$1c/2			;14: aruma
	dc.b	$30/2,$30/2			;15: boss1
	dc.b	$50/2,$20/2			;16: turi toge
	dc.b	$20/2,$30/2			;17: turi toge
	dc.b	$10/2,$20/2			;18: big ring
	dc.b	$40/2,$e0/2			;19: yogan
	dc.b	$80/2,$40/2			;20: yogan2 & yoganc
	dc.b	$100/2,$40/2			;21: yoganc
	dc.b	$40/2,$40/2			;22: yoganc
	dc.b	$10/2,$10/2			;23: bobin only
	dc.b	$08/2,$08/2			;24: tekyu & brobo tama
	dc.b	$40/2,$10/2			;25: zone4 buranko
	dc.b	$18/2,$18/2			;26: brobo
	dc.b	$10/2,$08/2			;27: yari 0
	dc.b	$30/2,$08/2			;28: yari 1
	dc.b	$50/2,$08/2			;29: yari 2
	dc.b	$08/2,$10/2			;30: yari 3
	dc.b	$08/2,$30/2			;31: yari 4
	dc.b	$08/2,$50/2			;32: yari 5
	dc.b	$08/2,$40/2			;33: bou only
	dc.b	$30/2,$30/2			;34: noko
	dc.b	$18/2,$30/2			;35: fire6
	dc.b	$90/2,$10/2			;36: ele

?jump2:
*colino		equ	$20		;1: collision no
*colicnt	equ	$21		;1: collision counter
	andi.w	#$3f,d0
	add.w	d0,d0
	lea	?colitbl-2(pc,d0.w),a2
	moveq	#0,d1
	move.b	(a2)+,d1
	move.w	xposi(a1),d0
	sub.w	d1,d0
	sub.w	d2,d0
	bcc.b	?jump3
	add.w	d1,d1
	add.w	d1,d0
	bcs.b	?jump4
	bra.w	?jump
?jump3:
	cmp.w	d4,d0
	bhi.w	?jump
?jump4:
	moveq	#0,d1
	move.b	(a2)+,d1
	move.w	yposi(a1),d0
	sub.w	d1,d0
	sub.w	d3,d0
	bcc.b	?jump5
	add.w	d1,d1
	add.w	d0,d1
	bcs.b	?atari
	bra.w	?jump
?jump5:
	cmp.w	d5,d0
	bhi.w	?jump
?atari:
*$00
*エネミー死ぬし　プレイヤーも死ぬ
*$80
*プレイヤーのみ死ぬ
*$40
*アイテム取る
*リング取る
	move.b	colino(a1),d1
	andi.b	#$c0,d1
	beq.w	pcolnomal
	cmpi.b	#$c0,d1
	beq.w	pcolspecial
	tst.b	d1
	bmi.w	pcolplay
pcolitem:
	move.b	colino(a1),d0
	andi.b	#$3f,d0
	cmpi.b	#6,d0
	beq.b	?item
?ring:
	cmpi.w	#90,nocolitimer(a0)	; 1.5 sec
	bcc.w	?ringe
	addq.b	#word,r_no0(a1)
?ringe:
	rts
?item:
	tst.w	yspeed(a0)
	bpl.b	?item2
	move.w	yposi(a0),d0
	subi.w	#$10,d0
	cmp.w	yposi(a1),d0
	bcs.b	?iteme
	neg.w	yspeed(a0)
	move.w	#-$180,yspeed(a1)
	tst.b	r_no1(a1)
	bne.b	?iteme
	addq.b	#word*2,r_no1(a1)
	rts
?item2:
	cmpi.b	#2,mstno(a0)
	bne.b	?iteme
	neg.w	yspeed(a0)
	addq.b	#word,r_no0(a1)
?iteme:
	rts

pcolnomal:
	tst.b	plpower_m		*player power muteki
	bne.b	?jump
	cmpi.b	#2,mstno(a0)
	bne.w	pcolplay
?jump:
	tst.b	colicnt(a1)
	beq.b	?jump0
	neg.w	xspeed(a0)
	neg.w	yspeed(a0)
	asr.w	xspeed(a0)
	asr.w	yspeed(a0)
	move.b	#0,colino(a1)
	subq.b	#1,colicnt(a1)
	bne.b	?jump4
	bset.b	#cd_die,cddat(a1)
?jump4:
	rts
?jump0:
	bset.b	#cd_die,cddat(a1)
	moveq	#0,d0
	move.w	emyscorecnt,d0
	addq.w	#2,emyscorecnt
	cmpi.w	#6,d0
	bcs.b	?jump5
	moveq	#6,d0
?jump5:
	move.w	d0,$3e(a1)
	move.w	escoretbl(pc,d0.w),d0
	cmpi.w	#16*2,emyscorecnt
	bcs.b	?jump6
	move.w	#10000/10,d0
	move.w	#10,$3e(a1)
?jump6:
*	moveq	#100/10,d0
	bsr.w	scoreup
	move.b	#yarare_act,actno(a1)
	move.b	#$00,r_no0(a1)
?jump3:
	tst.w	yspeed(a0)
	bmi.b	?jump1
	move.w	yposi(a0),d0
	cmp.w	yposi(a1),d0
	bcc.b	?jump2
	neg.w	yspeed(a0)
	rts
?jump1:
	addi.w	#$100,yspeed(a0)
	rts
?jump2:
	subi.w	#$100,yspeed(a0)
	rts
escoretbl:
	dc.w	100/10,200/10,500/10,1000/10
pcolplay2:
	bset.b	#cd_die,cddat(a1)
pcolplay:
	tst.b	plpower_m		*player power muteki
	beq.b	pcole
pcolend:
	moveq	#-1,d0
	rts
pcole:
	nop
	tst.w	nocolitimer(a0)
	bne.b	pcolend
	movea.l	a1,a2
playdamageset:
	tst.b	plpower_b
	bne.b	?damage
	tst.w	plring
	beq.w	?die
	jsr	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#flyring_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
?worknai:
?damage:
	move.b	#0,plpower_b
	move.b	#word*2,r_no0(a0)
	bsr.w	jumpcolsub
	bset.b	#cd_jump,cddat(a0)
	move.w	#-$400,yspeed(a0)	*-$440
	move.w	#-$200,xspeed(a0)	*-$200
	btst.b	#cd_water,cddat(a0)
	beq.b	?jump0
	move.w	#-$200,yspeed(a0)	*-$440
	move.w	#-$100,xspeed(a0)	*-$200
?jump0:
	move.w	xposi(a0),d0
	cmp.w	xposi(a2),d0
	bcs.b	?jump
	neg.w	xspeed(a0)
?jump:
*	move.w	yposi(a0),d0
*	cmp.w	yposi(a2),d0
*	bcs.b	?jump1
*	neg.w	yspeed(a0)
*?jump1:
	move.w	#00000,mspeed(a0)
	move.b	#26,mstno(a0)
*	move.w	#10*60,nocolitimer(a0)		;*** no dummy ***
	move.w	#2*60,nocolitimer(a0)
	move.w	#$a3,d0
	cmpi.b	#toge_act,(a2)	*actno(a2)
	bne.b	?jump2
	cmpi.b	#yari_act,(a2)	*actno(a2)
	bne.b	?jump2
	move.w	#$a6,d0
?jump2:
	jsr	soundset
?end:
	moveq	#-1,d0
	rts
?die:
	tst.w	debugflag
	bne.w	?damage
playdieset:
	tst.w	editmode
	bne.b	?end
	move.b	#0,plpower_m
	move.b	#word*3,r_no0(a0)
	bsr.w	jumpcolsub
	bset.b	#cd_jump,cddat(a0)
	move.w	#-$700,yspeed(a0)
	move.w	#00000,xspeed(a0)
	move.w	#00000,mspeed(a0)
	move.w	yposi(a0),$38(a0)	;yposi_m
	move.b	#24,mstno(a0)
	bset.b	#7,sproffset(a0)
	move.w	#$a3,d0
	cmpi.b	#toge_act,(a2)	*actno(a2)
	bne.b	?jump2
	move.w	#$a6,d0
?jump2:
	jsr	soundset
?end:
	moveq	#-1,d0
	rts
pcolspecial:
	move.b	colino(a1),d1
	andi.b	#$3f,d1
	cmpi.b	#11,d1
	beq.b	?imo
	cmpi.b	#12,d1
	beq.b	?yado
	cmpi.b	#23,d1
	beq.b	?bobin
	cmpi.b	#33,d1
	beq.b	?bou
	rts
?imo:
	bra.w	pcolplay2
?yado:
	sub.w	d0,d5
	cmpi.w	#08,d5
	bcc.b	?yado4
	move.w	xposi(a1),d0
	subq.w	#4,d0
	btst.b	#cd_right,cddat(a1)
	beq.b	?yado1
	subi.w	#$14-4,d0
?yado1:
	sub.w	d2,d0
	bcc.b	?yado2
	addi.w	#$18,d0
	bcs.b	?yado3
	bra.b	?yado4
?yado2:
	cmp.w	d4,d0
	bhi.b	?yado4
?yado3:
	bra.w	pcolplay
?yado4:
	bra.w	pcolnomal

?bobin:
?bou:
	addq.b	#1,colicnt(a1)
	rts

	end
