;;;	addsym
;;;	nolist
	include	equ.lib
	include macro.lib
;;;	list

	xdef	result,rwins,wincntadrset,resultwrttbl,r_msgwrt
	xdef	r_zonename0,r_zonename1,r_zonename2
	xdef	r_zonename4,r_zonename5,r_zonename6
	xref	colorset,sync,bitdev,boxwrt,action,patset,efectwrtsub,divdevcnt
	xref	fadein,fadeout,soundset,fadeout1,fadein0,bgmset,divdevset2
	xref	colorset2,scrinit,bitdevr,pause,random,scorewrt,scdcnv,mapdevr
	xref	actionsub,dualmodesub
	xref	masciicg,basciicg,resultmap,resultbgcg

resultwk	equ	0
;------------------------------------------------------------------------------
result:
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

	; set character
	svram	$010*$20		;$58
	lea	masciicg,a0		; mascii cg set
	bsr.w	bitdev

	svram	$070*$20		;$26
	lea	basciicg,a0		; bascii cg set
	bsr.w	bitdev

	lea	workram,a1
	lea	resultmap,a0
	move.w	#$6000,d0
	bsr.w	mapdevr
	boxset	workram,scrbbase+00*64*2+00*2,40,28

	move.w	resultno,d0
	add.w	d0,d0
	add.w	d0,d0
	add.w	d0,d0
	lea	resultmapa(pc),a2
	movea.l	0(a2,d0.w),a0
	movea.l	4(a2,d0.w),a2
	lea	workram,a1
	move.w	#$0000,d0
	bsr.w	mapdevr
	jsr	(a2)
	boxset	workram,scrabase+00*64*2+00*2,40,28

	clr.w	dmactrbuf
	move.l	#dmactrbuf,dmactradr
	clr.b	ringctrflag
	clr.w	efectwk
	lea	resultwrttbl,a2
	jsr	efectwrtsub	;@@@	bsr.w	efectwrtsub

	moveq	#0,d0
	bsr.w	divdevset2

	moveq	#38,d0			; result color set
	bsr.w	colorset

	moveq	#0,d0
	move.b	#$81,d0			; result BGM set
	cmp.w	nowbgm,d0
	beq.b	?jump
	move.w	d0,nowbgm
	bsr.w	bgmset			; bgm set
?jump:
	move.w	#30*60-1,waittimer	; 11?00 sec

	clr.w	dualmode		; dual mode clear

	clr.l	scra_h_posit
	clr.l	scra_v_posit
	clr.l	vscroll
	clr.l	vscroll3
	clr.l	vscroll3stk

	move.b	#rwins_act,actwk00+actno

	move.b	#contint_fl,int_flg
	bsr.w	sync
	tv_on
	bsr.w	fadein			; fade in
resultloop:
	move.b	#contint_fl,int_flg
	bsr.w	sync
	lea	resultwrttbl,a2
	jsr	efectwrtsub	;@@@	bsr.w	efectwrtsub

	jsr	action
	jsr	patset
	bsr.w	divdevcnt

	tst.l	divdevwk+0
	bne.b	resultloop
	move.b	swdata1+1,d0
	or.b	swdata2+1,d0
	andi.b	#$80,d0
	beq.b	resultloop
resultend:
	ifnz	0
	andi.b	#$20,d0
	bne.b	?jump
	move.b	#logomd,gmmode
	rts
?jump:
	move.w	resultno,d0
	addq.w	#1,d0
	cmpi.w	#5,d0
	bcs.b	?jump2
	moveq	#0,d0
?jump2:
	move.w	d0,resultno
	move.b	#resultmd,gmmode
	rts
	endif

resultendsub:
	move.w	resultno,d0
	bne.w	resultendsub2
resultendsub1:
	tst.b	stageno+1
	bne.b	?jump
	addq.b	#1,stageno+1
	move.b	#1,spselectcnt+1
	move.b	#gamemd,gmmode
	move.b	#0,plflag
	move.b	#0,pl2flag
	moveq	#1,d0
	move.w	d0,dualmode
	move.w	d0,vsgameflag
	moveq	#0,d0
	move.l	d0,plscore
	move.l	d0,pl2score
	move.l	#5000,extrascore
	move.l	#5000,extrascore2
	rts
?jump:
	move.b	#2,spselectcnt+1
	bsr.w	wincntadrset2
	lea	wintotal,a4
	clr.w	(a4)
	bsr.b	?sub
	bsr.b	?sub
	move.b	(a4),d1
	sub.b	1(a4),d1
	beq.b	?special
	move.w	#1,resultno
	move.b	#resultmd,gmmode
	rts
?special:
	move.b	spselectcnt,d0
	addq.b	#1,d0
	move.b	d0,spstageno
	move.w	#3,resultno
	move.b	#1,specflag
	move.b	#spgamemd,gmmode
	moveq	#1,d0
	move.w	d0,dualmode
	move.w	d0,vsgameflag
	move.b	#0,plflag
	move.b	#0,pl2flag
	rts
