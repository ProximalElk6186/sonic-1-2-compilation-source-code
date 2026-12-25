;;;	addsym
;;;	nolist
	include	equ.lib
	include macro.lib
;;;	list

	xdef	select,option,rdselect
	xref	colorset,sync,bitdev,boxwrt,action,patset,efectwrtsub
	xref	fadein,fadeout,soundset,fadeout1,fadein0,bgmset
	xref	colorset2,scrinit,bitdevr,pause,random,scorewrt,scdcnv,mapdevr
	xref	actionsub,dualmodesub,resultwrttbl
	xref	masciicg,basciicg,resultmap,selectbgcg
	xref	spselectcg,zoneselectcg
	xref	r_zonename0,r_zonename1,r_zonename2
	xref	r_zonename4,r_zonename5,r_zonename6

;------------------------------------------------------------------------------
selectwk0	equ	workram+$198*0
selectwk1	equ	workram+$198*1
selectwk2	equ	workram+$198*2
;------------------------------------------------------------------------------
rdselect:
option:
select:
	bsr.w	fadeout			; fade out
	di
	tv_off
	bsr.w	scrinit			; screen initiarize
	lea	vdp_cmd,a6
	move.w	#$80*256+%00000100,(a6)	;h_int off
	move.w	#$82*256+%00110000,(a6)	;scroll_a base address = 0c000h
	move.w	#$84*256+%00000111,(a6)	;scroll_b base address = 0e000h
	move.w	#$82*256+%00110000,(a6)	;scroll_a base address = 0c000h
	move.w	#$87*256+$00,(a6)	;back drop color = palet 0,0
	move.w	#$8c*256+%10000001,(a6)	;none interres
	move.w	#$90*256+%00000001,(a6)	;a,b_scroll (v_32,h_64)

	memclr	pbuffer,$400/4-1
	memclr	actwk00,$2000/4-1
	clr.w	dmactrbuf
	move.l	#dmactrbuf,dmactradr

	; set character
	svram	$010*$20		;$58
	lea	masciicg,a0		; mascii cg set
	bsr.w	bitdev

	svram	$070*$20		;$15
	lea	spselectcg,a0		; special stage select cg
	bsr.w	bitdev

	svram	$090*$20		;$aa
	lea	zoneselectcg,a0		; zone select cg
	bsr.w	bitdev

	lea	workram,a1
	lea	resultmap,a0
	move.w	#$6000,d0
	bsr.w	mapdevr
	boxset	workram,scrbbase+00*64*2+00*2,40,28

	cmpi.b	#optionmd,gmmode
	beq.w	option2
	cmpi.b	#rdselectmd,gmmode
	beq.w	rdselect2

	lea	selectwk0,a1
	lea	spselectmap,a0
	move.w	#$0070,d0
	bsr.w	mapdevr
	lea	selectwk1,a1
	lea	spselectmap,a0
	move.w	#$2070,d0
	bsr.w	mapdevr
	lea	selectwk2,a1
	lea	zoneselectmap,a0
	move.w	#$0090,d0
	bsr.w	mapdevr
	lea	selectwk2+15*24,a2
	moveq	#16-1,d1
?loop:
	move.w	#$207b,(a2)+
	dbra	d1,?loop

	bsr.w	spselectwrt
	addq.b	#1,spselectcnt
	andi.b	#3,spselectcnt
	bsr.w	spselectwrt2
	addq.b	#1,spselectcnt
	andi.b	#3,spselectcnt
	bsr.w	spselectwrt2
	addq.b	#1,spselectcnt
	andi.b	#3,spselectcnt
	bsr.w	spselectwrt2
	addq.b	#1,spselectcnt
	andi.b	#3,spselectcnt

	clr.w	playermode
	clr.b	spselectcnt+1
	clr.w	resultno
	clr.b	ringctrflag
	clr.w	efectwk
	clr.w	gameoverflag
	lea	resultwrttbl,a2
	jsr	efectwrtsub	;@@@	bsr.w	efectwrtsub

	moveq	#38,d0			; select color set
	bsr.w	colorset

	lea	colorwk+$20*2,a1
	lea	colorwk2+$20*2,a2
	moveq	#8-1,d1
?loop2:
	move.l	(a1),(a2)+
	clr.l	(a1)+
	dbra	d1,?loop2

	move.b	#$91,d0			; map BGM set
	jsr	bgmset	;@@@	bsr.w	bgmset

	move.w	#30*60-1,waittimer	; 11?00 sec

	clr.w	dualmode		; dual mode clear

	clr.l	scra_h_posit
	clr.l	scra_v_posit

	move.b	#contint_fl,int_flg
	bsr.w	sync
	tv_on
	bsr.w	fadein			; fade in
selectloop:
	move.b	#contint_fl,int_flg
	bsr.w	sync
	di
	bsr.w	spselectwrt2
	bsr.w	spselect
	bsr.w	spselectwrt
	ei
	lea	resultwrttbl,a2
	jsr	efectwrtsub	;@@@	bsr.w	efectwrtsub

	move.b	swdata1+1,d0
	or.b	swdata2+1,d0
	andi.b	#$80,d0
	bne.b	selectend
	bra.w	selectloop
*	tst.w	waittimer
*	bne.w	selectloop
selectend:
	bsr.w	spwincntadrset
	bmi.b	?jump
	move.w	#$ed,d0			; hazure se
	jsr	soundset	;@@@	bsr.w	soundset
	bra.w	selectloop
