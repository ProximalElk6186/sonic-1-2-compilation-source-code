;;;	addsym
;;;	nolist
	include	equ.lib
	include macro.lib
;;;	list

	xdef	act01,act02,act03,act04,act05,act06
*	xdef	bgspra,bgsprb,bgsprz
*	xdef	kumo,de1991,bomb,water,fire
	xref	frameout,sinset,speedset2,metpat
	xref	actionsub,dualmodesub

*	globals	on

;------------------------------------------------------------------------------
act01:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	act01_move_tbl(pc,d0.w),d1
	jmp	act01_move_tbl(pc,d1.w)
act01_move_tbl:
	dc.w	act01init-act01_move_tbl
	dc.w	act01move-act01_move_tbl
	dc.w	act01die-act01_move_tbl
	dc.w	act01erase-act01_move_tbl
act01init:
	addq.b	#word,r_no0(a0)
	move.w	#$0200,xposi(a0)
	move.w	#$0060,yposi(a0)
	move.l	#act01pat,patbase(a0)
	move.w	#$64f0,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#1,colicnt(a0)
	move.b	#3,sprpri(a0)
act01move:
	bsr.w	actionsub
	;
	subq.b	#1,pattim(a0)
	bpl.b	?end
	move.b	#16,pattim(a0)
	;
	move.b	patno(a0),d0
	addq.b	#1,d0
	cmpi.b	#2,d0
	bcs.b	?jump
	moveq	#0,d0
?jump:
	move.b	d0,patno(a0)
?end:
	rts
act01die:
act01erase:
	bra.w	frameout
act01pat:
	dc.w	act01_00-act01pat,act01_01-act01pat
	dc.w	act01_02-act01pat,act01_03-act01pat
act01_00:
	dc.b	00,1
	spno	$f0,$0f,$8000,$f0
act01_01:
	dc.b	00,1
	spno	$f0,$0f,$8010,$f0
act01_02:
	dc.b	00,8
	spno	$80,$0f,$8010,$f0
	spno	$60,$0f,$8010,$f0
	spno	$40,$0f,$8010,$f0
	spno	$20,$0f,$8010,$f0
	spno	$00,$0f,$8010,$f0
	spno	$e0,$0f,$8010,$f0
	spno	$c0,$0f,$8010,$f0
	spno	$a0,$0f,$8010,$f0
act01_03:
	dc.b	00,8
	spno	$80,$0f,$8000,$f0
	spno	$60,$0f,$8000,$f0
	spno	$40,$0f,$8000,$f0
	spno	$20,$0f,$8000,$f0
	spno	$00,$0f,$8000,$f0
	spno	$e0,$0f,$8000,$f0
	spno	$c0,$0f,$8000,$f0
	spno	$a0,$0f,$8000,$f0
;;;	even
;------------------------------------------------------------------------------
act02:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	act02_move_tbl(pc,d0.w),d1
	jmp	act02_move_tbl(pc,d1.w)
act02_move_tbl:
	dc.w	act02init-act02_move_tbl
	dc.w	act02move-act02_move_tbl
	dc.w	act02die-act02_move_tbl
	dc.w	act02erase-act02_move_tbl
act02init:
	addq.b	#word,r_no0(a0)
	move.w	#$0100,xposi(a0)
	move.w	#$0040,yposi(a0)
	move.l	#act01pat,patbase(a0)
	move.w	#$64f0,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#1,colicnt(a0)
	move.b	#3,patno(a0)
	move.b	#5,sprpri(a0)
act02move:
	bsr.w	actionsub
	;
	subq.b	#1,pattim(a0)
	bpl.b	?end
	move.b	#16,pattim(a0)
	;
?end:
	rts
act02die:
act02erase:
	bra.w	frameout
;------------------------------------------------------------------------------
act03:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	act03_move_tbl(pc,d0.w),d1
	jmp	act03_move_tbl(pc,d1.w)
act03_move_tbl:
	dc.w	act03init-act03_move_tbl
	dc.w	act03move-act03_move_tbl
	dc.w	act03die-act03_move_tbl
	dc.w	act03erase-act03_move_tbl
act03init:
	addq.b	#word,r_no0(a0)
*	move.w	#$0180,xposi(a0)
	move.w	#$0040,yposi(a0)
	move.l	#act01pat,patbase(a0)
