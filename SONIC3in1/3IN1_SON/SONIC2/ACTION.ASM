;;;	addsym
;;;	nolist
	include	equ.lib
	include macro.lib
;;;	list

	xdef	action,patset,frameout,speedset,speedset2,spatsetsub,patchg
	xdef	actionsub,actionsub2,actionsub3,frameout2,scronchk,scronchk2
	xdef	dualmodesub,dualmodesub2,frameoutchk,frameoutchkn,frameoutchkd
	xdef	frameoutchkx,spatset2sub
	xref	sinset,cosset,random
	xref	colichg,ringpatset,ringpatset1,ringpatset2
	xref	scorepatset,scorepatsetd,scorepatsetd2

	xref	advasp0,advasp1,hashi,plefect
	xref	buranko,thashi,ball,box
	xref	kani,hachi,htama,usagi
	xref	tensuu,door,mogura,item2,yuka,turi
	xref	zone,yfire,toge,flyring,baria,muteki,gameover,stclear,jyama
	xref	brkabe,masin,musi,sjump,yturi
	xref	mfire,fire,fblock,signal,gole,taki,backto,bigring
	xref	myogan,yogan,yogan2,usa,yado,dai,break2,bat
	xref	fetama,elev,pedal,hashira,fun,sisoo,brobo,uni
	xref	yari,kazari,mizu,bou,ben,mawaru,haguruma
	xref	noko,yukae,fire6,ele,beltc,yukai
	xref	save,ebigring,bten,spclear,chaos,cont,contplay,endpl,edchaos
	xref	rogo,staff,edchaos2
	xref	play00,play01,play02,play20,tail

;system use
	xref	ring,item	*,score
;
	xref	scopec,shima,break,bgspr,bgsprp,scoli
	xref	ssfx,bakuhatu,plawa,awa,rollc,rwins

;event
	xref	kaiten,prodai,gem,wfall,water,sloop,cablecar,dash,mega,terminal
	xref	ytama,door07,bryuka,movescr,stone
	xref	padjet,spikring,oilg,spring,spball,switch,cork,pivot,sikakeya
	xref	ochi,nobi,leaf,bjump
	xref	steam,hammar,tobira,bwall,shooter,spikeblk,nut,movedai,dai2,kassya
	xref	spike,crank,belt	;@@@	,rhombus,haguruma
	xref	spint,tekyu,ldai,pata,step,rdai,fjump,tswitch,tuta,sdoor	;@@@,hashira
	xref	dai3,kdai	;@@@,fun
	xref	bobin,bane,flipper,clselect
	xref	hasi0c,toge0c,box0c,ele0c,tubo0c,bamper,ita0c
	xref	fixpole,slot_ring
;enemy
	xref	oct,wasp,bbat,stego,gator,redz,seahorse,skyhorse,bfish
	xref	wfish2,snail,bball,mamabub,bubbler,vacume
;boss
	xref	billbomb,bboss1
	xref	bboss4,bboss3,bboss5,bboss6,bboss7,bboss8
	xref	bb7buddy,bboss2

*** yama ************************************************************************
	xref	y_fly
;;;	xref	y_mole		@@@
	xref	y_mole
	xref	y_renga
	xref	y_rock
	xref	y_pirania
	xref	y_yado
	xref	y_yadohd
	xref	y_ball
	xref	y_fball
	xref	y_prosio
	xref	y_proneck
	xref	y_shot
	xref	y_cup
	xref	y_gamera
	xref	y_kogame
	xref	y_jet
	xref	y_saru
	xref	y_mukade
	xref	y_kani
	xref	y_kanitume
	xref	y_kamakiri
	xref	y_kamashot
	xref	y_hotal
	xref	y_hitode
	xref	y_tuboh
	xref	y_tubov
	xref	y_kumobody
	xref	y_kumofoot
	xref	y_kumotire
	xref	y_kumoito
	xref	y_kumoshot
	xref	y_valkrie
	xref	y_coockdai
	xref	y_coock
	xref	y_msonic
	xref	y_logosonic
	xref	y_tm
	xref	y_airplan
	xref	y_sorakumo
	xref	y_propera
	xref	y_fan
	xref	y_ita
	xref	y_fire
	xref	y_cannon
	xref	y_beem
	xref	y_roll
	xref	y_chean
	xref	y_b_fire
	xref	y_elevator
	xref	y_itacan
	xref	y_haner
	xref	y_catapalt
	xref	y_hagare
	xref	y_block
	xref	y_dai
	xref	y_kemuri
	xref	y_boss10
	xref	y_eggman
	xref	y_lastboss
	xref	y_sandcrab
	xref	y_fade
	xref	y_end
	xref	y_endkumo
	xref	y_endplan
	xref	y_endflky
	xref	y_endsonic
	xref	y_endprop
*********************************************************************************

;special stage
	xref	sptail,sprngfly,spgoal,spchkpt
	xref	spstats,spintro,bspring,spbomb,sshadow,springcount
;;	xref	spenemy
	ifnz	0
spstats:
spintro:
bspring:
spbomb:
sptime:
sshadow:
springcount:
spenemy:
	endif
	bra.w	dummyact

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
	tst.b	actionstop
	bne.b	?end
	lea	actwk00,a0
	moveq	#128-1,d7
	moveq	#0,d0
	cmpi.b	#demomd,gmmode
	beq.b	?jump0
	cmpi.b	#gamemd,gmmode
	bne.b	?loop
?jump0:
	move.w	#128-1+16,d7
	tst.w	dualmode		; dual mode check
	bne.b	?jumpd
	cmpi.b	#word*3,playerwk+r_no0
	bcc.b	?plydie
?jumpd:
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
?end:
	rts
