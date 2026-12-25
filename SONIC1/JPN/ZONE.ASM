	list	off
	include	equ.lib
	include	macro.lib
	list	on

	.public	zone,gameover,stclear,spclear,chaos
	.extern	actionsub,frameout,soundset,divdevset,divdevset2,scoreup,bgmset

hposi_m		equ	$30
hposi_mm	equ	$32

;------------------------------------------------------------------------------
zone:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	zone_move_tbl(pc,d0.w),d1
	jmp	zone_move_tbl(pc,d1.w)
zone_move_tbl:
	dc.w	zone_init-zone_move_tbl
	dc.w	zone_move-zone_move_tbl
	dc.w	zone_die-zone_move_tbl
	dc.w	zone_die2-zone_move_tbl
zone_init:
*	subq.w	#1,pattim(a0)
*	beq.b	?start
*	rts
*?start:
*	moveq	#0,d0
*	move.b	stageno,d0
*	addi.w	#$81,d0
*	jsr	soundset

	movea.l	a0,a1
	moveq	#0,d0
	move.b	stageno,d0
	cmpi.w	#$103,stageno
	bne.b	?jump0
	moveq	#5,d0
?jump0:
	move.w	d0,d2
	cmpi.w	#$502,stageno
	bne.b	?jump00
	moveq	#6,d0
	moveq	#11,d2
?jump00:
	lea	zone_tbl2,a3
	lsl.w	#4,d0
	adda.w	d0,a3
	lea	zone_tbl,a2
	moveq	#4-1,d1
?loop:
	move.b	#zone_act,actno(a1)
	move.w	(a3),hposi(a1)
	move.w	(a3)+,hposi_mm(a1)
	move.w	(a3)+,hposi_m(a1)
	move.w	(a2)+,vposi(a1)
	move.b	(a2)+,r_no0(a1)
	move.b	(a2)+,d0
	bne.b	?jump
	move.b	d2,d0
?jump:
	cmpi.b	#7,d0
	bne.b	?jump2
	add.b	stageno+1,d0
	cmpi.b	#3,stageno+1
	bne.b	?jump2
	subq.b	#1,d0
?jump2:
	move.b	d0,patno(a1)
	move.l	#zonepat,patbase(a1)
	move.w	#$8580,sproffset(a1)
	move.b	#$f0/2,sprhsize(a1)
	move.b	#af_nomal,actflg(a1)
	move.b	#0,sprpri(a1)
	move.w	#1*60,pattim(a1)
	lea	actwide(a1),a1
	dbra	d1,?loop
zone_move:
	moveq	#$10,d1
	move.w	hposi_m(a0),d0
	cmp.w	hposi(a0),d0
	beq.b	?jump2
	bge.b	?jump
	neg.w	d1
?jump:
	add.w	d1,hposi(a0)
?jump2:
	move.w	hposi(a0),d0
	bmi.b	?end
	cmpi.w	#$200,d0
	bcc.b	?end
	bra.w	actionsub
?end:
	rts

zone_die:
zone_die2:
	tst.w	pattim(a0)
	beq.b	?jump0
	subq.w	#1,pattim(a0)
	bra.w	actionsub
?jump0:
	tst.b	actflg(a0)
	bpl.b	?frameout
	moveq	#$20,d1
	move.w	hposi_mm(a0),d0
	cmp.w	hposi(a0),d0
	beq.b	?frameout
	bge.b	?jump
	neg.w	d1
?jump:
	add.w	d1,hposi(a0)
?jump2:
	move.w	hposi(a0),d0
	bmi.b	?end
	cmpi.w	#$200,d0
	bcc.b	?end
	bra.w	actionsub
?end:
	rts
?frameout:
	cmpi.b	#word*2,r_no0(a0)
	bne.b	?jump3
	moveq	#2,d0
	jsr	divdevset
	moveq	#0,d0
	move.b	stageno,d0
	addi.w	#21,d0
	jsr	divdevset
?jump3:
	bra.w	frameout

;------------------------------------------------------------------------------
zone_tbl:
	dc.w	$00c0+$10,word*1*$100+00	;GREEN HILL
	dc.w	$00d4+$10,word*1*$100+06	;ZONE
	dc.w	$00da+$10,word*1*$100+07	;ACT.1
	dc.w	$00d0+$10,word*1*$100+10	;maru
zone_tbl2:
; GREEN HILL
	dc.w	$0000,$0120,$fefc,$013c,$0414,$0154,$0214,$0154
