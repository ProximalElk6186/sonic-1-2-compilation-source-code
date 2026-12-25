;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	hachi,hachipat,htama,htamapat
	xref	actionsub,frameout,speedset,speedset2,fcol,patchg,jumpcolchk
	xref	actwkchk,bakuha,frameout2,frameoutchk,dualmodesub

hachi_time	equ	$32		;2:
hachi_flag	equ	$34		;1:
hachi_actwk	equ	$3c		;4:

*	globals	on
;------------------------------------------------------------------------------
hachi:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	hachi_move_tbl(pc,d0.w),d1
	jmp	hachi_move_tbl(pc,d1.w)
hachi_move_tbl:
	dc.w	hachiinit-hachi_move_tbl
	dc.w	hachimove-hachi_move_tbl
	dc.w	hachidie-hachi_move_tbl
hachiinit:
	addq.b	#word,r_no0(a0)
	move.l	#hachipat,patbase(a0)
	move.w	#$0444,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
	move.b	#8,colino(a0)
	move.b	#$30/2,sprhsize(a0)
hachimove:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	hachimove_tbl(pc,d0.w),d1
	jsr	hachimove_tbl(pc,d1.w)
	lea	hachichg,a1
	bsr.w	patchg
	bra.w	frameoutchk
hachimove_tbl:
	dc.w	hachi_0-hachimove_tbl
	dc.w	hachi_1-hachimove_tbl
hachi_0:	;wait & attack
	subq.w	#1,hachi_time(a0)
	bpl.b	?jump
	btst.b	#1,hachi_flag(a0)
	bne.b	?atack
	addq.b	#word,r_no1(a0)
	move.w	#16*4*2-1,hachi_time(a0)
	move.w	#$400,xspeed(a0)
	move.b	#1,mstno(a0)
	btst.b	#cd_right,cddat(a0)
	bne.b	?jump
	neg.w	xspeed(a0)
?jump:
	rts
?atack:
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#htama_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	addi.w	#$1c,yposi(a1)
	move.w	#$200,yspeed(a1)
	move.w	#$200,xspeed(a1)
	move.w	#$18,d0
	btst.b	#cd_right,cddat(a0)
	bne.b	?jump1
	neg.w	d0
	neg.w	xspeed(a1)
?jump1:
	add.w	d0,xposi(a1)
	move.b	cddat(a0),cddat(a1)
	move.w	#15-1,hachi_time(a1)
	move.l	a0,hachi_actwk(a1)

	move.b	#1,hachi_flag(a0)
	move.w	#60-1,hachi_time(a0)
	move.b	#2,mstno(a0)
?worknai:
?end:
	rts

hachi_1:	;move
	subq.w	#1,hachi_time(a0)
	bmi.b	?jump2
	bsr.w	speedset2

	tst.b	hachi_flag(a0)
	bne.b	?end
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	bpl.b	?jump
	neg.w	d0
?jump:
	cmpi.w	#$60,d0
	bcc.b	?end
	tst.b	actflg(a0)
	bpl.b	?end
	move.b	#2,hachi_flag(a0)
	move.w	#30-1,hachi_time(a0)
	bra.b	?jump3
?jump2:
	move.b	#0,hachi_flag(a0)
	bchg.b	#cd_right,cddat(a0)
	move.w	#60-1,hachi_time(a0)
?jump3:
	subq.b	#word,r_no1(a0)
	move.w	#$000,xspeed(a0)
	move.b	#0,mstno(a0)
?end:
	rts

hachidie:
	bra.w	frameout
;------------------------------------------------------------------------------
htama:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	htama_move_tbl(pc,d0.w),d1
	jmp	htama_move_tbl(pc,d1.w)
htama_move_tbl:
	dc.w	htamainit-htama_move_tbl
	dc.w	htamamove-htama_move_tbl
	dc.w	htamamove2-htama_move_tbl
	dc.w	htamadie-htama_move_tbl
	dc.w	ktamamove-htama_move_tbl
htamainit:
	subq.w	#1,hachi_time(a0)
	bpl.b	htamasub
	addq.b	#word,r_no0(a0)
	move.l	#htamapat,patbase(a0)
	move.w	#$2444,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
	move.b	#$10/2,sprhsize(a0)
	andi.b	#$03,cddat(a0)
	tst.b	userflag(a0)
	beq.b	?end
	move.b	#word*4,r_no0(a0)
	move.b	#$87,colino(a0)
	move.b	#1,mstno(a0)
	bra.b	ktamamove2
?end:
htamamove:
	movea.l	hachi_actwk(a0),a1
	cmpi.b	#yarare_act,actno(a1)
	beq.b	htamadie
	lea	htamachg,a1
	bsr.w	patchg
	bra.w	actionsub
htamasub:
	movea.l	hachi_actwk(a0),a1
	cmpi.b	#yarare_act,actno(a1)
	beq.b	htamadie
	rts
htamamove2:
	btst.b	#cd_die,cddat(a0)
	bne.b	?jump
	move.b	#$87,colino(a0)
	move.b	#1,mstno(a0)
	bsr.w	speedset2
	lea	htamachg,a1
	bsr.w	patchg
	move.w	scralim_down,d0
	addi.w	#$00e0,d0
	cmp.w	yposi(a0),d0
	bcs.b	?end
	bra.w	actionsub
