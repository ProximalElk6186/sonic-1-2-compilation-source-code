;;;	addsym
;;;	nolist
	include	equ.lib
	include macro.lib
	include	ham_equ.lib
;;;	list

	xdef	continue,cont,contplay
	xref	colorset,sync,bitdev,boxwrt,action,patset
	xref	fadein,fadeout,soundset,fadeout1,fadein0,bgmset
	xref	colorset2,scrinit,bitdevr,pause,random,scorewrt,scdcnv,mapdevr
	xref	zonecg,contcg,contwrt,sdsoniccg,sdmilescg
	xref	actionsub,frameout,speedset,speedset2
	xref	playpat
	xref	playwrt,patchgmain,patchg,dualmodesub,dualmodesub2
	xref	foxwrt,foxpatchg,foxpat
	xref	ham_cg_zone_figure,ham_cg_zone_ascii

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
	bsr.w	contcgset
	svram	$500*$20		;$24
	lea	contcg,a0		; continue cg set
	bsr.w	bitdev
	svram	$524*$20		;$0c
	lea	sdsoniccg,a0		; sd sonic cg set
	cmpi.w	#2,playermode
	bne.b	?jump
	lea	sdmilescg,a0		; sd miles cg set
?jump:
	bsr.w	bitdev

	moveq	#10,d1
	jsr	contwrt			;score?asm

	moveq	#27,d0			; continue color set
	bsr.w	colorset
	move.w	#$000,colorwk2

	move.b	#$9c,d0			; continue BGM set
	bsr.w	bgmset			; bgm set

	move.w	#11*60-1,waittimer	; 11?00 sec

	clr.b	ringctrflag
	clr.l	scra_h_posi_crt
	move.l	#$01000000,scra_v_posi_crt
	move.b	#contplay_act,actwk00	;sonic
	move.b	#contplay_act,actwk01	;miles
	move.b	#word*3,actwk01+r_no0
	move.b	#cont_act,actwk02	;continue & start & time
	move.b	#cont_act,actwk03	;sdsonic
	move.b	#word*2,actwk03+r_no0
	jsr	action
	jsr	patset
	move.b	#contint_fl,int_flg
	bsr.w	sync
	tv_on
	bsr.w	fadein			; fade in
contloop:
	move.b	#contint_fl,int_flg
	bsr.w	sync
	cmpi.b	#word*2,playerwk+r_no0
	bcc.b	?jump
	di
	move.w	waittimer,d1
	divu	#60,d1
	andi.l	#$f,d1
	jsr	contwrt			;score?asm
	ei
?jump:
	jsr	action
	jsr	patset

	cmpi.w	#$180,playerwk2+xposi
	bcc.b	contend
	cmpi.b	#word*2,playerwk+r_no0
	bcc.b	contloop
	tst.w	waittimer
	bne.w	contloop
*	btst.b	#6,swdata1+1
*	beq.w	contloop
	move.b	#logomd,gmmode
	rts
contend:
	move.b	#gamemd,gmmode
	move.b	#3,pl_suu
	move.b	#3,pl2_suu
	moveq	#0,d0
	move.w	d0,plring
	move.l	d0,pltime
	move.l	d0,plscore
	move.b	d0,plflag
	move.w	d0,pl2ring
	move.l	d0,pl2time
	move.l	d0,pl2score
	move.b	d0,pl2flag
	move.l	#5000,extrascore
	move.l	#5000,extrascore2
	subq.b	#1,continue_suu
	rts
;------------------------------------------------------------------------------
contcgset:
	svram	$580*$20
	lea	ham_cg_zone_figure,a0
	bsr.w	bitdev					; ZONE 1,2,3

	lea	ham_ram,a4
	lea	ham_cg_zone_ascii,a0
	bsr.w	bitdevr					; ascii cg set to ram

	lea	ham_cont,a0
	svram	$590*$20
	lea	ham_ram,a1
	lea	vdp_data,a6