; LABYRINTH
	dc.w	$0000,$0120,$fef4,$0134,$040c,$014c,$020c,$014c
;   MARBLE
	dc.w	$0000,$0120,$fee0,$0120,$03f8,$0138,$01f8,$0138
; STAR LIGHT
*	dc.w	$0000,$0120,$fefc,$013c,$0414,$0154,$0214,$0154
	dc.w	$0000,$0120,$fefc,$013c,$0414,$0154,$0214,$0154
; SPARKLING
; SPRING YARD
*	dc.w	$0000,$0120,$fef4,$0134,$040c,$014c,$020c,$014c
	dc.w	$0000,$0120,$ff04,$0144,$041c,$015c,$021c,$015c
; CLOCK WORK
; SCRAP BRAIN
	dc.w	$0000,$0120,$ff04,$0144,$041c,$015c,$021c,$015c
;   FINAL
	dc.w	$0000,$0120,$fee4,$0124,$03ec,$03ec,$01ec,$012c

;------------------------------------------------------------------------------
gameover:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	gameover_move_tbl(pc,d0.w),d1
	jmp	gameover_move_tbl(pc,d1.w)
gameover_move_tbl:
	dc.w	gameover_init-gameover_move_tbl
	dc.w	gameover_move-gameover_move_tbl
	dc.w	gameover_die-gameover_move_tbl
gameover_init:
	tst.l	divdevwk+0
	beq.b	?jump
	rts
?jump:
	addq.b	#word,r_no0(a0)
	move.w	#$0050,hposi(a0)
	btst.b	#0,patno(a0)
	beq.b	?jump2
	move.w	#$01f0,hposi(a0)
?jump2:
	move.w	#$00f0,vposi(a0)
	move.l	#gameoverpat,patbase(a0)
	move.w	#$855e,sproffset(a0)
	move.b	#af_nomal,actflg(a0)
	move.b	#0,sprpri(a0)
gameover_move:
	moveq	#$10,d1
	cmpi.w	#$120,hposi(a0)
	beq.b	?jump2
	bcs.b	?jump
	neg.w	d1
?jump:
	add.w	d1,hposi(a0)
	bra.w	actionsub
?jump2:
	move.w	#12*60,pattim(a0)
	addq.b	#word,r_no0(a0)
	rts
gameover_die:
	move.b	swdata1+1,d0
	andi.b	#$70,d0			; abc button check
	bne.b	?jump
	btst.b	#0,patno(a0)
	bne.b	?end
	tst.w	pattim(a0)
	beq.b	?jump
	subq.w	#1,pattim(a0)
	bra.w	actionsub
?jump:
	tst.b	pltimeover_f
	bne.b	?jump2
	move.b	#continuemd,gmmode
	tst.b	continue_suu
	bne.b	?end
	move.b	#logomd,gmmode
	bra.b	?end
?jump2:
	clr.l	pltime_s
	move.w	#1,gameflag
?end:
	bra.w	actionsub

;------------------------------------------------------------------------------
stclear:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	stclear_move_tbl(pc,d0.w),d1
	jmp	stclear_move_tbl(pc,d1.w)
stclear_move_tbl:
	dc.w	stclear_init-stclear_move_tbl
	dc.w	stclear_move-stclear_move_tbl
	dc.w	stclear_wait-stclear_move_tbl
	dc.w	stclear_add-stclear_move_tbl
	dc.w	stclear_wait-stclear_move_tbl
	dc.w	stclear_end-stclear_move_tbl
	dc.w	stclear_wait-stclear_move_tbl
	dc.w	stclear_die-stclear_move_tbl
	dc.w	stclear_scr-stclear_move_tbl
stclear_init:
	tst.l	divdevwk+0
	beq.b	?jump
	rts
?jump:
	movea.l	a0,a1
	lea	stclear_tbl,a2
	moveq	#7-1,d1
?loop:
	move.b	#stclear_act,actno(a1)
	move.w	(a2),hposi(a1)
	move.w	(a2)+,hposi_mm(a1)
	move.w	(a2)+,hposi_m(a1)
	move.w	(a2)+,vposi(a1)
	move.b	(a2)+,r_no0(a1)
	move.b	(a2)+,d0
	cmpi.b	#6,d0
	bne.b	?jump2
	add.b	stageno+1,d0
?jump2:
	move.b	d0,patno(a1)
	move.l	#stclearpat,patbase(a1)
	move.w	#$8580,sproffset(a1)
	move.b	#af_nomal,actflg(a1)
	lea	actwide(a1),a1
	dbra	d1,?loop