*	move.w	#$64f0,sproffset(a0)
*	bsr.w	dualmodesub
	move.w	#$2680,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#1,colicnt(a0)
	move.b	#2,patno(a0)
	move.b	#3,sprpri(a0)
act03move:
	bsr.w	actionsub
	;
	subq.b	#1,pattim(a0)
	bpl.b	?end
	move.b	#20,pattim(a0)
	;
	move.b	patno(a0),d0
	addq.b	#1,d0
	cmpi.b	#4,d0
	bcs.b	?jump
	moveq	#2,d0
?jump:
	move.b	d0,patno(a0)
?end:
	rts
act03die:
act03erase:
	bra.w	frameout
;------------------------------------------------------------------------------
act04:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	act04_move_tbl(pc,d0.w),d1
	jmp	act04_move_tbl(pc,d1.w)
act04_move_tbl:
	dc.w	act04init-act04_move_tbl
	dc.w	act04move-act04_move_tbl
	dc.w	act04die-act04_move_tbl
	dc.w	act04erase-act04_move_tbl
act04init:
	addq.b	#word,r_no0(a0)
	move.l	#act04pat,patbase(a0)
	move.w	#$84f0,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_nomal,actflg(a0)
	move.b	#7,sprpri(a0)
act04move:
	bra.w	actionsub
act04die:
act04erase:
	bra.w	frameout
act04pat:
	dc.w	act04_00-act04pat,act04_01-act04pat
	dc.w	act04_02-act04pat,act04_03-act04pat
	dc.w	act04_04-act04pat,act04_05-act04pat
	dc.w	act04_06-act04pat,act04_07-act04pat
	dc.w	act04_08-act04pat,act04_09-act04pat
	dc.w	act04_0a-act04pat,act04_0b-act04pat
	dc.w	act04_0c-act04pat,act04_0d-act04pat
	dc.w	act04_0e-act04pat,act04_0f-act04pat
act04_00:
	dc.b	00,1
	spno	$00,$00,$0000,$00
act04_01:
	dc.b	00,1
	spno	$00,$00,$0001,$00
act04_02:
	dc.b	00,1
	spno	$00,$00,$0002,$00
act04_03:
	dc.b	00,1
	spno	$00,$00,$0003,$00
act04_04:
	dc.b	00,1
	spno	$00,$00,$0004,$00
act04_05:
	dc.b	00,1
	spno	$00,$00,$0005,$00
act04_06:
	dc.b	00,1
	spno	$00,$00,$0006,$00
act04_07:
	dc.b	00,1
	spno	$00,$00,$0007,$00
act04_08:
	dc.b	00,1
	spno	$00,$00,$0008,$00
act04_09:
	dc.b	00,1
	spno	$00,$00,$0009,$00
act04_0a:
	dc.b	00,1
	spno	$00,$00,$000a,$00
act04_0b:
	dc.b	00,1
	spno	$00,$00,$000b,$00
act04_0c:
	dc.b	00,1
	spno	$00,$00,$000c,$00
act04_0d:
	dc.b	00,1
	spno	$00,$00,$000d,$00
act04_0e:
	dc.b	00,1
	spno	$00,$00,$000e,$00
act04_0f:
	dc.b	00,1
	spno	$00,$00,$000f,$00
;;;	even
;------------------------------------------------------------------------------
act05:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	act05_move_tbl(pc,d0.w),d1
	jmp	act05_move_tbl(pc,d1.w)
act05_move_tbl:
	dc.w	act05init-act05_move_tbl
	dc.w	act05move-act05_move_tbl
	dc.w	act05die-act05_move_tbl
	dc.w	act05erase-act05_move_tbl
act05init:
	addq.b	#word,r_no0(a0)
*	move.w	#$00b0,hposi(a0)
	move.w	#$00a0,vposi(a0)
*	move.l	#marupat,patbase(a0)
	move.l	#act04pat,patbase(a0)
	move.w	#$8470,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_nomal,actflg(a0)
	move.b	#7,sprpri(a0)
act05move:
	bra.w	actionsub
act05die:
act05erase:
	bra.w	frameout
;------------------------------------------------------------------------------
act06:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	act06_move_tbl(pc,d0.w),d1
	jmp	act06_move_tbl(pc,d1.w)
