;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xref	disp_creditx,pre_title,cg_credit	; HAMANO

	xref	colorset,sync,bitdev,boxwrt,fadein,fadeout,soundset,soundinit,bgmset
	xref	colorset2,endasccg2,ascii,bitdevr,scr_set,scroll,Decompact
	xref	scrinit,aclchg,shtod,sqr,mapdevr,action,patset,clchgctr,unlze
	xref	mapset,mapwrt2,divdevwkclr,divdevcnt,divdevset2,clchgadva,advascroll
	xref	title_cg,titlesp_cg,newhand_cg,masciicg
	xref	emblem_map00,bg_a_map00,bg_a2_map00
*	xref	titleamap,titlebmap,titlecmap,titlecg,titlespcg
*	xref	staffcg
	xdef	adva

HA		equ	$0500
menuvsize	equ	24-1
skip_flg	set	$2f	;1:
;-------------------------------------------------------
;	adva
;-------------------------------------------------------

adva:
	move.b	#$fd,d0			; sound clr set
	bsr.w	bgmset			; sound set
	bsr.w	divdevwkclr
	bsr.w	fadeout			; fade out
	di
	lea	vdp_cmd,a6
	move.w	#$80*256+%00000100,(a6)	;h_int off
	move.w	#$82*256+%00110000,(a6)	;scroll_a base address = 0c000h
	move.w	#$84*256+%00000111,(a6)	;scroll_b base address = 0e000h
	move.w	#$90*256+%00000001,(a6)	;a,b_scroll (v_32,h_64)
	move.w	#$92*256+%00000000,(a6)	;window clear
	move.w	#$8b*256+%00000011,(a6)	;h_scroll a laster & v_scroll is all
	move.w	#$87*256+$20,(a6)	;back drop color = palet 2,0
	clr.b	waterflag

	move.w	#$8c*256+%10000001,(a6)	;none interres

	bsr.w	scrinit			; screen initiarize
	memclr	pbuffer,$400/4-1
	memclr	actwk00,$2000/4-1
	memclr	ramf7,$100/4-1
	memclr	rame0+$e00,$100/4-1

;================================================================ hamano
	svram	$0500*$20		; $0040
	lea	cg_credit,a0		; ending cg set
	bsr.w	bitdev

	lea	pre_title,a1
*	lea	pre_title_jpn,a1
*	tst.b	mdstatus
*	bpl.s	?nippon
*	lea	pre_title_us,a1
*?nippon:
	jsr	disp_creditx
;=======================================================================

	memclr	colorwk2,$80/4-1
	moveq	#03,d0			; game color set
	bsr.w	colorset
	bsr.w	fadein			; fade in
	di
*** SET CHARACTER ***
	svram	$0000*$20		; $0150
	lea	title_cg,a0		; title cg set
	bsr.w	bitdev

	svram	$0150*$20		; $02a2
	lea	titlesp_cg,a0		; title cg set
	bsr.w	bitdev

	svram	$0150*$20+$2a2*$20	; $000a
	lea	newhand_cg,a0		; title cg set
	bsr.w	bitdev

	svram	$0158*$20+$2a2*$20+$008*$20	; $0008
	lea	advaspcg,a0		; adva sprite cg set
	bsr.w	bitdev

	; set character
	svram	$680*$20		;$47
	lea	masciicg,a0		; mascii cg set
	bsr.w	bitdev

*	ldirvm	ascii,$540*$20,$29*$20/2
*	nop

	move.b	#0,plflag
	move.b	#0,pl2flag
	move.w	#0,editmode
	move.w	#0,demoflag
	move.w	#0,yu2
	move.w	#0,clchgtim
	move.w	#0,dualmode
	move.b	#0,ringctrflag


	bsr.w	fadeout			; fade out
	di

*** SET MAP ***
	lea	workram,a1
	lea	bg_a_map00,a0
	move.w	#$4000,d0
	bsr.w	mapdevr
	boxset	workram,scrbbase+00*64*2+00*2,40,28

	lea	workram,a1
	lea	bg_a2_map00,a0
	move.w	#$4000,d0
	bsr.w	mapdevr
	boxset	workram,scrbbase+00*64*2+40*2,24,28

	lea	workram,a1
	lea	emblem_map00,a0
	move.w	#$e000,d0		; $2000 + $4000 = $6000
	bsr.w	mapdevr
*** SET @1992 SEGA ***
	lea	workram+$858,a1
	lea	sega_map,a2
	moveq	#11-1,d6
?loop0:
	move.w	(a2)+,(a1)+
	dbra	d6,?loop0
	boxset	workram,scrabase+00*64*2+00*2,40,28

	memclr	colorwk,$100/4-1
	moveq	#01,d0			; adva color set
	bsr.w	colorset

;	move.b	#$99,d0			; title BGM set
;	bsr.w	bgmset

	move.b	#0,debugflag
	move.w	#0,dualmode

	move.w	#$280,waittimer		; 6?26 sec

;	memclr	actwk02,$40/4-1

*** SET ACTION ***
	clr.w	swdata1
	move.b	#advasp0_act,actwk01	; SONIC
	move.b	#$02,actwk01+userflag

;	move.b	#advasp0_act,actwk02	; MILES
;	move.b	#$04,actwk02+userflag
;
;	move.b	#advasp0_act,actwk03	; MASK LEFT
;	move.b	#$06,actwk03+userflag
;
;	move.b	#advasp0_act,actwk04	; MASK RIGHT
;	move.b	#$08,actwk04+userflag
;
;	move.b	#advasp0_act,actwk05	; FLASH
;	move.b	#$0a,actwk05+userflag
;
;	move.b	#advasp1_act,actwk10

?jumpjp:
	jsr	action
	jsr	patset

	moveq	#0,d0
	bsr.w	divdevset2

	move.w	#0,kakurecnt
	move.w	#0,kakurecnt2


*	move.w	#$0101,kakureflag
*	move.w	#$0101,kakureflag+2
	nop
	nop
	nop
	nop
	nop
	nop

	move.w	#$0004,plposiwkadr
	move.w	#$0000,playposiwk

*2p vs init ***
	lea	wincntwk,a1
	moveq	#4*3-1,d0
?loop:
	move.w	#$ffff,(a1)+
	dbra	d0,?loop

	move.w	#-$280,scra_h_posit
***************
	tv_on
	bsr.w	fadein			; fade in
advaloop:
	move.b	#advaint_fl,int_flg
	bsr.w	sync

	jsr	action
	jsr	advascroll	;@@@	bsr.w	advascroll
	jsr	patset
	lea	sprbuf+4,a1
	moveq	#$00,d0
	moveq	#80-1,d6
?loop0:
	tst.w	(a1)
	bne.b	?100
	bchg	#2,d0
	move.w	d0,2(a1)
?100:
	addq.w	#$08,a1
	dbra	d6,?loop0

	bsr.w	divdevcnt

	bsr.w	kakurechk

	tst.w	waittimer
	beq.w	advaend2		; demo jump
	tst.b	actwk01+skip_flg
	beq.w	advaloop
	move.b	swdata1+1,d0
	or.b	swdata2+1,d0
	andi.b	#$80,d0
	beq.w	advaloop