?plydie:
	moveq	#16-1,d7
	bsr.b	?loop
	moveq	#96-1+16,d7
	bsr.b	?loop2
	moveq	#16-1,d7
	bra.b	?loop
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
	dc.l	play20			;02
	dc.l	colichg			;03
	dc.l	water			;04
	dc.l	tail			;05
	dc.l	sloop			;06
	dc.l	oilg			;07
	dc.l	plefect			;08
	dc.l	play01			;09
	dc.l	plawa			;10
	dc.l	kaiten			;11
	dc.l	prodai			;12
	dc.l	gole			;13
	dc.l	advasp0			;14
	dc.l	advasp1			;15
	dc.l	play02			;16
	dc.l	hashi			;17
	dc.l	gem			;18
	dc.l	wfall			;19
	dc.l	sisoo			;20
	dc.l	buranko			;21
	dc.l	cablecar		;22
	dc.l	thashi			;23
	dc.l	shima			;24
	dc.l	dai			;25
	dc.l	break			;26
	dc.l	dash			;27
	dc.l	bgspr			;28
	dc.l	mega			;29
	dc.l	terminal		;30
	dc.l	break2			;31
	dc.l	ytama			;32
	dc.l	rwins			;33
	dc.l	sikakeya		;34
	dc.l	ochi			;35
	dc.l	awa			;36
	dc.l	ring			;37
	dc.l	item			;38
	dc.l	bakuhatu		;39
	dc.l	usagi			;40
	dc.l	tensuu			;41
	dc.l	door			;42
	dc.l	nobi			;43
	dc.l	leaf			;44
	dc.l	door07			;45
	dc.l	item2			;46
	dc.l	bryuka			;47
	dc.l	movescr			;48
	dc.l	scopec			;49
	dc.l	stone			;50
	dc.l	padjet			;51
	dc.l	zone			;52
	dc.l	muteki			;53
	dc.l	toge			;54
	dc.l	flyring			;55
	dc.l	baria			;56
	dc.l	gameover		;57
	dc.l	stclear			;58
	dc.l	jyama			;59
	dc.l	brkabe			;60
	dc.l	cork			;61
	dc.l	masin			;62
	dc.l	fun			;63
	dc.l	bjump			;64
	dc.l	sjump			;65
	dc.l	steam			;66
	dc.l	spikring		;67
	dc.l	bobin			;68
	dc.l	spring			;69
	dc.l	spball			;70
	dc.l	switch			;71
	dc.l	pivot			;72
	dc.l	taki			;73

	dc.l	oct			;74 	new bill
	dc.l	wasp			;75	new bill
	dc.l	dummyact		;76			bbat
	dc.l	dummyact		;77			stego
	dc.l	dummyact		;78			gator
	dc.l	dummyact		;79			redz
	dc.l	seahorse		;80	new bill
	dc.l	bboss6			;81	new bill
	dc.l	bboss3			;82	new bill
	dc.l	bb7buddy		;83	new bill
	dc.l	bboss7			;84	new bill
	dc.l	bboss8			;85	new bill
	dc.l	bboss2			;86	new bill
	dc.l	bboss5			;87	new bill
	dc.l	billbomb		;88	new bill
	dc.l	spgoal			;89	new bill
	dc.l	spchkpt			;90	new bill
	dc.l	sprngfly		;91	new bill
	dc.l	wfish2			;92	new bill
	dc.l	bboss1			;93	new bill
	dc.l	spstats			;94 	new bill
	dc.l	spintro			;95	new bill
	dc.l	bspring			;96	new bill
	dc.l	spbomb			;97	new bill
*	dc.l	sptime			;98	new bill	TAKE OUT
	dc.l	dummyact
	dc.l	sshadow			;99	new bill

	dc.l	hammar			;100
	dc.l	tobira			;101
	dc.l	bwall			;102
	dc.l	shooter			;103
	dc.l	spikeblk		;104
	dc.l	nut			;105
	dc.l	movedai			;106
	dc.l	dai2			;107
	dc.l	kassya			;108
	dc.l	spike			;109
	dc.l	crank			;110
	dc.l	spclear			;111
	dc.l	haguruma		;112
	dc.l	bgsprp			;113
	dc.l	belt			;114
	dc.l	spint			;115
	dc.l	scoli			;116
	dc.l	tekyu			;117
	dc.l	ldai			;118
	dc.l	pata			;119
	dc.l	step			;120
	dc.l	save			;121
	dc.l	rdai			;122
	dc.l	fjump			;123
	dc.l	hashira			;124
	dc.l	bten			;125
	dc.l	ssfx			;126
	dc.l	tswitch			;127
	dc.l	tuta			;128
	dc.l	sdoor			;129
	dc.l	dai3			;130
	dc.l	kdai			;131
	dc.l	rollc			;132
	dc.l	bane			;133
	dc.l	flipper			;134
	dc.l	springcount		;135	new bill	
	dc.l	sptail			;136	new bill
	dc.l	bboss4			;137	new bill
	dc.l	staff			;138
	dc.l	clselect		;139

*** yama ************************************************************************
	dc.l	y_fly			;140
	dc.l	y_mole			;141
	dc.l	y_mole			;142
	dc.l	y_renga			;143
	dc.l	y_rock			;144
	dc.l	y_pirania		;145
	dc.l	y_yado			;146
	dc.l	y_yadohd		;147
	dc.l	y_ball			;148
	dc.l	y_fball			;149
	dc.l	y_prosio		;150
	dc.l	y_proneck		;151
	dc.l	y_shot			;152
	dc.l	y_cup			;153
	dc.l	y_gamera		;154
	dc.l	y_kogame		;155
	dc.l	y_jet			;156
	dc.l	y_saru			;157
	dc.l	y_mukade		;158
	dc.l	y_kani			;159
	dc.l	y_kanitume		;160
	dc.l	y_kamakiri		;161
	dc.l	y_kamashot		;162
	dc.l	y_hotal			;163
	dc.l	y_hitode		;164
	dc.l	y_tuboh			;165
	dc.l	y_tubov			;166
	dc.l	y_kumobody		;167
	dc.l	y_kumofoot		;168
	dc.l	y_kumotire		;169
	dc.l	y_kumoito		;170
	dc.l	y_kumoshot		;171
	dc.l	y_valkrie		;172
	dc.l	y_coockdai		;173
	dc.l	y_coock			;174
	dc.l	y_msonic		;175
	dc.l	y_logosonic		;176
	dc.l	y_tm			;177
	dc.l	y_airplan		;178
	dc.l	y_sorakumo		;179
	dc.l	y_propera		;180
	dc.l	y_fan			;181
	dc.l	y_ita			;182
	dc.l	y_fire			;183
	dc.l	y_cannon		;184
	dc.l	y_beem			;185
	dc.l	y_roll			;186
	dc.l	y_chean			;187
	dc.l	y_b_fire		;188
	dc.l	y_elevator		;189
	dc.l	y_itacan		;190
	dc.l	y_haner			;191
	dc.l	y_catapalt		;192
	dc.l	y_hagare		;193
	dc.l	y_block			;194
	dc.l	y_dai			;195
	dc.l	y_kemuri		;196
	dc.l	y_boss10		;197
	dc.l	y_eggman		;198
	dc.l	y_lastboss		;199
	dc.l	y_sandcrab		;200
	dc.l	y_fade			;201
	dc.l	y_end			;202
	dc.l	y_endkumo		;203
	dc.l	y_endplan		;204
	dc.l	y_endflky		;205
	dc.l	y_endsonic		;206
	dc.l	y_endprop		;207
	dc.l	dummyact		;208
	dc.l	dummyact		;209