act06_move_tbl:
	dc.w	act06init-act06_move_tbl
	dc.w	act06move-act06_move_tbl
	dc.w	act06die-act06_move_tbl
	dc.w	act06erase-act06_move_tbl
act06init:
	addq.b	#word,r_no0(a0)
act06move:
	rts
act06die:
act06erase:
	bra.w	frameout

;;;	align

;------------------------------------------------------------------------------
	end

;------------------------------------------------------------------------------
bgspra:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bgspra_move_tbl(pc,d0.w),d1
	jmp	bgspra_move_tbl(pc,d1.w)
bgspra_move_tbl:
	dc.w	bgsprainit-bgspra_move_tbl
	dc.w	bgspramove-bgspra_move_tbl
	dc.w	bgspradie-bgspra_move_tbl
	dc.w	bgspraerase-bgspra_move_tbl
bgsprainit:
	addq.b	#word,r_no0(a0)
	move.l	#bgsprpat,patbase(a0)
	move.w	#$0000,sproffset(a0)
	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
bgspramove:
	bsr.w	actionsub

	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	?jump
	rts
?jump:
bgspradie:
bgspraerase:
	bsr.w	frameout
	rts
;------------------------------------------------------------------------------
bgsprb:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bgsprb_move_tbl(pc,d0.w),d1
	jmp	bgsprb_move_tbl(pc,d1.w)
bgsprb_move_tbl:
	dc.w	bgsprbinit-bgsprb_move_tbl
	dc.w	bgsprbmove-bgsprb_move_tbl
	dc.w	bgsprbdie-bgsprb_move_tbl
	dc.w	bgsprberase-bgsprb_move_tbl
bgsprbinit:
	addq.b	#word,r_no0(a0)
	move.l	#bgsprpat,patbase(a0)
	move.w	#$0000,sproffset(a0)
	bsr.w	dualmodesub
	ori.b	#af_scrb,actflg(a0)
	move.b	#7,sprpri(a0)
bgsprbmove:
	bsr.w	actionsub
*	move.w	xposi(a0),d0
*	sub.w	scrb_h_posit,d0
*	addi.w	#$80,d0
*	bmi.w	frameout
	rts
bgsprbdie:
bgsprberase:
	bsr.w	frameout
	rts
;------------------------------------------------------------------------------
bgsprz:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bgsprz_move_tbl(pc,d0.w),d1
	jmp	bgsprz_move_tbl(pc,d1.w)
bgsprz_move_tbl:
	dc.w	bgsprzinit-bgsprz_move_tbl
	dc.w	bgsprzmove-bgsprz_move_tbl
	dc.w	bgsprzdie-bgsprz_move_tbl
	dc.w	bgsprzerase-bgsprz_move_tbl
bgsprzinit:
	addq.b	#word,r_no0(a0)
	move.l	#bgsprpat,patbase(a0)
	move.w	#$8000,sproffset(a0)
	bsr.w	dualmodesub
	ori.b	#af_scrz,actflg(a0)
	move.b	#0,sprpri(a0)
bgsprzmove:
	bsr.w	actionsub
*	move.w	xposi(a0),d0
*	sub.w	scrz_h_posit,d0
*	addi.w	#$80,d0
*	bmi.w	frameout
	rts
bgsprzdie:
bgsprzerase:
	bsr.w	frameout
	rts
;------------------------------------------------------------------------------
kumo:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	kumo_move_tbl(pc,d0.w),d1
	jmp	kumo_move_tbl(pc,d1.w)
kumo_move_tbl:
	dc.w	kumoinit-kumo_move_tbl
	dc.w	kumomove-kumo_move_tbl
	dc.w	kumodie-kumo_move_tbl
	dc.w	kumoerase-kumo_move_tbl
kumoinit:
	addq.b	#word,r_no0(a0)
	move.l	#bgsprpat,patbase(a0)
	move.w	#$c000,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scrz,actflg(a0)
	move.b	#0,sprpri(a0)
	move.w	userflag(a0),xspeed(a0)
kumomove:
	bsr.w	speedset2
	bsr.w	actionsub
	move.w	xposi(a0),d0
	sub.w	scrz_h_posit,d0
	addi.w	#$80,d0
	bmi.b	?jump
	rts
