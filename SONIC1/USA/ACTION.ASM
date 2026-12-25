	list off
	include	equ.lib
	include macro.lib
	list on

	.public	action,patset,frameout,speedset,speedset2,spatsetsub
	.public	actionsub,actionsub2,frameout2,scronchk,scronchk2
	.extern	sinset,cosset,random
*	.extern	act01,act02,act03,act04,act05,act06
	.extern	advasp0,advasp1,hashi,mizuhane,plawa
	.extern	buranko,thashi,shima,ball,break,bgspr,switch
	.extern	buta,bbomb,kani,score,hachi,htama,bakuha,ring,item,yarare,usagi
	.extern	tensuu,door,fish,fish2,mogura,item2,yuka,ochi,turi,switch2,box
	.extern	zone,yfire,toge,flyring,baria,gameover,stclear,jyama
	.extern	brkabe,boss1,masin,yarare2,musi,sjump,kamere,aruma,kageb,yturi
	.extern	mfire,fire,fblock,signal,bobin,gole,btama,taki,backto,bigring
	.extern	myogan,yogan,yogan2,usa,yado,bryuka,dai,break2,yoganc,bat,dai2
	.extern	tekyu,fetama,elev,pedal,step,hashira,fun,sisoo,water,brobo,uni
	.extern	yari,dai3,kazari,kassya,awa,mizu,bou,ben,mawaru,haguruma,belt
	.extern	pata,noko,dai4,yukae,fire6,ele,beltc,yukai,scoli,shooter,imo
	.extern	save,ebigring,bten,spclear,chaos,cont,contplay,endpl,edchaos
	.extern	boss3,b3fire,boss5,b5blk,boss2,boss4,b4sball,boss6,b6blk
	.extern	rogo,staff,endboss,edchaos2
	.extern	play00,play01,play02
	.extern	piston,boss7,lamp

; actflg
;	bit 7 = screen on flag     0_no screen 1_on screen
;	bit 6 = loop flag          0_loop left 1_loop right
;	bit 5 = one sprite mode    0_nomal 1_one sprite
;	bit 4 = sprite vsize check 0_nomal 1_sprvsize check
;	bit 3 = scroll ride mode   0_nomal 1_scrolla 2_scrollb 3_scrollz
;	bit 2 = scroll ride mode   0_nomal 1_scrolla 2_scrollb 3_scrollz
;	bit 1 = up&down revers     0_nomal 1_revers
;	bit 0 = left&right revers  0_nomal 1_revers

;-------------------------------------------------------
;	action routine
;-------------------------------------------------------
action:
	lea	actwk00,a0
	moveq	#128-1,d7
	moveq	#0,d0
	cmpi.b	#word*3,playerwk+r_no0
	bcc.b	?plydie
?loop:
	move.b	(a0),d0			;actno read
	beq.b	?jump
	add.w	d0,d0
	add.w	d0,d0
	movea.l	act_tbl-4(pc,d0.w),a1
	jsr	(a1)
	moveq	#0,d0
?jump:
	lea	actwide(a0),a0
	dbra	d7,?loop
	rts
?plydie:
	moveq	#32-1,d7
	bsr.b	?loop
	moveq	#96-1,d7
?loop2:
	moveq	#0,d0
	move.b	(a0),d0			;actno read
	beq.b	?jump2
	tst.b	actflg(a0)
	bpl.b	?jump2
	bsr.w	actionsub
?jump2:
	lea	actwide(a0),a0
	dbra	d7,?loop2
	rts