advaend:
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
	bsr.w	soundset		; sound set

	moveq	#0,d0
	move.b	advaselect,d0
	bne.b	?jump
?1pgame:
	moveq	#0,d0
	move.w	d0,vsgameflag
	move.w	d0,dualmode
	move.w	d0,stageno
	tst.b	kakureflag
	beq.b	?1pgame2
	btst.b	#6,swdata1+0
	beq.b	?1pgame2
	move.b	#rdselectmd,gmmode
	rts
?1pgame2:
	move.w	d0,spstageno
	move.w	d0,chaoscnt
	move.l	d0,chaosflag+0
	move.l	d0,chaosflag+4
	rts
?jump:
	subq.b	#1,d0
	bne.b	?option
?vsgame:
	moveq	#1,d1
	move.w	d1,vsgameflag
	move.w	d1,dualmode
	moveq	#0,d0
	move.w	d0,chaoscnt
	move.l	d0,chaosflag+0
	move.l	d0,chaosflag+4
	move.b	#selectmd,gmmode
	move.b	#0,spselectcnt
	rts
?option:
	move.b	#optionmd,gmmode
	move.b	#0,spoptioncnt
	rts

advaend2:
	move.b	#$f9,d0			; fade out set
	bsr.w	soundset		; sound set

	move.w	demono,d0
	andi.w	#7,d0
	add.w	d0,d0
	move.w	advdemotbl(pc,d0.w),d0
	move.w	d0,stageno
	addq.w	#1,demono
	cmpi.w	#4,demono
	bcs.b	?jump
	move.w	#0,demono
?jump:
	move.w	#1,demoflag
	move.b	#demomd,gmmode
	cmpi.w	#$0000,stageno
	bne.b	?demo2
	move.w	#1,dualmode
?demo2:
*	cmpi.w	#$0000,d0
*	bne.b	?jump1
*	move.w	#1,dualmode
*?jump1:
*	cmpi.w	#$600,d0
*	bne.b	?jump2
*	move.b	#spgamemd,gmmode
*	clr.w	stageno
*	clr.b	spstageno
?jump2:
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
	rts
advdemotbl:
	dc.w	$0000,$0d00,$0f00,$0c00

;------------------------------------------------------------------------------
kakurechk:
	lea	kakuretable,a0
	move.w	kakurecnt,d0		; kakure counter
	adda.w	d0,a0
	move.b	swdata1+1,d0
	andi.b	#$0f,d0
	beq.b	?jump1
	cmp.b	(a0),d0
	bne.b	?jump0
	addq.w	#1,kakurecnt		; kakure counter
	tst.b	1(a0)
	bne.b	?jump1
	bchg.b	#7,mdstatus		; mega drive status (Japan or Us)
	move.b	#$b5,d0			; ring se set
	bsr.w	soundset		; sound set
?jump0:
	move.w	#0,kakurecnt
?jump1:
	rts
kakuretable:
	dc.b	$01,$02,$02,$02,$01,$00
*	dc.b	$01,$01,$02,$02,$04,$08,$04,$08,$00,$ff
;;;	even
;------------------------------------------------------------------------------
advaspcg:
	dc.w	$000a
	dc.b	$80
	dc.b	$04,$09,$14,$0a,$26,$3b,$34,$08,$74,$0b
	dc.b	$81
	dc.b	$02,$00,$25,$1b,$35,$1c,$47,$7c,$58,$fa,$78,$fb
	dc.b	$86
	dc.b	$06,$3d,$15,$18,$22,$01,$46,$3a,$55,$19,$66,$3c
	dc.b	$87
	dc.b	$05,$1a
	dc.b	$ff

	dc.b	$b9,$fd,$b1,$09,$09,$09,$09,$df,$45,$7d,$5c,$e4,$94,$44,$4c,$92
	dc.b	$ee,$92,$39,$70,$90,$90,$90,$90,$91,$e7,$d9,$75,$8d,$10,$9d,$fa
	dc.b	$63,$45,$74,$4f,$bb,$c6,$8f,$4a,$77,$5c,$b4,$44,$49,$c1,$83,$b4
	dc.b	$84,$84,$8e,$5d,$78,$3f,$3a,$29,$dd,$24,$79,$f6,$5e,$49,$44,$44
	dc.b	$c9,$28,$88,$f2,$79,$79,$d7,$c4,$d7,$5a,$1f,$89,$1e,$7d,$96,$88
	dc.b	$88,$88,$89,$38,$30,$76,$91,$bb,$8c,$8f,$d7,$45,$6d,$21,$32,$4f
	dc.b	$d5,$00
;;;	even

sega_map:
	dc.w	$0680+$0b,$0000+$00,$0680+$01,$0680+$09,$0680+$09,$0680+$02
	dc.w	$0000+$00,$0680+$20,$0680+$12,$0680+$14,$0680+$0e

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end





























	ifnz	0
	cmpi.b	#$c0,swdata1+0
	bne.w	advaend1
*	btst.b	#6,swdata1+0		; player1 switch data
*	beq.w	advaend1
	move.b	#$91,d0			; map BGM set
	bsr.w	bgmset
	moveq	#02,d0			; adva color set
	bsr.w	colorset2
	lea	hscrollbuff,a1
	moveq	#0,d0
	move.w	#$380/4-1,d1
?loop:
	move.l	d0,(a1)+
	dbra	d1,?loop
	move.l	d0,vscroll
	di
	lea	vdp_data,a6
	svram	scrbbase+00*64*2+00*2
	move.w	#64*32*2/4-1,d1
?loop2:
	move.l	d0,(a6)
	dbra	d1,?loop2
	bsr.w	optmsgset
advaloop2:
	move.b	#advaint_fl,int_flg
	bsr.w	sync
	bsr.w	optselect
	bsr.w	divdevcnt
	tst.l	divdevwk+0
	bne.b	advaloop2
	andi.b	#%11110000,swdata1+1	; player1 switch data
	beq.b	advaloop2
*	move.w	#0,dualmode
*	btst.b	#4,swdata1+0
*	beq.b	?dual
*	move.w	#1,dualmode
*?dual:
	move.w	advacnt,d0
	cmpi.w	#menuvsize,d0
	bne.b	?jump
	btst.b	#6,swdata1+1
	bne.b	advaloop2
	move.w	soundcnt,d0
	addi.w	#$80,d0
*	tst.b	kakureflag+3
*	beq.b	?jump000
*	cmpi.w	#$9f,d0
*	beq.b	?jump00
*	cmpi.w	#$9e,d0
*	beq.b	?jump01
*?jump000:
*	cmpi.w	#$93+1,d0
*	bcs.b	?jump0
*	cmpi.w	#$a0,d0
*	bcs.b	advaloop2
*?jump0:
	bsr.w	soundset
	bra.b	advaloop2