?sub:
	moveq	#0,d1
	move.b	(a5),d1
	sub.b	1(a5),d1
	beq.b	?jump1
	bcs.b	?2pwin
?1pwin:
	addq.b	#1,(a4)
	bra.b	?jump1
?2pwin:
	addq.b	#1,1(a4)
?jump1:
	addq.w	#2,a5
	rts
resultendsub2:
	subq.w	#1,d0
	bne.b	resultendsub3
resultendsub2sub:
	lea	wincntwk,a4
	moveq	#0,d0
	moveq	#0,d1
	move.w	(a4)+,d0
	add.l	d0,d1
	move.w	(a4)+,d0
	add.l	d0,d1
	addq.w	#2,a4
	move.w	(a4)+,d0
	add.l	d0,d1
	move.w	(a4)+,d0
	add.l	d0,d1
	addq.w	#2,a4
	move.w	(a4)+,d0
	add.l	d0,d1
	move.w	(a4)+,d0
	add.l	d0,d1
	addq.w	#2,a4
	move.w	(a4)+,d0
	add.l	d0,d1
	move.w	(a4)+,d0
	add.l	d0,d1
*	move.w	(a4)+,d0
*	add.l	d0,d1
	swap	d1
	tst.w	d1
	bne.b	?jump
	move.w	#2,resultno
	move.b	#resultmd,gmmode
	rts
?jump:
	tst.w	gameoverflag
	beq.b	?jump2
*2p vs init ***
	lea	wincntwk,a1
	moveq	#4*3-1,d0
?loop:
	move.w	#$ffff,(a1)+
	dbra	d0,?loop
	move.b	#3,pl_suu
	move.b	#3,pl2_suu
?jump2:
	move.b	#selectmd,gmmode
	rts
resultendsub3:
	subq.w	#1,d0
	bne.b	resultendsub4
	move.b	#logomd,gmmode
	rts
resultendsub4:
	subq.w	#1,d0
	bne.w	resultendsub5
	cmpi.b	#3,spselectcnt
	beq.b	?special
	move.w	#1,resultno
	move.b	#resultmd,gmmode
	rts
?special:
	tst.b	spselectcnt+1
	beq.b	?special2
	cmpi.b	#2,spselectcnt+1
	beq.b	?specialend
	bsr.w	wincntadrset2
	lea	wintotal,a4
	clr.w	(a4)
	bsr.b	?sub
	bsr.b	?sub
	move.b	(a4),d1
	sub.b	1(a4),d1
	bne.b	?specialend
?special2:
	addq.b	#1,spselectcnt+1
	addq.b	#1,spstageno
	move.w	#3,resultno
	move.b	#1,specflag
	move.b	#spgamemd,gmmode
	move.w	#1,dualmode
	move.w	#0,nowbgm
	rts
?sub:
	moveq	#0,d1
	move.b	(a5),d1
	sub.b	1(a5),d1
	beq.b	?jump1
	bcs.b	?2pwin
?1pwin:
	addq.b	#1,(a4)
	bra.b	?jump1
?2pwin:
	addq.b	#1,1(a4)
?jump1:
	addq.w	#2,a5
	rts
?specialend:
	move.w	#4,resultno
	move.b	#resultmd,gmmode
	rts
resultendsub5:
	bra.w	resultendsub2sub
;------------------------------------------------------------------------------
rwins:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	rwins_move_tbl(pc,d0.w),d1
	jmp	rwins_move_tbl(pc,d1.w)
rwins_move_tbl:
	dc.w	rwins_init-rwins_move_tbl
	dc.w	rwins_move-rwins_move_tbl
rwins_inittbl:
	dc.w	$00f0,$0148	;1:
	dc.w	$00f0,$0130	;2:
	dc.w	$00e0,$0148	;3:
	dc.w	$00f0,$0148	;4:
	dc.w	$00f0,$0148	;5:
rwins_init:
	addq.b	#word,r_no0(a0)
	move.w	resultno,d0
	add.w	d0,d0
	add.w	d0,d0
	move.l	rwins_inittbl(pc,d0.w),hposi(a0)
	move.l	#rwinspat,patbase(a0)
	move.w	#$0070,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_nomal,actflg(a0)
	move.b	#0,sprpri(a0)
	moveq	#2,d1
	move.b	wintotal,d0
	sub.b	wintotal+1,d0
	beq.b	?jump
	bcs.b	?2pwin
?1pwin:
	moveq	#0,d1
	bra.b	?jump
?2pwin:
	moveq	#1,d1
?jump:
	move.b	d1,patno(a0)
rwins_move:
	andi.w	#$07ff,sproffset(a0)
	btst.b	#3,systemtimer+3
	beq.b	?jump0
	ori.w	#$2000,sproffset(a0)
?jump0:
	jmp	actionsub
rwinspat:
	dc.w	rwinssp00-rwinspat
	dc.w	rwinssp01-rwinspat
	dc.w	rwinssp02-rwinspat
