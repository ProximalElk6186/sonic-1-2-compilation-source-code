;;;	addsym
;;;	nolist
	include	equ.lib
	include macro.lib
;;;	list

	xdef	pcol,pcole,playdieset,playdamageset,pcolplay		*,scol
	xref	scoreups,soundset,jumpcolsub,actwkchk,ringcolchk,bampercolchk

nocolitimer	equ	$30
mutekitimer	equ	$32
speeduptimer	equ	$34
colicnt_ms	equ	$32		; Bill Mod

plpower		equ	$2b		;1: player power

plpower_bb	equ	0		; player power baria
plpower_mb	equ	1		; player power muteki
plpower_sb	equ	2		; player power speedup
plpower_ab	equ	3		; player power akuarangu
;------------------------------------------------------------------------------
;	player colition
;
pcol:
	nop
	jsr	ringcolchk	;@@@	bsr.w	ringcolchk
	cmpi.b	#$0c,stageno
	bne.b	?jumpc
	jsr	bampercolchk	;@@@	bsr.w	bampercolchk
?jumpc:
	tst.b	bossstart
	bne.w	bossmode
	move.w	xposi(a0),d2
	move.w	yposi(a0),d3
	subi.w	#$08,d2
	moveq	#0,d5
	move.b	sprvs(a0),d5
	subq.b	#3,d5
	sub.w	d5,d3
	cmpi.b	#77,patno(a0)
	bne.b	?jump0
	addi.w	#12,d3
	moveq	#10,d5
?jump0:
*	subi.w	#$10,d3		*$14,d3
	move.w	#$10,d4
*	move.w	#$20,d5		*$28,d5
	add.w	d5,d5
	lea	actwk10,a1
	move.w	#96-1+16,d6
?loop:
*	tst.b	(a1)			;actno check
*	beq.b	?jump
*	tst.b	actflg(a1)
*	bpl.b	?jump
	move.b	colino(a1),d0
	bne.w	?jump2
?jump:
	lea	actwide(a1),a1
	dbra	d6,?loop
	moveq	#0,d0
	rts
?jump2:
	andi.w	#$3f,d0
	add.w	d0,d0
	lea	colitbl-2(pc,d0.w),a2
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
	add.w	d1,d0
	bcs.w	pcolatari
	bra.w	?jump
?jump5:
	cmp.w	d5,d0
	bhi.w	?jump
	bra.w	pcolatari

	dc.b	$08/2,$08/2			;0: dummy
colitbl:
	dc.b	$28/2,$28/2			;1: ball
	dc.b	$18/2,$28/2			;2: toge yoko & usa
	dc.b	$28/2,$18/2			;3: toge tate
	dc.b	$08/2,$20/2			;4: toge hashi
	dc.b	$18/2,$24/2			;5: buta & mogura
	dc.b	$20/2,$20/2			;6: kani & item & boss center
	dc.b	$0c/2,$0c/2			;7: bbomb & htama & ring
	dc.b	$30/2,$18/2			;8: hachi
	dc.b	$18/2,$20/2			;9: fish
	dc.b	$20/2,$10/2			;10: bamper only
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
	dc.b	$18/2,$18/2			;26: brobo & tekyu
	dc.b	$10/2,$08/2			;27: yari 0
	dc.b	$30/2,$08/2			;28: yari 1
	dc.b	$50/2,$08/2			;29: yari 2
	dc.b	$08/2,$10/2			;30: yari 3
	dc.b	$08/2,$30/2			;31: yari 4
	dc.b	$08/2,$50/2			;32: yari 5
	dc.b	$08/2,$20/2			;33: bou only
	dc.b	$30/2,$30/2			;34: noko
	dc.b	$18/2,$30/2			;35: fire6
	dc.b	$90/2,$10/2			;36: ele
	dc.b	$30/2,$50/2			;37: spikring
	dc.b	$20/2,$08/2			;38: spike of spikeblk & steam
	dc.b	$40/2,$04/2			;39: buranko (zone0b)
*** yama ************************************************************************
	dc.b	$08/2,$80/2			;40: PROPERA (ZONE10)
	dc.b	$30/2,$100/2			;41: FIRE (ZONE10)
	dc.b	$40/2,$20/2			;42: DAI (ZONE10)
	dc.b	$20/2,$40/2			;43: LASER (ZONE10)
	dc.b	$20/2,$60/2			;44: LASER (ZONE10)
	dc.b	$20/2,$80/2			;45: LASER (ZONE10)
	dc.b	$20/2,$a0/2			;46: LASER (ZONE10)