?jump:
	addi.w	#$200,xposi(a0)
	rts
kumodie:
kumoerase:
	bsr.w	frameout
	rts
;------------------------------------------------------------------------------
de1991:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	de1991_move_tbl(pc,d0.w),d1
	jmp	de1991_move_tbl(pc,d1.w)
de1991_move_tbl:
	dc.w	de1991init-de1991_move_tbl
	dc.w	de1991move-de1991_move_tbl
	dc.w	de1991die-de1991_move_tbl
	dc.w	de1991erase-de1991_move_tbl
de1991init:
	addq.b	#word,r_no0(a0)
	move.l	#td1991pat,patbase(a0)
	move.w	#$0200,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#1,sprpri(a0)
de1991move:
	bsr.w	actionsub
	tst.w	hposi(a0)
	beq.b	?end
	bra.w	?jump

	cmpi.w	#$120,hposi(a0)
	bhi.b	?jump
	move.w	#$120,hposi(a0)
	addq.b	#word,r_no0(a0)
	move.b	#4*60,pattimm(a0)
?jump:
	tst.b	patno(a0)
	bne.b	?jump2
	cmpi.w	#$0e0-$20,hposi(a0)
	bhi.b	?end
	move.w	#$0e0-$20,hposi(a0)
	addq.b	#word,r_no0(a0)
?end:
	rts
?jump2:
	cmpi.w	#$168-$20,hposi(a0)
	bhi.b	?end
	move.w	#$168-$20,hposi(a0)
	addq.b	#word,r_no0(a0)
	rts

de1991die:
	bsr.w	actionsub
	rts

	tst.b	patno(a0)
	bne.b	?jump
	subq.b	#1,pattimm(a0)
	bpl.b	?jump
	addq.b	#word,r_no0(a0)
	move.w	#$120-$80,d0
	add.w	scra_h_posit,d0
	move.w	d0,xposi(a0)
?jump:
	rts
de1991erase:
	bsr.w	actionsub
	rts
;------------------------------------------------------------------------------
bomb:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bomb_move_tbl(pc,d0.w),d1
	jmp	bomb_move_tbl(pc,d1.w)
bomb_move_tbl:
	dc.w	bombinit-bomb_move_tbl
	dc.w	bombmove-bomb_move_tbl
	dc.w	bombdie-bomb_move_tbl
	dc.w	bomberase-bomb_move_tbl
bombinit:
	addq.b	#word,r_no0(a0)
*	move.l	#bombpat,patbase(a0)
*	move.w	#$6480,sproffset(a0)
*	bsr.w	dualmodesub
	move.w	#$6000,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
bombmove:
	subq.b	#1,pattim(a0)
	bpl.b	?end
	move.b	#13,pattim(a0)
	;
	move.b	patno(a0),d0
	addq.b	#1,d0
	cmpi.b	#7,d0
	bcs.b	?jump
	move.b	#70,pattim(a0)
	moveq	#0,d0
?jump:
	move.b	d0,patno(a0)
?end:
	bsr.w	actionsub
	rts
bombdie:
bomberase:
	bsr.w	frameout
	rts
;------------------------------------------------------------------------------
water:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	water_move_tbl(pc,d0.w),d1
	jmp	water_move_tbl(pc,d1.w)
water_move_tbl:
	dc.w	waterinit-water_move_tbl
	dc.w	watermove-water_move_tbl
	dc.w	waterdie-water_move_tbl
	dc.w	watererase-water_move_tbl
waterinit:
	addq.b	#word,r_no0(a0)
*	move.l	#waterpat,patbase(a0)
	move.w	#$44e0,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#0,sprpri(a0)
watermove:
	bchg.b	#af_lrrev,actflg(a0)
	bsr.w	actionsub
	rts
waterdie:
watererase:
	bsr.w	frameout
	rts
;------------------------------------------------------------------------------
fire:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	fire_move_tbl(pc,d0.w),d1
	jmp	fire_move_tbl(pc,d1.w)
fire_move_tbl:
	dc.w	fireinit-fire_move_tbl
	dc.w	firemove-fire_move_tbl
	dc.w	firedie-fire_move_tbl
	dc.w	fireerase-fire_move_tbl