stclear_move:
	moveq	#$10,d1
	move.w	hposi_m(a0),d0
	cmp.w	hposi(a0),d0
	beq.b	?jump2
	bge.b	?jump
	neg.w	d1
?jump:
	add.w	d1,hposi(a0)
?jump1:
	move.w	hposi(a0),d0
	bmi.b	?end
	cmpi.w	#$200,d0
	bcc.b	?end
	bra.w	actionsub
?end:
	rts
?jump3:
	move.b	#word*7,r_no0(a0)
	bra.w	stclear_die
?jump2:
	cmpi.b	#word*7,actwk1c+r_no0
	beq.b	?jump3
	cmpi.b	#4,patno(a0)
	bne.b	?jump1
	addq.b	#word,r_no0(a0)
	move.w	#03*60,pattim(a0)
stclear_wait:
	subq.w	#1,pattim(a0)
	bne.b	?jump
	addq.b	#word,r_no0(a0)
?jump:
	bra.w	actionsub
stclear_add:
	bsr.w	actionsub
	move.b	#1,bonus_f
	moveq	#0,d0
	tst.w	timebonus
	beq.b	?jump
	addi.w	#10,d0
	subi.w	#10,timebonus
?jump:
	tst.w	ringbonus
	beq.b	?jump2
	addi.w	#10,d0
	subi.w	#10,ringbonus
?jump2:
	tst.w	d0
	bne.b	?jump3
	move.w	#$c5,d0
	jsr	soundset
	addq.b	#word,r_no0(a0)
	cmpi.w	#$501,stageno
	bne.b	?jump4
	addq.b	#word*2,r_no0(a0)
?jump4:
	move.w	#03*60,pattim(a0)
?end:
	rts
?jump3:
	jsr	scoreup
	move.b	systemtimer+3,d0
	andi.b	#$3,d0
	bne.b	?end
	move.w	#$cd,d0
	jmp	soundset
stclear_end:
	move.b	stageno,d0
	andi.w	#7,d0
	lsl.w	#3,d0
	move.b	stageno+1,d1
	andi.w	#3,d1
	add.w	d1,d1
	add.w	d1,d0
	move.w	stcleartbl(pc,d0.w),d0
	move.w	d0,stageno
	tst.w	d0
	bne.b	?jump1
	move.b	#logomd,gmmode
	bra.b	?end
?jump1:
	clr.b	plflag
	tst.b	specflag
	beq.b	?jump2
*	clr.w	stageno
	move.b	#spgamemd,gmmode
	bra.b	?end
?jump2:
	move.w	#1,gameflag
?end:
	bra.w	actionsub

stcleartbl:
* 1 3 5 2 4 6
	dc.w	$0001,$0002,$0200,$0000	;1
	dc.w	$0101,$0102,$0300,$0502	;2
	dc.w	$0201,$0202,$0400,$0000	;3
	dc.w	$0301,$0302,$0500,$0000	;4
	dc.w	$0401,$0402,$0100,$0000	;5
	dc.w	$0501,$0103,$0000,$0000	;6

stclear_die:
	moveq	#$20,d1
	move.w	hposi_mm(a0),d0
	cmp.w	hposi(a0),d0
	beq.b	?frameout
	bge.b	?jump
	neg.w	d1
?jump:
	add.w	d1,hposi(a0)
?jump2:
	move.w	hposi(a0),d0
	bmi.b	?end
	cmpi.w	#$200,d0
	bcc.b	?end
	bra.w	actionsub
?end:
	rts
?frameout:
	cmpi.b	#4,patno(a0)
	bne.w	frameout
	addq.b	#word,r_no0(a0)
	clr.b	plautoflag
	move.w	#$8d,d0
	jmp	bgmset
stclear_scr:
	addq.w	#2,scralim_right
	cmpi.w	#$2100,scralim_right
	beq.w	frameout
	rts

;------------------------------------------------------------------------------
stclear_tbl:
	dc.w	$0004,$0124,$00bc,word*1*$100+00	;SONIC HAS
	dc.w	$fee0,$0120,$00d0,word*1*$100+01	;PASSED
	dc.w	$040c,$014c,$00d6,word*1*$100+06	;ACT.1
	dc.w	$0520,$0120,$00ec,word*1*$100+02	;SCORE       000000
	dc.w	$0540,$0120,$00fc,word*1*$100+03	;TIME BONUS  000000
	dc.w	$0560,$0120,$010c,word*1*$100+04	;RING BONUS  000000
	dc.w	$020c,$014c,$00cc,word*1*$100+05	;maru

