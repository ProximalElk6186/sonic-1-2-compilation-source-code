	list off
	include	equ.lib
	include macro.lib
	list on

	.public	continue,cont,contplay
	.extern	colorset,sync,bitdev,boxwrt,action,patset
	.extern	fadein,fadeout,soundset,fadeout1,fadein0,bgmset
	.extern	colorset2,scrinit,bitdevr,pause,random,scorewrt,scdcnv,mapdevr
	.extern	zonecg,contcg,contwrt,sdsoniccg
	.extern	actionsub,frameout,speedset,speedset2
	.extern	playpat
	.extern	playwrt,patchgmain,patchg

*	globals	on
*------------------------------------------------------------------------------
continue:
	bsr.w	fadeout			; fade out
	di
	tv_off
	lea	vdp_cmd,a6
	move.w	#$80*256+%00000100,(a6)	;h_int off
	move.w	#$87*256+$00,(a6)	;back drop color = palet 0,0

	bsr.w	scrinit			; screen initiarize
	memclr	actwk00,$2000/4-1

	; set character
	svram	$580*$20		;$80
	lea	zonecg,a0		; zone cg set
	bsr.w	bitdev
	svram	$500*$20		;$25
	lea	contcg,a0		; continue cg set
	bsr.w	bitdev
	svram	$551*$20		;$1e
	lea	sdsoniccg,a0		; sd sonic cg set
	bsr.w	bitdev

	moveq	#10,d1
	jsr	contwrt

	moveq	#18,d0			; continue color set
	bsr.w	colorset

	move.b	#$90,d0			; continue BGM set
	bsr.w	bgmset			; bgm set

	move.w	#11*60-1,waittimer	; 11.00 sec

	clr.l	scra_h_posit
	move.l	#$01000000,scra_v_posit
	move.b	#contplay_act,actwk00
	move.b	#cont_act,actwk01
	move.b	#cont_act,actwk02
	move.b	#3,actwk02+sprpri
	move.b	#4,actwk02+patno
	move.b	#cont_act,actwk03
	move.b	#word*2,actwk03+r_no0
	jsr	action
	jsr	patset

	tv_on
	bsr.w	fadein			; fade in
contloop:
	move.b	#contint_fl,int_flg
	bsr.w	sync
	cmpi.b	#word*3,playerwk+r_no0
	bcc.b	?jump
	di
	move.w	waittimer,d1
	divu	#60,d1
	andi.l	#$f,d1
	jsr	contwrt
	ei
?jump:
	jsr	action
	jsr	patset

	cmpi.w	#$180,playerwk+xposi
	bcc.b	contend
	cmpi.b	#word*3,playerwk+r_no0
	bcc.b	contloop
	tst.w	waittimer
	bne.w	contloop
	move.b	#logomd,gmmode
	rts
contend:
	move.b	#gamemd,gmmode
	move.b	#3,pl_suu
	moveq	#0,d0
	move.w	d0,plring
	move.l	d0,pltime
	move.l	d0,plscore
	move.b	d0,plflag
	subq.b	#1,continue_suu
	rts
;------------------------------------------------------------------------------
*------------------------------------------------------------------------------
cont:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	cont_move_tbl(pc,d0.w),d1
	jmp	cont_move_tbl(pc,d1.w)
cont_move_tbl:
	dc.w	cont_init-cont_move_tbl
	dc.w	cont_move-cont_move_tbl
	dc.w	cont_init2-cont_move_tbl
	dc.w	cont_move2-cont_move_tbl
cont_init:
	addq.b	#word,r_no0(a0)
	move.l	#contpat,patbase(a0)
	move.w	#$8500,sproffset(a0)
	move.b	#af_nomal,actflg(a0)
	move.b	#$78/2,sprhsize(a0)
	move.w	#$120,hposi(a0)
	move.w	#$0c0,vposi(a0)
	move.w	#0,plring
cont_move:
	jmp	actionsub
cont_tbl:
	dc.w	$008a+20*07,$008a+20*08,$008a+20*06,$008a+20*09,$008a+20*05
	dc.w	$008a+20*10,$008a+20*04,$008a+20*11,$008a+20*03,$008a+20*12
	dc.w	$008a+20*02,$008a+20*13,$008a+20*01,$008a+20*14,$008a+20*00
cont_init2:
	movea.l	a0,a1
	lea	cont_tbl,a2
	moveq	#0,d1
	move.b	continue_suu,d1
	subq.b	#2,d1
	bcc.b	?jump
	jmp	frameout
?jump:
	moveq	#1,d3
	cmpi.b	#15-1,d1
	bcs.b	?jump2
	moveq	#0,d3
	moveq	#15-1,d1
?jump2:
	move.b	d1,d2
	andi.b	#1,d2
?loop:
	move.b	#cont_act,actno(a1)
	move.w	(a2)+,hposi(a1)
	tst.b	d2
	beq.b	?jump3
	subi.w	#10,hposi(a1)
?jump3:
	move.w	#$d0,vposi(a1)
	move.b	#6,patno(a1)
	move.b	#word*3,r_no0(a1)
	move.l	#contpat,patbase(a1)
	move.w	#$8551,sproffset(a1)
	move.b	#af_nomal,actflg(a1)
	lea	actwide(a1),a1
	dbra	d1,?loop
	lea	-actwide(a1),a1
	move.b	d3,userflag(a1)