*********************************************************************************
	dc.l	hasi0c			;210
	dc.l	toge0c			;211
	dc.l	box0c			;212
	dc.l	ele0c			;213
	dc.l	tubo0c			;214
	dc.l	bamper			;215
	dc.l	ita0c			;216
	dc.l	fixpole			;217
	dc.l	cont			;218
	dc.l	contplay		;219
	dc.l	slot_ring		;220

dummyact:
	bra.w	frameout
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
frameoutchk:
	tst.w	dualmode		; dual mode check
	beq.b	?frameoutd
	bra.w	actionsub
?frameoutd:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	?frameout
	bra.w	actionsub
?frameout:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?frameout2
	bclr.b	#7,2(a2,d0.w)
?frameout2:
	bra.w	frameout

frameoutchkx:
	tst.w	dualmode		; dual mode check
	beq.b	?frameoutd
	bra.w	actionsub
?frameoutd:
*	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	?frameout
	bra.w	actionsub
?frameout:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?frameout2
	bclr.b	#7,2(a2,d0.w)
?frameout2:
	bra.w	frameout

frameoutchkn:
	tst.w	dualmode		; dual mode check
	beq.b	?frameoutd
	rts
?frameoutd:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	?frameout
	rts
?frameout:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?frameout2
	bclr.b	#7,2(a2,d0.w)
?frameout2:
	bra.w	frameout

frameoutchkd:
	tst.w	dualmode		; dual mode check
	bne.b	?frameoutd

	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	?frameout
	bra.w	actionsub
?frameout:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?frameout2
	bclr.b	#7,2(a2,d0.w)
?frameout2:
	bra.w	frameout

?frameoutd:
	move.w	xposi(a0),d0
	andi.w	#$ff00,d0
	move.w	d0,d1
	sub.w	scrahposit,d0
	cmpi.w	#$300,d0
	bhi.w	?frameoutd0
	bra.w	actionsub
?frameoutd0:
	sub.w	sc2ahposit,d1
	cmpi.w	#$300,d1
	bhi.w	?frameoutd1
	bra.w	actionsub
?frameoutd1:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?frameoutd2
	bclr.b	#7,2(a2,d0.w)
?frameoutd2:
	bra.w	frameout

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
actionsub:
	lea	pbuffer,a1
	move.w	sprpri(a0),d0		; sprite priority
	lsr.w	#1,d0
	andi.w	#$380,d0
	adda.w	d0,a1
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
	adda.w	d0,a2
	cmpi.w	#63*2,(a2)
	bcc.b	?end
	addq.w	#2,(a2)
	adda.w	(a2),a2
	move.w	a1,(a2)
?end:
	rts
actionsub3:
	lea	pbuffer,a1
*	lsr.w	#1,d0
*	andi.w	#$380,d0
	adda.w	d0,a1
	cmpi.w	#63*2,(a1)
	bcc.b	?end
	addq.w	#2,(a1)
	adda.w	(a1),a1
	move.w	a0,(a1)
?end:
	rts
;------------------------------------------------------------------------------
r_no2	equ	$2a		; Bill Mod

patchg:
	moveq	#0,d0
	move.b	mstno(a0),d0
	cmp.b	mstno+1(a0),d0
	beq.b	?jump
	move.b	d0,mstno+1(a0)
	move.b	#0,patcnt(a0)
	move.b	#0,pattim(a0)
?jump:
	subq.b	#1,pattim(a0)
	bpl.b	?end
	add.w	d0,d0
	adda.w	(a1,d0.w),a1
	move.b	(a1),pattim(a0)
	;
	moveq	#0,d1
	move.b	patcnt(a0),d1
	move.b	1(a1,d1.w),d0
	bmi.b	?sub
?subend:
*	move.b	d0,d1
*	andi.b	#$1f,d0
	andi.b	#$7f,d0
	move.b	d0,patno(a0)
	move.b	cddat(a0),d1
	andi.b	#$03,d1
	andi.b	#$fc,actflg(a0)
	or.b	d1,actflg(a0)

*	move.b	cddat(a0),d0
*	rol.b	#3,d1
*	eor.b	d0,d1
*	andi.b	#3,d1
*	andi.b	#$fc,actflg(a0)
*	or.b	d1,actflg(a0)
	addq.b	#1,patcnt(a0)
?end:
	rts
?sub:
	addq.b	#1,d0
	bne.b	?sub2
;-1
	move.b	#0,patcnt(a0)
	move.b	1(a1),d0
	bra.b	?subend
?sub2:
	addq.b	#1,d0
	bne.b	?sub3
;-2
	move.b	2(a1,d1.w),d0
	sub.b	d0,patcnt(a0)
	sub.b	d0,d1
	move.b	1(a1,d1.w),d0
	bra.b	?subend
?sub3:
	addq.b	#1,d0
	bne.b	?sub4
;-3
	move.b	2(a1,d1.w),mstno(a0)
	rts
?sub4:
	addq.b	#1,d0
	bne.b	?sub5
;-4
	addq.b	#word,r_no0(a0)
	move.b	#0,pattim(a0)
	addq.b	#1,patcnt(a0)
	rts
?sub5:
	addq.b	#1,d0
	bne.b	?sub6
;-5
	move.b	#0,patcnt(a0)
	clr.b	r_no1(a0)
	rts
?sub6:
	addq.b	#1,d0
	bne.b	?sub7
;-6
	addq.b	#word,r_no1(a0)
	rts
?sub7:
	addq.b	#1,d0			; Bill Mod
	bne.b	?sub8
;-7
	addq.b	#word,r_no2(a0)		; End Bill Mod
?sub8:
	rts
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
;-------------------------------------------------------
;	pattern set
;-------------------------------------------------------
sprmax		equ	80
*patsettbl:
*	dc.l	0
*	dc.l	scra_h_posi_crt
*	dc.l	scrb_h_posit
*	dc.l	scrz_h_posit
patset:
	tst.w	dualmode		; dual mode check
	bne.w	patset2

	lea	sprbuf,a2
	moveq	#0,d5			;link data init
	moveq	#0,d4
	tst.b	ringctrflag
	beq.b	?jump
	jsr	scorepatset	;@@@	bsr.w	scorepatset
	bsr.w	ringpatset
?jump:
	lea	pbuffer,a4
	moveq	#08-1,d7		;p_loop counter
patsetloop:
	tst.w	(a4)			;action exist on p_line .
	beq.w	patsetend		;no exist
	moveq	#2,d6
patsetloop2:
	movea.w	(a4,d6.w),a0		;action work address set
	tst.b	(a0)			;action no check
	beq.w	patsetret
*	beq.w	patseterr
*	tst.l	patbase(a0)
*	beq.w	patseterr