*	dc.w	$053f,$013f,$00ec,word*1*$100+02	;SCORE       000000
*	dc.w	$053f,$013f,$00fc,word*1*$100+03	;TIME BONUS  000000
*	dc.w	$053f,$013f,$010c,word*1*$100+04	;RING BONUS  000000

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
spclear:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	spclear_move_tbl(pc,d0.w),d1
	jmp	spclear_move_tbl(pc,d1.w)
spclear_move_tbl:
	dc.w	spclear_init-spclear_move_tbl
	dc.w	spclear_move-spclear_move_tbl
	dc.w	spclear_wait-spclear_move_tbl
	dc.w	spclear_add-spclear_move_tbl
	dc.w	spclear_wait-spclear_move_tbl
	dc.w	spclear_end-spclear_move_tbl
	dc.w	spclear_wait-spclear_move_tbl
	dc.w	spclear_cont-spclear_move_tbl
	dc.w	spclear_wait-spclear_move_tbl
	dc.w	spclear_end-spclear_move_tbl
	dc.w	spclear_sonic-spclear_move_tbl
spclear_init:
	tst.l	divdevwk+0
	beq.b	?jump
	rts
?jump:
	movea.l	a0,a1
	lea	spclear_tbl,a2
	moveq	#4-1,d1
	cmpi.w	#50,plring
	bcs.b	?loop
	addq.w	#1,d1
?loop:
	move.b	#spclear_act,actno(a1)
	move.w	(a2)+,hposi(a1)
	move.w	(a2)+,hposi_m(a1)
	move.w	(a2)+,vposi(a1)
	move.b	(a2)+,r_no0(a1)
	move.b	(a2)+,patno(a1)
	move.l	#spclearpat,patbase(a1)
	move.w	#$8580,sproffset(a1)
	move.b	#af_nomal,actflg(a1)
	lea	actwide(a1),a1
	dbra	d1,?loop
	moveq	#7,d0
	move.b	chaoscnt,d1
	beq.b	?jump2
	moveq	#0,d0
	cmpi.b	#6,d1
	bne.b	?jump2
	moveq	#8,d0
	move.w	#$018,hposi(a0)
	move.w	#$118,hposi_m(a0)
?jump2:
	move.b	d0,patno(a0)
spclear_move:
	moveq	#$10,d1
	move.w	hposi_m(a0),d0
	cmp.w	hposi(a0),d0
	beq.b	?jump2
	bge.b	?jump
	neg.w	d1
?jump:
	add.w	d1,hposi(a0)
?jump1:
	move.w	hposi(a0),d0
	bmi.b	?end
	cmpi.w	#$200,d0
	bcc.b	?end
	bra.w	actionsub
?end:
	rts
?jump2:
	cmpi.b	#2,patno(a0)
	bne.b	?jump1
	addq.b	#word,r_no0(a0)
	move.w	#03*60,pattim(a0)
	move.b	#chaos_act,actwk20
spclear_wait:
	subq.w	#1,pattim(a0)
	bne.b	?jump
	addq.b	#word,r_no0(a0)
?jump:
	bra.w	actionsub
spclear_add:
	bsr.w	actionsub
	move.b	#1,bonus_f
	tst.w	ringbonus
	beq.b	?jump2
	subi.w	#10,ringbonus
	moveq	#10,d0
	jsr	scoreup
	move.b	systemtimer+3,d0
	andi.b	#$3,d0
	bne.b	?end
	move.w	#$cd,d0
	jmp	soundset
?jump2:
	move.w	#$c5,d0
	jsr	soundset
	addq.b	#word,r_no0(a0)
	move.w	#03*60,pattim(a0)
	cmpi.w	#50,plring
	bcs.b	?end
	move.w	#01*60,pattim(a0)
	addq.b	#word*2,r_no0(a0)
?end:
	rts
spclear_end:
	move.w	#1,gameflag
	bra.w	actionsub
spclear_cont:
	move.b	#4,actwk1b+patno
	move.b	#word*10,actwk1b+r_no0
	move.w	#$bf,d0
	jsr	soundset
	addq.b	#word,r_no0(a0)
	move.w	#06*60,pattim(a0)
	bra.w	actionsub
spclear_sonic:
	move.b	systemtimer+3,d0
	andi.b	#$f,d0
	bne.b	?end
	bchg.b	#0,patno(a0)
?end:
	bra.w	actionsub