?jump:
	moveq	#0,d0
	move.b	spselectcnt,d0
	add.w	d0,d0
	move.w	?tbl(pc,d0.w),d0
	bmi.b	?special
	move.w	d0,stageno
	move.w	#1,dualmode		; dual mode set
	move.b	#gamemd,gmmode
	move.b	#0,plflag
	move.b	#0,pl2flag
	moveq	#0,d0
	move.l	d0,plscore
	move.l	d0,pl2score
	move.l	#5000,extrascore
	move.l	#5000,extrascore2
	rts
?special:
	move.b	#4,spstageno
	move.b	#spgamemd,gmmode
	moveq	#1,d0
	move.w	d0,dualmode
	move.w	d0,vsgameflag
	rts
?tbl:
	dc.w	$0000,$0b00,$0c00,$ffff

spselect:
	move.b	swdata1+1,d0
	or.b	swdata2+1,d0
	move.b	d0,d1
	andi.b	#3,d0
	beq.b	?jump
	bchg.b	#1,spselectcnt
?jump:
	andi.b	#12,d1
	beq.b	?jump2
	bchg.b	#0,spselectcnt
?jump2:
	rts

spselectwrt:
	moveq	#0,d0
	move.b	spselectcnt,d0
	lsl.w	#4,d0
	lea	s_msgtbladr,a3
	lea	(a3,d0.w),a3

	move.w	#$6000,d0
	lea	selectwk0+02*17*2+02*2,a2
	movea.l	(a3)+,a1
	bsr.w	s_msgwrt
	lea	selectwk0+04*17*2+06*2,a2
	movea.l	(a3)+,a1
	bsr.w	s_msgwrt
	lea	selectwk0+06*17*2+06*2,a2
	movea.l	4(a3),a1
	bsr.w	spwincntadrset
	bmi.b	?jump
	lea	selectwk2+13*24,a1
?jump:
	moveq	#3-1,d1
?loop2:
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	lea	13*2(a2),a2
	dbra	d1,?loop2
	lea	selectwk0,a1
	move.l	(a3)+,d0
	moveq	#17-1,d1
	moveq	#12-1,d2
	jsr	boxwrt	;@@@	bsr.w	boxwrt
	lea	zoneselectcolor,a1
	moveq	#0,d0
	move.b	(a3),d0
	lsl.w	#5,d0
	lea	(a1,d0.w),a1
	lea	colorwk+$20*2,a2
	moveq	#8-1,d1
?loop:
	move.l	(a1)+,(a2)+
	dbra	d1,?loop
	rts

spwincntadrset:
	moveq	#0,d0
	move.b	spselectcnt,d0
	move.w	d0,d1
	add.w	d0,d0
	add.w	d1,d0
	add.w	d0,d0
	lea	wincntwk0,a5
	lea	(a5,d0.w),a5
	move.w	(a5),d0
	add.w	2(a5),d0
	rts

spselectwrt2:
	moveq	#0,d0
	move.b	spselectcnt,d0
	lsl.w	#4,d0
	lea	s_msgtbladr,a3
	lea	(a3,d0.w),a3
	moveq	#0,d0
	lea	selectwk1+02*17*2+02*2,a2
	movea.l	(a3)+,a1
	bsr.w	s_msgwrt
	lea	selectwk1+04*17*2+06*2,a2
	movea.l	(a3)+,a1
	bsr.w	s_msgwrt
	lea	selectwk1+06*17*2+06*2,a2
	lea	selectwk2+15*24,a1
	bsr.w	spwincntadrset
	bmi.b	?jump
	lea	selectwk2+13*24,a1
?jump:
	moveq	#3-1,d1
?loop2:
	move.l	(a1)+,(a2)+
	move.l	(a1)+,(a2)+
	lea	13*2(a2),a2
	dbra	d1,?loop2
	lea	selectwk1,a1
	move.l	(a3)+,d0
	moveq	#17-1,d1
	moveq	#12-1,d2
	jmp	boxwrt	;@@@	bra.w	boxwrt

dclv	macro	dclv1,dclv2,dclv3,dclv4,dclv5
	dc.l	(dclv1),(dclv2)
	dc.l	(($3fff&(dclv3))+$4000)*$10000+(($1c000&(dclv3)).shr.14)
	dc.l	((dclv4)*$1000000+((dclv5)&$ffffff))
	endm

s_msgtbladr:
	dclv	r_zonename0,r_zonename5,scrabase+02*64*2+02*2,00,selectwk2+00*24
	dclv	r_zonename1,r_zonename5,scrabase+02*64*2+22*2,05,selectwk2+05*24
	dclv	r_zonename2,r_zonename5,scrabase+15*64*2+02*2,06,selectwk2+06*24
	dclv	r_zonename4,r_zonename6,scrabase+15*64*2+22*2,12,selectwk2+12*24

s_msgwrt:
	moveq	#0,d1
	move.b	(a1)+,d1
?loop:
	move.b	(a1)+,d0
	move.w	d0,(a2)+
	dbra	d1,?loop
	rts

;------------------------------------------------------------------------------
optionwk0	equ	workram+$160*0
optionwk1	equ	workram+$160*1
optionwk2	equ	workram+$160*2
;------------------------------------------------------------------------------
option2:
	lea	optionwk0,a1
	lea	spoptionmap,a0
	move.w	#$0070,d0
	bsr.w	mapdevr

	lea	optionwk1,a1
	lea	spoptionmap,a0
	move.w	#$2070,d0
	bsr.w	mapdevr

	clr.b	spoptioncnt
	bsr.w	spoptionwrt
	addq.b	#1,spoptioncnt
	bsr.w	spoptionwrt2
	addq.b	#1,spoptioncnt
	bsr.w	spoptionwrt2

	clr.b	spoptioncnt
	clr.b	ringctrflag
	clr.w	efectwk
	lea	resultwrttbl,a2
	jsr	efectwrtsub	;@@@	bsr.w	efectwrtsub

	moveq	#38,d0			; option color set
	bsr.w	colorset

	move.b	#$91,d0			; map BGM set
	jsr	bgmset	;@@@	bsr.w	bgmset

	clr.w	dualmode		; dual mode clear

	clr.l	scra_h_posit
	clr.l	scra_v_posit

	clr.w	kakurecnt
	clr.w	kakurecnt2

	move.b	#contint_fl,int_flg
	bsr.w	sync
	tv_on
	bsr.w	fadein			; fade in