rwinssp00:
; 1P               Hsize 032 Vsize 016
	dc.b	$00,$03

	spno	$f8,$0d,$0000,$00
; WINS             Hsize 056 Vsize 016
	spno	$f8,$0d,$000c,$28
	spno	$f8,$09,$0014,$48

rwinssp01:
; 2P               Hsize 032 Vsize 016
	dc.b	$00,$04

	spno	$f8,$05,$0008,$00
	spno	$f8,$05,$0004,$10
; WINS             Hsize 056 Vsize 016
	spno	$f8,$0d,$000c,$28
	spno	$f8,$09,$0014,$48

rwinssp02:
; TIDE             Hsize 048 Vsize 016
	dc.b	$00,$02

	spno	$f8,$0d,$001a,$18
	spno	$f8,$05,$0022,$38


;------------------------------------------------------------------------------
*d6 d7
resultwrt1:
*zone
	move.w	#resultwk+06*40*2+09*2,d2
	moveq	#0,d0
	bsr.w	r_zonewrt
	move.w	#resultwk+06*40*2+27*2,d2
	moveq	#0,d1
	move.b	spselectcnt+1,d1
	addq.b	#1,d1
	bsr.w	r_cntwrt
*score
	move.w	#resultwk+10*40*2+15*2,d2
	move.l	plscore,d1
	bsr.w	r_scorewrt
	move.w	#resultwk+10*40*2+25*2,d2
	move.l	pl2score,d1
	bsr.w	r_scorewrt
*time
	move.w	#resultwk+12*40*2+13*2,d2
	moveq	#0,d0
	move.w	pltime,d1
	bsr.w	r_cntwrt
	move.w	#resultwk+12*40*2+16*2,d2
	moveq	#0,d1
	move.b	pltime+2,d1
	bsr.w	r_cntwrt
	move.w	#resultwk+12*40*2+19*2,d2
	moveq	#0,d1
	move.b	pltime+3,d1
	mulu	#$1b0,d1
	lsr.l	#8,d1
	bsr.w	r_cntwrt

	move.w	#resultwk+12*40*2+23*2,d2
	moveq	#0,d0
	move.w	pl2time,d1
	bsr.w	r_cntwrt
	move.w	#resultwk+12*40*2+26*2,d2
	moveq	#0,d1
	move.b	pl2time+2,d1
	bsr.w	r_cntwrt
	move.w	#resultwk+12*40*2+29*2,d2
	moveq	#0,d1
	move.b	pl2time+3,d1
	mulu	#$1b0,d1
	lsr.l	#8,d1
	bsr.w	r_cntwrt
*ring
	move.w	#resultwk+14*40*2+19*2,d2
	moveq	#0,d0
	move.w	plring,d1
	bsr.w	r_cntwrt
	move.w	#resultwk+14*40*2+29*2,d2
	move.w	pl2ring,d1
	bsr.w	r_cntwrt
*ring_t
	move.w	#resultwk+16*40*2+19*2,d2
	moveq	#0,d0
	move.w	plring_t,d1
	bsr.w	r_cntwrt
	move.w	#resultwk+16*40*2+29*2,d2
	move.w	pl2ring_t,d1
	bsr.w	r_cntwrt
*item
	move.w	#resultwk+18*40*2+19*2,d2
	moveq	#0,d0
	move.w	plitem,d1
	bsr.w	r_cntwrt
	move.w	#resultwk+18*40*2+29*2,d2
	move.w	pl2item,d1
	bsr.w	r_cntwrt
*hantei
	bsr.w	wincntadrset
	move.w	#resultwk+10*40*2+34*2,d2
	move.w	#$6000,d0
	move.l	plscore,d1
	sub.l	pl2score,d1
	bsr.w	r_winwrt
	move.w	#resultwk+12*40*2+34*2,d2
	move.l	pl2time,d1
	sub.l	pltime,d1
	bsr.w	r_winwrt
	move.w	#resultwk+14*40*2+34*2,d2
	moveq	#0,d1
	move.w	plring,d1
	sub.w	pl2ring,d1
	bsr.w	r_winwrt
	move.w	#resultwk+16*40*2+34*2,d2
	moveq	#0,d1
	move.w	plring_t,d1
	sub.w	pl2ring_t,d1
	bsr.w	r_winwrt
	move.w	#resultwk+18*40*2+34*2,d2
	moveq	#0,d1
	move.w	plitem,d1
	sub.w	pl2item,d1
	bsr.w	r_winwrt
*win counter
	move.w	#resultwk+22*40*2+19*2,d2
	moveq	#0,d0
	moveq	#0,d1
	move.b	(a4),d1
	bsr.w	r_cntwrt
	move.w	#resultwk+22*40*2+23*2,d2
	moveq	#0,d1
	move.b	1(a4),d1
	bsr.w	r_cntwrt
	move.w	(a4),wintotal
	rts