*?jump00:
*	move.b	#endingmd,gmmode
*	move.w	#$600,stageno
*	rts
*?jump01:
*	move.b	#enddemomd,gmmode
*	move.b	#$91,d0			; staff BGM set
*	bsr.w	soundset		; sound set
*	move.w	#00,enddemono
*	rts
?jump:
	add.w	d0,d0
	move.w	?opselecttbl(pc,d0.w),d0
	bmi.w	advaloop2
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
	rts
?opselecttbl:
	dc.w	$0000,$0001
*	dc.w	$0100,$0101
*	dc.w	$0200,$0201
*	dc.w	$0300,$0301
	dc.w	$0400,$0401
	dc.w	$0500	*,$0501
*	dc.w	$0600,$0601
	dc.w	$0700,$0701
	dc.w	$ffff,$ffff
*	dc.w	$0900,$0901
	dc.w	$0a00,$0a01
	dc.w	$0b00,$0b01
	dc.w	$0c00,$0c01
	dc.w	$0d00,$0d01
*	dc.w	$0e00,$0e01
	dc.w	$0f00,$0f01
	dc.w	$1000,$0600
	dc.w	$0e00
	dc.w	$4000,$0000
?jump2:
	andi.w	#$3fff,d0
	move.w	d0,stageno
advaend1:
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
	move.w	d0,spstageno
	move.w	d0,chaoscnt
	move.l	d0,chaosflag+0
	move.l	d0,chaosflag+4
	move.b	d0,continue_suu
	move.l	#5000,extrascore
	move.l	#5000,extrascore2

	move.b	#$f9,d0			; fade out set
	bsr.w	soundset		; sound set

	moveq	#0,d0
	move.b	advaselect,d0
	bne.b	?jump
?1pgame:
	moveq	#0,d0
	move.w	d0,vsgameflag
	move.w	d0,dualmode
*	memclr	$fe8000,$1000/4-1
*	memclr	$fec000,$1000/4-1
	rts
?jump:
	subq.b	#1,d0
	bne.b	?option
?vsgame:
	moveq	#1,d1
	move.w	d1,vsgameflag
	move.w	d1,dualmode
	move.b	#selectmd,gmmode
	move.b	#0,spselectcnt
	rts
?option:
	move.b	#optionmd,gmmode
	move.b	#0,spoptioncnt
	rts

kakuretable:
	dc.b	$01,$02,$02,$02,$02,$01,$00,$ff
*	dc.b	$01,$01,$02,$02,$04,$08,$04,$08,$00,$ff
kakuretable2:
	dc.b	$01,$02,$02,$02,$02,$01,$00,$ff

advaend2:
	move.w	#30,waittimer		; 0?5 sec
advaloop3:
	move.b	#advaint_fl,int_flg
	bsr.w	sync

*	bsr.w	action
*	bsr.w	scroll
*	bsr.w	patset
*	bsr.w	clchgctr
	bsr.w	divdevcnt

	move.w	playerwk+xposi,d0
	addq.w	#2,d0
	move.w	d0,playerwk+xposi
	cmpi.w	#$1c00,d0
	bcs.b	?jump0
	move.b	#logomd,gmmode
	rts
?jump0:
	andi.b	#%10000000,swdata1+1	; player1 switch data
	bne.w	advaend
	tst.w	waittimer
	bne.w	advaloop3

	move.b	#$f9,d0			; fade out set
	bsr.w	soundset		; sound set

	move.w	demono,d0
	andi.w	#7,d0
	add.w	d0,d0
	move.w	advdemotbl(pc,d0.w),d0
	move.w	d0,stageno
	addq.w	#1,demono
	cmpi.w	#4,demono
	bcs.b	?jump
	move.w	#0,demono
?jump:
	move.w	#1,demoflag
	move.b	#demomd,gmmode
	cmpi.w	#$0000,d0
	bne.b	?jump1
	move.w	#1,dualmode
?jump1:
	cmpi.w	#$600,d0
	bne.b	?jump2
	move.b	#spgamemd,gmmode
	clr.w	stageno
	clr.b	spstageno
?jump2:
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
	rts
advdemotbl:
	dc.w	$0d00,$0000,$0c00,$0700

	dc.w	$0500,$0500,$0500,$0500
	dc.w	$0400,$0400,$0400,$0400		*$0600
*	dc.w	$0000,$0200,$0400,$0400		*$0600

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
	bsr.w	optmsgset
	rts
?end:
	cmpi.w	#menuvsize,advacnt
	bne.b	?end2
	move.w	soundcnt,d0
	move.b	swdata1+1,d1
	andi.b	#%00001100,d1
	beq.b	?jump5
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
	btst.b	#6,swdata1+1
	beq.b	?jump6
	addi.b	#$10,d0
	andi.b	#$7f,d0
?jump6:
	move.w	d0,soundcnt
	bsr.w	optmsgset
?end2:
	rts

optmsgset:
	lea	optionmsg,a1
	lea	vdp_data,a6
	svreg	scrbbase+01*64*2+06*2,d4
	move.w	#$8540,d3
	moveq	#menuvsize,d1
?loop:
	move.l	d4,4(a6)
	bsr.w	optmsgsub
	addi.l	#$00800000,d4
	dbra	d1,?loop

	moveq	#0,d0
	move.w	advacnt,d0
	move.w	d0,d1
	svreg	scrbbase+01*64*2+06*2,d4
	lsl.w	#7,d0
	swap	d0
	add.l	d0,d4
	lea	optionmsg,a1
	mulu	#27,d1
	adda.w	d1,a1
	move.w	#$c540,d3
	move.l	d4,4(a6)
	bsr.w	optmsgsub

	move.w	#$8540,d3
	cmpi.w	#menuvsize,advacnt
	bne.b	?jump
	move.w	#$c540,d3
?jump:
	svram	scrbbase+24*64*2+24*2
*	svram	scrbbase+25*64*2+22*2
	move.w	soundcnt,d0
	addi.w	#$80,d0
	move.b	d0,d2
	lsr.b	#4,d0
	bsr.w	hexwrt
	move.b	d2,d0
	bsr.w	hexwrt
	rts
hexwrt:
	andi.w	#$000f,d0
	cmpi.b	#$0a,d0
	bcs.b	?jump
	addi.b	#aa-s9-1,d0
?jump:
	add.w	d3,d0
	move.w	d0,(a6)
	rts

optmsgsub:
	moveq	#27-1,d2
?loop2:
	moveq	#0,d0
	move.b	(a1)+,d0
	bpl.b	?jump
	move.w	#0,(a6)
	dbra	d2,?loop2
	rts
?jump:
	add.w	d3,d0
	move.w	d0,(a6)
	dbra	d2,?loop2
	rts

sc		equ	$ff
s0		equ	$00
s1		equ	$01
s2		equ	$02
s3		equ	$03
s4		equ	$04
s5		equ	$05
s6		equ	$06
s7		equ	$07
s8		equ	$08
s9		equ	$09