;------------------------------------------------------------------------------
spclear_tbl:
*	dc.w	$0020,$0120,$00c4,word*1*$100+07	;SPECIAL STAGE
*	dc.w	$0008,$0108,$00c4,word*1*$100+08	;SONIC HAS COLLECTED
*	dc.w	$0008,$0108,$00c4,word*1*$100+08	;SONIC GOT THEM ALL

	dc.w	$0020,$0120,$00c4,word*1*$100+00	;CHAOS EMERALDS
	dc.w	$0320,$0120,$0118,word*1*$100+01	;SCORE       000000
	dc.w	$0360,$0120,$0128,word*1*$100+02	;RING BONUS  000000
	dc.w	$01ec,$011c,$00c4,word*1*$100+03	;maru
	dc.w	$03a0,$0120,$0138,word*1*$100+06	;CONTINUE
;------------------------------------------------------------------------------
chaos:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	chaos_move_tbl(pc,d0.w),d1
	jmp	chaos_move_tbl(pc,d1.w)
chaos_move_tbl:
	dc.w	chaos_init-chaos_move_tbl
	dc.w	chaos_move-chaos_move_tbl
chaos_tbl:
	dc.w	$0110,$0128,$00f8,$0140,$00e0,$0158
*	dc.w	$00e0,$00f8,$0110,$0128,$0140,$0158
chaos_init:
	movea.l	a0,a1
	lea	chaos_tbl,a2
	moveq	#0,d2
	moveq	#0,d1
	move.b	chaoscnt,d1
	subq.b	#1,d1
	bcs.w	frameout
*	moveq	#6-1,d1
?loop:
	move.b	#chaos_act,actno(a1)
	move.w	(a2)+,hposi(a1)
	move.w	#$f0,vposi(a1)
	lea	chaosflag,a3
	move.b	(a3,d2.w),d3
	move.b	d3,patno(a1)
	move.b	d3,mstno(a1)
	addq.b	#1,d2
	addq.b	#word,r_no0(a1)
	move.l	#chaospat,patbase(a1)
	move.w	#$8541,sproffset(a1)
	move.b	#af_nomal,actflg(a1)
	lea	actwide(a1),a1
	dbra	d1,?loop
chaos_move:
	move.b	patno(a0),d0
	move.b	#6,patno(a0)
	cmpi.b	#6,d0
	bne.b	?jump
	move.b	mstno(a0),patno(a0)
?jump:
	bra.w	actionsub
;------------------------------------------------------------------------------

;------------------------------------------------------------------------------
zonepat:
	dc.w	zonesp00-zonepat
	dc.w	zonesp01-zonepat
	dc.w	zonesp02-zonepat
*	dc.w	zonesp00-zonepat
	dc.w	zonesp03-zonepat
	dc.w	zonesp04-zonepat
	dc.w	zonesp05-zonepat
	dc.w	zonesp06-zonepat
	dc.w	zonesp07-zonepat
	dc.w	zonesp08-zonepat
	dc.w	zonesp09-zonepat
	dc.w	zonesp10-zonepat
	dc.w	zonesp11-zonepat
zonesp00:
; GREEN HILL
	dc.b	$09

; G                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$18,$b4
; R                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$3a,$c4
; E                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$10,$d4
; E                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$10,$e4
; N                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$2e,$f4

; H                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$1c,$14
; I                Ｈサイズ 008 Ｖサイズ 016
	dc.b	$f8,$01,$00,$20,$24
; L                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$26,$2c
; L                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$26,$3c

zonesp01:
; LABYRINTH
	dc.b	$09

; L                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$26,$bc
; A                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$00,$cc
; B                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$04,$dc
; Y                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$4a,$ec
; R                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$3a,$fc
; I                Ｈサイズ 008 Ｖサイズ 016
	dc.b	$f8,$01,$00,$20,$0c
; N                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$2e,$14
; T                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$42,$24
; H                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$1c,$34

zonesp02:
; MARBLE
	dc.b	$06

; M                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$2a,$cf
; A                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$00,$e0
; R                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$3a,$f0
; B                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$04,$00
; L                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$26,$10
; E                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$10,$20

zonesp03:
; STAR LIGHT
	dc.b	$09

; S                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$3e,$b4
; T                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$42,$c4
; A                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$00,$d4
; R                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$3a,$e4

; L                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$26,$04
; I                Ｈサイズ 008 Ｖサイズ 016
	dc.b	$f8,$01,$00,$20,$14
; G                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$18,$1c
; H                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$1c,$2c
; T                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$42,$3c

zonesp04:
; SPRING YARD
	dc.b	$0a