;------------------------------------------------------------------------------
*d6 d7
resultwrt2:
*zone
	move.w	#resultwk+07*40*2+09*2,d2
	moveq	#0,d0
	bsr.w	r_zonewrt
*win counter
	bsr.w	wincntadrset2
	lea	wintotal,a4
	clr.w	(a4)
	move.w	#resultwk+11*40*2+20*2,d6
	bsr.w	r_winwrtsub2

	move.w	#resultwk+14*40*2+20*2,d6
	bsr.w	r_winwrtsub2

	move.w	#resultwk+19*40*2+20*2,d6
	bsr.w	r_winwrtsub2

	rts

;------------------------------------------------------------------------------
*d6 d7
resultwrt3:
*win counter
	lea	wincntwk,a5
	lea	wintotal,a4
	clr.w	(a4)
	move.w	#resultwk+06*40*2+20*2,d6
	bsr.w	r_winwrtsub
	move.w	#resultwk+07*40*2+20*2,d6
	bsr.w	r_winwrtsub
	move.w	#resultwk+08*40*2+20*2,d6
	bsr.w	r_winwrtsub

	move.w	#resultwk+10*40*2+20*2,d6
	bsr.w	r_winwrtsub
	move.w	#resultwk+11*40*2+20*2,d6
	bsr.w	r_winwrtsub
	move.w	#resultwk+12*40*2+20*2,d6
	bsr.w	r_winwrtsub

	move.w	#resultwk+14*40*2+20*2,d6
	bsr.w	r_winwrtsub
	move.w	#resultwk+15*40*2+20*2,d6
	bsr.w	r_winwrtsub
	move.w	#resultwk+16*40*2+20*2,d6
	bsr.w	r_winwrtsub

	move.w	#resultwk+18*40*2+20*2,d6
	bsr.w	r_winwrtsub
	move.w	#resultwk+19*40*2+20*2,d6
	bsr.w	r_winwrtsub
	move.w	#resultwk+20*40*2+20*2,d6
	bsr.w	r_winwrtsub

*win counter
	move.w	#resultwk+22*40*2+21*2,d2
	moveq	#0,d0
	moveq	#0,d1
	move.b	(a4),d1
	bsr.w	r_cntwrt
	move.w	#resultwk+22*40*2+24*2,d2
	moveq	#0,d1
	move.b	1(a4),d1
	bsr.w	r_cntwrt
	rts
;------------------------------------------------------------------------------
resultwrt4:
*stageno
	move.w	#resultwk+07*40*2+27*2,d2
	moveq	#0,d1
	move.b	spselectcnt+1,d1
	addq.b	#1,d1
	bsr.w	r_cntwrt
*ring
	move.w	#resultwk+15*40*2+19*2,d2
	moveq	#0,d0
	move.w	specialring00,d1
	bsr.w	r_cntwrt
	move.w	#resultwk+15*40*2+27*2,d2
	move.w	specialring10,d1
	bsr.w	r_cntwrt
*ring
	move.w	#resultwk+17*40*2+19*2,d2
	moveq	#0,d0
	move.w	specialring01,d1
	bsr.w	r_cntwrt
	move.w	#resultwk+17*40*2+27*2,d2
	move.w	specialring11,d1
	bsr.w	r_cntwrt
*ring
	move.w	#resultwk+19*40*2+19*2,d2
	moveq	#0,d0
	move.w	specialring02,d1
	bsr.w	r_cntwrt
	move.w	#resultwk+19*40*2+27*2,d2
	move.w	specialring12,d1
	bsr.w	r_cntwrt
*hantei
	bsr.w	wincntadrset
	move.w	#$6000,d0
	move.w	#resultwk+15*40*2+32*2,d2
	moveq	#0,d1
	move.w	specialring00,d1
	sub.w	specialring10,d1
	bsr.w	r_winwrt
	move.w	#resultwk+17*40*2+32*2,d2
	moveq	#0,d1
	move.w	specialring01,d1
	sub.w	specialring11,d1
	bsr.w	r_winwrt
	move.w	#resultwk+19*40*2+32*2,d2
	moveq	#0,d1
	move.w	specialring02,d1
	sub.w	specialring12,d1
	bsr.w	r_winwrt
	move.w	(a4),wintotal
	rts
;------------------------------------------------------------------------------
resultwrt5:
*win counter
	bsr.w	wincntadrset2
	lea	wintotal,a4
	clr.w	(a4)
	move.w	#resultwk+15*40*2+18*2,d6
	bsr.w	r_winwrtsub3

	move.w	#resultwk+17*40*2+18*2,d6
	bsr.w	r_winwrtsub3

	move.w	#resultwk+19*40*2+18*2,d6
	bsr.w	r_winwrtsub3

	rts
;------------------------------------------------------------------------------
wincntadrset:
	lea	wincntwk0,a4
	move.b	spselectcnt,d0
	beq.b	?jump
	lea	wincntwk1,a4
	subq.b	#1,d0
	beq.b	?jump
	lea	wincntwk2,a4
	subq.b	#1,d0
	beq.b	?jump
	lea	wincntwk3,a4