aa		equ	$11
bb		equ	$12
cc		equ	$13
dd		equ	$14
ee		equ	$15
ff		equ	$16
gg		equ	$17
hh		equ	$18
ii		equ	$19
jj		equ	$1a
kk		equ	$1b
ll		equ	$1c
mm		equ	$1d
nn		equ	$1e
oo		equ	$1f
pp		equ	$20
qq		equ	$21
rr		equ	$22
ss		equ	$23
tt		equ	$24
uu		equ	$25
vv		equ	$26
ww		equ	$27
xx		equ	$28
yy		equ	$0f
zz		equ	$10

optionmsg:
 dc?b gg,rr,ee,ee,nn,sc,hh,ii,ll,ll,sc,zz,oo,nn,ee,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
 dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
*dc?b oo,cc,ee,aa,nn,sc,ww,ii,nn,dd,sc,zz,oo,nn,ee,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
*dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
*dc?b ww,oo,oo,dd,sc,zz,oo,nn,ee,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
*dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
*dc?b ss,aa,nn,dd,sc,zz,oo,nn,ee,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
*dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
 dc?b mm,ee,tt,rr,oo,pp,oo,ll,ii,ss,sc,zz,oo,nn,ee,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
 dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
 dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s2
*dc?b tt,rr,oo,pp,ii,cc,aa,ll,sc,ss,uu,nn,sc,zz,oo,nn,ee,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
*dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
*dc?b bb,ll,uu,ee,sc,oo,cc,ee,aa,nn,sc,zz,oo,nn,ee,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
*dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
 dc?b hh,ii,ll,ll,sc,tt,oo,pp,sc,zz,oo,nn,ee,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
 dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
 dc?b hh,ii,dd,dd,ee,nn,sc,pp,aa,ll,aa,cc,ee,sc,zz,oo,nn,ee,sc,sc,ss,tt,aa,gg,ee,sc,s0
 dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
*dc?b ss,nn,oo,ww,sc,ww,oo,rr,ll,dd,sc,zz,oo,nn,ee,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
*dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
 dc?b oo,ii,ll,sc,oo,cc,ee,aa,nn,sc,zz,oo,nn,ee,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
 dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
 dc?b dd,uu,ss,tt,sc,hh,ii,ll,ll,sc,zz,oo,nn,ee,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
 dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
 dc?b cc,aa,ss,ii,nn,oo,sc,nn,ii,gg,hh,tt,sc,zz,oo,nn,ee,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
 dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
 dc?b cc,hh,ee,mm,ii,cc,aa,ll,sc,pp,ll,aa,nn,tt,sc,zz,oo,nn,ee,sc,ss,tt,aa,gg,ee,sc,s0
 dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
*dc?b gg,ee,nn,oo,cc,ii,dd,ee,sc,cc,ii,tt,yy,sc,zz,oo,nn,ee,sc,sc,ss,tt,aa,gg,ee,sc,s0
*dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
 dc?b nn,ee,oo,sc,gg,rr,ee,ee,nn,sc,hh,ii,ll,ll,sc,zz,oo,nn,ee,sc,ss,tt,aa,gg,ee,sc,s0
 dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
 dc?b ss,kk,yy,sc,cc,hh,aa,ss,ee,sc,zz,oo,nn,ee,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
 dc?b ss,kk,yy,sc,ff,oo,rr,tt,rr,ee,ss,ss,sc,zz,oo,nn,ee,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
 dc?b dd,ee,aa,tt,hh,sc,ee,gg,gg,sc,zz,oo,nn,ee,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
 dc?b ss,pp,ee,cc,ii,aa,ll,sc,ss,tt,aa,gg,ee,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc
 dc?b ss,oo,uu,nn,dd,sc,ss,ee,ll,ee,cc,tt,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc
;;;	even
	endif
	ifnz	0
green hill zone     stage 0
                    stage 1
ocean wind zone     stage 0
                    stage 1
wood zone           stage 0
                    stage 1
sand zone           stage 0
                    stage 1
metropolis zone     stage 0
                    stage 1
tropical sun zone   stage 0
                    stage 1
blue ocean zone     stage 0
                    stage 1
hill top zone       stage 0
                    stage 1
hidden palace zone  stage 0
                    stage 1
snow world zone     stage 0
                    stage 1
oil ocean zone      stage 0
                    stage 1
dust hill zone      stage 0
                    stage 1
casino night zone   stage 0
                    stage 1
chemical plant zone stage 0
                    stage 1
genocide city zone  stage 0
                    stage 1
neo green hill zone stage 0
                    stage 1
death egg zone      stage 0
                    stage 1

	endif

testsub:
	lea	workram,a1
	move.w	#34*22-1,d2
?loop:
	move.w	(a1),d0
	move.w	d0,d1
	andi.w	#$f800,d1
	andi.w	#$07ff,d0
	lsr.w	#1,d0
	or.w	d0,d1
	move.w	d1,(a1)+
	dbra	d2,?loop
	rts
testcnv:
	lea	$fe0000,a1
	lea	$fe0080,a2
	lea	mapwk,a3
	move.w	#$40-1,d1
?loop2:
	bsr.w	?sub
	bsr.w	?sub
	dbra	d1,?loop2

	lea	$fe0000,a1
	lea	$ff0000,a2
	move.w	#$80/2-1,d1
?loops:
	move.w	#$000,(a2)+
	dbra	d1,?loops
	move.w	#$7f80/2-1,d1
?loops2:
	move.w	(a1)+,(a2)+
	dbra	d1,?loops2
	rts

	lea	$fe0000,a1
	lea	mapwk,a3
	moveq	#$80/4-1,d0
?loop7:
	move.l	(a1)+,(a3)+
	dbra	d0,?loop7
	moveq	#0,d7
	lea	$fe0000,a1
	move.w	#$100-1,d5
?loop6:
	lea	mapwk,a3
	move.w	d7,d6
?loop3:
	movem.l	a1-a3,-(sp)
	move.w	#$80/2-1,d0
?loop4:
	cmp.w	(a1)+,(a3)+
	bne.b	?jump3
	dbra	d0,?loop4
	movem.l	(sp)+,a1-a3
	addi.w	#$80,a1
	dbra	d5,?loop6
	bra.b	?jump4
?jump3:
	movem.l	(sp)+,a1-a3
	addi.w	#$80,a3
	dbra	d6,?loop3
?jump:
	moveq	#$80/4-1,d0
?loop5:
	move.l	(a1)+,(a3)+
	dbra	d0,?loop5
	addq.l	#1,d7
	dbra	d5,?loop6
?jump4:
	bra.b	?jump4
?sub:
	moveq	#8-1,d0
?loop:
	move.l	(a3)+,(a1)+
	move.l	(a3)+,(a1)+
	move.l	(a3)+,(a1)+
	move.l	(a3)+,(a1)+
	move.l	(a3)+,(a2)+
	move.l	(a3)+,(a2)+
	move.l	(a3)+,(a2)+
	move.l	(a3)+,(a2)+
	dbra	d0,?loop
	addi.w	#$80,a1
	addi.w	#$80,a2
	rts



	ifnz	0
	bsr.w	scr_set
	bsr.w	scroll