; S                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$3e,$ac
; P                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$36,$bc
; R                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$3a,$cc
; I                Ｈサイズ 008 Ｖサイズ 016
	dc.b	$f8,$01,$00,$20,$dc
; N                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$2e,$e4
; G                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$18,$f4

; Y                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$4a,$14
; A                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$00,$24
; R                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$3a,$34
; D                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$0c,$44

	comment				@
; SPARKLING
	dc.b	$09

; S                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$3e,$bc
; P                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$36,$cc
; A                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$00,$dc
; R                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$3a,$ec
; K                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$22,$fc
; L                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$26,$0c
; I                Ｈサイズ 008 Ｖサイズ 016
	dc.b	$f8,$01,$00,$20,$1c
; N                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$2e,$24
; G                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$18,$34
					@
zonesp05:
; SCRAP BRAIN
	dc.b	$0a

; S                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$3e,$ac
; C                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$08,$bc
; R                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$3a,$cc
; A                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$00,$dc
; P                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$36,$ec

; B                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$04,$0c
; R                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$3a,$1c
; A                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$00,$2c
; I                Ｈサイズ 008 Ｖサイズ 016
	dc.b	$f8,$01,$00,$20,$3c
; N                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$2e,$44

	comment				@
; CLOCK WORK
	dc.b	$08

; C                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$08,$b0
; L                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$26,$c0
; O                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$32,$d0
; C                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$08,$e0
; K                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$22,$f0

; O                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$32,$20
; R                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$3a,$30
; K                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$22,$40
					@
zonesp06:
; ZONE
	dc.b	$04

; Z                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$4e,$e0
; O                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$32,$f0
; N                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$2e,$00
; E                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$10,$10

zonesp07:
; ACT.1
	dc.b	$02

; ACT              Ｈサイズ 032 Ｖサイズ 008
	dc.b	$04,$0c,$00,$53,$e8+4
; 1                Ｈサイズ 008 Ｖサイズ 024
	dc.b	$f4,$02,$00,$57,$08+4

zonesp08	equ	$
; ACT.2
	dc.b	$02

; ACT              Ｈサイズ 032 Ｖサイズ 008
	dc.b	$04,$0c,$00,$53,$e8+4
; 2                Ｈサイズ 016 Ｖサイズ 024
	dc.b	$f4,$06,$00,$5a,$08+0

zonesp09	equ	$
; ACT.3
	dc.b	$02

; ACT              Ｈサイズ 032 Ｖサイズ 008
	dc.b	$04,$0c,$00,$53,$e8+4
; 3                Ｈサイズ 016 Ｖサイズ 024
	dc.b	$f4,$06,$00,$60,$08+0

zonesp10	equ	$
; B02              Ｈサイズ 056 Ｖサイズ 056
	dc.b	$0d

	dc.b	$e4,$0c,$00,$70,$f4
	dc.b	$e4,$02,$00,$74,$14
	dc.b	$ec,$04,$00,$77,$ec
	dc.b	$f4,$05,$00,$79,$e4
	dc.b	$14,$0c,$18,$70,$ec
	dc.b	$04,$02,$18,$74,$e4
	dc.b	$0c,$04,$18,$77,$04
	dc.b	$fc,$05,$18,$79,$0c
	dc.b	$ec,$08,$00,$7d,$fc
	dc.b	$f4,$0c,$00,$7c,$f4
	dc.b	$fc,$08,$00,$7c,$f4
	dc.b	$04,$0c,$00,$7c,$ec
	dc.b	$0c,$08,$00,$7c,$ec

zonesp11:
; FINAL
	dc.b	$05

; F                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$14,$dc
; I                Ｈサイズ 008 Ｖサイズ 016
	dc.b	$f8,$01,$00,$20,$ec
; N                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$2e,$f4
; A                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$00,$04
; L                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$26,$14

;------------------------------------------------------------------------------
gameoverpat:
	dc.w	gameoversp0-gameoverpat
	dc.w	gameoversp1-gameoverpat
	dc.w	gameoversp2-gameoverpat
	dc.w	gameoversp3-gameoverpat
gameoversp0	equ	$
; GAME             Ｈサイズ 064 Ｖサイズ 016
	dc.b	$02

	dc.b	$f8,$0d,$00,$00,$b8
	dc.b	$f8,$0d,$00,$08,$d8

gameoversp1	equ	$
; OVER             Ｈサイズ 064 Ｖサイズ 016
	dc.b	$02

	dc.b	$f8,$0d,$00,$14,$08
	dc.b	$f8,$0d,$00,$0c,$28