?jump:
	moveq	#0,d0
	move.b	spselectcnt+1,d0
	add.w	d0,d0
	lea	(a4,d0.w),a4
?jump2:
	clr.w	(a4)
	rts

;------------------------------------------------------------------------------
wincntadrset2:
	lea	wincntwk0,a5
	move.b	spselectcnt,d0
	beq.b	?jump
	lea	wincntwk1,a5
	subq.b	#1,d0
	beq.b	?jump
	lea	wincntwk2,a5
	subq.b	#1,d0
	beq.b	?jump
	lea	wincntwk3,a5
?jump:
	rts
;------------------------------------------------------------------------------
r_winwrtsub:
	move.w	(a5),d0
	bmi.b	?jump
	move.w	d6,d2
	moveq	#0,d0
	moveq	#0,d1
	move.b	(a5),d1
	bsr.w	r_cntwrt
	addq.w	#4*2,d6
	move.w	d6,d2
	moveq	#0,d1
	move.b	1(a5),d1
	bsr.w	r_cntwrt
	addi.w	#9*2,d6
	move.w	d6,d2
	move.w	#$6000,d0
	moveq	#0,d1
	move.b	(a5),d1
	sub.b	1(a5),d1
	bsr.w	r_winwrt
	addq.w	#2,a5
	rts
?jump:
	addq.w	#2*2,d6
	not.w	d0
	bne.b	?jump2
	lea	r_nogame,a1		;-1
	move.w	d6,d2
	bsr.w	r_msgwrt
	addi.w	#11*2,d6
	move.w	d6,d2
	lea	r_spacemsg,a1
	bsr.w	r_msgwrt
	addq.w	#2,a5
	rts
?jump2:
	moveq	#0,d0
	lea	r_gameover,a1		;-??
	move.w	d6,d2
	bsr.w	r_msgwrt
	addi.w	#11*2,d6
	move.w	d6,d2
	move.w	#$6000,d0
	moveq	#0,d1
	move.b	(a5),d1
	sub.b	1(a5),d1
	bsr.w	r_winwrt
	addq.w	#2,a5
	rts
;------------------------------------------------------------------------------
r_winwrtsub2:
	move.w	(a5),d0
	bmi.b	?jump
	move.w	d6,d2
	moveq	#0,d0
	moveq	#0,d1
	move.b	(a5),d1
	bsr.w	r_cntwrt
	addq.w	#4*2,d6
	move.w	d6,d2
	moveq	#0,d1
	move.b	1(a5),d1
	bsr.w	r_cntwrt
	addi.w	#6*2,d6
	move.w	d6,d2
	move.w	#$6000,d0
	moveq	#0,d1
	move.b	(a5),d1
	sub.b	1(a5),d1
	bsr.w	r_winwrt
	addq.w	#2,a5
	rts
?jump:
	not.w	d0
	bne.b	?jump2
	lea	r_nogame,a1		;-1
	move.w	d6,d2
	bsr.w	r_msgwrt
	addi.w	#10*2,d6
	move.w	d6,d2
	lea	r_spacemsg,a1
	bsr.w	r_msgwrt
	addq.w	#2,a5
	rts
?jump2:
	moveq	#0,d0
	lea	r_gameover,a1		;-??
	move.w	d6,d2
	bsr.w	r_msgwrt
	addi.w	#10*2,d6
	move.w	d6,d2
	move.w	#$6000,d0
	moveq	#0,d1
	move.b	(a5),d1
	sub.b	1(a5),d1
	bsr.w	r_winwrt
	addq.w	#2,a5
	rts
;------------------------------------------------------------------------------
r_winwrtsub3:
	move.w	(a5),d0
	bmi.b	?jump
	move.w	d6,d2
	moveq	#0,d0
	moveq	#0,d1
	move.b	(a5),d1
	bsr.w	r_cntwrt
	addi.w	#6*2,d6
	move.w	d6,d2
	moveq	#0,d1
	move.b	1(a5),d1
	bsr.w	r_cntwrt
	addi.w	#8*2,d6
	move.w	d6,d2
	move.w	#$6000,d0
	moveq	#0,d1
	move.b	(a5),d1
	sub.b	1(a5),d1
	bsr.w	r_winwrt
	addq.w	#2,a5
	rts
?jump:
	not.w	d0
	bne.b	?jump2
	lea	r_nogame,a1		;-1
	move.w	d6,d2
	addq.w	#2*2,d2
	bsr.w	r_msgwrt
	addi.w	#10*2,d6
	move.w	d6,d2
	lea	r_spacemsg,a1
	bsr.b	r_msgwrt
	addq.w	#2,a5
	rts
?jump2:
	moveq	#0,d0
	lea	r_gameover,a1		;-??
	move.w	d6,d2
	bsr.b	r_msgwrt
	addi.w	#10*2,d6
	move.w	d6,d2
	move.w	#$6000,d0
	moveq	#0,d1
	move.b	(a5),d1
	sub.b	1(a5),d1
	bsr.w	r_winwrt
	addq.w	#2,a5
	rts