optionloop:
	move.b	#contint_fl,int_flg
	bsr.w	sync
	di
	bsr.w	spoptionwrt2
	bsr.w	spoption
	bsr.w	spoptionwrt
	ei
	lea	resultwrttbl,a2
	jsr	efectwrtsub	;@@@	bsr.w	efectwrtsub

	move.b	swdata1+1,d0
	or.b	swdata2+1,d0
	andi.b	#$80,d0
	bne.b	optionend
	bra.w	optionloop
optionend:
	move.b	spoptioncnt,d0
	bne.b	?jump
	moveq	#0,d0
	move.w	d0,dualmode
	move.w	d0,vsgameflag
	move.w	d0,stageno
	move.b	#gamemd,gmmode
	rts
?jump:
	subq.b	#1,d0
	bne.b	?jump2
	moveq	#1,d0
	move.w	d0,dualmode
	move.w	d0,vsgameflag
	move.b	#selectmd,gmmode
	move.b	#0,spselectcnt
	move.w	#0,playermode
	rts
?jump2:
	move.b	#logomd,gmmode
	rts

spoption:
	moveq	#0,d2
	move.b	spoptioncnt,d2
	move.b	swdata1+1,d0
	or.b	swdata2+1,d0
	btst	#0,d0	;@@@	btst.b	#0,d0		;up lever check
	beq.b	?jump
	subq.b	#1,d2
	bcc.b	?jump
	move.b	#2,d2
?jump:
	btst	#1,d0	;@@@	btst.b	#1,d0		;down lever check
	beq.b	?jump2
	addq.b	#1,d2
	cmpi.b	#3,d2
	bcs.b	?jump2
	moveq	#0,d2
?jump2:
	move.b	d2,spoptioncnt
	lsl.w	#2,d2
	move.b	spoptiontbl(pc,d2.w),d3
	movea.l	spoptiontbl(pc,d2.w),a1
	move.w	(a1),d2
	btst	#2,d0	;@@@	btst.b	#2,d0		;left lever check
	beq.b	?jump3
	subq.b	#1,d2
	bcc.b	?jump3
	move.b	d3,d2
?jump3:
	btst	#3,d0	;@@@	btst.b	#3,d0		;right lever check
	beq.b	?jump4
	addq.b	#1,d2
	cmp.b	d3,d2
	bls.b	?jump4
	moveq	#0,d2
?jump4:
	btst	#6,d0	;@@@	btst.b	#6,d0		;right lever check
	beq.b	?jump5
	addi.b	#$10,d2
	cmp.b	d3,d2
	bls.b	?jump5
	moveq	#0,d2
?jump5:
	move.w	d2,(a1)
	cmpi.b	#2,spoptioncnt
	bne.b	?jump6
	andi.w	#$30,d0
	beq.b	?jump6
	move.w	soundcnt,d0
	addi.w	#$80,d0
	jsr	bgmset	;@@@	bsr.w	bgmset
	lea	sdkakuretable,a0
	lea	sdkakuretable1,a2
	lea	kakureflag,a1
	moveq	#0,d2
	bsr.w	sdkakurechk
?jump6:
	rts
spoptiontbl:
	dc.l	($03*$1000000+playermodes).and.$ffffffff	;@@@	dc.l	$03*$1000000+playermodes
	dc.l	($02*$1000000+itemflag).and.$ffffffff		;@@@	dc.l	$02*$1000000+itemflag
	dc.l	($80*$1000000+soundcnt).and.$ffffffff		;@@@	dc.l	$80*$1000000+soundcnt

spoptionwrt:
	bsr.w	spopmsgadrset
	moveq	#0,d1
	move.b	spoptioncnt,d1
	lsl.w	#3,d1
	lea	s_msgtbladr2,a3
	lea	(a3,d1.w),a3

	move.w	#$6000,d0
	lea	optionwk0+01*22*2+02*2,a2
	movea.l	(a3)+,a1
	bsr.w	s_msgwrt
	lea	optionwk0+04*22*2+03*2,a2

	moveq	#0,d1
	cmpi.b	#2,spoptioncnt
	beq.b	?jump2
	move.b	spoptioncnt,d1
	lsl.w	#2,d1
	lea	spoptiontbl(pc),a1
	movea.l	(a1,d1.w),a1
	move.w	(a1),d1
	lsl.w	#2,d1
?jump2:
	movea.l	(a4,d1.w),a1
	bsr.w	s_msgwrt
	cmpi.b	#2,spoptioncnt
	bne.b	?jump3
	lea	optionwk0+04*22*2+09*2,a2
	bsr.w	spsoundset
?jump3:
	lea	optionwk0,a1
	move.l	(a3)+,d0
	moveq	#22-1,d1
	moveq	#08-1,d2
	jmp	boxwrt	;@@@	bra.w	boxwrt