*	lea	blockwk,a1
*	lea	zone1blk,a0
*	move.w	#$0000,d0
*	bsr.w	mapdevr

	lea	zone1blk,a0
	lea	blockwk,a1
	move.w	#$300*8/2-1,d2
?loop0:
	move.w	(a0)+,d0
	tst.w	dualmode		; dual mode check
	beq.b	?jump
	move.w	d0,d1
	andi.w	#$f800,d0
	andi.w	#$07ff,d1
	lsr.w	#1,d1
	or.w	d1,d0
?jump:
	move.w	d0,(a1)+
	dbra	d2,?loop0

	lea	zone1map,a0
*	lea	mapwk,a1
*	lea	mapwk,a4
*	bsr.w	bitdevr
*	bsr.w	unlze

	moveq	#0,d1
	moveq	#0,d2
	move.w	(a0)+,d0
	lea	0(a0,d0.w),a1
	lea	mapwk,a2
	lea	mapwk+$8000,a3
?loop:
	bsr.w	Decompact
	tst.w	d0
	bmi.b	?loop

*	bsr.w	testcnv

	bsr.w	mapset
	endif




;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xref	colorset,sync,bitdev,boxwrt,fadein,fadeout,soundset,soundinit,bgmset
	xref	colorset2,endasccg2,ascii,bitdevr,scr_set,scroll,Decompact
	xref	scrinit,aclchg,shtod,sqr,mapdevr,action,patset,clchgctr,unlze
	xref	mapset,mapwrt2,divdevwkclr,divdevcnt,divdevset2,clchgadva,advascroll
	xref	titleamap,titlebmap,titlecmap,titlecg,titlespcg
	xref	staffcg
	xdef	adva

menuvsize	equ	24-1
;-------------------------------------------------------
;	adva
;-------------------------------------------------------

adva:
	move.b	#$fd,d0			; sound clr set
	bsr.w	bgmset			; sound set
	bsr.w	divdevwkclr
	bsr.w	fadeout			; fade out
	di
*	bsr.w	soundinit
	lea	vdp_cmd,a6
	move.w	#$80*256+%00000100,(a6)	;h_int off
	move.w	#$82*256+%00110000,(a6)	;scroll_a base address = 0c000h
	move.w	#$84*256+%00000111,(a6)	;scroll_b base address = 0e000h
	move.w	#$90*256+%00000001,(a6)	;a,b_scroll (v_32,h_64)
	move.w	#$92*256+%00000000,(a6)	;window clear
	move.w	#$8b*256+%00000011,(a6)	;h_scroll a laster & v_scroll is all
	move.w	#$87*256+$20,(a6)	;back drop color = palet 2,0
	clr.b	waterflag

	move.w	#$8c*256+%10000001,(a6)	;none interres
*	move.w	#0,dualmode		; dual mode clear

*	tv_off
	bsr.w	scrinit			; screen initiarize
	memclr	pbuffer,$400/4-1
	memclr	actwk00,$2000/4-1
	memclr	ramf7,$100/4-1
	memclr	rame0+$e00,$100/4-1

*	svram	$000*$20		; $a6
*	lea	tonderucg,a0
*	bsr.w	bitdev
*	svram	$300*$20		; $60
*	lea	staffcg,a0		; staff cg set
*	bsr.w	bitdev
*	lea	workram,a1
*	lea	tonderumap,a0
*	move.w	#$0000,d0
*	bsr.w	mapdevr
*	boxset	workram,scrabase+00*64*2+00*2,40,28

*	move.w	#1*60,waittimer		; 1?00 sec
*	ei
	memclr	colorwk2,$80/4-1
	moveq	#03,d0			; game color set
	bsr.w	colorset
*	move.b	#staff_act,actwk02
*	jsr	action
*	jsr	patset
	bsr.w	fadein			; fade in
*	move.b	#logoint_fl,int_flg
*	bsr.w	sync
	di
	; set character
	svram	$000*$20		; $0191
	lea	titlecg,a0		; title cg set
	bsr.w	bitdev
	svram	$200*$20		; $00c1
	lea	titlespcg,a0		; title sprite cg set
	bsr.w	bitdev
*	svram	$510*$20		; $0002
*	lea	tmcg,a0			; tm cg set
*	bsr.w	bitdev
	svram	$2f0*$20		; $000a
	lea	advaspcg,a0		; adva sprite cg set
	bsr.w	bitdev

	ldirvm	ascii,$680*$20,$29*$20/2
	nop

	move.b	#0,plflag
	move.b	#0,pl2flag
	move.w	#0,editmode
	move.w	#0,demoflag
	move.w	#0,yu2
*	move.w	#1,demoflag
	move.w	#$0000,stageno
	move.w	#0,clchgtim


	bsr.w	fadeout			; fade out
	di
*	bsr.w	scrinit			; screen initiarize
*	lea	vdp_cmd,a5
*	lea	vdp_data,a6
*	lea	scrb_h_posit,a3
*	lea	mapwkb,a4
*	move.w	#$6000,d2		; scroll b vram address set
*	bsr.w	mapwrt2

	lea	workram,a1
	lea	titleamap,a0
	move.w	#$0000,d0
	bsr.w	mapdevr
	boxset	workram,scrabase+00*64*2+00*2,40,28
	lea	workram,a1
	lea	titlebmap,a0
	move.w	#$0000,d0
	bsr.w	mapdevr
	boxset	workram,scrbbase+00*64*2+00*2,32,28
	lea	workram,a1
	lea	titlecmap,a0
	move.w	#$0000,d0
	bsr.w	mapdevr
	boxset	workram,scrbbase+00*64*2+32*2,32,28

	moveq	#01,d0			; adva color set
	bsr.w	colorset

	move.b	#$99,d0			; title BGM set
	bsr.w	bgmset

	move.b	#0,debugflag
	move.w	#0,dualmode

	move.w	#$178,waittimer		; 6?26 sec

	memclr	actwk02,$40/4-1
	move.b	#advasp0_act,actwk01
	move.b	#advasp0_act,actwk02
	move.b	#1,actwk02+patno
	move.b	#advasp1_act,actwk03
*	tst.b	mdstatus		; mega drive status (Japan or Us)
*	bpl.b	?jumpjp
*	move.b	#advasp1_act,actwk03
*	move.b	#3,actwk03+patno
?jumpjp:
*	move.b	#advasp1_act,actwk04
*	move.b	#2,actwk04+patno
	jsr	action
*	bsr.w	scroll
	jsr	patset

	moveq	#0,d0
	bsr.w	divdevset2

	move.w	#0,kakurecnt
	move.w	#0,kakurecnt2

*	move.b	#$01,kakureflag

	move.w	#$0101,kakureflag
	move.w	#$0101,kakureflag+2

	move.w	#$0004,plposiwkadr
	move.w	#$0000,playposiwk