fireinit:
	addq.b	#word,r_no0(a0)
*	move.l	#firepat,patbase(a0)
	move.w	#$4380,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
firemove:
	subq.b	#1,pattim(a0)
	bpl.b	?end
	move.b	#7,pattim(a0)
	;
	move.b	patno(a0),d0
	addq.b	#1,d0
	andi.b	#3,d0
	move.b	d0,patno(a0)
?end:
	bsr.w	actionsub
	rts
firedie:
fireerase:
	bsr.w	frameout
	rts
;------------------------------------------------------------------------------
bgsprpat:
	dc.w	shimasp-bgsprpat
	dc.w	sakai1sp-bgsprpat
	dc.w	sakai2sp-bgsprpat
	dc.w	sakai1spr-bgsprpat
	dc.w	sakai2spr-bgsprpat
shimasp:
; B_SHIMA          Ｈサイズ 144 Ｖサイズ 088
	dc.b	00,$30

	spno	$d4,$04,$6001,$c8
	spno	$d4,$04,$6003,$d8
	spno	$d4,$04,$6003,$e8
	spno	$d4,$04,$6803,$18
	spno	$d4,$04,$6801,$28
	spno	$dc,$05,$6005,$b8
	spno	$dc,$05,$6009,$c8
	spno	$dc,$05,$600d,$d8
	spno	$dc,$05,$6011,$e8
	spno	$dc,$05,$6015,$f8
	spno	$dc,$05,$6015,$08
	spno	$dc,$05,$6019,$18
	spno	$dc,$05,$6009,$28
	spno	$dc,$05,$6805,$38
	spno	$ec,$05,$601d,$b8
	spno	$ec,$05,$6021,$c8
	spno	$ec,$05,$6025,$d8
	spno	$ec,$05,$6029,$e8
	spno	$ec,$05,$6029,$f8
	spno	$ec,$05,$6029,$08
	spno	$ec,$05,$6029,$18
	spno	$ec,$05,$6021,$28
	spno	$ec,$05,$681d,$38
	spno	$fc,$05,$602d,$b8
	spno	$fc,$05,$6031,$c8
	spno	$fc,$05,$6031,$d8
	spno	$fc,$05,$6031,$e8
	spno	$fc,$05,$6031,$f8
	spno	$fc,$05,$6031,$08
	spno	$fc,$05,$6031,$18
	spno	$fc,$05,$6031,$28
	spno	$fc,$05,$682d,$38
	spno	$0c,$01,$6035,$c0
	spno	$0c,$05,$6031,$c8
	spno	$0c,$05,$6031,$d8
	spno	$0c,$05,$6031,$e8
	spno	$0c,$05,$6031,$f8
	spno	$0c,$05,$6031,$08
	spno	$0c,$05,$6031,$18
	spno	$0c,$05,$6031,$28
	spno	$0c,$01,$6835,$38
	spno	$1c,$05,$6037,$c8
	spno	$1c,$05,$603b,$d8
	spno	$1c,$05,$603f,$e8
	spno	$1c,$05,$603f,$f8
	spno	$1c,$05,$683f,$08
	spno	$1c,$05,$683b,$18
	spno	$1c,$05,$6837,$28

sakai1sp:
; SAKAI1           Ｈサイズ 008 Ｖサイズ 032
	dc.b	00,$01

	spno	$00,$03,$6043,$00

sakai2sp:
; SAKAI2           Ｈサイズ 016 Ｖサイズ 064
	dc.b	00,$04

	spno	$00,$05,$6005,$f8
	spno	$10,$05,$601d,$f8
	spno	$20,$05,$602d,$f8
	spno	$30,$01,$6035,$00

sakai1spr:
; SAKAI1           Ｈサイズ 008 Ｖサイズ 032
	dc.b	00,$01

	spno	$00,$03,$6843,$00

sakai2spr:
; SAKAI2           Ｈサイズ 016 Ｖサイズ 064
	dc.b	00,$04

	spno	$00,$05,$6805,$00
	spno	$10,$05,$681d,$00
	spno	$20,$05,$682d,$00
	spno	$30,$01,$6835,$00



	comment				@
	dc.w	kumosp-bgsprpat
	dc.w	treesp-bgsprpat
	dc.w	boo1-bgsprpat
	dc.w	boo2-bgsprpat
	dc.w	boo22-bgsprpat
	dc.w	boo4-bgsprpat
	dc.w	yashi-bgsprpat
	dc.w	yashi2-bgsprpat
	dc.w	iwa-bgsprpat