*	bclr.b	#af_screen,actflg(a0)
	andi.b	#$7f,actflg(a0)
	move.b	actflg(a0),d0
	move.b	d0,d4
	btst.l	#af_manyspr,d0
	bne.w	manysprset
	andi.w	#%0000000000001100,d0
	beq.b	?jump0

*	movea.l	patsettbl(pc,d0.w),a1
	lea	scra_h_posi_crt,a1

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
	bge.w	patsetret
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
	andi.w	#$7ff,d2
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
	add.w	d1,d1
	adda.w	(a1,d1.w),a1
	move.w	(a1)+,d1		;read counter
	subq.w	#1,d1
	bmi.b	?jump4
?jump3:
	bsr.w	spatset
?jump4:
*	bset.b	#af_screen,actflg(a0)
	ori.b	#$80,actflg(a0)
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
*patseterr:
*	move.w	$1,d0

*	bra.b	patsetret

;r_no0_ms	equ	$0a		;1: routin no 0
;sprhsize_ms	equ	$0e		;1: sprite hsize
;manysprcnt	equ	$0f		;1: many sprite counter
;sprpositbl	equ	$10		;48:6*8	xposi,yposi,actflg,patno
manysprset:
	move.l	a4,-(sp)
	lea	scra_h_posit,a4
	move.w	sproffset(a0),a3
	move.l	patbase(a0),a5

	moveq	#0,d0
	move.b	sprhsize_ms(a0),d0
	move.w	xposi(a0),d3
	sub.w	(a4),d3
	move.w	d3,d1
	add.w	d0,d1
	bmi.w	?end
	move.w	d3,d1
	sub.w	d0,d1
	cmpi.w	#$140,d1
	bge.w	?end
	addi.w	#$80,d3

	btst.l	#af_sprvsize,d4
	beq.b	?jump
	moveq	#0,d0
	move.b	sprvsize_ms(a0),d0
	move.w	yposi(a0),d2
	sub.w	4(a4),d2
	move.w	d2,d1
	add.w	d0,d1
	bmi.w	?end
	move.w	d2,d1
	sub.w	d0,d1
	cmpi.w	#$0e0,d1
	bge.w	?end
	addi.w	#$80,d2
	bra.b	?jump2
?jump:
	move.w	yposi(a0),d2
	sub.w	4(a4),d2
	addi.w	#$80,d2
	andi.w	#$7ff,d2
	cmpi.w	#$060,d2
	bcs.b	?end
	cmpi.w	#$180,d2		*$1e0
	bcc.b	?end
?jump2:
	moveq	#0,d1
	move.b	patno_ms(a0),d1
	beq.b	?jump3
	add.w	d1,d1
	movea.l	a5,a1
	adda.w	(a1,d1.w),a1
	move.w	(a1)+,d1		;read counter
	subq.w	#1,d1
	bmi.b	?jump3
	move.w	d4,-(sp)
	bsr.w	spatset_ms
	move.w	(sp)+,d4
?jump3:
	ori.b	#$80,actflg(a0)

	lea	sprpositbl(a0),a6
	moveq	#0,d0
	move.b	manysprcnt(a0),d0
	subq.w	#1,d0
	bcs.b	?end
?loop:
	swap	d0
	move.w	(a6)+,d3		;xposi
	sub.w	(a4),d3
	addi.w	#$80,d3

	move.w	(a6)+,d2		;yposi
	sub.w	4(a4),d2
	addi.w	#$80,d2
	andi.w	#$7ff,d2

	addq.w	#1,a6
	moveq	#0,d1
	move.b	(a6)+,d1		;patno
	add.w	d1,d1
	movea.l	a5,a1
	adda.w	(a1,d1.w),a1
	move.w	(a1)+,d1		;read counter
	subq.w	#1,d1
	bmi.b	?jump4
	move.w	d4,-(sp)
	bsr.w	spatset_ms
	move.w	(sp)+,d4
?jump4:
	swap	d0
	dbra	d0,?loop

?end:
	movea.l	(sp)+,a4
	bra.w	patsetret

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
spatset_ms:
	cmpi.b	#sprmax,d5
	bcs.b	billmod				; Bill Mod
;;;;	bcs.b	spatsetsub
	rts
spatset:
	move.w	sproffset(a0),a3
	cmpi.b	#sprmax,d5
	bcc.b	spend
billmod
	btst.l	#af_lrrev,d4
	bne.b	spatseth
	btst.l	#af_udrev,d4
	bne.w	spatsetv
spatsetsub:
?loop:
*	cmpi.b	#sprmax,d5
*	beq.b	spend

	move.b	(a1)+,d0		;read v_offset
	ext.w	d0
	add.w	d2,d0
	move.w	d0,(a2)+		;cell_vposi set
	move.b	(a1)+,(a2)+		;sprite size set
	addq.b	#1,d5			;linkdata +1
	move.b	d5,(a2)+		;linkdata set
	move.w	(a1)+,d0
	add.w	a3,d0
	move.w	d0,(a2)+		;pattern number set
	addq.w	#2,a1
	move.w	(a1)+,d0		;read h_offset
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
*	cmpi.b	#sprmax,d5
*	beq.b	spendh

	move.b	(a1)+,d0		;read v_offset
	ext.w	d0
	add.w	d2,d0
	move.w	d0,(a2)+		;cell_vposi set
	move.b	(a1)+,d4
	move.b	d4,(a2)+		;sprite size set
	addq.b	#1,d5			;linkdata +1
	move.b	d5,(a2)+		;linkdata set
	move.w	(a1)+,d0
	add.w	a3,d0
	eori.w	#$0800,d0
	move.w	d0,(a2)+		;pattern number set
	addq.w	#2,a1
	move.w	(a1)+,d0		;read h_offset
	neg.w	d0
	move.b	spatsetrev(pc,d4.w),d4
*	add.b	d4,d4			;size data left 1bit shift
*	andi.w	#$18,d4
*	addq.w	#$08,d4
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
spatsetrev:
	dc.b	$08,$08,$08,$08,$10,$10,$10,$10
	dc.b	$18,$18,$18,$18,$20,$20,$20,$20

;-------------------------------------------------------
;	sprite pattern set	(v revers)
;-------------------------------------------------------
;		d2 = vposi
;		d3 = hposi
;		a3 = sprite no & color no
spatsetrev2:
	dc.b	$08,$10,$18,$20,$08,$10,$18,$20
	dc.b	$08,$10,$18,$20,$08,$10,$18,$20
spatsetv:
?loop:
*	cmpi.b	#sprmax,d5
*	beq.b	spendv

	move.b	(a1)+,d0		;read v_offset
	move.b	(a1),d4			;read size data
	ext.w	d0
	neg.w	d0
	move.b	spatsetrev2(pc,d4.w),d4