*********************************************************************************
	dc.b	$20/2,$04/2			;47: oil ocean boss laser
	dc.b	$20/2,$02/2			;48: arrow boss zone0f
	dc.b	$04/2,$10/2			;49: deadly rock in dust hill
*** shimada Sep 19th ************************************************************
	dc.b	$40/2,$38/2			;50: hill top boss


bossmode:
	lea	colitbl-2(pc),a3
	move.w	xposi(a0),d2
	move.w	yposi(a0),d3
	subi.w	#$08,d2
	moveq	#0,d5
	move.b	sprvs(a0),d5
	subq.b	#3,d5
	sub.w	d5,d3
	cmpi.b	#77,patno(a0)		*しゃがみパターン
	bne.b	?jump0
	addi.w	#12,d3
	moveq	#10,d5
?jump0:
*	subi.w	#$10,d3		*$14,d3
	move.w	#$10,d4
*	move.w	#$20,d5		*$28,d5
	add.w	d5,d5
	lea	actwk10,a1
	move.w	#96-1+16,d6
bossmodeloop:
*	tst.b	(a1)			;actno check
*	beq.b	?jump
*	tst.b	actflg(a1)
*	bpl.b	?jump
	move.b	colino(a1),d0
	bne.b	bcolchk
bossmodeend:
	lea	actwide(a1),a1
	dbra	d6,bossmodeloop
	moveq	#0,d0
	rts
bcolchk:
	bsr.w	bosscolchk
?jump2:
	andi.w	#$3f,d0
	beq.s	bossmodeend		; bill mod
	add.w	d0,d0
	lea	(a3,d0.w),a2
	moveq	#0,d1
	move.b	(a2)+,d1
	move.w	xposi(a1),d0
	sub.w	d1,d0
	sub.w	d2,d0
	bcc.b	?jump3
	add.w	d1,d1
	add.w	d1,d0
	bcs.b	?jump4
	bra.b	bossmodeend
?jump3:
	cmp.w	d4,d0
	bhi.b	bossmodeend
?jump4:
	moveq	#0,d1
	move.b	(a2)+,d1
	move.w	yposi(a1),d0
	sub.w	d1,d0
	sub.w	d3,d0
	bcc.b	?jump5
	add.w	d1,d1
	add.w	d1,d0
	bcs.b	pcolatari
	bra.b	bossmodeend
?jump5:
	cmp.w	d5,d0
	bhi.b	bossmodeend
*	bra.w	pcolatari

pcolatari:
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
	move.w	playerwk+nocolitimer,d0
	tst.w	dualmode		; dual mode check
	beq.b	?ring2
	move.w	nocolitimer(a0),d0
?ring2:
	cmpi.w	#90,d0			; 1?5 sec
	bcc.w	?ringe
	move.b	#word*2,r_no0(a1)
	move.w	a0,$3e(a1)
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
	move.b	#word*2,r_no1(a1)
	rts
?item2:
	cmpa.w	#playerwk.and.$ffff,a0	;@@@	cmpa.w	#playerwk,a0
	beq.b	?item3
	tst.w	dualmode		; dual mode check
	beq.b	?iteme
?item3:
	cmpi.b	#2,mstno(a0)
	bne.b	?iteme
	neg.w	yspeed(a0)
	move.b	#word*2,r_no0(a1)
	move.w	a0,$3e(a1)
?iteme:
	rts

pcolnomal:
	btst.b	#plpower_mb,plpower(a0)	*player power muteki
	bne.b	?jump
	cmpi.b	#9,mstno(a0)
	beq.b	?jump
	cmpi.b	#2,mstno(a0)
	bne.w	pcolplay
?jump:
	btst	#af_manyspr,actflg(a1)		; Bill Mod
	beq.s	?norm
	tst.b	colicnt_ms(a1)
	beq.s	?done
	neg.w	xspeed(a0)
	neg.w	yspeed(a0)
*	cmp.b	#3,bossstart
*	beq.s	?skip
*	asr.w	xspeed(a0)
*	asr.w	yspeed(a0)
?skip
	move.b	#0,colino(a1)
	subq.b	#1,colicnt_ms(a1)
?done
	rts	
?norm						; End Bill Mod
	tst.b	colicnt(a1)
	beq.b	?jump0
	neg.w	xspeed(a0)
	neg.w	yspeed(a0)