;------------------------------------------------------------------------------
r_winwrt:
	lea	r_tiedmsg,a1
	beq.b	?jump
	bcs.b	?2pwin
?1pwin:
	lea	r_1pwinmsg,a1
	addq.b	#1,(a4)
	bra.b	?jump
?2pwin:
	lea	r_2pwinmsg,a1
	addq.b	#1,1(a4)
?jump:
	bra.b	r_msgwrt
r_zonewrt:
	lea	r_zonename0,a1
	move.b	spselectcnt,d1
	beq.b	?jump
	lea	r_zonename1,a1
	subq.b	#1,d1
	beq.b	?jump
	lea	r_zonename2,a1
	subq.b	#1,d1
	beq.b	?jump
	lea	r_zonename3,a1
?jump:
r_msgwrt:
	lea	workram,a2
	lea	(a2,d2.w),a2
	moveq	#0,d1
	move.b	(a1)+,d1
?loop:
	move.b	(a1)+,d0
	move.w	d0,(a2)+
	dbra	d1,?loop
	rts


r_cntwrt:
	lea	workram,a2
	lea	(a2,d2.w),a2
	lea	r_subtbl3,a3
	moveq	#0,d2
	moveq	#3-1,d5
?loop:
	moveq	#0,d3
	move.w	(a3)+,d4
?jump2:
	sub.w	d4,d1
	bcs.b	?jump3
	addq.w	#1,d3
	bra.b	?jump2
?jump3:
	add.w	d4,d1
	tst.w	d5
	beq.b	?jump5
	tst.w	d3
	beq.b	?jump4
	moveq	#1,d2
?jump4:
	tst.w	d2
	beq.b	?jump6
?jump5:
	addi.b	#$10,d3
	move.b	d3,d0
	move.w	d0,(a2)
?jump6:
	addq.w	#2,a2
	dbra	d5,?loop
	rts
r_subtbl3:
	dc.w	100
	dc.w	10
	dc.w	1

r_scorewrt:
	lea	workram,a2
	lea	(a2,d2.w),a2
	lea	r_subtbl6,a3
	moveq	#0,d2
	moveq	#6-1,d5
?loop:
	moveq	#0,d3
	move.l	(a3)+,d4
?jump2:
	sub.l	d4,d1
	bcs.b	?jump3
	addq.w	#1,d3
	bra.b	?jump2
?jump3:
	add.l	d4,d1
	tst.w	d3
	beq.b	?jump4
	moveq	#1,d2
?jump4:
	tst.w	d2
	beq.b	?jump6
?jump5:
	addi.b	#$10,d3
	move.b	d3,d0
	move.w	d0,(a2)
?jump6:
	addq.w	#2,a2
	dbra	d5,?loop
	rts

r_subtbl6:
	dc.l	100000
	dc.l	10000
	dc.l	1000
	dc.l	100
	dc.l	10
	dc.l	1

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

r_zonename0:
	dc.b	12-1,ee,mm,ee,rr,aa,ll,dd,sc,hh,ii,ll,ll	; EMERALD HILL
r_zonename1:
	dc.b	12-1,sc,mm,yy,ss,tt,ii,cc,sc,cc,aa,vv,ee	;  MYSTIC CAVE
r_zonename2:
	dc.b	12-1,cc,aa,ss,ii,nn,oo,sc,nn,ii,gg,hh,tt	; CASINO NIGHT
r_zonename3:
	dc.b	13-1,ss,pp,ee,cc,ii,aa,ll,sc,ss,tt,aa,gg,ee	;SPECIAL STAGE
r_zonename4:
	dc.b	12-1,sc,sc,sc,ss,pp,ee,cc,ii,aa,ll,sc,sc	;SPECIAL
r_zonename5:
	dc.b	05-1,zz,oo,nn,ee,sc				;ZONE
r_zonename6:
	dc.b	05-1,ss,tt,aa,gg,ee				;STAGE

r_gameover:
	dc.b	09-1,gg,aa,mm,ee,sc,oo,vv,ee,rr
r_timeover:
	dc.b	09-1,tt,ii,mm,ee,sc,oo,vv,ee,rr
r_nogame:
	dc.b	07-1,nn,oo,sc,gg,aa,mm,ee
r_tiedmsg:
	dc.b	04-1,tt,ii,ee,dd
r_1pwinmsg:
	dc.b	03-1,sc,s1,pp
r_2pwinmsg:
	dc.b	03-1,sc,s2,pp
r_spacemsg:
	dc.b	04-1,sc,sc,sc,sc
;;;	even

;------------------------------------------------------------------------------
resultwrttbl:
;result bg 
	dc.w	01-1

	dc.l	(-1)*$1000000+resultbgcg
	dc.w	$001*$20
	dc.b	06,10
	dc.b	$00,200-1,$0a,06-1,$14,06-1
	dc.b	$1e,200-1,$14,06-1,$0a,06-1