kumosp:
; KUMO1            Ｈサイズ 088 Ｖサイズ 048
	dc.b	00,$05

	spno	$f0,$0f,$00a5,$d4
	spno	$e8,$0f,$00b5,$f4
	spno	$f0,$06,$00c5,$14
	spno	$08,$0d,$00cb,$f4
	spno	$10,$00,$00d3,$14

treesp:
; TREE             Ｈサイズ 064 Ｖサイズ 048
	dc.b	00,$04

	spno	$f0,$09,$207d,$f0
	spno	$f8,$04,$2083,$08
	spno	$00,$0f,$2085,$e0
	spno	$00,$0f,$2095,$00

boo1:
; BOO              Ｈサイズ 016 Ｖサイズ 032
	dc.b	00,$01

	spno	$00,$00,$20d4,$00

boo2:
; BOO              Ｈサイズ 016 Ｖサイズ 032
	dc.b	00,$01

	spno	$00,$01,$20d4,$00

boo22:
; BOO              Ｈサイズ 016 Ｖサイズ 032
	dc.b	00,$01

	spno	$00,$01,$20d5,$00

boo4:
; BOO              Ｈサイズ 016 Ｖサイズ 032
	dc.b	00,$01

	spno	$00,$03,$20d4,$00

yashi:
; YASHI            Ｈサイズ 080 Ｖサイズ 080
	dc.b	00,$0b

	spno	$e0,$0f,$2001,$d8
	spno	$d8,$0f,$2011,$f8
	spno	$00,$0d,$2021,$d8
	spno	$00,$0d,$2029,$f8
	spno	$d8,$00,$2031,$18
	spno	$f8,$08,$2032,$f8
	spno	$f0,$02,$2035,$18
	spno	$10,$00,$2038,$e8
	spno	$10,$00,$2039,$10
	spno	$10,$00,$003a,$f8
	spno	$18,$01,$003b,$f8

yashi2:
	dc.b	00,$01

	spno	$00,$01,$003b,$00

iwa:
; IWA              Ｈサイズ 080 Ｖサイズ 064
	dc.b	00,$05

	spno	$e8,$0e,$003d,$e0
	spno	$e8,$0e,$0049,$00
	spno	$00,$0f,$0055,$d8
	spno	$00,$0f,$0065,$f8
	spno	$00,$07,$0075,$18
					@

td1991pat:
	dc.w	td1991sp-td1991pat
	dc.w	td1991sp2-td1991pat
td1991sp:
; DE               Ｈサイズ 128 Ｖサイズ 088
	dc.b	00,$0a

	spno	$d4,$0e,$0000,$c0+$20
	spno	$f4,$0f,$000c,$c0+$20
	spno	$14,$0a,$001c,$c0+$20
	spno	$d4,$0f,$0025,$00	*$e0+$20
	spno	$f4,$0f,$0035,$00	*$e0+$20
	spno	$14,$0e,$0045,$00	*$e0+$20
	spno	$d4,$02,$0051,$00+$20
	spno	$fc,$0e,$0054,$08+$20
	spno	$fc,$06,$0060,$28+$20
	spno	$14,$0e,$0066,$00+$20

td1991sp2:
; SEKKIN           Ｈサイズ 128 Ｖサイズ 088
	dc.b	00,$0c

	spno	$d4,$0f,$0072,$c0+$20
	spno	$f4,$0f,$0082,$c0+$20
	spno	$14,$0e,$0092,$c0+$20
	spno	$d4,$0f,$009e,$00	*$e0+$20
	spno	$f4,$0f,$00ae,$00	*$e0+$20
	spno	$14,$0e,$00be,$00	*$e0+$20
	spno	$dc,$0f,$00ca,$00+$20
	spno	$fc,$0f,$00da,$00+$20
	spno	$1c,$0d,$00ea,$00+$20
	spno	$dc,$07,$00f2,$20+$20
	spno	$fc,$07,$00fa,$20+$20
	spno	$1c,$05,$0102,$20+$20

;;;	align

	end