*	asr.w	xspeed(a0)
*	asr.w	yspeed(a0)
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
	movea.w	a0,a3			;scoreups use
	bsr.w	scoreups
	move.b	#bakuhatu_act,actno(a1)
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
	btst.b	#plpower_mb,plpower(a0)	*player power muteki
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
	move.w	plring,d0
	cmpa.w	#playerwk.and.$ffff,a0	;@@@	cmpa.w	#playerwk,a0
	beq.b	?1p
	tst.w	dualmode		; dual mode check
	beq.b	?jumpd
	move.w	pl2ring,d0
?1p:
	btst.b	#plpower_bb,plpower(a0)	*player power baria
	bne.b	?damage

	tst.w	d0			;plring
	beq.w	?die
	jsr	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#flyring_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.w	a0,$3e(a1)
?worknai:
?damage:
	bclr.b	#plpower_bb,plpower(a0)	*player power baria
?jumpd:
	move.b	#word*2,r_no0(a0)
	jsr	jumpcolsub	;@@@	bsr.w	jumpcolsub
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
*	cmpi.b	#yari_act,(a2)	*actno(a2)
*	bne.b	?jump2
	move.w	#$a6,d0
?jump2:
	jsr	soundset
?end:
	moveq	#-1,d0
	rts
?die:
*	tst.w	debugflag
*	bne.w	?damage
playdieset:
	tst.w	editmode
	bne.b	?end
	clr.b	plpower(a0)		*player power clear
	move.b	#word*3,r_no0(a0)
	jsr	jumpcolsub	;@@@	bsr.w	jumpcolsub
	bset.b	#cd_jump,cddat(a0)
	move.w	#-$700,yspeed(a0)
	move.w	#00000,xspeed(a0)
	move.w	#00000,mspeed(a0)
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
	cmpi.b	#06,d1
	beq.b	?rollc
	cmpi.b	#07,d1			; bill mod
	beq.w	?billmod		; bill mod
	cmpi.b	#11,d1
	beq.b	?imo
	cmpi.b	#10,d1
	beq.b	?bamper
	cmpi.b	#12,d1
	beq.b	?yado
	cmpi.b	#20,d1
	beq.b	?leaf
	cmpi.b	#21,d1
	beq.b	?leaf
	cmpi.b	#22,d1
	beq.b	?leaf
	cmpi.b	#23,d1
	beq.b	?bobin
	cmpi.b	#24,d1
	beq.b	?savestar
	cmpi.b	#26,d1			; bill mod
	beq.b	?billmod2		; bill mod
	cmpi.b	#33,d1
	beq.b	?bou
*	cmpi.b	#40,d1
*	beq.b	?tuta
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

?savestar:
?bamper:
?rollc:
?leaf:
?bobin:
	move.w	a0,d1
	subi.w	#playerwk&$ffff,d1
	beq.b	?bobin2
	addq.b	#1,colicnt(a1)
?bobin2:
	addq.b	#1,colicnt(a1)
	rts
?bou:
	addq.b	#1,colicnt(a1)
	rts
?billmod
	move.b	#2,colicnt(a1)
	bra.w	pcolnomal
?billmod2
	move.b	#-1,colicnt(a1)
	bra.w	pcolnomal

;------------------------------------------------------------------------------
; Boss Collision		Boss Collision			Boss Collision
;------------------------------------------------------------------------------
variable1	equ	$38		;1

bosscolchk
	cmp.b	#$f,d0
	bne.s	?done
	moveq	#0,d0
	move.b	bossstart,d0
	beq.s	?done
	subq	#1,d0

	add.w	d0,d0
	move.w	bosscoltable(pc,d0.w),d0
	jmp	bosscoltable(pc,d0.w)
?done
	rts

bosscoltable:
	dc.w	boss1colchk-bosscoltable
	dc.w	boss2colchk-bosscoltable
	dc.w	boss3colchk-bosscoltable
	dc.w	boss4colchk-bosscoltable
	dc.w	boss5colchk-bosscoltable
	dc.w	boss6colchk-bosscoltable
	dc.w	boss7colchk-bosscoltable
	dc.w	boss8colchk-bosscoltable
	dc.w	boss9colchk-bosscoltable

;-------------------------------------------------------------------------------
boss1colchk:
;-------------------------------------------------------------------------------
boss2colchk:
	move.b	colino(a1),d0
boss9colchk:
	rts
;-------------------------------------------------------------------------------

boss3colchk:
	tst.b	bossstate
	bne.s	boss31chk
	; ship only
boss30chk:
	rts
	; ship fireing