?loop0:
	moveq	#0,d0
	move.b	(a0)+,d0
	bmi.s	contcgsete
	lsl.w	#5,d0
	lea	(a1,d0.w),a2
	moveq	#0,d1
	move.b	(a0)+,d1
	lsl.w	#3,d1
	subq.w	#1,d1
?loop1:
	move.l	(a2)+,(a6)
	dbra	d1,?loop1
	bra.s	?loop0
contcgsete:
	rts

ham_cont:	dc.w	_C,_T,_I,_U,EOD		; CONTINUE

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
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_nomal,actflg(a0)
	move.b	#$78/2,sprhsize(a0)
	move.w	#$120,hposi(a0)
	move.w	#$0c0,vposi(a0)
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
	move.b	#4,patno(a1)
	move.b	#word*3,r_no0(a1)
	move.l	#contpat,patbase(a1)
	move.w	#$8524,sproffset(a1)
	jsr	dualmodesub2	;@@@	bsr.w	dualmodesub2
	move.b	#af_nomal,actflg(a1)
	lea	actwide(a1),a1
	dbra	d1,?loop
	lea	-actwide(a1),a1
	move.b	d3,userflag(a1)
cont_move2:
	tst.b	userflag(a0)
	beq.b	?jump
	cmpi.b	#word*2,playerwk+r_no0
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
	dc.w	contfoxinit-contplay_move_tbl
	dc.w	contfoxmove-contplay_move_tbl
	dc.w	contfoxmove2-contplay_move_tbl
contplayinit:
	addq.b	#word,r_no0(a0)
	move.w	#$011c-$80,xposi(a0)
	move.w	#$011c+$80,yposi(a0)
	move.l	#playpat,patbase(a0)
	move.w	#$0780,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#2,sprpri(a0)
	move.b	#32,mstno(a0)
contplaymove:
	tst.b	swdata1+1
	bmi.b	?jump
	jsr	patchgmain
	jmp	playwrt
?jump:
	addq.b	#word,r_no0(a0)
	move.b	#33,mstno(a0)
	clr.w	mspeed(a0)
	move.b	#$e0,d0			; fade out set
	bsr.w	soundset		; sound set
contplaymove2:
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

contfoxinit:
	addq.b	#word,r_no0(a0)
	move.w	#$0138-$80,xposi(a0)
	move.w	#$0120+$80,yposi(a0)
	move.l	#contpat,patbase(a0)
	move.w	#$0500,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#2,sprpri(a0)
	move.b	#0,mstno(a0)
contfoxmove:
	tst.b	swdata1+1
	bmi.b	?jump
	lea	contfoxchg,a1
	jmp	patchg
?jump:
	addq.b	#word,r_no0(a0)
	move.l	#foxpat,patbase(a0)
	move.w	#$07a0,sproffset(a0)
	move.b	#0,mstno(a0)
	clr.w	mspeed(a0)
	move.b	#$e0,d0			; fade out set
	bsr.w	soundset		; sound set
contfoxmove2:
	cmpi.w	#$720,mspeed(a0)
	bne.b	?jump
	move.w	#$1000,xspeed(a0)
	bra.b	?jump2
?jump:
	addi.w	#$018,mspeed(a0)
?jump2:
	jsr	speedset2
	jsr	foxpatchg
	jmp	foxwrt

*------------------------------------------------------------------------------
contfoxchg:
	dc.w	contfoxchg0-contfoxchg
contfoxchg0:
	dc.b	10-1	;timer
	dc.b	02,03,-1
;;;	even
*------------------------------------------------------------------------------
contpat:
	dc.w	contsp0-contpat
	dc.w	contsp0-contpat
	dc.w	contsp00-contpat
	dc.w	contsp01-contpat
	dc.w	sdsonicsp00-contpat
	dc.w	sdsonicsp01-contpat
contsp0:
	dc.b	00,$0b
; C
	spno	$f8,$05,$0010+$80,$c4
; O
	spno	$f8,$05,$0008+$80,$d4
; N
	spno	$f8,$05,$0004+$80,$e4
; T
	spno	$f8,$05,$0014+$80,$f4
; I
	spno	$f8,$01,$0018+$80,$04