cont_move2:
	tst.b	userflag(a0)
	beq.b	?jump
	cmpi.b	#word*3,playerwk+r_no0
	bcs.b	?jump
	move.b	systemtimer+3,d0
	andi.b	#1,d0
	bne.b	?jump
	tst.w	playerwk+xspeed
	bne.b	?frameout
	rts
?jump:
	move.b	systemtimer+3,d0
	andi.b	#$f,d0
	bne.b	?end
	bchg.b	#0,patno(a0)
?end:
	jmp	actionsub
?frameout:
	jmp	frameout
*------------------------------------------------------------------------------
contplay:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	contplay_move_tbl(pc,d0.w),d1
	jsr	contplay_move_tbl(pc,d1.w)
	jmp	actionsub
contplay_move_tbl:
	dc.w	contplayinit-contplay_move_tbl
	dc.w	contplaymove-contplay_move_tbl
	dc.w	contplaymove2-contplay_move_tbl
	dc.w	contplaymove3-contplay_move_tbl
contplayinit:
	addq.b	#word,r_no0(a0)
	move.w	#$00a0,xposi(a0)
	move.w	#$00c0,yposi(a0)
	move.l	#playpat,patbase(a0)
	move.w	#$0780,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#2,sprpri(a0)
	move.b	#29,mstno(a0)
	move.w	#$400,yspeed(a0)
contplaymove:
	cmpi.w	#$1a0,yposi(a0)
	bne.b	?jump
	addq.b	#word,r_no0(a0)
	clr.w	yspeed(a0)
	move.l	#contpat,patbase(a0)
	move.w	#$8500,sproffset(a0)
	move.b	#0,mstno(a0)
	bra.b	contplaymove2
?jump:
	jsr	speedset2
	jsr	patchgmain
	jmp	playwrt
contplaymove2:
	tst.b	swdata1+1
	bmi.b	?jump
	lea	contplaychg,a1
	jmp	patchg
?jump:
	addq.b	#word,r_no0(a0)
	move.l	#playpat,patbase(a0)
	move.w	#$0780,sproffset(a0)
	move.b	#30,mstno(a0)
	clr.w	mspeed(a0)
	subi.w	#8,yposi(a0)
	move.b	#$e0,d0			; fade out set
	bsr.w	soundset		; sound set
contplaymove3:
	cmpi.w	#$800,mspeed(a0)
	bne.b	?jump
	move.w	#$1000,xspeed(a0)
	bra.b	?jump2
?jump:
	addi.w	#$020,mspeed(a0)
?jump2:
	jsr	speedset2
	jsr	patchgmain
	jmp	playwrt

*------------------------------------------------------------------------------
contplaychg:
	dc.w	contplaychg0-contplaychg
contplaychg0:
	dc.b	05-1	;timer
	dc.b	01,01,01,01,02,02,02,03,03,-1
*------------------------------------------------------------------------------
contpat:
	dc.w	contsp0-contpat
	dc.w	contsp1-contpat
	dc.w	contsp2-contpat
	dc.w	contsp3-contpat
	dc.w	contsp4-contpat
	dc.w	contsp6-contpat
	dc.w	contsp6-contpat
	dc.w	contsp7-contpat
contsp0	equ	$
	dc.b	$0b
; C                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$08+$80,$c4
; O                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$32+$80,$d4
; N                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$2e+$80,$e4
; T                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$42+$80,$f4
; I                Ｈサイズ 008 Ｖサイズ 016
	dc.b	$f8,$01,$00,$20+$80,$04
; N                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$2e+$80,$0c
; U                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$46+$80,$1c
; E                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$10+$80,$2c
; STER             Ｈサイズ 016 Ｖサイズ 016
	dc.b	$38,$05,$20,$21,$e8
	dc.b	$38,$05,$20,$21,$08
; TIME
	dc.b	$38-2,$05,$01,$fc,$f8		;00

contsp1	equ	$
	dc.b	$03
; C03              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$04,$05,$00,$15,$fc
; C02              Ｈサイズ 040 Ｖサイズ 024
	dc.b	$f4,$0a,$00,$06,$ec
	dc.b	$f4,$06,$00,$0f,$04

contsp2	equ	$
	dc.b	$03
; C04              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$04,$05,$00,$19,$fc
; C02              Ｈサイズ 040 Ｖサイズ 024
	dc.b	$f4,$0a,$00,$06,$ec
	dc.b	$f4,$06,$00,$0f,$04

contsp3	equ	$
	dc.b	$03
; C05              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$04,$05,$00,$1d,$fc
; C02              Ｈサイズ 040 Ｖサイズ 024
	dc.b	$f4,$0a,$00,$06,$ec
	dc.b	$f4,$06,$00,$0f,$04

contsp4	equ	$
	dc.b	$02
; C01              Ｈサイズ 048 Ｖサイズ 016
	dc.b	$60,$09,$20,$00,$e8
	dc.b	$60,$09,$28,$00,$00

contsp6	equ	$
; S_SONIC3         Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$00,$06,$00,$12,$00

contsp7	equ	$
; S_SONIC4         Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$00,$06,$00,$18,$00

*------------------------------------------------------------------------------
*------------------------------------------------------------------------------

	end