boss31chk:
	move.w	d7,-(sp)
	moveq	#0,d1
	move.b	sprpositbl+5(a1),d1		; the patno
	subq.b	#2,d1
	cmp.b	#7,d1
	bgt.s	?done
	move.w	d1,d7
	add.w	d7,d7
	move.w	xposi(a1),d0
	btst	#af_lrrev,actflg(a1)
	beq.s	?left
	add.w	xtable(pc,d7.w),d0
	bra.s	?join
?left
	sub.w	xtable(pc,d7.w),d0
?join
	move.b	boss31colitable(pc,d1.w),d1
	or.l	#$40000,d1
	move.w	yposi(a1),d7
	sub.w	#28,d7
	bsr	colisub
?done	
	move.w	(sp)+,d7
	move.b	colino(a1),d0
	rts
xtable:
	dc.w	28,32,40,52,60,68,96,112
boss31colitable:
	dc.b	4,4,8,12,20,28,36,8
	
;-------------------------------------------------------------------------------
boss4colchk:
	move.w	d7,-(sp)
	move.w	xposi(a1),d0
	move.w	yposi(a1),d7
	tst.b	bossstate
	beq.s	?exit
	add.w	#4,d7
	sub.w	#80,d0	
	btst	#af_lrrev,actflg(a1)
	beq.s	?ok
	add.w	#160,d0
?ok	move.l	#$140010,d1
	bsr	colisub		
?exit:
	move.w	(sp)+,d7
	move.b	colino(a1),d0
	rts

;	move.w	d7,-(sp)
;;	bsr	afbsub
;	move.w	xposi(a1),d0
;	move.w	yposi(a1),d7
;
;	cmp.b	#1,bossstate
;	bgt.s	boss4colchk2
;	beq.s	boss4colchk1
;boss4colchk0:
;	sub.w	#16,d7
;	sub.w	#72,d0
;	btst	#af_lrrev,actflg(a1)
;	beq.s	?ok
;	add.w	#144,d0
;?ok	move.l	#$80008,d1
;	bsr	colisub		
;	move.w	(sp)+,d7
;	move.b	colino(a1),d0
;	rts
;boss4colchk1:
;	sub.w	#12,d7
;	sub.w	#76,d0
;	btst	#af_lrrev,actflg(a1)
;	beq.s	?ok
;	add.w	#152,d0
;?ok	move.l	#$140010,d1
;	bsr	colisub		
;	move.w	(sp)+,d7
;	move.b	colino(a1),d0
;	rts
;boss4colchk2:
;	add.w	#4,d7
;	sub.w	#80,d0	
;	btst	#af_lrrev,actflg(a1)
;	beq.s	?ok
;	add.w	#160,d0
;?ok	move.l	#$140010,d1
;	bsr	colisub		
;	move.w	(sp)+,d7
;	move.b	colino(a1),d0
;	rts

;;afbsub:
;;	move.w	#0,a5
;;	move.w	#16,a4
;;?loop
;;	move.w	xposi(a1),d0
;;	move.w	yposi(a1),d7
;;	add.w	#32,d7	
;;	sub.w	a4,d0
;;	move.l	#$40004,d1
;;	bsr	colisub
;;	move.w	#-16,a4
;;	add.w	#1,a5
;;	cmp.w	#1,a5
;;	beq.s	?loop
;;	rts

;-------------------------------------------------------------------------------
boss5colchk:
	sf	variable1(a1)
	cmp.b	#1,bossstate
	blt.s	boss5colchk0
;;;;	beq.s	boss5colchk1
boss5coldhk1:
	move.w	d7,-(sp)
;;	cmp.b	#2,bossstate
;;	beq.s	?skipafb
;;	bsr	afbsetup
;;	bsr	colisub
;;?skipafb
	move.w	xposi(a1),d0
	move.w	yposi(a1),d7
	add.w	#4,d7	
	sub.w	#48,d0
	btst	#af_lrrev,actflg(a1)
	beq.s	?ok2
	add.w	#96,d0
?ok2	move.l	#$40004,d1
	bsr	colisub
	move.w	(sp)+,d7
	move.b	colino(a1),d0
	cmp.w	#2*60,nocolitimer(a0)
	bne.s	?done
	st	variable1(a1)
?done
	rts

boss5colchk0:
	move.w	d7,-(sp)
;;	bsr	afbsetup
;;	bsr	colisub
	move.w	#20,a5
	move.w	#0,a4
?loop	move.w	xposi(a1),d0
	move.w	yposi(a1),d7
	sub.w	#32,d7
	add.w	a5,d0
	move.l	#$100004,d1
	bsr	colisub
	move.w	#-20,a5
	add.w	#1,a4
	cmp.w	#1,a4
	beq.s	?loop
	move.w	(sp)+,d7
	move.b	colino(a1),d0
	cmp.w	#2*60,nocolitimer(a0)
	bne.s	?done
	st	variable1(a1)