*2p vs init ***
	lea	wincntwk,a1
	moveq	#4*3-1,d0
?loop:
	move.w	#$ffff,(a1)+
	dbra	d0,?loop
***************
	tv_on
	bsr.w	fadein			; fade in
advaloop:
	move.b	#advaint_fl,int_flg
	bsr.w	sync

	jsr	action
	jsr	advascroll	;@@@	bsr.w	advascroll
	jsr	patset
*	bsr.w	clchgctr
*	bsr.w	clchgadva
	bsr.w	divdevcnt

*	move.w	playposiwk,d0
*	addq.w	#2,d0
*	move.w	d0,playposiwk
*	cmpi.w	#$1c00,d0
*	bcs.b	?jump
*	move.b	#logomd,gmmode
*	rts
?jump:
	tst.b	mdstatus		; mega drive status (Japan or Us)
	bpl.b	?jumpjp2
	lea	kakuretable2,a0
	bra.b	?jumpus
?jumpjp2:
	lea	kakuretable,a0
?jumpus:
	move.w	kakurecnt,d0		; kakure counter
	adda.w	d0,a0
	move.b	swdata1+1,d0
	andi.b	#$0f,d0
	cmp.b	(a0),d0
	bne.b	?jump0
	addq.w	#1,kakurecnt		; kakure counter
	tst.b	d0
	bne.b	?jump1
	lea	kakureflag,a0
	move.w	kakurecnt2,d1
	lsr.w	#1,d1
	andi.w	#3,d1
	beq.b	?jumpus2
	tst.b	mdstatus		; mega drive status (Japan or Us)
	bpl.b	?jumpus2
	moveq	#1,d1
	move.b	d1,1(a0,d1.w)
?jumpus2:
	move.b	#1,(a0,d1.w)
	move.b	#$b5,d0			; ring se set
	bsr.w	soundset		; sound set
	bra.b	?jump1
?jump0:
	tst.b	d0
	beq.b	?jump1
	cmpi.w	#9,kakurecnt
	beq.b	?jump1
	move.w	#0,kakurecnt
?jump1:
	move.b	swdata1+1,d0
	andi.b	#$20,d0
	beq.b	?jump2
	addq.w	#1,kakurecnt2		; kakure counter
?jump2:

	tst.w	waittimer
	beq.w	advaend2		; demo jump
	andi.b	#%10000000,swdata1+1	; player1 switch data
	beq.w	advaloop
advaend:
	moveq	#0,d0
	move.b	actwk03+patno,d0
	move.w	d0,dualmode
	bne.w	advaend1
	tst.b	kakureflag
	beq.w	advaend1
	cmpi.b	#$c0,swdata1+0
	bne.w	advaend1
*	btst.b	#6,swdata1+0		; player1 switch data
*	beq.w	advaend1
	move.b	#$91,d0			; map BGM set
	bsr.w	bgmset
	moveq	#02,d0			; adva color set
	bsr.w	colorset2
	lea	hscrollbuff,a1
	moveq	#0,d0
	move.w	#$380/4-1,d1
?loop:
	move.l	d0,(a1)+
	dbra	d1,?loop
	move.l	d0,vscroll
	di
	lea	vdp_data,a6
	svram	scrbbase+00*64*2+00*2
	move.w	#64*32*2/4-1,d1
?loop2:
	move.l	d0,(a6)
	dbra	d1,?loop2
	bsr.w	optmsgset
advaloop2:
	move.b	#advaint_fl,int_flg
	bsr.w	sync
	bsr.w	optselect
	bsr.w	divdevcnt
	tst.l	divdevwk+0
	bne.b	advaloop2
	andi.b	#%11110000,swdata1+1	; player1 switch data
	beq.b	advaloop2
*	move.w	#0,dualmode
*	btst.b	#4,swdata1+0
*	beq.b	?dual
*	move.w	#1,dualmode
*?dual:
	move.w	advacnt,d0
	cmpi.w	#menuvsize,d0
	bne.b	?jump
	btst.b	#6,swdata1+1
	bne.b	advaloop2
	move.w	soundcnt,d0
	addi.w	#$80,d0
*	tst.b	kakureflag+3
*	beq.b	?jump000
*	cmpi.w	#$9f,d0
*	beq.b	?jump00
*	cmpi.w	#$9e,d0
*	beq.b	?jump01
*?jump000:
*	cmpi.w	#$93+1,d0
*	bcs.b	?jump0
*	cmpi.w	#$a0,d0
*	bcs.b	advaloop2
*?jump0:
	bsr.w	soundset
	bra.b	advaloop2
*?jump00:
*	move.b	#endingmd,gmmode
*	move.w	#$600,stageno
*	rts
*?jump01:
*	move.b	#enddemomd,gmmode
*	move.b	#$91,d0			; staff BGM set
*	bsr.w	soundset		; sound set
*	move.w	#00,enddemono
*	rts
?jump:
	add.w	d0,d0
	move.w	?opselecttbl(pc,d0.w),d0
	bmi.w	advaloop2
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
	rts
?opselecttbl:
	dc.w	$0000,$0001
*	dc.w	$0100,$0101
*	dc.w	$0200,$0201
*	dc.w	$0300,$0301
	dc.w	$0400,$0401
	dc.w	$0500	*,$0501
*	dc.w	$0600,$0601
	dc.w	$0700,$0701
	dc.w	$ffff,$ffff
*	dc.w	$0900,$0901
	dc.w	$0a00,$0a01
	dc.w	$0b00,$0b01
	dc.w	$0c00,$0c01
	dc.w	$0d00,$0d01
*	dc.w	$0e00,$0e01
	dc.w	$0f00,$0f01
	dc.w	$1000,$0600
	dc.w	$0e00
	dc.w	$4000,$0000
?jump2:
	andi.w	#$3fff,d0
	move.w	d0,stageno
advaend1:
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
	move.b	d0,spstageno
	move.b	d0,chaoscnt
	move.l	d0,chaosflag+0
	move.l	d0,chaosflag+4
	move.b	d0,continue_suu
	move.l	#5000,extrascore
	move.l	#5000,extrascore2

	move.b	#$f9,d0			; fade out set
	bsr.w	soundset		; sound set

	tst.w	vsgameflag
	beq.b	?vsgame
	move.b	#selectmd,gmmode
	move.b	#0,spselectcnt
?vsgame:
*	memclr	$fe8000,$1000/4-1
*	memclr	$fec000,$1000/4-1
	rts
kakuretable:
	dc.b	$01,$02,$02,$02,$02,$01,$00,$ff
*	dc.b	$01,$01,$02,$02,$04,$08,$04,$08,$00,$ff
kakuretable2:
	dc.b	$01,$02,$02,$02,$02,$01,$00,$ff

advaend2:
	move.w	#30,waittimer		; 0?5 sec
advaloop3:
	move.b	#advaint_fl,int_flg
	bsr.w	sync