spoptionwrt2:
	bsr.w	spopmsgadrset
	moveq	#0,d1
	move.b	spoptioncnt,d1
	lsl.w	#3,d1
	lea	s_msgtbladr2,a3
	lea	(a3,d1.w),a3

	moveq	#0,d0
	lea	optionwk1+01*22*2+02*2,a2
	movea.l	(a3)+,a1
	bsr.w	s_msgwrt
	lea	optionwk1+04*22*2+03*2,a2
	moveq	#0,d1
	cmpi.b	#2,spoptioncnt
	beq.b	?jump2
	move.b	spoptioncnt,d1
	lsl.w	#2,d1
	lea	spoptiontbl(pc),a1
	movea.l	(a1,d1.w),a1
	move.w	(a1),d1
	lsl.w	#2,d1
?jump2:
	movea.l	(a4,d1.w),a1
	bsr.w	s_msgwrt
	cmpi.b	#2,spoptioncnt
	bne.b	?jump3
	lea	optionwk1+04*22*2+09*2,a2
	bsr.w	spsoundset
?jump3:
	lea	optionwk1,a1
	move.l	(a3)+,d0
	moveq	#22-1,d1
	moveq	#08-1,d2
	jmp	boxwrt	;@@@	bra.w	boxwrt

spopmsgadrset:
	lea	optionmsgadr,a4
	tst.b	mdstatus		; mega drive status (Japan or Us)
	bpl.b	?jump0
	lea	optionmsgadr2,a4
?jump0:
	tst.b	spoptioncnt
	beq.b	?jump
	lea	optionmsgadr3,a4
?jump:
	cmpi.b	#2,spoptioncnt
	bne.b	?jump1
	lea	optionmsgadr4,a4
?jump1:
	rts

spsoundset:
	move.w	soundcnt,d1
	move.b	d1,d2
	lsr.b	#4,d1
	bsr.b	sphexset
	move.b	d2,d1
sphexset:
	andi.w	#$000f,d1
	cmpi.b	#$0a,d1
	bcs.b	?jump
	addi.b	#aa-s9-1,d1
?jump:
	addi.b	#$10,d1
	move.b	d1,d0
	move.w	d0,(a2)+
	rts

dclv2	macro	dclv21,dclv22
	dc.l	(dclv21)
	dc.l	(($3fff&(dclv22))+$4000)*$10000+(($1c000&(dclv22)).shr.14)
	endm

s_msgtbladr2:
	dclv2	r_playerselect,scrabase+03*64*2+09*2
	dclv2	r_vsitems,scrabase+11*64*2+09*2
	dclv2	r_soundtest,scrabase+19*64*2+09*2

optionmsgadr:
	dc.l	r_sonicmiles
	dc.l	r_soniconly
	dc.l	r_milesonly
optionmsgadr2:
	dc.l	r_sonictails
	dc.l	r_soniconly
	dc.l	r_tailsonly
optionmsgadr3:
	dc.l	r_allkinditems
	dc.l	r_teleport
optionmsgadr4:
	dc.l	r_soundno

;------------------------------------------------------------------------------
rdselectwk0	equ	workram
rdselectwk1	equ	workram+40*28*2
;------------------------------------------------------------------------------
rdselect2:
	lea	rdselectwk0,a1
	lea	rdselectmap,a0
	move.w	#$0000,d0
	bsr.w	mapdevr
	boxset	rdselectwk0,scrabase+00*64*2+00*2,40,28
	moveq	#0,d3
	bsr.w	soundcntwrt

	lea	rdselectwk1,a1
	lea	zoneselectmap,a0
	move.w	#$0090,d0
	bsr.w	mapdevr
	bsr.w	zonepicwrt

	clr.w	playermode
	clr.w	resultno
	clr.b	ringctrflag
	clr.w	efectwk
	lea	resultwrttbl,a2
	jsr	efectwrtsub	;@@@	bsr.w	efectwrtsub

	moveq	#38,d0			; rdselect color set
	bsr.w	colorset

	lea	colorwk+$20*2,a1
	lea	colorwk2+$20*2,a2
	moveq	#8-1,d1
?loop2:
	move.l	(a1),(a2)+
	clr.l	(a1)+
	dbra	d1,?loop2

	move.b	#$91,d0			; map BGM set
	jsr	bgmset	;@@@	bsr.w	bgmset

	move.w	#30*60-1,waittimer	; 11?00 sec

	clr.w	dualmode		; dual mode clear

	clr.l	scra_h_posit
	clr.l	scra_v_posit

	clr.w	kakurecnt
	clr.w	kakurecnt2

	move.b	#contint_fl,int_flg
	bsr.w	sync
	tv_on
	bsr.w	fadein			; fade in
rdselectloop:
	move.b	#contint_fl,int_flg
	bsr.w	sync
	di
	moveq	#0,d3
	bsr.w	rdselectwrt
	bsr.w	optselect
	move.w	#$6000,d3
	bsr.w	rdselectwrt
	bsr.w	zonepicwrt
	ei
	lea	resultwrttbl,a2
	jsr	efectwrtsub	;@@@	bsr.w	efectwrtsub

	move.b	swdata1+1,d0
	or.b	swdata2+1,d0
	andi.b	#$80,d0
	bne.b	rdselectend
	bra.w	rdselectloop
rdselectend:
	move.w	advacnt,d0
	add.w	d0,d0
	move.w	?rdselecttbl(pc,d0.w),d0
	bmi.w	?advajump
	cmpi.w	#$4000,d0
	bne.b	?jump2
	move.b	#spgamemd,gmmode
	clr.w	stageno
	move.b	#3,pl_suu
	move.b	#3,pl2_suu
	moveq	#0,d0
	move.w	d0,plring
	move.l	d0,pltime
	move.l	d0,plscore
	move.w	d0,pl2ring
	move.l	d0,pl2time
	move.l	d0,pl2score
	move.l	#5000,extrascore
	move.l	#5000,extrascore2
	move.w	playermodes,playermode
	rts