*	lsl.b	#3,d4			;size data left 3bit shift
*	andi.w	#$18,d4
*	addq.w	#$08,d4
	sub.w	d4,d0
	add.w	d2,d0
	move.w	d0,(a2)+		;cell_vposi set
	move.b	(a1)+,(a2)+		;sprite size set
	addq.b	#1,d5			;linkdata +1
	move.b	d5,(a2)+		;linkdata set
	move.w	(a1)+,d0
	add.w	a3,d0
	eori.w	#$1000,d0
	move.w	d0,(a2)+		;pattern number set
	addq.w	#2,a1
	move.w	(a1)+,d0		;read h_offset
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
spatsetrev3:
	dc.b	$08,$10,$18,$20,$08,$10,$18,$20
	dc.b	$08,$10,$18,$20,$08,$10,$18,$20
spatsethv:
?loop:
*	cmpi.b	#sprmax,d5
*	beq.b	spendhv

	move.b	(a1)+,d0		;read v_offset
	move.b	(a1),d4			;read size data
	ext.w	d0
	neg.w	d0
	move.b	spatsetrev3(pc,d4.w),d4
*	lsl.b	#3,d4			;size data left 3bit shift
*	andi.w	#$18,d4
*	addq.w	#$08,d4
	sub.w	d4,d0
	add.w	d2,d0
	move.w	d0,(a2)+		;cell_vposi set
	move.b	(a1)+,d4
	move.b	d4,(a2)+		;sprite size set
	addq.b	#1,d5			;linkdata +1
	move.b	d5,(a2)+		;linkdata set
	move.w	(a1)+,d0
	add.w	a3,d0
	eori.w	#$1800,d0
	move.w	d0,(a2)+		;pattern number set
	addq.w	#2,a1
	move.w	(a1)+,d0		;read h_offset
	neg.w	d0
	move.b	spatsetrev4(pc,d4.w),d4
*	add.b	d4,d4			;size data left 1bit shift
*	andi.w	#$18,d4
*	addq.w	#$08,d4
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
spatsetrev4:
	dc.b	$08,$08,$08,$08,$10,$10,$10,$10
	dc.b	$18,$18,$18,$18,$20,$20,$20,$20

;------------------------------------------------------------------------------
;-------------------------------------------------------
;	pattern set	(dual mode only)
;-------------------------------------------------------
;------------------------------------------------------------------------------
sprmax2		equ	40
*patset2tbl:
*	dc.l	0
*	dc.l	scra_h_posit
*	dc.l	scrb_h_posit
*	dc.l	scrz_h_posit
patset2:
	lea	sprbuf,a2
	moveq	#2,d5			;link data init
	moveq	#0,d4
	move.l	#$01d80f01,(a2)+
	move.l	#$00000001,(a2)+
	move.l	#$01d80f02,(a2)+
	move.l	#$00000000,(a2)+
	tst.b	ringctrflag
	beq.b	?jump
	jsr	scorepatsetd	;@@@	bsr.w	scorepatsetd
	bsr.w	ringpatset1
?jump:
	lea	pbuffer,a4
	moveq	#08-1,d7		;p_loop counter
patset2loop:
	move.w	(a4),d0			;action exist on p_line .
	beq.w	patset2end		;no exist
	move.w	d0,-(sp)
	moveq	#2,d6
patset2loop2:
	movea.w	(a4,d6.w),a0		;action work address set
	tst.b	(a0)			;action no check
	beq.w	patset2ret
*	bclr.b	#af_screen,actflg(a0)
	andi.b	#$7f,actflg(a0)
	move.b	actflg(a0),d0
	move.b	d0,d4
	btst.l	#af_manyspr,d0
	bne.w	manysprset2
	andi.w	#%0000000000001100,d0
	beq.b	?jump0

*	movea.l	patset2tbl(pc,d0.w),a1
	lea	scra_h_posit,a1
	moveq	#0,d0
	move.b	sprhsize(a0),d0
	move.w	xposi(a0),d3
	sub.w	(a1),d3
	move.w	d3,d1
	add.w	d0,d1
	bmi.w	patset2ret
	move.w	d3,d1
	sub.w	d0,d1
	cmpi.w	#$140,d1
	bge.b	patset2ret
	addi.w	#$80,d3

	btst.l	#af_sprvsize,d4
	beq.b	?jump
	moveq	#0,d0
	move.b	sprvsize(a0),d0
	move.w	yposi(a0),d2
	sub.w	4(a1),d2
	move.w	d2,d1
	add.w	d0,d1
	bmi.b	patset2ret
	move.w	d2,d1
	sub.w	d0,d1
	cmpi.w	#$0e0,d1
	bge.b	patset2ret
	addi.w	#$100,d2
	bra.b	?jump2
?jump0:
	move.w	vposi(a0),d2
	move.w	hposi(a0),d3
	addi.w	#$80,d2
	bra.b	?jump2
?jump:
	move.w	yposi(a0),d2
	sub.w	4(a1),d2
	addi.w	#$80,d2
	cmpi.w	#$060,d2
	bcs.b	patset2ret
	cmpi.w	#$180,d2		*$1e0
	bcc.b	patset2ret
	addi.w	#$80,d2
?jump2:
	move.l	patbase(a0),a1
	moveq	#0,d1
	btst.l	#af_onespr,d4
	bne.b	?jump3
	move.b	patno(a0),d1
	add.w	d1,d1
	adda.w	(a1,d1.w),a1
	move.w	(a1)+,d1		;read counter
	subq.w	#1,d1
	bmi.b	?jump4
?jump3:
	bsr.w	spatset2
?jump4:
*	bset.b	#af_screen,actflg(a0)
	ori.b	#$80,actflg(a0)
patset2ret:
	addq.w	#2,d6
*	subq.w	#2,(a4)
	subq.w	#2,(sp)
	bne.w	patset2loop2
	addq.w	#2,sp
patset2end:
	lea	64*2(a4),a4
	dbra	d7,patset2loop

	move.b	d5,linkdata
	cmpi.b	#sprmax,d5
*	cmpi.b	#sprmax2,d5
	bcc.b	?end
	move.l	#0,(a2)			;sprite end set
	bra.b	patset3
?end:
*	move.b	#0,sprbuf+39*8+3
	move.b	#0,-5(a2)		; link data clear
*	bra.b	patset3

*patset3tbl:
*	dc.l	0
*	dc.l	sc2a_h_posit
*	dc.l	sc2b_h_posit
*	dc.l	sc2z_h_posit

patset3:
?loop:
	tst.w	hintflag
	bne.b	?loop