gameoversp2	equ	$
; TIME             Ｈサイズ 056 Ｖサイズ 016
	dc.b	$02

	dc.b	$f8,$09,$00,$1c,$c0+4
	dc.b	$f8,$0d,$00,$08,$d8+4

gameoversp3	equ	$
; OVER             Ｈサイズ 064 Ｖサイズ 016
	dc.b	$02

	dc.b	$f8,$0d,$00,$14,$08+4
	dc.b	$f8,$0d,$00,$0c,$28+4

;------------------------------------------------------------------------------
stclearpat:
	dc.w	stclearsp0-stclearpat
	dc.w	stclearsp1-stclearpat
	dc.w	stclearsp2-stclearpat
	dc.w	stclearsp3-stclearpat
	dc.w	stclearsp4-stclearpat
	dc.w	zonesp10-stclearpat
	dc.w	zonesp07-stclearpat
	dc.w	zonesp08-stclearpat
	dc.w	zonesp09-stclearpat

stclearsp0	equ	$
	dc.b	$08

; S                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$3e,$b8
; O                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$32,$c8
; N                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$2e,$d8
; I                Ｈサイズ 008 Ｖサイズ 016
	dc.b	$f8,$01,$00,$20,$e8
; C                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$08,$f0
; H                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$1c,$10
; A                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$00,$20
; S                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$3e,$30

stclearsp1	equ	$
	dc.b	$06

; P                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$36,$d0
; A                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$00,$e0
; S                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$3e,$f0
; S                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$3e,$00
; E                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$10,$10
; D                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$0c,$20

stclearsp2	equ	$
	dc.b	$06

*$06ca-$0580=$014a
	dc.b	$f8,$0d,$01,$4a,$b0		;scor
	dc.b	$f8,$01,$01,$62,$d0		;e

	dc.b	$f8,$09,$01,$64,$18		; 000
	dc.b	$f8,$0d,$01,$6a,$30		;0000
; B01              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f7,$04,$00,$6e,$cd
	dc.b	$ff,$04,$18,$6e,$cd

stclearsp3	equ	$
	dc.b	$07

	dc.b	$f8,$0d,$01,$5a,$b0		;time
; BONUS            Ｈサイズ 040 Ｖサイズ 016
	dc.b	$f8,$0d,$00,$66,$d9
	dc.b	$f8,$01,$01,$4a,$f9
; B01              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f7,$04,$00,$6e,$f6
	dc.b	$ff,$04,$18,$6e,$f6

	dc.b	$f8,$0d,$ff,$f0,$28		;0000
	dc.b	$f8,$01,$01,$70,$48		;   0

stclearsp4	equ	$
	dc.b	$07

	dc.b	$f8,$0d,$01,$52,$b0		;ring
; BONUS            Ｈサイズ 040 Ｖサイズ 016
	dc.b	$f8,$0d,$00,$66,$d9
	dc.b	$f8,$01,$01,$4a,$f9
; B01              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f7,$04,$00,$6e,$f6
	dc.b	$ff,$04,$18,$6e,$f6

	dc.b	$f8,$0d,$ff,$f8,$28		;0000
	dc.b	$f8,$01,$01,$70,$48		;   0
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
spclearpat:
	dc.w	spclearsp0-spclearpat
	dc.w	spclearsp1-spclearpat
	dc.w	spclearsp2-spclearpat
	dc.w	zonesp10-spclearpat
	dc.w	spclearsp4-spclearpat
	dc.w	spclearsp5-spclearpat
	dc.w	spclearsp6-spclearpat
	dc.w	spclearsp7-spclearpat
	dc.w	spclearsp8-spclearpat

spclearsp0	equ	$
	dc.b	$0d

; C                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$08,$90
; H                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$1c,$a0
; A                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$00,$b0
; O                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$32,$c0
; S                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$3e,$d0

; E                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$10,$f0
; M                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$2a,$00
; E                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$10,$10
; R                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$3a,$20
; A                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$00,$30
; L                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$26,$40
; D                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$0c,$50
; S                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$3e,$60

spclearsp1	equ	$
	dc.b	$06

*$06ca-$0580=$014a
	dc.b	$f8,$0d,$01,$4a,$b0		;scor
	dc.b	$f8,$01,$01,$62,$d0		;e

	dc.b	$f8,$09,$01,$64,$18		; 000
	dc.b	$f8,$0d,$01,$6a,$30		;0000
; B01              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f7,$04,$00,$6e,$cd
	dc.b	$ff,$04,$18,$6e,$cd