?advajump:
	move.b	#logomd,gmmode
	rts
?rdselecttbl:
	dc.w	$0000,$0001
	dc.w	$0d00,$0d01
	dc.w	$0f00,$0f01
	dc.w	$0c00,$0c01
	dc.w	$0700,$0701
	dc.w	$0b00,$0b01
	dc.w	$0a00,$0a01
	dc.w	$0400,$0401,$0500
	dc.w	$1000
	dc.w	$0600
	dc.w	$0e00
	dc.w	$4000
	dc.w	$ffff
?jump2:
	andi.w	#$3fff,d0
	move.w	d0,stageno
	move.b	#gamemd,gmmode
	move.b	#3,pl_suu
	move.b	#3,pl2_suu
	moveq	#0,d0
	move.w	d0,plring
	move.l	d0,pltime
	move.l	d0,plscore
	move.w	d0,pl2ring
	move.l	d0,pl2time
	move.l	d0,pl2score
	move.b	d0,continue_suu
	move.l	#5000,extrascore
	move.l	#5000,extrascore2

	move.b	#$f9,d0			; fade out set
	jsr	soundset	;@@@	bsr.w	soundset		; sound set
	moveq	#0,d0
	move.w	d0,vsgameflag
	move.w	d0,dualmode

	ifnz	0
	btst.b	#4,swdata1+0
	bne.b	?demo

	move.w	stageno,d0
	andi.w	#$1f00,d0
	lsl.w	#2,d0
	lea	$fe8000,a1
	lea	(a1,d0.w),a1
	move.w	#$400/2-1,d0
?loop:
	clr.w	(a1)+
	dbra	d0,?loop

	cmpi.w	#$0000,stageno
	bne.b	?jump
	move.w	#1,dualmode
?jump:

*	memclr	$fe8000,$4000/4-1
	tst.b	stageno
	bne.b	?jump3
	memclr	$fec000,$4000/4-1
?jump3:
	rts

?demo:
	move.w	#1,demoflag
	move.b	#demomd,gmmode
	cmpi.w	#$0000,stageno
	bne.b	?demo2
	move.w	#1,dualmode
?demo2:
	endif
	rts
;------------------------------------------------------------------------------
menuvsize	equ	22-1

optselect:
	move.b	swdata1+1,d1
	andi.b	#%00000011,d1
	bne.b	?jump
	subq.w	#1,advatimer
	bpl.b	?end
?jump:
	move.w	#11,advatimer
	move.b	swdata1+0,d1
	andi.b	#%00000011,d1
	beq.b	?end
	move.w	advacnt,d0
	btst.l	#0,d1			*up lever check
	beq.b	?jump2
	subq.w	#1,d0
	bcc.b	?jump2
	moveq	#menuvsize,d0
?jump2:
	btst.l	#1,d1			*down lever check
	beq.b	?jump3
	addq.w	#1,d0
	cmpi.w	#menuvsize+1,d0
	bcs.b	?jump3
	moveq	#0,d0
?jump3:
	move.w	d0,advacnt
	rts
?end:
	cmpi.w	#menuvsize,advacnt
	bne.b	?lrleverchk
	move.w	soundcnt,d0
	move.b	swdata1+1,d1
	btst.l	#2,d1			*left lever check
	beq.b	?jump4
	subq.b	#1,d0
	bcc.b	?jump4
	moveq	#$80-1,d0
?jump4:
	btst.l	#3,d1			*right lever check
	beq.b	?jump5
	addq.b	#1,d0
	cmpi.w	#$80,d0
	bcs.b	?jump5
	moveq	#0,d0
?jump5:
	btst.l	#6,d1			*a button check
	beq.b	?jump6
	addi.b	#$10,d0
	andi.b	#$7f,d0
?jump6:
	move.w	d0,soundcnt
	andi.w	#$30,d1			*b & c button check
	beq.b	?end2
	move.w	soundcnt,d0
	addi.w	#$80,d0
	jsr	bgmset	;@@@	bsr.w	bgmset
	lea	sdkakuretable2,a0
	lea	sdkakuretable3,a2
	lea	kakureflag+2,a1
	moveq	#1,d2
	bsr.w	sdkakurechk
?end2:
	rts

?lrleverchk:
	move.b	swdata1+1,d1
	andi.b	#$0c,d1
	beq.b	?lrleverchke
	move.w	advacnt,d0
	move.b	?lrlevertbl(pc,d0.w),d0
	move.w	d0,advacnt
?lrleverchke:
	rts
?lrlevertbl:
	dc.b	14,15,17,17,18,18,19,19,20,20,21,21,12,13
	dc.b	00,01,01,02,04,06,08,10

;------------------------------------------------------------------------------
rdselectwrt:
	lea	rdselectwk0,a4
	lea	rdselecttbl,a5
	lea	vdp_data,a6

	moveq	#0,d0
	move.w	advacnt,d0
	lsl.w	#2,d0
	lea	(a5,d0.w),a3
	moveq	#0,d0
	move.b	(a3),d0
	mulu	#40*2,d0
	moveq	#0,d1
	move.b	1(a3),d1
	add.w	d1,d0
	lea	(a4,d0.w),a1
	moveq	#0,d1
	move.b	(a3),d1
	lsl.w	#7,d1
	add.b	1(a3),d1
	addi.w	#scrabase,d1
	lsl.l	#2,d1
	lsr.w	#2,d1
	ori.w	#$4000,d1
	swap	d1
	move.l	d1,4(a6)

	moveq	#14-1,d2