act_tbl:
	dc.l	play00			;01
	dc.l	act01			;02
	dc.l	act02			;03
	dc.l	act03			;04
	dc.l	act04			;05
	dc.l	act05			;06
	dc.l	act06			;07
	dc.l	mizuhane		;08
	dc.l	play01			;09
	dc.l	plawa			;10
	dc.l	bou			;11
	dc.l	ben			;12
	dc.l	gole			;13
	dc.l	advasp0			;14
	dc.l	advasp1			;15
	dc.l	play02			;16
	dc.l	hashi			;17
	dc.l	signal			;18
	dc.l	mfire			;19
	dc.l	fire			;20
	dc.l	buranko			;21
	dc.l	yari			;22
	dc.l	thashi			;23
	dc.l	shima			;24
	dc.l	ball			;25
	dc.l	break			;26
	dc.l	water			;27
	dc.l	bgspr			;28
	dc.l	switch			;29
	dc.l	buta			;30
	dc.l	kani			;31
	dc.l	bbomb			;32
	dc.l	score			;33
	dc.l	hachi			;34
	dc.l	htama			;35
	dc.l	bakuha			;36
	dc.l	ring			;37
	dc.l	item			;38
	dc.l	yarare			;39
	dc.l	usagi			;40
	dc.l	tensuu			;41
	dc.l	door			;42
	dc.l	fish			;43
	dc.l	fish2			;44
	dc.l	mogura			;45
	dc.l	item2			;46
	dc.l	yuka			;47
	dc.l	ochi			;48
	dc.l	turi			;49
	dc.l	switch2			;50
	dc.l	box			;51
	dc.l	zone			;52
	dc.l	yfire			;53
	dc.l	toge			;54
	dc.l	flyring			;55
	dc.l	baria			;56
	dc.l	gameover		;57
	dc.l	stclear			;58
	dc.l	jyama			;59
	dc.l	brkabe			;60
	dc.l	boss1			;61
	dc.l	masin			;62
	dc.l	yarare2			;63
	dc.l	musi			;64
	dc.l	sjump			;65
	dc.l	kamere			;66
	dc.l	aruma			;67
	dc.l	kageb			;68
	dc.l	yturi			;69
	dc.l	fblock			;70
	dc.l	bobin			;71
	dc.l	btama			;72
	dc.l	taki			;73
	dc.l	backto			;74
	dc.l	bigring			;75
	dc.l	myogan			;76
	dc.l	yogan			;77
	dc.l	yogan2			;78
	dc.l	usa			;79
	dc.l	yado			;80
	dc.l	bryuka			;81
	dc.l	dai			;82
	dc.l	break2			;83
	dc.l	yoganc			;84
	dc.l	bat			;85
	dc.l	dai2			;86
	dc.l	tekyu			;87
	dc.l	fetama			;88
	dc.l	elev			;89
	dc.l	pedal			;90
	dc.l	step			;91
	dc.l	hashira			;92
	dc.l	fun			;93
	dc.l	sisoo			;94
	dc.l	brobo			;95
	dc.l	uni			;96
	dc.l	dai3			;97
	dc.l	kazari			;98
	dc.l	kassya			;99
	dc.l	awa			;100
	dc.l	mizu			;101
	dc.l	mawaru			;102
	dc.l	haguruma		;103
	dc.l	belt			;104
	dc.l	pata			;105
	dc.l	noko			;106
	dc.l	dai4			;107
	dc.l	yukae			;108
	dc.l	fire6			;109
	dc.l	ele			;110
	dc.l	beltc			;111
	dc.l	yukai			;112
	dc.l	scoli			;113
	dc.l	shooter			;114
	dc.l	boss3			;115
	dc.l	b3fire			;116
	dc.l	boss5			;117
	dc.l	b5blk			;118
	dc.l	boss2			;119
	dc.l	imo			;120
	dc.l	save			;121
	dc.l	boss4			;122
	dc.l	b4sball			;123
	dc.l	ebigring		;124
	dc.l	bten			;125
	dc.l	spclear			;126
	dc.l	chaos			;127
	dc.l	cont			;128
	dc.l	contplay		;129
	dc.l	boss6			;130
	dc.l	b6blk			;131
	dc.l	piston			;132
	dc.l	boss7			;133
	dc.l	lamp			;134
	dc.l	endpl			;135
	dc.l	edchaos			;136
	dc.l	rogo			;137
	dc.l	staff			;138
	dc.l	endboss			;139
	dc.l	edchaos2		;140

act01:
act02:
act03:
act04:
act05:
act06:

;------------------------------------------------------------------------------
speedset:
	move.l	xposi(a0),d2
	move.l	yposi(a0),d3
	move.w	xspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d2
	move.w	yspeed(a0),d0
	addi.w	#$0038,yspeed(a0)
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d3
	move.l	d2,xposi(a0)
	move.l	d3,yposi(a0)
	rts