*	lea	sprbuf+40*8,a2
*	move.w	#40,d5			;link data init
	lea	sprbuf2,a2
	moveq	#0,d5			;link data init
	moveq	#0,d4
	tst.b	ringctrflag
	beq.b	?jump
	jsr	scorepatsetd2	;@@@	bsr.w	scorepatsetd2
	bsr.w	ringpatset2
?jump:
	lea	pbuffer,a4
	moveq	#08-1,d7		;p_loop counter
patset3loop:
	move.w	(a4),d0			;action exist on p_line .
	beq.w	patset3end		;no exist
	move.w	d0,-(sp)
	moveq	#2,d6
patset3loop2:
	movea.w	(a4,d6.w),a0		;action work address set
	tst.b	(a0)			;action no check
	beq.w	patset3ret
*	bclr.b	#af_screen,actflg(a0)
	move.b	actflg(a0),d0
	move.b	d0,d4
	btst.l	#af_manyspr,d0
	bne.w	manysprset3
	andi.w	#%0000000000001100,d0
	beq.b	?jump0

*	movea.l	patset3tbl(pc,d0.w),a1
	lea	sc2a_h_posit,a1
	moveq	#0,d0
	move.b	sprhsize(a0),d0
	move.w	xposi(a0),d3
	sub.w	(a1),d3
	move.w	d3,d1
	add.w	d0,d1
	bmi.w	patset3ret
	move.w	d3,d1
	sub.w	d0,d1
	cmpi.w	#$140,d1
	bge.b	patset3ret
	addi.w	#$80,d3

	btst.l	#af_sprvsize,d4
	beq.b	?jump
	moveq	#0,d0
	move.b	sprvsize(a0),d0
	move.w	yposi(a0),d2
	sub.w	4(a1),d2
	move.w	d2,d1
	add.w	d0,d1
	bmi.b	patset3ret
	move.w	d2,d1
	sub.w	d0,d1
	cmpi.w	#$0e0,d1
	bge.b	patset3ret
	addi.w	#$100+$e0,d2
	bra.b	?jump2
?jump0:
	move.w	vposi(a0),d2
	move.w	hposi(a0),d3
	addi.w	#$80+$e0,d2
	bra.b	?jump2
?jump:
	move.w	yposi(a0),d2
	sub.w	4(a1),d2
	addi.w	#$80,d2
	cmpi.w	#$060,d2
	bcs.b	patset3ret
	cmpi.w	#$180,d2		*$1e0
	bcc.b	patset3ret
	addi.w	#$80+$e0,d2
?jump2:
	move.l	patbase(a0),a1
	moveq	#0,d1
	btst.l	#af_onespr,d4
	bne.b	?jump3
	move.b	patno(a0),d1
	add.w	d1,d1
	adda.w	(a1,d1.w),a1
	move.w	(a1)+,d1		;read counter
	subq.w	#1,d1
	bmi.b	?jump4
?jump3:
	bsr.w	spatset2
?jump4:
*	bset.b	#af_screen,actflg(a0)
	ori.b	#$80,actflg(a0)
patset3ret:
	addq.w	#2,d6
*	subq.w	#2,(a4)
	subq.w	#2,(sp)
	bne.w	patset3loop2
	addq.w	#2,sp
	tst.b	actionstop
	bne.b	patset3end
	move.w	#0,(a4)
patset3end:
	lea	64*2(a4),a4
	dbra	d7,patset3loop
	move.b	d5,linkdata
	cmpi.b	#sprmax,d5
	beq.b	?end
	move.l	#0,(a2)			;sprite end set
	rts
?end:
	move.b	#0,-5(a2)		; link data clear
	rts

;sprhsize_ms	equ	$08		;1: sprite hsize
;manysprcnt	equ	$09		;1: many sprite counter
;xposi_ms	equ	$0a		;4: x_position many sprite mode
;yposi_ms	equ	$0c		;4: y_position many sprite mode
;patno_ms	equ	$0e		;1: pattern no
;sprpositbl	equ	$10		;48:6*8	xposi,yposi,patno,actflg
manysprset2:
	move.l	a4,-(sp)
	lea	scra_h_posit,a4
	move.w	sproffset(a0),a3
	move.l	patbase(a0),a5

	moveq	#0,d0
	move.b	sprhsize_ms(a0),d0
	move.w	xposi(a0),d3
	sub.w	(a4),d3
	move.w	d3,d1
	add.w	d0,d1
	bmi.w	?end
	move.w	d3,d1
	sub.w	d0,d1
	cmpi.w	#$140,d1
	bge.w	?end
	addi.w	#$80,d3

	btst.l	#af_sprvsize,d4
	beq.b	?jump
	moveq	#0,d0
	move.b	sprvsize_ms(a0),d0
	move.w	yposi(a0),d2
	sub.w	4(a4),d2
	move.w	d2,d1
	add.w	d0,d1
	bmi.w	?end
	move.w	d2,d1
	sub.w	d0,d1
	cmpi.w	#$0e0,d1
	bge.w	?end
	addi.w	#$100,d2
	bra.b	?jump2
?jump:
	move.w	yposi(a0),d2
	sub.w	4(a4),d2
	addi.w	#$80,d2
	cmpi.w	#$060,d2
	bcs.b	?end
	cmpi.w	#$180,d2		*$1e0
	bcc.b	?end
	addi.w	#$80,d2
?jump2:
	moveq	#0,d1
	move.b	patno_ms(a0),d1
	beq.b	?jump3
	add.w	d1,d1
	movea.l	a5,a1
	adda.w	(a1,d1.w),a1
	move.w	(a1)+,d1		;read counter
	subq.w	#1,d1
	bmi.b	?jump3
	move.w	d4,-(sp)
	bsr.w	spatset2_ms
	move.w	(sp)+,d4
?jump3:
	ori.b	#$80,actflg(a0)

	lea	sprpositbl(a0),a6
	moveq	#0,d0
	move.b	manysprcnt(a0),d0
	subq.w	#1,d0
	bcs.b	?end
?loop:
	swap	d0
	move.w	(a6)+,d3		;xposi
	sub.w	(a4),d3
	addi.w	#$80,d3

	move.w	(a6)+,d2		;yposi
	sub.w	4(a4),d2
	addi.w	#$100,d2

	addq.w	#1,a6
	moveq	#0,d1
	move.b	(a6)+,d1		;patno
	add.w	d1,d1
	movea.l	a5,a1
	adda.w	(a1,d1.w),a1
	move.w	(a1)+,d1		;read counter
	subq.w	#1,d1
	bmi.b	?jump4
	move.w	d4,-(sp)
	bsr.w	spatset2_ms
	move.w	(sp)+,d4
?jump4:
	swap	d0
	dbra	d0,?loop

?end:
	movea.l	(sp)+,a4
	bra.w	patset2ret