;------------------------------------------------------------------------------
resultmapa:
	dc.l	result1map,resultwrt1
	dc.l	result2map,resultwrt2
	dc.l	result3map,resultwrt3
	dc.l	result6map,resultwrt4
	dc.l	result7map,resultwrt5
result1map:
	dc.b	$07,$0c
	dc.w	$0010
	dc.w	$0000
	dc.b	$7d,$f7,$df,$7d,$da,$cb,$88,$2b,$ee,$48,$05,$fb,$01,$f6,$ed,$b0
	dc.b	$5f,$7d,$f7,$df,$7d,$f4,$fa,$8d,$c5,$82,$b1,$10,$00,$34,$97,$00
	dc.b	$d3,$ef,$be,$fa,$3c,$42,$22,$d5,$f8,$84,$85,$a9,$f3,$1a,$09,$85
	dc.b	$63,$07,$df,$77,$a0,$c0,$40,$2c,$17,$88,$9b,$01,$8e,$01,$04,$b8
	dc.b	$e4,$75,$af,$be,$f7,$31,$88,$98,$54,$22,$5b,$b0,$40,$38,$10,$08
	dc.b	$07,$02,$01,$04,$bb,$04,$03,$81,$00,$80,$70,$20,$10,$4b,$8e,$47
	dc.b	$5a,$fb,$ef,$73,$17,$89,$85,$62,$47,$38,$04,$18,$e0,$10,$4b,$8e
	dc.b	$47,$5a,$fb,$ef,$79,$18,$8b,$06,$21,$e1,$48,$00,$5e,$26,$15,$89
	dc.b	$16,$e0,$10,$63,$80,$41,$2e,$39,$1d,$6b,$ef,$bd,$dc,$4c,$31,$11
	dc.b	$0a,$80,$01,$f1,$60,$d5,$8e,$01,$06,$38,$04,$12,$e3,$91,$d6,$be
	dc.b	$fb,$ef,$be,$fb,$ee,$78,$0d,$00,$06,$22,$c1,$88,$78,$52,$00,$0d
	dc.b	$33,$d0,$20,$00,$0e,$00,$02,$0f,$be,$fb,$ef,$be,$fb,$ef,$be,$fb
	dc.b	$ef,$ab,$fc
;;;	even

result2map:
	dc.b	$07,$0c
	dc.w	$0010
	dc.w	$0000
	dc.b	$7d,$f7,$df,$7d,$da,$cb,$88,$2b,$ee,$48,$05,$fb,$01,$f6,$ed,$b0
	dc.b	$5f,$7d,$f7,$df,$7d,$f7,$df,$6f,$98,$dc,$58,$2b,$11,$3e,$fb,$ef
	dc.b	$be,$9f,$31,$a0,$98,$56,$30,$7d,$f7,$db,$e8,$1a,$00,$04,$40,$01
	dc.b	$a4,$80,$43,$90,$70,$00,$10,$4f,$8e,$47,$5a,$fb,$ef,$be,$fb,$ea
	dc.b	$74,$0d,$00,$02,$40,$00,$d2,$5d,$02,$00,$00,$e0,$00,$20,$9f,$1c
	dc.b	$8e,$b5,$f7,$df,$7d,$f7,$3e,$0c,$05,$a2,$21,$00,$98,$3c,$29,$00
	dc.b	$0c,$06,$21,$e1,$20,$89,$f7,$df,$7d,$f4,$ba,$04,$00,$01,$c0,$00
	dc.b	$41,$f7,$df,$7d,$f7,$df,$7d,$f7,$df,$73,$b8,$c4,$4a,$22,$00,$0d
	dc.b	$c5,$82,$b1,$13,$ef,$be,$fb,$ef,$be,$fa,$ff,$c0
;;;	even