?loop2:
	move.w	(a1)+,d0
	add.w	d3,d0
	move.w	d0,(a6)
	dbra	d2,?loop2

	addq.w	#2,a3
	moveq	#0,d0
	move.b	(a3),d0
	beq.b	?jump
	mulu	#40*2,d0
	moveq	#0,d1
	move.b	1(a3),d1
	add.w	d1,d0
	lea	(a4,d0.w),a1
	moveq	#0,d1
	move.b	(a3),d1
	lsl.w	#7,d1
	add.b	1(a3),d1
	addi.w	#scrabase,d1
	lsl.l	#2,d1
	lsr.w	#2,d1
	ori.w	#$4000,d1
	swap	d1
	move.l	d1,4(a6)

	move.w	(a1)+,d0
	add.w	d3,d0
	move.w	d0,(a6)
?jump:
	cmpi.w	#menuvsize,advacnt
	bne.b	?jump2
	bsr.w	soundcntwrt
?jump2:
	rts
soundcntwrt:
	svram	scrabase+18*64*2+34*2
	move.w	soundcnt,d0
	move.b	d0,d2
	lsr.b	#4,d0
	bsr.b	?hexwrt
	move.b	d2,d0
?hexwrt:
	andi.w	#$000f,d0
	cmpi.b	#$0a,d0
	bcs.b	?jump
	addi.b	#aa-s9-1,d0
?jump:
	addi.b	#$10,d0
	add.w	d3,d0
	move.w	d0,(a6)
	rts
;------------------------------------------------------------------------------
zonepicwrt:
	move.w	advacnt,d0
	lea	zonepictbl,a3
	lea	(a3,d0.w),a3
	lea	rdselectwk1,a1
	moveq	#0,d0
	move.b	(a3),d0
	lsl.w	#3,d0
	move.w	d0,d1
	add.w	d0,d0
	add.w	d1,d0
	lea	(a1,d0.w),a1
	svreg	scrabase+22*64*2+27*2,d0
	moveq	#04-1,d1
	moveq	#03-1,d2
	jsr	boxwrt	;@@@	bsr.w	boxwrt
	lea	zoneselectcolor,a1
	moveq	#0,d0
	move.b	(a3),d0
	lsl.w	#5,d0
	lea	(a1,d0.w),a1
	lea	colorwk+$20*2,a2
	moveq	#8-1,d1
?loop:
	move.l	(a1)+,(a2)+
	dbra	d1,?loop
	rts
zonepictbl:
	dc.b	0,0,7,7,8,8,6,6,2,2,5,5,4,4,1,1,1,9,10,11,12,14

;------------------------------------------------------------------------------
rdselecttbl:
	dc.w	03*$100+03*2,03*$100+18*2
	dc.w	03*$100+03*2,04*$100+18*2

	dc.w	06*$100+03*2,06*$100+18*2
	dc.w	06*$100+03*2,07*$100+18*2

	dc.w	09*$100+03*2,09*$100+18*2
	dc.w	09*$100+03*2,10*$100+18*2

	dc.w	12*$100+03*2,12*$100+18*2
	dc.w	12*$100+03*2,13*$100+18*2

	dc.w	15*$100+03*2,15*$100+18*2
	dc.w	15*$100+03*2,16*$100+18*2

	dc.w	18*$100+03*2,18*$100+18*2
	dc.w	18*$100+03*2,19*$100+18*2

	dc.w	21*$100+03*2,21*$100+18*2
	dc.w	21*$100+03*2,22*$100+18*2


	dc.w	03*$100+22*2,03*$100+36*2
	dc.w	03*$100+22*2,04*$100+36*2
	dc.w	03*$100+22*2,05*$100+36*2

	dc.w	06*$100+22*2,0

	dc.w	09*$100+22*2,0

	dc.w	12*$100+22*2,0

	dc.w	15*$100+22*2,0

	dc.w	18*$100+22*2,18*$100+36*2

;------------------------------------------------------------------------------
sdkakurechk:
	move.w	kakurecnt,d0		; kakure counter
	adda.w	d0,a0
	move.w	soundcnt,d0
	cmp.b	(a0),d0
	bne.b	?jump
	addq.w	#1,kakurecnt		; kakure counter
	tst.b	1(a0)
	bne.b	?jump2
	move.w	#$101,(a1)
	move.b	#$b5,d0			; ring se set
	jsr	soundset	;@@@	bsr.w	soundset		; sound set
?jump:
	move.w	#0,kakurecnt
?jump2:
	move.w	kakurecnt2,d0		; kakure counter
	adda.w	d0,a2
	move.w	soundcnt,d0
	cmp.b	(a2),d0
	bne.b	?jump4
	addq.w	#1,kakurecnt2		; kakure counter
	tst.b	1(a2)
	bne.b	?jump5
	tst.w	d2
	bne.b	?jump3
	move.b	#15,continue_suu
	move.b	#$3f,d0			; continue set
	jsr	bgmset		;@@@	bsr.w	bgmset			; bgm set
	bra.b	?jump4
?jump3:
	move.w	#7,chaoscnt
	move.b	#$9d,d0			; chaos emerald bgm
	jsr	bgmset		;@@@	bsr.w	bgmset			; bgm set
?jump4:
	move.w	#0,kakurecnt2
?jump5:
	rts
sdkakuretable:
	dc.b	$19,$65,$09,$17,$00
sdkakuretable1:
	dc.b	$01,$01,$02,$04,$00
sdkakuretable2:
	dc.b	$01,$09,$09,$02,$01,$01,$02,$04,$00
sdkakuretable3:
	dc.b	$04,$01,$02,$06,$00
;;;	even
;------------------------------------------------------------------------------
sc		equ	$00
s0		equ	$10
s1		equ	$11
s2		equ	$12
s3		equ	$13
s4		equ	$14
s5		equ	$15
s6		equ	$16
s7		equ	$17
s8		equ	$18
s9		equ	$19
st		equ	$1a
mc		equ	$1b
co		equ	$1c
pi		equ	$1d