*	bsr.w	action
*	bsr.w	scroll
*	bsr.w	patset
*	bsr.w	clchgctr
	bsr.w	divdevcnt

	move.w	playerwk+xposi,d0
	addq.w	#2,d0
	move.w	d0,playerwk+xposi
	cmpi.w	#$1c00,d0
	bcs.b	?jump0
	move.b	#logomd,gmmode
	rts
?jump0:
	andi.b	#%10000000,swdata1+1	; player1 switch data
	bne.w	advaend
	tst.w	waittimer
	bne.w	advaloop3

	move.b	#$f9,d0			; fade out set
	bsr.w	soundset		; sound set

	move.w	demono,d0
	andi.w	#7,d0
	add.w	d0,d0
	move.w	advdemotbl(pc,d0.w),d0
	move.w	d0,stageno
	addq.w	#1,demono
	cmpi.w	#4,demono
	bcs.b	?jump
	move.w	#0,demono
?jump:
	move.w	#1,demoflag
	move.b	#demomd,gmmode
	cmpi.w	#$0000,d0
	bne.b	?jump1
	move.w	#1,dualmode
?jump1:
	cmpi.w	#$600,d0
	bne.b	?jump2
	move.b	#spgamemd,gmmode
	clr.w	stageno
	clr.b	spstageno
?jump2:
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
	rts
advdemotbl:
	dc.w	$0d00,$0000,$0c00,$0700

	dc.w	$0500,$0500,$0500,$0500
	dc.w	$0400,$0400,$0400,$0400		*$0600
*	dc.w	$0000,$0200,$0400,$0400		*$0600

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
	bsr.w	optmsgset
	rts
?end:
	cmpi.w	#menuvsize,advacnt
	bne.b	?end2
	move.w	soundcnt,d0
	move.b	swdata1+1,d1
	andi.b	#%00001100,d1
	beq.b	?jump5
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
	btst.b	#6,swdata1+1
	beq.b	?jump6
	addi.b	#$10,d0
	andi.b	#$7f,d0
?jump6:
	move.w	d0,soundcnt
	bsr.w	optmsgset
?end2:
	rts

optmsgset:
	lea	optionmsg,a1
	lea	vdp_data,a6
	svreg	scrbbase+01*64*2+06*2,d4
	move.w	#$8680,d3
	moveq	#menuvsize,d1
?loop:
	move.l	d4,4(a6)
	bsr.w	optmsgsub
	addi.l	#$00800000,d4
	dbra	d1,?loop

	moveq	#0,d0
	move.w	advacnt,d0
	move.w	d0,d1
	svreg	scrbbase+01*64*2+06*2,d4
	lsl.w	#7,d0
	swap	d0
	add.l	d0,d4
	lea	optionmsg,a1
	mulu	#27,d1
	adda.w	d1,a1
	move.w	#$c680,d3
	move.l	d4,4(a6)
	bsr.w	optmsgsub

	move.w	#$8680,d3
	cmpi.w	#menuvsize,advacnt
	bne.b	?jump
	move.w	#$c680,d3
?jump:
	svram	scrbbase+24*64*2+24*2
*	svram	scrbbase+25*64*2+22*2
	move.w	soundcnt,d0
	addi.w	#$80,d0
	move.b	d0,d2
	lsr.b	#4,d0
	bsr.w	hexwrt
	move.b	d2,d0
	bsr.w	hexwrt
	rts
hexwrt:
	andi.w	#$000f,d0
	cmpi.b	#$0a,d0
	bcs.b	?jump
	addi.b	#aa-s9-1,d0
?jump:
	add.w	d3,d0
	move.w	d0,(a6)
	rts

optmsgsub:
	moveq	#27-1,d2
?loop2:
	moveq	#0,d0
	move.b	(a1)+,d0
	bpl.b	?jump
	move.w	#0,(a6)
	dbra	d2,?loop2
	rts
?jump:
	add.w	d3,d0
	move.w	d0,(a6)
	dbra	d2,?loop2
	rts

sc		equ	$ff
s0		equ	$00
s1		equ	$01
s2		equ	$02
s3		equ	$03
s4		equ	$04
s5		equ	$05
s6		equ	$06
s7		equ	$07
s8		equ	$08
s9		equ	$09

aa		equ	$11
bb		equ	$12
cc		equ	$13
dd		equ	$14
ee		equ	$15
ff		equ	$16
gg		equ	$17
hh		equ	$18
ii		equ	$19
jj		equ	$1a
kk		equ	$1b
ll		equ	$1c
mm		equ	$1d
nn		equ	$1e
oo		equ	$1f
pp		equ	$20
qq		equ	$21
rr		equ	$22
ss		equ	$23
tt		equ	$24
uu		equ	$25
vv		equ	$26
ww		equ	$27
xx		equ	$28
yy		equ	$0f
zz		equ	$10

optionmsg:
 dc?b gg,rr,ee,ee,nn,sc,hh,ii,ll,ll,sc,zz,oo,nn,ee,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
 dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
*dc?b oo,cc,ee,aa,nn,sc,ww,ii,nn,dd,sc,zz,oo,nn,ee,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
*dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
*dc?b ww,oo,oo,dd,sc,zz,oo,nn,ee,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
*dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
*dc?b ss,aa,nn,dd,sc,zz,oo,nn,ee,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
*dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
 dc?b mm,ee,tt,rr,oo,pp,oo,ll,ii,ss,sc,zz,oo,nn,ee,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
 dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
 dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s2
*dc?b tt,rr,oo,pp,ii,cc,aa,ll,sc,ss,uu,nn,sc,zz,oo,nn,ee,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
*dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
*dc?b bb,ll,uu,ee,sc,oo,cc,ee,aa,nn,sc,zz,oo,nn,ee,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
*dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
 dc?b hh,ii,ll,ll,sc,tt,oo,pp,sc,zz,oo,nn,ee,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
 dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
 dc?b hh,ii,dd,dd,ee,nn,sc,pp,aa,ll,aa,cc,ee,sc,zz,oo,nn,ee,sc,sc,ss,tt,aa,gg,ee,sc,s0
 dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
*dc?b ss,nn,oo,ww,sc,ww,oo,rr,ll,dd,sc,zz,oo,nn,ee,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
*dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
 dc?b oo,ii,ll,sc,oo,cc,ee,aa,nn,sc,zz,oo,nn,ee,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
 dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
 dc?b dd,uu,ss,tt,sc,hh,ii,ll,ll,sc,zz,oo,nn,ee,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
 dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
 dc?b cc,aa,ss,ii,nn,oo,sc,nn,ii,gg,hh,tt,sc,zz,oo,nn,ee,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
 dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
 dc?b cc,hh,ee,mm,ii,cc,aa,ll,sc,pp,ll,aa,nn,tt,sc,zz,oo,nn,ee,sc,ss,tt,aa,gg,ee,sc,s0
 dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