;------------------------------------------------------------------------------
speedset2:
	move.l	xposi(a0),d2
	move.l	yposi(a0),d3
	move.w	xspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d2
	move.w	yspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d3
	move.l	d2,xposi(a0)
	move.l	d3,yposi(a0)
	rts
;------------------------------------------------------------------------------
actionsub:
	lea	pbuffer,a1
	move.w	sprpri(a0),d0		; sprite priority
	lsr.w	#1,d0
	andi.w	#$380,d0
*	lsl.w	#7,d0			;*$80
	adda.w	d0,a1
?loop:
	cmpi.w	#63*2,(a1)
	bcc.b	?end
	addq.w	#2,(a1)
	adda.w	(a1),a1
	move.w	a0,(a1)
?end:
	rts
actionsub2:
	lea	pbuffer,a2
	move.w	sprpri(a1),d0		; sprite priority
	lsr.w	#1,d0
	andi.w	#$380,d0
*	andi.w	#7,d0
*	lsl.w	#7,d0			;*$80
	adda.w	d0,a2
?loop:
	cmpi.w	#63*2,(a2)
	bcc.b	?end
	addq.w	#2,(a2)
	adda.w	(a2),a2
	move.w	a1,(a2)
?end:
	rts
;------------------------------------------------------------------------------
frameout:
	movea.l	a0,a1
frameout2:
	moveq	#0,d1
	moveq	#actwide/4-1,d0
?loop:
	move.l	d1,(a1)+
	dbra	d0,?loop
	rts
;------------------------------------------------------------------------------
;-------------------------------------------------------
;	pattern set
;-------------------------------------------------------
sprmax		equ	80
patsettbl:
	dc.l	0
	dc.l	scra_h_posit
	dc.l	scrb_h_posit
	dc.l	scrz_h_posit
patset:
	lea	sprbuf,a2
	moveq	#0,d5			;link data init
	lea	pbuffer,a4
	moveq	#08-1,d7		;p_loop counter
patsetloop:
	tst.w	(a4)			;action exist on p_line ?
	beq.w	patsetend		;no exist
	moveq	#2,d6
patsetloop2:
	movea.w	(a4,d6.w),a0		;action work address set
	tst.b	(a0)			;action no check
	beq.w	patsetret
*	move.w	vposi(a0),d2
*	move.w	hposi(a0),d3
	bclr.b	#af_screen,actflg(a0)
	move.b	actflg(a0),d0
	move.b	d0,d4
	andi.w	#%0000000000001100,d0
*	beq.b	?jump2
	beq.b	?jump0
	movea.l	patsettbl(pc,d0.w),a1
	moveq	#0,d0
	move.b	sprhsize(a0),d0
	move.w	xposi(a0),d3
	sub.w	(a1),d3
	move.w	d3,d1
	add.w	d0,d1
	bmi.w	patsetret
	move.w	d3,d1
	sub.w	d0,d1
	cmpi.w	#$140,d1
	bge.b	patsetret
	addi.w	#$80,d3
	btst.l	#af_sprvsize,d4
	beq.b	?jump
	moveq	#0,d0
	move.b	sprvsize(a0),d0
	move.w	yposi(a0),d2
	sub.w	4(a1),d2
	move.w	d2,d1
	add.w	d0,d1
	bmi.b	patsetret
	move.w	d2,d1
	sub.w	d0,d1
	cmpi.w	#$0e0,d1
	bge.b	patsetret
	addi.w	#$80,d2
	bra.b	?jump2
?jump0:
	move.w	vposi(a0),d2
	move.w	hposi(a0),d3
	bra.b	?jump2
?jump:
	move.w	yposi(a0),d2
	sub.w	4(a1),d2
	addi.w	#$80,d2
	cmpi.w	#$060,d2
	bcs.b	patsetret
	cmpi.w	#$180,d2		*$1e0
	bcc.b	patsetret
?jump2:
	move.l	patbase(a0),a1
	moveq	#0,d1
	btst.l	#af_onespr,d4
	bne.b	?jump3
	move.b	patno(a0),d1
	add.b	d1,d1
	adda.w	(a1,d1.w),a1
	move.b	(a1)+,d1		;read counter
	subq.b	#1,d1
	bmi.b	?jump4
?jump3:
	bsr.w	spatset