spclearsp2	equ	$
	dc.b	$07

	dc.b	$f8,$0d,$01,$52,$b0		;ring
; BONUS            Ｈサイズ 040 Ｖサイズ 016
	dc.b	$f8,$0d,$00,$66,$d9
	dc.b	$f8,$01,$01,$4a,$f9
; B01              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f7,$04,$00,$6e,$f6
	dc.b	$ff,$04,$18,$6e,$f6

	dc.b	$f8,$0d,$ff,$f8,$28		;0000
	dc.b	$f8,$01,$01,$70,$48		;   0

spclearsp4	equ	$
; CONTINUE         Ｈサイズ 072 Ｖサイズ 016
	dc.b	$04

	dc.b	$f8,$0d,$ff,$e0-$0f,$b0
	dc.b	$f8,$0d,$ff,$e8-$0f,$d0
	dc.b	$f8,$01,$ff,$f0-$0f,$f0
; S_SONIC3         Ｈサイズ 016 Ｖサイズ 024
	dc.b	$f8,$06,$1f,$f2-$0f,$40

spclearsp5	equ	$
; CONTINUE         Ｈサイズ 072 Ｖサイズ 016
	dc.b	$04

	dc.b	$f8,$0d,$ff,$e0-$0f,$b0
	dc.b	$f8,$0d,$ff,$e8-$0f,$d0
	dc.b	$f8,$01,$ff,$f0-$0f,$f0
; S_SONIC4         Ｈサイズ 016 Ｖサイズ 024
	dc.b	$f8,$06,$1f,$f8-$0f,$40

spclearsp6	equ	$
; CONTINUE         Ｈサイズ 072 Ｖサイズ 016
	dc.b	$03

	dc.b	$f8,$0d,$ff,$e0-$0f,$b0
	dc.b	$f8,$0d,$ff,$e8-$0f,$d0
	dc.b	$f8,$01,$ff,$f0-$0f,$f0

spclearsp7	equ	$
	dc.b	$0c
; S                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$3e,$9c
; P                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$36,$ac
; E                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$10,$bc
; C                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$08,$cc
; I                Ｈサイズ 008 Ｖサイズ 016
	dc.b	$f8,$01,$00,$20,$dc
; A                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$00,$e4
; L                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$26,$f4

; S                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$3e,$14
; T                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$42,$24
; A                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$00,$34
; G                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$18,$44
; E                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$10,$54

spclearsp8	equ	$
	dc.b	$0f
*SONIC GOT THEM ALL

; S                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$3e,$88
; O                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$32,$98
; N                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$2e,$a8
; I                Ｈサイズ 008 Ｖサイズ 016
	dc.b	$f8,$01,$00,$20,$b8
; C                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$08,$c0

; G                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$18,$d8
; O                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$32,$e8
; T                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$42,$f8

; T                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$42,$10
; H                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$1c,$20
; E                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$10,$30
; M                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$2a,$40

; A                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$00,$58
; L                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$26,$68
; L                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$26,$78


	comment				@
	dc.b	$11

; S                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$3e,$80
; O                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$32,$90
; N                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$2e,$a0
; I                Ｈサイズ 008 Ｖサイズ 016
	dc.b	$f8,$01,$00,$20,$b0
; C                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$08,$b8

; H                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$1c,$cc
; A                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$00,$dc
; S                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$3e,$ec

; C                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$08,$00
; O                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$32,$10
; L                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$26,$20
; L                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$26,$30
; E                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$10,$40
; C                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$08,$50
; T                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$42,$60
; E                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$10,$70
; D                Ｈサイズ 016 Ｖサイズ 016
	dc.b	$f8,$05,$00,$0c,$7f

					@
;------------------------------------------------------------------------------
chaospat:
	dc.w	chaossp0-chaospat
	dc.w	chaossp1-chaospat
	dc.w	chaossp2-chaospat
	dc.w	chaossp3-chaospat
	dc.w	chaossp4-chaospat
	dc.w	chaossp5-chaospat
	dc.w	chaossp6-chaospat

chaossp0	equ	$
; C2               Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$20,$04,$f8

chaossp1	equ	$
; C1               Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$00,$f8

chaossp2	equ	$
; C3               Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$40,$04,$f8

chaossp3	equ	$
; C4               Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$60,$04,$f8

chaossp4	equ	$
; C5               Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$20,$08,$f8

chaossp5	equ	$
; C6               Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$20,$0c,$f8

chaossp6	equ	$
	dc.b	$00

;------------------------------------------------------------------------------
	end