?jump:
	move.b	#bakuha_act,actno(a0)
	move.b	#$00,r_no0(a0)
	bra.w	bakuha
?end:
htamadie:
	bra.w	frameout
ktamamove:
	tst.b	actflg(a0)
	bpl.b	htamadie
	bsr.w	speedset2
ktamamove2:
	lea	htamachg,a1
	bsr.w	patchg
	bra.w	actionsub
;------------------------------------------------------------------------------
hachichg:
	dc.w	hachichg0-hachichg,hachichg1-hachichg
	dc.w	hachichg2-hachichg
hachichg0:
	dc.b	02-1	;timer
	dc.b	00,01,-1
hachichg1:
	dc.b	02-1	;timer
	dc.b	02,03,-1
hachichg2:
	dc.b	02-1	;timer
	dc.b	04,05,-1
;;;	even
;------------------------------------------------------------------------------
htamachg:
	dc.w	htamachg0-htamachg
	dc.w	htamachg1-htamachg
htamachg0:
	dc.b	08-1	;timer
	dc.b	00,01,-4
htamachg1:
	dc.b	02-1	;timer
	dc.b	02,03,-1
;;;	even
;------------------------------------------------------------------------------
hachipat:
	dc.w	hachisp0-hachipat
	dc.w	hachisp1-hachipat
	dc.w	hachisp2-hachipat
	dc.w	hachisp3-hachipat
	dc.w	hachisp4-hachipat
	dc.w	hachisp5-hachipat

hachisp0:
; H01              Ｈサイズ 048 Ｖサイズ 024
	dc.b	00,$04+$02

	spno	$f4,$09,$0000,$e8
	spno	$f4,$09,$000f,$00
	spno	$04,$08,$0015,$e8
	spno	$04,$04,$0018,$00
; H03              Ｈサイズ 040 Ｖサイズ 008
	spno	$f1,$08,$001a,$ec
	spno	$f1,$04,$001d,$04

hachisp1:
; H01              Ｈサイズ 048 Ｖサイズ 024
	dc.b	00,$04+$02

	spno	$f4,$09,$0000,$e8
	spno	$f4,$09,$000f,$00
	spno	$04,$08,$0015,$e8
	spno	$04,$04,$0018,$00
; H04              Ｈサイズ 040 Ｖサイズ 008
	spno	$f4,$08,$001f,$ec
	spno	$f4,$04,$0022,$04

hachisp2:
; H01              Ｈサイズ 048 Ｖサイズ 024
	dc.b	00,$04+$02+1
; H08              Ｈサイズ 008 Ｖサイズ 008
	spno	$04,$00,$0030,$0c

	spno	$f4,$09,$0000,$e8
	spno	$f4,$09,$000f,$00
	spno	$04,$08,$0015,$e8
	spno	$04,$04,$0018,$00
; H03              Ｈサイズ 040 Ｖサイズ 008
	spno	$f1,$08,$001a,$ec
	spno	$f1,$04,$001d,$04

hachisp3:
; H01              Ｈサイズ 048 Ｖサイズ 024
	dc.b	00,$04+$02+1
; H09              Ｈサイズ 016 Ｖサイズ 008
	spno	$04,$04,$0031,$0c

	spno	$f4,$09,$0000,$e8
	spno	$f4,$09,$000f,$00
	spno	$04,$08,$0015,$e8
	spno	$04,$04,$0018,$00
; H04              Ｈサイズ 040 Ｖサイズ 008
	spno	$f4,$08,$001f,$ec
	spno	$f4,$04,$0022,$04

hachisp4:
; H02              Ｈサイズ 040 Ｖサイズ 032
	dc.b	00,$04+$02

	spno	$f4,$0d,$0000,$ec
	spno	$04,$0c,$0008,$ec
	spno	$04,$00,$000c,$0c
	spno	$0c,$04,$000d,$f4
; H03              Ｈサイズ 040 Ｖサイズ 008
	spno	$f1,$08,$001a,$ec
	spno	$f1,$04,$001d,$04

hachisp5:
; H02              Ｈサイズ 040 Ｖサイズ 032
	dc.b	00,$02+$02

	spno	$f4,$0d,$0000,$ec
	spno	$04,$0c,$0008,$ec
	spno	$04,$00,$000c,$0c
	spno	$0c,$04,$000d,$f4
; H04              Ｈサイズ 040 Ｖサイズ 008
	spno	$f4,$08,$001f,$ec
	spno	$f4,$04,$0022,$04
;;;	even
;------------------------------------------------------------------------------
htamapat:
	dc.w	htamasp0-htamapat
	dc.w	htamasp1-htamapat
	dc.w	htamasp2-htamapat
	dc.w	htamasp3-htamapat
htamasp0:
; H05              Ｈサイズ 016 Ｖサイズ 016
	dc.b	00,$01

	spno	$f8,$05,$0024,$f8

htamasp1:
; H06              Ｈサイズ 016 Ｖサイズ 016
	dc.b	00,$01

	spno	$f8,$05,$0028,$f8

htamasp2:
; H07              Ｈサイズ 016 Ｖサイズ 016
	dc.b	00,$01

	spno	$f8,$05,$002c,$f8

htamasp3:
; H10              Ｈサイズ 016 Ｖサイズ 016
	dc.b	00,$01

	spno	$f8,$05,$0033,$f8
;;;	even
;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------

	end