; N
	spno	$f8,$05,$0004+$80,$0c
; U
	spno	$f8,$05,$001a+$80,$1c
; E
	spno	$f8,$05,$0000+$80,$2c
; STAR             Hsize 016 Vsize 016
	spno	$38,$05,$2020,$e8
	spno	$38,$05,$2020,$08
; TIME
	spno	$38-2,$05,$01fc,$f8		;00

contsp00:
; 1                Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0000,$f0

contsp01:
; 2                Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0010,$f0

sdsonicsp00:
; SD_1             Hsize 016 Vsize 024
	dc.b	$00,$01

	spno	$00,$06,$0000,$00

sdsonicsp01:
; SD_2             Hsize 016 Vsize 024
	dc.b	$00,$01

	spno	$00,$06,$0006,$00

*------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
*------------------------------------------------------------------------------

	end


;
;	Map table
;
contsp00:
; 1                Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0000,$f0

contsp01:
; 2                Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0010,$f0

contsp02:
; STAR             Hsize 016 Vsize 016
	spno	$f8,$05,$0020,$f8





contpat:
	dc.w	contsp0-contpat
	dc.w	contsp1-contpat
	dc.w	contsp2-contpat
	dc.w	contsp3-contpat
	dc.w	contsp4-contpat
	dc.w	contsp6-contpat
	dc.w	contsp6-contpat
	dc.w	contsp7-contpat
contsp0:
	dc.b	00,$0b
; C                Ｈサイズ 016 Ｖサイズ 016
	spno	$f8,$05,$0008+$80,$c4
; O                Ｈサイズ 016 Ｖサイズ 016
	spno	$f8,$05,$0032+$80,$d4
; N                Ｈサイズ 016 Ｖサイズ 016
	spno	$f8,$05,$002e+$80,$e4
; T                Ｈサイズ 016 Ｖサイズ 016
	spno	$f8,$05,$0042+$80,$f4
; I                Ｈサイズ 008 Ｖサイズ 016
	spno	$f8,$01,$0020+$80,$04
; N                Ｈサイズ 016 Ｖサイズ 016
	spno	$f8,$05,$002e+$80,$0c
; U                Ｈサイズ 016 Ｖサイズ 016
	spno	$f8,$05,$0046+$80,$1c
; E                Ｈサイズ 016 Ｖサイズ 016
	spno	$f8,$05,$0010+$80,$2c
; STER             Ｈサイズ 016 Ｖサイズ 016
	spno	$38,$05,$2021,$e8
	spno	$38,$05,$2021,$08
; TIME
	spno	$38-2,$05,$01fc,$f8		;00

contsp1:
	dc.b	00,$03
; C03              Ｈサイズ 016 Ｖサイズ 016
	spno	$04,$05,$0015,$fc
; C02              Ｈサイズ 040 Ｖサイズ 024
	spno	$f4,$0a,$0006,$ec
	spno	$f4,$06,$000f,$04

contsp2:
	dc.b	00,$03
; C04              Ｈサイズ 016 Ｖサイズ 016
	spno	$04,$05,$0019,$fc
; C02              Ｈサイズ 040 Ｖサイズ 024
	spno	$f4,$0a,$0006,$ec
	spno	$f4,$06,$000f,$04

contsp3:
	dc.b	00,$03
; C05              Ｈサイズ 016 Ｖサイズ 016
	spno	$04,$05,$001d,$fc
; C02              Ｈサイズ 040 Ｖサイズ 024
	spno	$f4,$0a,$0006,$ec
	spno	$f4,$06,$000f,$04

contsp4:
	dc.b	00,$02
; C01              Ｈサイズ 048 Ｖサイズ 016
	spno	$60,$09,$2000,$e8
	spno	$60,$09,$2800,$00

contsp6:
; S_SONIC3         Ｈサイズ 016 Ｖサイズ 024
	dc.b	00,$01

	spno	$00,$06,$0012,$00

contsp7:
; S_SONIC4         Ｈサイズ 016 Ｖサイズ 024
	dc.b	00,$01

	spno	$00,$06,$0018,$00