aa		equ	$1e
bb		equ	$1f
cc		equ	$20
dd		equ	$21
ee		equ	$22
ff		equ	$23
gg		equ	$24
hh		equ	$25
ii		equ	$26
jj		equ	$27
kk		equ	$28
ll		equ	$29
mm		equ	$2a
nn		equ	$2b
oo		equ	$2c
pp		equ	$2d
qq		equ	$2e
rr		equ	$2f
ss		equ	$30
tt		equ	$31
uu		equ	$32
vv		equ	$33
ww		equ	$34
xx		equ	$35
yy		equ	$36
zz		equ	$37

r_playerselect:
	;	* PLAYER SELECT *
	dc.b	17-1,st,sc,pp,ll,aa,yy,ee,rr,sc,ss,ee,ll,ee,cc,tt,sc,st
r_sonicmiles:
	;	SONIC AND MILES
	dc.b	15-1,ss,oo,nn,ii,cc,sc,aa,nn,dd,sc,mm,ii,ll,ee,ss
r_sonictails:
	;	SONIC AND TAILS
	dc.b	15-1,ss,oo,nn,ii,cc,sc,aa,nn,dd,sc,tt,aa,ii,ll,ss
r_soniconly:
	;	SONIC ALONE
	dc.b	15-1,ss,oo,nn,ii,cc,sc,aa,ll,oo,nn,ee,sc,sc,sc,sc
r_milesonly:
	;	MILES ALONE
	dc.b	15-1,mm,ii,ll,ee,ss,sc,aa,ll,oo,nn,ee,sc,sc,sc,sc
r_tailsonly:
	;	TAILS ALONE
	dc.b	15-1,tt,aa,ii,ll,ss,sc,aa,ll,oo,nn,ee,sc,sc,sc,sc

r_vsitems:
	;	* VS MODE ITEMS *
	dc.b	17-1,st,sc,vv,ss,sc,mm,oo,dd,ee,sc,ii,tt,ee,mm,ss,sc,st
r_allkinditems:
	;	ALL KINDS ITEMS
	dc.b	15-1,aa,ll,ll,sc,kk,ii,nn,dd,ss,sc,ii,tt,ee,mm,ss
r_teleport:
	;	TELEPORT ONLY
	dc.b	15-1,tt,ee,ll,ee,pp,oo,rr,tt,sc,oo,nn,ll,yy,sc,sc

r_soundtest:
	;	*  SOUND TEST   *
	dc.b	17-1,st,sc,sc,ss,oo,uu,nn,dd,sc,tt,ee,ss,tt,sc,sc,sc,st
r_soundno:
	;	       00
	dc.b	15-1,sc,sc,sc,sc,sc,sc,s0,s0,sc,sc,sc,sc,sc,sc,sc

;------------------------------------------------------------------------------
zoneselectcolor:
	dc.w	$0000,$0000,$0048,$006a,$008e,$00ce,$0eee,$00e0
	dc.w	$00a4,$0082,$0062,$0000,$0e86,$0026,$0e42,$0c00
	dc.w	$0000,$0000,$0ce2,$0000,$0480,$0240,$0eee,$04ac
	dc.w	$006a,$0026,$0842,$0620,$0400,$0000,$0000,$0000
	dc.w	$0000,$0000,$0a26,$0c48,$0e8c,$00ce,$00c4,$0080
	dc.w	$0c00,$0000,$0eee,$0eea,$0ec8,$006e,$004a,$0028
	dc.w	$0000,$0000,$0048,$006a,$008e,$00ce,$0eee,$00e0
	dc.w	$00a4,$0082,$0062,$0808,$0a4a,$0026,$0626,$0404

	dc.w	$0000,$0000,$0048,$006a,$008e,$00ce,$0eee,$00e0
	dc.w	$00a4,$0082,$0062,$0400,$0e86,$006e,$0e42,$0c00
	dc.w	$0000,$0000,$0ce2,$08c0,$0480,$0240,$0eee,$02ac
	dc.w	$006a,$0026,$0aa6,$0000,$060a,$0408,$0204,$0000
	dc.w	$0000,$0000,$0c06,$0c0a,$0c6e,$0068,$008a,$0000
	dc.w	$02ce,$00ec,$00ae,$006e,$0eee,$0000,$000e,$00c4
	dc.w	$0000,$0000,$0eee,$0aaa,$0000,$0666,$0444,$0e40
	dc.w	$0c00,$0800,$00ce,$028e,$000e,$0084,$0062,$0020

	dc.w	$0000,$0000,$06ce,$04ac,$028a,$0068,$0046,$00e8
	dc.w	$00c4,$0080,$0040,$0eee,$0c00,$0ec0,$0860,$0000
	dc.w	$0000,$0000,$0eee,$0eca,$0e86,$0e64,$0e42,$06ae
	dc.w	$048a,$0268,$0246,$0024,$0888,$0444,$000e,$0008

	dc.w	$0000,$0000,$0eee,$0eca,$0e86,$0e64,$0e42,$06ae
	dc.w	$048a,$0268,$0246,$0024,$0888,$0444,$000e,$0008
	dc.w	$0000,$0000,$0e64,$0e86,$0ea8,$0eca,$0eee,$0000
	dc.w	$00ae,$006e,$0e22,$00e0,$0000,$0000,$0000,$0000

	dc.w	$0000,$0e20,$004e,$006e,$0048,$008c,$00ce,$08ee
	dc.w	$0800,$0400,$0000,$0ee8,$0e80,$0e60,$0000,$0000

	dc.w	$0000,$0000,$0a22,$0c42,$0000,$0e66,$0eee,$0aaa
	dc.w	$0888,$0444,$08ae,$046a,$000e,$0000,$00ee,$0000
	dc.w	$0000,$0000,$0a22,$0c42,$0000,$0e66,$0eee,$0aaa
	dc.w	$0888,$0444,$08ae,$046a,$000e,$0000,$00ee,$0000