*dc?b gg,ee,nn,oo,cc,ii,dd,ee,sc,cc,ii,tt,yy,sc,zz,oo,nn,ee,sc,sc,ss,tt,aa,gg,ee,sc,s0
*dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
 dc?b nn,ee,oo,sc,gg,rr,ee,ee,nn,sc,hh,ii,ll,ll,sc,zz,oo,nn,ee,sc,ss,tt,aa,gg,ee,sc,s0
 dc?b sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
 dc?b ss,kk,yy,sc,cc,hh,aa,ss,ee,sc,zz,oo,nn,ee,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
 dc?b ss,kk,yy,sc,ff,oo,rr,tt,rr,ee,ss,ss,sc,zz,oo,nn,ee,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
 dc?b dd,ee,aa,tt,hh,sc,ee,gg,gg,sc,zz,oo,nn,ee,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s0
 dc?b ss,pp,ee,cc,ii,aa,ll,sc,ss,tt,aa,gg,ee,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc
 dc?b ss,oo,uu,nn,dd,sc,ss,ee,ll,ee,cc,tt,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc
;;;	even
	ifnz	0
green hill zone     stage 0
                    stage 1
ocean wind zone     stage 0
                    stage 1
wood zone           stage 0
                    stage 1
sand zone           stage 0
                    stage 1
metropolis zone     stage 0
                    stage 1
tropical sun zone   stage 0
                    stage 1
blue ocean zone     stage 0
                    stage 1
hill top zone       stage 0
                    stage 1
hidden palace zone  stage 0
                    stage 1
snow world zone     stage 0
                    stage 1
oil ocean zone      stage 0
                    stage 1
dust hill zone      stage 0
                    stage 1
casino night zone   stage 0
                    stage 1
chemical plant zone stage 0
                    stage 1
genocide city zone  stage 0
                    stage 1
neo green hill zone stage 0
                    stage 1
death egg zone      stage 0
                    stage 1

	endif

testsub:
	lea	workram,a1
	move.w	#34*22-1,d2
?loop:
	move.w	(a1),d0
	move.w	d0,d1
	andi.w	#$f800,d1
	andi.w	#$07ff,d0
	lsr.w	#1,d0
	or.w	d0,d1
	move.w	d1,(a1)+
	dbra	d2,?loop
	rts
testcnv:
	lea	$fe0000,a1
	lea	$fe0080,a2
	lea	mapwk,a3
	move.w	#$40-1,d1
?loop2:
	bsr.w	?sub
	bsr.w	?sub
	dbra	d1,?loop2

	lea	$fe0000,a1
	lea	$ff0000,a2
	move.w	#$80/2-1,d1
?loops:
	move.w	#$000,(a2)+
	dbra	d1,?loops
	move.w	#$7f80/2-1,d1
?loops2:
	move.w	(a1)+,(a2)+
	dbra	d1,?loops2
	rts

	lea	$fe0000,a1
	lea	mapwk,a3
	moveq	#$80/4-1,d0
?loop7:
	move.l	(a1)+,(a3)+
	dbra	d0,?loop7
	moveq	#0,d7
	lea	$fe0000,a1
	move.w	#$100-1,d5
?loop6:
	lea	mapwk,a3
	move.w	d7,d6
?loop3:
	movem.l	a1-a3,-(sp)
	move.w	#$80/2-1,d0
?loop4:
	cmp.w	(a1)+,(a3)+
	bne.b	?jump3
	dbra	d0,?loop4
	movem.l	(sp)+,a1-a3
	addi.w	#$80,a1
	dbra	d5,?loop6
	bra.b	?jump4
?jump3:
	movem.l	(sp)+,a1-a3
	addi.w	#$80,a3
	dbra	d6,?loop3
?jump:
	moveq	#$80/4-1,d0
?loop5:
	move.l	(a1)+,(a3)+
	dbra	d0,?loop5
	addq.l	#1,d7
	dbra	d5,?loop6
?jump4:
	bra.b	?jump4
?sub:
	moveq	#8-1,d0
?loop:
	move.l	(a3)+,(a1)+
	move.l	(a3)+,(a1)+
	move.l	(a3)+,(a1)+
	move.l	(a3)+,(a1)+
	move.l	(a3)+,(a2)+
	move.l	(a3)+,(a2)+
	move.l	(a3)+,(a2)+
	move.l	(a3)+,(a2)+
	dbra	d0,?loop
	addi.w	#$80,a1
	addi.w	#$80,a2
	rts

;------------------------------------------------------------------------------
advaspcg:
	dc.w	$000a
	dc.b	$80
	dc.b	$04,$09,$14,$0a,$26,$3b,$34,$08,$74,$0b
	dc.b	$81
	dc.b	$02,$00,$25,$1b,$35,$1c,$47,$7c,$58,$fa,$78,$fb
	dc.b	$86
	dc.b	$06,$3d,$15,$18,$22,$01,$46,$3a,$55,$19,$66,$3c
	dc.b	$87
	dc.b	$05,$1a
	dc.b	$ff

	dc.b	$b9,$fd,$b1,$09,$09,$09,$09,$df,$45,$7d,$5c,$e4,$94,$44,$4c,$92
	dc.b	$ee,$92,$39,$70,$90,$90,$90,$90,$91,$e7,$d9,$75,$8d,$10,$9d,$fa
	dc.b	$63,$45,$74,$4f,$bb,$c6,$8f,$4a,$77,$5c,$b4,$44,$49,$c1,$83,$b4
	dc.b	$84,$84,$8e,$5d,$78,$3f,$3a,$29,$dd,$24,$79,$f6,$5e,$49,$44,$44
	dc.b	$c9,$28,$88,$f2,$79,$79,$d7,$c4,$d7,$5a,$1f,$89,$1e,$7d,$96,$88
	dc.b	$88,$88,$89,$38,$30,$76,$91,$bb,$8c,$8f,$d7,$45,$6d,$21,$32,$4f
	dc.b	$d5,$00
;;;	even
;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end

	ifnz	0

	bsr.w	scr_set
	bsr.w	scroll
*	lea	blockwk,a1
*	lea	zone1blk,a0
*	move.w	#$0000,d0
*	bsr.w	mapdevr

	lea	zone1blk,a0
	lea	blockwk,a1
	move.w	#$300*8/2-1,d2
?loop0:
	move.w	(a0)+,d0
	tst.w	dualmode		; dual mode check
	beq.b	?jump
	move.w	d0,d1
	andi.w	#$f800,d0
	andi.w	#$07ff,d1
	lsr.w	#1,d1
	or.w	d1,d0
?jump:
	move.w	d0,(a1)+
	dbra	d2,?loop0

	lea	zone1map,a0
*	lea	mapwk,a1
*	lea	mapwk,a4
*	bsr.w	bitdevr
*	bsr.w	unlze

	moveq	#0,d1
	moveq	#0,d2
	move.w	(a0)+,d0
	lea	0(a0,d0.w),a1
	lea	mapwk,a2
	lea	mapwk+$8000,a3
?loop:
	bsr.w	Decompact
	tst.w	d0
	bmi.b	?loop

*	bsr.w	testcnv

	bsr.w	mapset
	endif