?done
	rts
;;afbsetup:
;;	move.w	xposi(a1),d0
;;	move.w	yposi(a1),d7
;;	add.w	#40,d7
;;	add.w	#4,d0
;;	btst	#af_lrrev,actflg(a1)
;;	beq.s	?ok
;;	sub.w	#8,d0
?ok
;;	move.l	#$80010,d1
;;	move.l	#$40002,d1
;;	rts
;-------------------------------------------------------------------------------
boss6colchk:
	tst.b	bossstate		; ship state so exit
	beq.s	?done

	move.w	d7,-(sp)
	move.w	xposi(a1),d0
	move.w	yposi(a1),d7
	add.w	#40,d7	
	move.l	#$80010,d1

	cmp.b	#1,bossstate
	beq.s	?ok
	move.w	#$20,d1
	sub.w	#8,d7
	add.w	#4,d0
?ok	bsr	colisub
	move.w	(sp)+,d7
?done	move.b	colino(a1),d0
	rts

;-------------------------------------------------------------------------------
boss7colchk:
	move.b	colino(a1),d0			; collision OK
	rts

;-------------------------------------------------------------------------------
boss8colchk:
	cmp.b	#1,bossstate
	blt.s	bboss8colchk0	; ship
	beq.s	bboss8colchk1	; gun
 ; snake
bboss8colchk2:
	move.w	d7,-(sp)
	move.w	xposi(a1),d0
	move.w	yposi(a1),d7

	moveq	#0,d1
	move.b	patno_ms(a1),d1		; the patno
	subq.b	#2,d1
	add.w	d1,d1
	btst	#af_lrrev,actflg(a1)
	beq.s	?left
	add.w	b8pt(pc,d1.w),d0
	bra.s	?join
?left	sub.w	b8pt(pc,d1.w),d0
?join	sub.w	b8pt+2(pc,d1.w),d7
	move.l	#$60008,d1	
	bsr	colisub
	move.w	(sp)+,d7
	move.w	#0,d0
	rts
b8pt:
	dc.w	20,0,16,16,16,-16
 ; cannon
bboss8colchk1:
	move.w	d7,-(sp)
	move.w	xposi(a1),d0
	move.w	yposi(a1),d7
	moveq	#16,d1
	btst	#af_lrrev,actflg(a1)
	beq.s	?sub
	neg.w	d1
?sub	sub.w	d1,d0
	move.l	#$8000c,d1
	bsr	colisub2

	move.w	(sp)+,d7
	move.b	#0,d0
	rts	
 ; Ship only
bboss8colchk0:
	move.b	colino(a1),d0
	rts
;-------------------------------------------------------------------------------
;-------------------------------------------------------------------------------

; If Hit Sonic Gets Hurt
; d0 = xposi
; d7 = yposi
; d1 - low = xoffset / high = yoffset

colisub:
	sub.w	d1,d0
	sub.w	d2,d0
	bcc.b	?jump3
	add.w	d1,d1
	add.w	d1,d0
	bcs.b	?jump4
?out	
	rts
?jump3:
	cmp.w	d4,d0
	bhi.s	?out
?jump4:
	swap	d1
	sub.w	d1,d7
	sub.w	d3,d7
	bcc.b	?jump5
	add.w	d1,d1
	add.w	d1,d7
	bcs.w	pcolplay
	bra.s	?out
?jump5:
	cmp.w	d5,d7
	bhi.w	?out
	bra.w	pcolplay

;-------------------------------------------------------------------------------
;-------------------------------------------------------------------------------
; Nobody Gets Hurt
; d0 = xposi
; d7 = yposi
; d1 - low = xoffset / high = yoffset
colisub2:
	sub.w	d1,d0
	sub.w	d2,d0
	bcc.b	?jump3
	add.w	d1,d1
	add.w	d1,d0
	bcs.b	?jump4
?out
	rts
?jump3:
	cmp.w	d4,d0
	bhi.s	?out
?jump4:
	swap	d1
	sub.w	d1,d7
	sub.w	d3,d7
	bcc.b	?jump5
	add.w	d1,d1
	add.w	d1,d7
	bcs.w	?here
	bra.s	?out
?jump5:
	cmp.w	d5,d7
	bhi.w	?out
?here
	neg.w	xspeed(a0)
	neg.w	yspeed(a0)
	rts

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