;------------------------------------------------------------------------------
spselectmap:
	dc.b	$05,$03
	dc.w	$0001
	dc.w	$0000
	dc.b	$06,$60,$20,$9d,$07,$80,$57,$68,$86,$e0,$15,$da,$21,$b8,$05,$76
	dc.b	$88,$6e,$01,$53,$06,$10,$9e,$0a,$13,$a2,$1b,$80,$54,$c1,$84,$2c
	dc.b	$04,$e8,$86,$e0,$15,$3a,$22,$a1,$0b,$e0,$31,$3a,$21,$b8,$05,$4e
	dc.b	$88,$a8,$42,$f8,$0c,$4e,$88,$6e,$01,$53,$81,$20,$08,$43,$40,$4e
	dc.b	$88,$60,$66,$10,$02,$00,$70,$66,$93,$03,$f8
;;;	even

spoptionmap:
	dc.b	$05,$00
	dc.w	$0001
	dc.w	$0000
	dc.b	$06,$78,$a0,$88,$27,$d2,$07,$81,$5f,$4a,$89,$b8,$15,$f4,$a8,$9b
	dc.b	$81,$5f,$4a,$89,$b8,$15,$f4,$a8,$9a,$8b,$e7,$c2,$0c,$39,$44,$f2
	dc.b	$9f,$38,$73,$81,$4f,$e0
;;;	even

rdselectmap:
	dc.b	$07,$0d
	dc.w	$0010
	dc.w	$4000
	dc.b	$7d,$f7,$df,$7d,$f7,$da,$f6,$11,$05,$41,$10,$5e,$0f,$05,$21,$0c
	dc.b	$00,$12,$84,$c1,$48,$52,$97,$00,$45,$2f,$21,$50,$44,$18,$85,$e1
	dc.b	$60,$5a,$16,$05,$21,$30,$60,$9f,$00,$45,$f5,$38,$02,$4f,$a1,$c0
	dc.b	$12,$7d,$f5,$b8,$02,$6a,$fe,$08,$02,$50,$88,$2a,$09,$82,$00,$78
	dc.b	$29,$80,$02,$d0,$a4,$1e,$0a,$c3,$18,$03,$80,$22,$97,$80,$c0,$28
	dc.b	$0d,$a0,$00,$80,$25,$07,$83,$00,$89,$f6,$b8,$02,$4f,$be,$fb,$fe
	dc.b	$c1,$e0,$b8,$32,$07,$83,$10,$98,$20,$80,$02,$f0,$c8,$26,$0a,$d2
	dc.b	$e0,$08,$a5,$f0,$34,$09,$82,$b0,$92,$00,$08,$c2,$c0,$bc,$31,$0b
	dc.b	$c2,$20,$c0,$30,$7d,$6e,$00,$93,$ef,$be,$ff,$b0,$80,$1e,$0c,$02
	dc.b	$60,$ac,$2c,$80,$02,$b0,$98,$24,$09,$43,$14,$b8,$02,$29,$51,$08
	dc.b	$7b,$03,$c1,$88,$4b,$00,$04,$41,$20,$48,$fb,$5c,$01,$27,$df,$7d
	dc.b	$fa,$21,$2c,$10,$a5,$0e,$41,$88,$58,$16,$ad,$c0,$11,$4b,$e0,$60
	dc.b	$16,$84,$41,$00,$4c,$0f,$05,$30,$00,$60,$18,$83,$c1,$20,$44,$fa
	dc.b	$dc,$01,$27,$df,$7d,$ff,$41,$50,$6c,$18,$06,$21,$30,$41,$00,$04
	dc.b	$00,$f0,$66,$11,$27,$c0,$11,$4b,$d8,$60,$16,$06,$41,$58,$43,$00
	dc.b	$06,$21,$10,$60,$18,$c0,$00,$d0,$1c,$41,$00,$69,$f5,$38,$02,$4f
	dc.b	$be,$e4,$2c,$02,$8e,$9b,$87,$ce,$85,$80,$31,$e0,$2c,$09,$82,$98
	dc.b	$00,$2c,$08,$02,$20,$78,$2b,$54,$05,$2a,$69,$f9,$3d,$37,$d7,$01
	dc.b	$4a,$7a,$a4,$2d,$5f,$17,$ac,$fb,$b4,$b5,$88,$7a,$be,$2f,$69,$f7
	dc.b	$69,$6b,$70,$f5,$7c,$5e,$eb,$ee,$f0,$c0,$2b,$6b,$dc,$7d,$ec,$01
	dc.b	$f7,$60,$e0,$14,$b6,$5c,$5f,$3c,$1c,$01,$f7,$dd,$fe

;;;	even

zoneselectmap:
	dc.b	$08,$09
	dc.w	$0092
	dc.w	$4050
	dc.b	$bf,$00,$5f,$84,$2f,$c4,$17,$e3,$0b,$f2,$02,$37,$e5,$1b,$f3,$0d
	dc.b	$59,$c7,$9c,$d7,$3b,$cd,$b3,$75,$f9,$e2,$ad,$11,$87,$8d,$a3,$47
	dc.b	$61,$e3,$e8,$d2,$18,$79,$12,$ed,$d3,$df,$c0
;;;	even

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------

	end