manysprset3:
	move.l	a4,-(sp)
	lea	sc2a_h_posit,a4
	move.w	sproffset(a0),a3
	move.l	patbase(a0),a5

	moveq	#0,d0
	move.b	sprhsize_ms(a0),d0
	move.w	xposi(a0),d3
	sub.w	(a4),d3
	move.w	d3,d1
	add.w	d0,d1
	bmi.w	?end
	move.w	d3,d1
	sub.w	d0,d1
	cmpi.w	#$140,d1
	bge.w	?end
	addi.w	#$80,d3

	btst.l	#af_sprvsize,d4
	beq.b	?jump
	moveq	#0,d0
	move.b	sprvsize_ms(a0),d0
	move.w	yposi(a0),d2
	sub.w	4(a4),d2
	move.w	d2,d1
	add.w	d0,d1
	bmi.w	?end
	move.w	d2,d1
	sub.w	d0,d1
	cmpi.w	#$0e0,d1
	bge.w	?end
	addi.w	#$100+$e0,d2
	bra.b	?jump2
?jump:
	move.w	yposi(a0),d2
	sub.w	4(a4),d2
	addi.w	#$80,d2
	cmpi.w	#$060,d2
	bcs.b	?end
	cmpi.w	#$180,d2		*$1e0
	bcc.b	?end
	addi.w	#$80+$e0,d2
?jump2:
	moveq	#0,d1
	move.b	patno_ms(a0),d1
	beq.b	?jump3
	add.w	d1,d1
	movea.l	a5,a1
	adda.w	(a1,d1.w),a1
	move.w	(a1)+,d1		;read counter
	subq.w	#1,d1
	bmi.b	?jump3
	move.w	d4,-(sp)
	bsr.w	spatset2_ms
	move.w	(sp)+,d4
?jump3:
	ori.b	#$80,actflg(a0)

	lea	sprpositbl(a0),a6
	moveq	#0,d0
	move.b	manysprcnt(a0),d0
	subq.w	#1,d0
	bcs.b	?end
?loop:
	swap	d0
	move.w	(a6)+,d3		;xposi
	sub.w	(a4),d3
	addi.w	#$80,d3

	move.w	(a6)+,d2		;yposi
	sub.w	4(a4),d2
	addi.w	#$1e0,d2

	addq.w	#1,a6
	moveq	#0,d1
	move.b	(a6)+,d1		;patno
	add.w	d1,d1
	movea.l	a5,a1
	adda.w	(a1,d1.w),a1
	move.w	(a1)+,d1		;read counter
	subq.w	#1,d1
	bmi.b	?jump4
	move.w	d4,-(sp)
	bsr.w	spatset2_ms
	move.w	(sp)+,d4
?jump4:
	swap	d0
	dbra	d0,?loop

?end:
	movea.l	(sp)+,a4
	bra.w	patset3ret

;------------------------------------------------------------------------------
dualmodesub:
	tst.w	dualmode		; dual mode check
	beq.b	?end
	move.w	sproffset(a0),d0
	andi.w	#$7ff,d0
	lsr.w	#1,d0
	andi.w	#$f800,sproffset(a0)
	add.w	d0,sproffset(a0)
?end:
	rts
dualmodesub2:
	tst.w	dualmode		; dual mode check
	beq.b	?end
	move.w	sproffset(a1),d0
	andi.w	#$7ff,d0
	lsr.w	#1,d0
	andi.w	#$f800,sproffset(a1)
	add.w	d0,sproffset(a1)
?end:
	rts
;------------------------------------------------------------------------------
;voffset,size,sprno,sprno,hoffset
;voffset,size,sprno,sprno,sprno2,sprno2,hoffset,hoffset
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

spatset2_ms:
	cmpi.b	#sprmax,d5
	bcs.b	spatset2sub
	rts
spatset2:
	move.w	sproffset(a0),a3
	cmpi.b	#sprmax,d5
	bcc.b	spend2

	btst.l	#af_lrrev,d4
	bne.b	spatset2h
	btst.l	#af_udrev,d4
	bne.w	spatset2v
spatset2sub:
?loop:
*	cmpi.b	#sprmax,d5
*	beq.b	spend2

	move.b	(a1)+,d0		;read v_offset
	ext.w	d0
	add.w	d2,d0
	move.w	d0,(a2)+		;cell_vposi set

	move.b	(a1)+,d4		;sprite size set
	move.b	spatsettbl(pc,d4.w),(a2)+

	addq.b	#1,d5			;linkdata +1
	move.b	d5,(a2)+		;linkdata set

	addq.w	#2,a1
	move.w	(a1)+,d0
	add.w	a3,d0
	move.w	d0,(a2)+		;pattern number set

	move.w	(a1)+,d0		;read h_offset
	add.w	d3,d0
	andi.w	#$1ff,d0
	bne.b	?jump
	addq.w	#1,d0
?jump:
	move.w	d0,(a2)+		;cell_hposi set
	dbra	d1,?loop
spend2:
	rts
spatsettbl:
	dc.b	$00,$00,$01,$01,$04,$04,$05,$05
	dc.b	$08,$08,$09,$09,$0c,$0c,$0d,$0d

;-------------------------------------------------------
;	sprite pattern set	(h revers)
;-------------------------------------------------------
;		d2 = vposi
;		d3 = hposi
;		a3 = sprite no & color no
spatset2h:
	btst.l	#af_udrev,d4
	bne.w	spatset2hv
?loop:
*	cmpi.b	#sprmax,d5
*	beq.b	spend2h

	move.b	(a1)+,d0		;read v_offset
	ext.w	d0
	add.w	d2,d0
	move.w	d0,(a2)+		;cell_vposi set
	move.b	(a1)+,d4		;sprite size set
	move.b	spatsettbl(pc,d4.w),(a2)+
	addq.b	#1,d5			;linkdata +1
	move.b	d5,(a2)+		;linkdata set
	addq.w	#2,a1
	move.w	(a1)+,d0
	add.w	a3,d0
	eori.w	#$0800,d0
	move.w	d0,(a2)+		;pattern number set
	move.w	(a1)+,d0		;read h_offset
	neg.w	d0
	move.b	spatset2rev(pc,d4.w),d4
*	add.b	d4,d4			;size data left 1bit shift
*	andi.w	#$18,d4
*	addq.w	#$08,d4
	sub.w	d4,d0

	add.w	d3,d0
	andi.w	#$1ff,d0
	bne.b	?jump
	addq.w	#1,d0
?jump:
	move.w	d0,(a2)+		;cell_hposi set
	dbra	d1,?loop
spend2h:
	rts