?jump4:
	bset.b	#af_screen,actflg(a0)
patsetret:
	addq.w	#2,d6
	subq.w	#2,(a4)
	bne.w	patsetloop2
patsetend:
	lea	64*2(a4),a4
	dbra	d7,patsetloop

	move.b	d5,linkdata
	cmpi.b	#sprmax,d5
	beq.b	?end
	move.l	#0,(a2)			;sprite end set
	rts
?end:
	move.b	#0,-5(a2)		; link data clear
	rts

;-------------------------------------------------------
;	sprite pattern set
;-------------------------------------------------------
;		d0 = work
;		d1 = sprite counter
;		d2 = vposi
;		d3 = hposi
;		d4 = work
;		d5 = link data
;		a0 = action work address
;		a1 = sprite pattern table address
;		a2 = sprite buffer address
;		a3 = sprite no & color no
spatset:
*	moveq	#0,d1
*	btst.l	#af_onespr,d4
*	bne.b	?jump
*	move.b	(a1)+,d1		;read counter
*	subq.b	#1,d1
*	bmi.b	spend
*?jump:
	move.w	sproffset(a0),a3

	btst.l	#af_lrrev,d4
	bne.b	spatseth
	btst.l	#af_udrev,d4
	bne.w	spatsetv
spatsetsub:
?loop:
	cmpi.b	#sprmax,d5
	beq.b	spend

	move.b	(a1)+,d0		;read v_offset
	ext.w	d0
	add.w	d2,d0
	move.w	d0,(a2)+		;cell_vposi set
	move.b	(a1)+,(a2)+		;sprite size set
	addq.b	#1,d5			;linkdata +1
	move.b	d5,(a2)+		;linkdata set
	move.b	(a1)+,d0
	lsl.w	#8,d0
	move.b	(a1)+,d0
	add.w	a3,d0
	move.w	d0,(a2)+		;pattern number set
	move.b	(a1)+,d0		;read h_offset
	ext.w	d0
	add.w	d3,d0
	andi.w	#$1ff,d0
	bne.b	?jump
	addq.w	#1,d0
?jump:
	move.w	d0,(a2)+		;cell_hposi set
	dbra	d1,?loop
spend:
	rts
;-------------------------------------------------------
;	sprite pattern set	(h revers)
;-------------------------------------------------------
;		d2 = vposi
;		d3 = hposi
;		a3 = sprite no & color no
spatseth:
	btst.l	#af_udrev,d4
	bne.w	spatsethv
?loop:
	cmpi.b	#sprmax,d5
	beq.b	spendh

	move.b	(a1)+,d0		;read v_offset
	ext.w	d0
	add.w	d2,d0
	move.w	d0,(a2)+		;cell_vposi set
	move.b	(a1)+,d4
	move.b	d4,(a2)+		;sprite size set
	addq.b	#1,d5			;linkdata +1
	move.b	d5,(a2)+		;linkdata set
	move.b	(a1)+,d0
	lsl.w	#8,d0
	move.b	(a1)+,d0
	add.w	a3,d0
	eori.w	#$0800,d0
	move.w	d0,(a2)+		;pattern number set
	move.b	(a1)+,d0		;read h_offset
	ext.w	d0
	neg.w	d0
	add.b	d4,d4			;size data left 1bit shift
	andi.w	#$18,d4
	addq.w	#$08,d4
	sub.w	d4,d0
	add.w	d3,d0
	andi.w	#$1ff,d0
	bne.b	?jump
	addq.w	#1,d0
?jump:
	move.w	d0,(a2)+		;cell_hposi set
	dbra	d1,?loop
spendh:
	rts