result3map:
	dc.b	$07,$0c
	dc.w	$0010
	dc.w	$0000
	dc.b	$7d,$f7,$df,$7d,$da,$cb,$88,$2b,$ee,$48,$05,$fb,$01,$f6,$ed,$b0
	dc.b	$5f,$7d,$ee,$63,$41,$30,$ac,$60,$fb,$ef,$7b,$11,$0a,$84,$42,$f0
	dc.b	$f0,$a4,$42,$00,$12,$89,$85,$22,$94,$78,$84,$43,$48,$80,$87,$20
	dc.b	$e0,$00,$20,$b7,$1c,$8e,$b5,$f5,$78,$84,$83,$48,$f4,$08,$00,$03
	dc.b	$80,$00,$82,$dc,$72,$3a,$d7,$d4,$e4,$30,$0e,$8c,$11,$e8,$10,$00
	dc.b	$07,$00,$01,$05,$b8,$e4,$75,$af,$be,$fa,$1e,$85,$43,$61,$80,$c4
	dc.b	$4c,$20,$00,$08,$03,$c3,$31,$12,$20,$70,$0d,$23,$d0,$20,$00,$0e
	dc.b	$00,$02,$0b,$71,$c8,$eb,$5f,$54,$0e,$01,$a4,$7a,$04,$00,$01,$c0
	dc.b	$00,$41,$6e,$39,$1d,$6b,$ea,$72,$18,$07,$46,$08,$f4,$08,$00,$03
	dc.b	$80,$00,$82,$dc,$72,$3a,$d7,$df,$7f,$d8,$80,$3c,$30,$13,$0a,$c5
	dc.b	$80,$01,$58,$98,$48,$25,$18,$a3,$c4,$22,$1a,$47,$a0,$40,$00,$1c
	dc.b	$00,$04,$1f,$7b,$88,$48,$34,$8f,$40,$80,$00,$38,$00,$08,$2d,$c7
	dc.b	$23,$ad,$7d,$4e,$43,$00,$e8,$c1,$1e,$81,$00,$00,$70,$00,$10,$5b
	dc.b	$8e,$47,$5a,$fb,$ef,$7c,$18,$0b,$44,$42,$01,$30,$78,$52,$00,$18
	dc.b	$0c,$43,$c2,$41,$12,$3c,$42,$21,$a4,$7a,$04,$00,$01,$c0,$00,$41
	dc.b	$6e,$39,$1d,$6b,$ea,$f1,$09,$06,$91,$e8,$10,$00,$07,$00,$01,$05
	dc.b	$b8,$e4,$75,$af,$aa,$07,$00,$d2,$3d,$02,$00,$00,$e0,$00,$20,$b7
	dc.b	$1c,$8e,$b5,$f7,$df,$53,$c0,$68,$00,$31,$16,$0c,$43,$c2,$90,$00
	dc.b	$69,$38,$21,$0e,$41,$c0,$80,$41,$f7,$df,$7d,$f7,$df,$57,$b8,$c4
	dc.b	$4a,$22,$00,$09,$03,$c2,$a1,$13,$ef,$be,$fb,$eb,$7f
;;;	even

result6map:
	dc.b	$07,$04
	dc.w	$0010
	dc.w	$0000
	dc.b	$7d,$f7,$df,$7d,$da,$d7,$10,$6f,$b9,$40,$5f,$e0,$3e,$dd,$bc,$17
	dc.b	$df,$7d,$f7,$df,$7d,$f7,$d0,$f8,$60,$5a,$44,$40,$4c,$3c,$52,$00
	dc.b	$60,$62,$3c,$48,$44,$97,$01,$a4,$b8,$0d,$3e,$fb,$ef,$be,$fb,$ef
	dc.b	$be,$8f,$11,$12,$d5,$78,$89,$16,$a7,$cc,$d0,$98,$ac,$c1,$f7,$df
	dc.b	$f2,$40,$4a,$44,$40,$50,$5a,$58,$4c,$56,$62,$fb,$ef,$be,$c7,$41
	dc.b	$a0,$01,$10,$01,$a6,$00,$5b,$80,$83,$ef,$be,$c7,$41,$a0,$01,$20
	dc.b	$01,$a6,$38,$08,$2d,$c0,$41,$f7,$df,$63,$a0,$d0,$00,$98,$00,$d3
	dc.b	$1c,$04,$16,$e0,$20,$fb,$ef,$be,$fb,$ef,$be,$fb,$ef,$be,$fb,$ef
	dc.b	$be,$fb,$ef,$be,$cf,$f0
;;;	even

result7map:
	dc.b	$07,$04
	dc.w	$0010
	dc.w	$0000
	dc.b	$7d,$f7,$df,$7d,$da,$d7,$10,$6f,$b9,$40,$5f,$e0,$3e,$dd,$bc,$17
	dc.b	$df,$7d,$f7,$df,$7d,$f7,$d2,$ec,$60,$5a,$44,$40,$4c,$3c,$52,$8d
	dc.b	$13,$0e,$43,$c4,$84,$4f,$be,$fb,$ef,$be,$fb,$ef,$af,$c4,$44,$b5
	dc.b	$4e,$22,$45,$a9,$f3,$34,$26,$2b,$30,$7d,$f7,$df,$7d,$f7,$df,$a2
	dc.b	$61,$c8,$78,$90,$89,$1e,$83,$40,$02,$20,$03,$49,$80,$8f,$01,$c4
	dc.b	$78,$08,$3e,$fb,$ec,$51,$30,$e4,$3c,$48,$44,$8f,$41,$a0,$01,$20
	dc.b	$01,$a4,$f8,$08,$23,$c0,$71,$1e,$02,$0f,$be,$fb,$14,$4c,$39,$0f
	dc.b	$12,$11,$23,$d0,$68,$00,$4c,$00,$69,$3e,$02,$08,$f0,$1c,$47,$80
	dc.b	$83,$ef,$be,$fb,$ef,$be,$fb,$ef,$be,$fb,$ef,$be,$fb,$ef,$be,$fb
	dc.b	$9f,$c0
;;;	even

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------

	end