spatset2rev:
	dc.b	$08,$08,$08,$08,$10,$10,$10,$10
	dc.b	$18,$18,$18,$18,$20,$20,$20,$20

;-------------------------------------------------------
;	sprite pattern set	(v revers)
;-------------------------------------------------------
;		d2 = vposi
;		d3 = hposi
;		a3 = sprite no & color no
spatset2rev2:
	dc.b	$08,$10,$18,$20,$08,$10,$18,$20
	dc.b	$08,$10,$18,$20,$08,$10,$18,$20
spatset2v:
?loop:
*	cmpi.b	#sprmax,d5
*	beq.b	spend2v

	move.b	(a1)+,d0		;read v_offset
	move.b	(a1),d4			;read size data
	ext.w	d0
	neg.w	d0
	move.b	spatset2rev2(pc,d4.w),d4
*	lsl.b	#3,d4			;size data left 3bit shift
*	andi.w	#$18,d4
*	addq.w	#$08,d4
	sub.w	d4,d0
	add.w	d2,d0
	move.w	d0,(a2)+		;cell_vposi set
	move.b	(a1)+,d4		;sprite size set
	move.b	spatsettbl2(pc,d4.w),(a2)+
	addq.b	#1,d5			;linkdata +1
	move.b	d5,(a2)+		;linkdata set
	addq.w	#2,a1
	move.w	(a1)+,d0
	add.w	a3,d0
	eori.w	#$1000,d0
	move.w	d0,(a2)+		;pattern number set
	move.w	(a1)+,d0		;read h_offset
	add.w	d3,d0
	andi.w	#$1ff,d0
	bne.b	?jump
	addq.w	#1,d0
?jump:
	move.w	d0,(a2)+		;cell_hposi set
	dbra	d1,?loop
spend2v:
	rts

spatsettbl2:
	dc.b	$00,$00,$01,$01,$04,$04,$05,$05
	dc.b	$08,$08,$09,$09,$0c,$0c,$0d,$0d
;-------------------------------------------------------
;	sprite pattern set	(hv revers)
;-------------------------------------------------------
;		d2 = vposi
;		d3 = hposi
;		a3 = sprite no & color no
spatset2rev3:
	dc.b	$08,$10,$18,$20,$08,$10,$18,$20
	dc.b	$08,$10,$18,$20,$08,$10,$18,$20
spatset2hv:
?loop:
*	cmpi.b	#sprmax,d5
*	beq.b	spend2hv

	move.b	(a1)+,d0		;read v_offset
	move.b	(a1),d4			;read size data
	ext.w	d0
	neg.w	d0
	move.b	spatset2rev3(pc,d4.w),d4
*	lsl.b	#3,d4			;size data left 3bit shift
*	andi.w	#$18,d4
*	addq.w	#$08,d4
	sub.w	d4,d0
	add.w	d2,d0
	move.w	d0,(a2)+		;cell_vposi set
	move.b	(a1)+,d4		;sprite size set
	move.b	spatsettbl2(pc,d4.w),(a2)+
	addq.b	#1,d5			;linkdata +1
	move.b	d5,(a2)+		;linkdata set
	addq.w	#2,a1
	move.w	(a1)+,d0
	add.w	a3,d0
	eori.w	#$1800,d0
	move.w	d0,(a2)+		;pattern number set
	move.w	(a1)+,d0		;read h_offset
	neg.w	d0
	move.b	spatset2rev4(pc,d4.w),d4
*	add.b	d4,d4			;size data left 1bit shift
*	andi.w	#$18,d4
*	addq.w	#$08,d4
	sub.w	d4,d0
	add.w	d3,d0
	andi.w	#$1ff,d0
	bne.b	?jump
	addq.w	#1,d0
?jump:
	move.w	d0,(a2)+		;cell_hposi set

	dbra	d1,?loop
spend2hv:
	rts
spatset2rev4:
	dc.b	$08,$08,$08,$08,$10,$10,$10,$10
	dc.b	$18,$18,$18,$18,$20,$20,$20,$20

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

;;;	align

;------------------------------------------------------------------------------
	end

*	move.w	(a2),d0
*	lsr.w	#2,d0
*	lsr.b	#1,d0
*	lsl.w	#2,d0
*	move.w	d0,(a2)
	addq.w	#1,a2
	addq.b	#1,d5			;linkdata +1
	move.b	d5,(a2)+		;linkdata set
	move.b	(a1)+,d0
	lsl.w	#8,d0
	move.b	(a1)+,d0
	add.w	a3,d0

*	lsl.l	#5,d0
*	lsr.w	#1,d0
*	lsr.l	#5,d0


	spno	$f8,$0f,$0000,$f8
	spno	$f8,$0f,$2001,$ff
	spno	$f8,$0f,$4002,$00
	spno	$f8,$0f,$6003,$70
	spno	$f8,$0f,$8004,$7f
	spno	$f8,$03,$f005,$80
	spno	$f8,$03,$f806,$81
	spno	$f8,$03,$ff07,$08
	spno	$f8,$03,$1f08,$08
	spno	$f8,$04,$f8f9,$00
	spno	$f8,$03,$070a,$00
	spno	$f8,$03,$0f0b,$00



spatset1:
*	moveq	#0,d1
*	btst.l	#af_onespr,d4
*	bne.b	?jump
*	move.b	(a1)+,d1		;read counter
*	subq.b	#1,d1
*	bmi.b	spend1
*?jump:
	move.w	sproffset(a0),a3

	btst.l	#af_lrrev,d4
	bne.b	spatseth1
	btst.l	#af_udrev,d4
	bne.w	spatsetv1
spatsetsub1:
?loop:
	cmpi.b	#sprmax,d5
	beq.b	spend1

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
spend1:
	rts
;-------------------------------------------------------
;	sprite pattern set	(h revers)
;-------------------------------------------------------
;		d2 = vposi
;		d3 = hposi
;		a3 = sprite no & color no
spatseth1:
	btst.l	#af_udrev,d4
	bne.w	spatsethv1
?loop:
	cmpi.b	#sprmax,d5
	beq.b	spendh1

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
spendh1:
	rts

;-------------------------------------------------------
;	sprite pattern set	(v revers)
;-------------------------------------------------------
;		d2 = vposi
;		d3 = hposi
;		a3 = sprite no & color no
spatsetv1:
?loop:
	cmpi.b	#sprmax,d5
	beq.b	spendv1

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
spendv1:
	rts

;-------------------------------------------------------
;	sprite pattern set	(hv revers)
;-------------------------------------------------------
;		d2 = vposi
;		d3 = hposi
;		a3 = sprite no & color no
spatsethv1:
?loop:
	cmpi.b	#sprmax,d5
	beq.b	spendhv1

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
spendhv1:
	rts