;-------------------------------------------------------
;	sprite pattern set	(v revers)
;-------------------------------------------------------
;		d2 = vposi
;		d3 = hposi
;		a3 = sprite no & color no
spatsetv:
?loop:
	cmpi.b	#sprmax,d5
	beq.b	spendv

	move.b	(a1)+,d0		;read v_offset
	move.b	(a1),d4			;read size data
	ext.w	d0
	neg.w	d0
	lsl.b	#3,d4			;size data left 3bit shift
	andi.w	#$18,d4
	addq.w	#$08,d4
	sub.w	d4,d0
	add.w	d2,d0
	move.w	d0,(a2)+		;cell_vposi set
	move.b	(a1)+,(a2)+		;sprite size set
	addq.b	#1,d5			;linkdata +1
	move.b	d5,(a2)+		;linkdata set
	move.b	(a1)+,d0
	lsl.w	#8,d0
	move.b	(a1)+,d0
	add.w	a3,d0
	eori.w	#$1000,d0
	move.w	d0,(a2)+		;pattern number set
	move.b	(a1)+,d0		;read h_offset
	ext.w	d0
	add.w	d3,d0
	andi.w	#$1ff,d0
	bne.b	?jump
	addq.w	#1,d0
?jump:
	move.w	d0,(a2)+		;cell_hposi set
	dbra	d1,?loop
spendv:
	rts

;-------------------------------------------------------
;	sprite pattern set	(hv revers)
;-------------------------------------------------------
;		d2 = vposi
;		d3 = hposi
;		a3 = sprite no & color no
spatsethv:
?loop:
	cmpi.b	#sprmax,d5
	beq.b	spendhv

	move.b	(a1)+,d0		;read v_offset
	move.b	(a1),d4			;read size data
	ext.w	d0
	neg.w	d0
	lsl.b	#3,d4			;size data left 3bit shift
	andi.w	#$18,d4
	addq.w	#$08,d4
	sub.w	d4,d0
	add.w	d2,d0
	move.w	d0,(a2)+		;cell_vposi set
	move.b	(a1)+,d4
	move.b	d4,(a2)+		;sprite size set
	addq.b	#1,d5			;linkdata +1
	move.b	d5,(a2)+		;linkdata set
	move.b	(a1)+,d0
	lsl.w	#8,d0
	move.b	(a1)+,d0
	add.w	a3,d0
	eori.w	#$1800,d0
	move.w	d0,(a2)+		;pattern number set
	move.b	(a1)+,d0		;read h_offset
	ext.w	d0
	neg.w	d0
	add.b	d4,d4			;size data left 1bit shift
	andi.w	#$18,d4
	addq.w	#$08,d4
	sub.w	d4,d0
	add.w	d3,d0
	andi.w	#$1ff,d0
	bne.b	?jump
	addq.w	#1,d0
?jump:
	move.w	d0,(a2)+		;cell_hposi set

	dbra	d1,?loop
spendhv:
	rts

;------------------------------------------------------------------------------
scronchk:
;z=0:ok	z=1:no
	move.w	xposi(a0),d0
	sub.w	scra_h_posit,d0
	bmi.b	scronchke
	cmpi.w	#$140,d0
	bge.b	scronchke
	move.w	yposi(a0),d1
	sub.w	scra_v_posit,d1
	bmi.b	scronchke
	cmpi.w	#$0e0,d1
	bge.b	scronchke
	moveq	#0,d0
	rts
scronchke:
	moveq	#1,d0
	rts
;------------------------------------------------------------------------------
scronchk2:
;z=0:ok	z=1:no
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	move.w	xposi(a0),d0
	sub.w	scra_h_posit,d0
	add.w	d1,d0
	bmi.b	scronchk2e
	add.w	d1,d1
	sub.w	d1,d0
	cmpi.w	#$140,d0
	bge.b	scronchk2e
	move.w	yposi(a0),d1
	sub.w	scra_v_posit,d1
	bmi.b	scronchk2e
	cmpi.w	#$0e0,d1
	bge.b	scronchk2e
	moveq	#0,d0
	rts
scronchk2e:
	moveq	#1,d0
	rts

;------------------------------------------------------------------------------
	end

speedset:
	move.l	xposi(a0),d2
	move.l	yposi(a0),d3
	move.w	xspeed(a0),d0
*	add.w	#$0038,d0
*	move.w	d0,xspeed(a0)
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d2
	move.w	yspeed(a0),d0
*	add.w	gspeed(a0),d0
*	add.w	#$0300,d0
*	btst.b	#cd_rideon,cddat(a0)
*	bne.b	?jump
	add.w	#$0038,d0
*?jump:
	move.w	d0,yspeed(a0)
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d3
	move.l	d2,xposi(a0)
	move.l	d3,yposi(a0)
	rts
;------------------------------------------------------------------------------
