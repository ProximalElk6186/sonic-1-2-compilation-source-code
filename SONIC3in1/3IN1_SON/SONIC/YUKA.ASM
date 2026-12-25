	list off
	include	equ.lib
	include macro.lib
	list on

	.public	yuka,yfire,firepat
	.extern	frameout,frameout2,speedset2,sinset,rideplayset_t,sinset,patchg
	.extern	actionsub,actwkchk2,rideonchk_t,ridechk,atarichk,atariridechk_t
	.extern	soundset

yposi_m		equ	$2c
xposi_m		equ	$2a
rideontbl	equ	$30
rideon_time	equ	$34
yuka_flag	equ	$35
yukasuu		equ	$36
yukaadr		equ	$38
*	globals	on

;------------------------------------------------------------------------------
yuka:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	yuka_move_tbl(pc,d0.w),d1
	jmp	yuka_move_tbl(pc,d1.w)
yuka_move_tbl:
	dc.w	yukainit-yuka_move_tbl
	dc.w	yukamove-yuka_move_tbl
yukasettbl:
	dc.w	yukatbl-yukasettbl,00*$100+$80/2
	dc.w	yukatbl4-yukasettbl,01*$100+$80/2
	dc.w	yukatbl5-yukasettbl,02*$100+$40/2
yukainit:
	addq.b	#word,r_no0(a0)
	move.l	#yukapat,patbase(a0)
	move.w	#$c000,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#5,sprpri(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.w	xposi(a0),xposi_m(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	lsr.w	#2,d0
	andi.w	#%11100,d0
	lea	yukasettbl(pc,d0.w),a1
	move.w	(a1)+,d0
	lea	yukasettbl(pc,d0.w),a2
	move.l	a2,rideontbl(a0)
	move.b	(a1)+,patno(a0)
	move.b	(a1),sprhsize(a0)
	andi.b	#$0f,userflag(a0)
*	move.w	#$80,direc(a0)
	move.b	#$80/2,sprvsize(a0)
	bset.b	#af_sprvsize,actflg(a0)
yukamove:
	bsr.w	yukakind
	tst.b	r_no1(a0)
	beq.b	?jump3
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	addi.w	#22/2,d1
	bsr.w	ridechk
	btst.b	#cd_rideon,cddat(a1)
	bne.w	?jump2
	clr.b	r_no1(a0)
	bra.b	?jump4
?jump2:
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	addi.w	#22/2,d1
	move.l	rideontbl(a0),a2
	move.w	xposi(a0),d2
	bsr.w	rideplayset_t
	bra.b	?jump4
?jump3:
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	addi.w	#22/2,d1
	move.w	#$40/2,d2
	cmpi.b	#2,patno(a0)
	bne.b	?jump5
	move.w	#$60/2,d2
?jump5:
	move.l	rideontbl(a0),a2
	bsr.w	atariridechk_t
?jump4:
	bsr.w	actionsub
	bra.w	yukafoutchk

yukakind:
	moveq	#0,d0
	move.b	userflag(a0),d0
	andi.w	#7,d0
	add.w	d0,d0
	move.w	yukakindtbl(pc,d0.w),d1
	jmp	yukakindtbl(pc,d1.w)
yukakindtbl:
	dc.w	yuka_n-yukakindtbl		;0
	dc.w	yuka_ud0-yukakindtbl		;1
	dc.w	yuka_ud1-yukakindtbl		;2
	dc.w	yuka_ud2-yukakindtbl		;3
	dc.w	yuka_ud3-yukakindtbl		;4
	dc.w	yuka_nd-yukakindtbl		;5
yuka_n:
	rts
yuka_ud0:
	move.b	sysdirec0,d0
	move.w	#$20,d1
	bra.b	yuka_ud
yuka_ud1:
	move.b	sysdirec1,d0
	move.w	#$30,d1
	bra.b	yuka_ud
yuka_ud2:
	move.b	sysdirec2,d0
	move.w	#$40,d1
	bra.b	yuka_ud
yuka_ud3:
	move.b	sysdirec3,d0
	move.w	#$60,d1
yuka_ud:
	btst.b	#3,userflag(a0)
	beq.b	?jump
	neg.w	d0
	add.w	d1,d0
?jump:
	move.w	yposi_m(a0),d1
	sub.w	d0,d1
	move.w	d1,yposi(a0)
	rts
yuka_nd:
	move.b	rideon_time(a0),d0
	tst.b	r_no1(a0)
	bne.b	?jump2
	subq.b	#2,d0
	bcc.b	?jump3
	moveq	#0,d0
	bra.b	?jump3
?jump2:
	addq.b	#4,d0
	cmpi.b	#$40,d0
	bcs.b	?jump3
	move.b	#$40,d0
?jump3:
	move.b	d0,rideon_time(a0)
	jsr	sinset
	lsr.w	#4,d0
	move.w	d0,d1
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
	cmpi.b	#$20,rideon_time(a0)
	bne.b	?jump4
	tst.b	yuka_flag(a0)
	bne.b	?jump4
	move.b	#1,yuka_flag(a0)
	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#yfire_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi_m(a0),yposi_m(a1)
	addq.w	#8,yposi_m(a1)
	subq.w	#3,yposi_m(a1)
	subi.w	#$40,xposi(a1)
	move.l	rideontbl(a0),rideontbl(a1)
	move.l	a0,yukaadr(a1)
	movea.l	a0,a2
	bsr.b	yukasuuset
?worknai:
?jump4:
	moveq	#0,d2
	lea	yukasuu(a0),a2
	move.b	(a2)+,d2
	subq.b	#1,d2
	bcs.b	?end
?loop:
	moveq	#0,d0
	move.b	(a2)+,d0
	lsl.w	#6,d0
	addi.w	#(actwk.and.$ffff),d0
	movea.w	d0,a1
	move.w	d1,yoffset(a1)
	dbra	d2,?loop
?end:
	rts
yukasuuset:
	lea	yukasuu(a2),a2
	moveq	#0,d0
	move.b	(a2),d0
	addq.b	#1,(a2)
	lea	1(a2,d0.w),a2
	move.w	a1,d0
	subi.w	#actwk.and.$ffff,d0
	lsr.w	#6,d0
	andi.w	#$007f,d0
	move.b	d0,(a2)
	rts

yukafoutchk:
	tst.b	yuka_flag(a0)
	beq.b	?jump
	tst.b	actflg(a0)
	bpl.b	?frameout
?jump:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	rts
?frameout:
	moveq	#0,d2
	lea	yukasuu(a0),a2
	move.b	(a2),d2
	clr.b	(a2)+
	subq.b	#1,d2
	bcs.b	?end
?loop:
	moveq	#0,d0
	move.b	(a2),d0
	clr.b	(a2)+
	lsl.w	#6,d0
	addi.w	#(actwk.and.$ffff),d0
	movea.w	d0,a1
	bsr.w	frameout2
	dbra	d2,?loop
	move.b	#0,yuka_flag(a0)
	move.b	#0,rideon_time(a0)
?end:
	rts

;------------------------------------------------------------------------------
yukatbl:
	dc.b	16+16,16+16,16+16,16+16,16+16,16+16
	dc.b	16+16,16+16,16+16,16+16,16+16,16+16,16+16,16+16
	dc.b	17+16,18+16,19+16,20+16,21+16,22+16,23+16,24+16
	dc.b	25+16,26+16,27+16,28+16,29+16,30+16,31+16,32+16
	dc.b	32+16,32+16,32+16,32+16,32+16,32+16,32+16,32+16
	dc.b	32+16,32+16,32+16,32+16,32+16,32+16,32+16,32+16
	dc.b	32+16,31+16,30+16,29+16,28+16,27+16,26+16,25+16
	dc.b	24+16,23+16,22+16,21+16,20+16,19+16,18+16,17+16
	dc.b	16+16,16+16,16+16,16+16,16+16,16+16,16+16,16+16
	dc.b	16+16,16+16,16+16,16+16,16+16,16+16
yukatbl5:
	dc.b	16+32,16+32,16+32,16+32,16+32,16+32
	dc.b	16+32,16+32,16+32,16+32,16+32,16+32,16+32,16+32
	dc.b	16+32,16+32,16+32,16+32,16+32,16+32,16+32,16+32
	dc.b	16+32,16+32,16+32,16+32,16+32,16+32,16+32,16+32
	dc.b	16+32,16+32,16+32,16+32,16+32,16+32,16+32,16+32
	dc.b	16+32,16+32,16+32,16+32,16+32,16+32
yukatbl4:
	dc.b	16+16,16+16,16+16,16+16,16+16,16+16
	dc.b	17+16,18+16,19+16,20+16,21+16,22+16,23+16,24+16
	dc.b	25+16,26+16,27+16,28+16,29+16,30+16,31+16,32+16
	dc.b	33+16,34+16,35+16,36+16,37+16,38+16,39+16,40+16
	dc.b	41+16,42+16,43+16,44+16,45+16,46+16,47+16,48+16
	dc.b	48+16,48+16,48+16,48+16,48+16,48+16,48+16,48+16
	dc.b	48+16,48+16,48+16,48+16,48+16,48+16,48+16,48+16
	dc.b	48+16,47+16,46+16,45+16,44+16,43+16,42+16,41+16
	dc.b	40+16,39+16,38+16,37+16,36+16,35+16,34+16,33+16
	dc.b	32+16,32+16,32+16,32+16,32+16,32+16

;------------------------------------------------------------------------------
yoffset		equ	$3c
yfire:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	yfire_move_tbl(pc,d0.w),d1
	jmp	yfire_move_tbl(pc,d1.w)
yfire_move_tbl:
	dc.w	yfireinit-yfire_move_tbl
	dc.w	yfiremove-yfire_move_tbl
	dc.w	yfiremove2-yfire_move_tbl
yfireinit:
	addq.b	#word,r_no0(a0)
	move.l	#firepat,patbase(a0)
	move.w	#$0345,sproffset(a0)
	move.w	xposi(a0),xposi_m(a0)
*	move.w	yposi(a0),yposi_m(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#1,sprpri(a0)
	move.b	#$8b,colino(a0)
	move.b	#$10/2,sprhsize(a0)
	move.w	#$c8,d0
	jsr	soundset
	tst.b	userflag(a0)
	beq.b	?jump
	addq.b	#word,r_no0(a0)
	bra.w	yfiremove2
?jump:
yfiremove:
	move.l	rideontbl(a0),a1
	move.w	xposi(a0),d1
	sub.w	xposi_m(a0),d1
	addi.w	#12,d1
	move.w	d1,d0
	lsr.w	#1,d0
	move.b	(a1,d0.w),d0
	neg.w	d0
	add.w	yposi_m(a0),d0
	move.w	d0,d2
	add.w	yoffset(a0),d0
	move.w	d0,yposi(a0)
	cmpi.w	#$78+12,d1
	bcc.b	?jump2
	addi.l	#$10000,xposi(a0)	*$40000,xposi(a0)
	cmpi.w	#$74+12,d1
	bcc.b	?jump2
	move.l	xposi(a0),d0
	addi.l	#$00080000,d0
	and.l	#$000fffff,d0
	bne.b	?jump2
	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
*	addq.b	#word*2,r_no0(a1)
	move.b	#yfire_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	d2,yposi_m(a1)
	move.w	yoffset(a0),yoffset(a1)
*	move.l	#firepat,patbase(a1)
*	move.w	#$0345,sproffset(a1)
*	move.b	#af_scra,actflg(a1)
*	move.b	#2,sprpri(a1)
*	move.b	#$10/2,sprhsize(a1)
	move.b	#1,userflag(a1)
	movea.l	yukaadr(a0),a2
	bsr.w	yukasuuset
?worknai:
?jump2:
	bra.b	yfiremove3
yfiremove2:
	move.w	yposi_m(a0),d0
	add.w	yoffset(a0),d0
	move.w	d0,yposi(a0)
yfiremove3:
	lea	yfirechg,a1
	bsr.w	patchg
	bra.w	actionsub
;------------------------------------------------------------------------------
yfirechg:
	dc.w	yfirechg0-yfirechg
yfirechg0:
	dc.b	06-1	;timer
	dc.b	00,00+pc_lrrev,01,01+pc_lrrev,-1

;------------------------------------------------------------------------------
yukapat:
	dc.w	yukasp0-yukapat
	dc.w	yukasp1-yukapat
	dc.w	yukasp2-yukapat

yukasp0	equ	$
; YUKA5            Ｈサイズ 128 Ｖサイズ 064
	dc.b	$0d

	dc.b	$d8,$06,$00,$57,$c0
	dc.b	$f0,$05,$00,$53,$c0
	dc.b	$00,$0f,$00,$01,$c0
	dc.b	$d0,$0f,$00,$27,$d0
	dc.b	$f0,$0d,$00,$37,$d0
	dc.b	$f0,$0f,$00,$01,$e0
	dc.b	$d0,$0f,$00,$11,$f0
	dc.b	$d0,$0f,$00,$3f,$10
	dc.b	$f0,$0d,$00,$4f,$10
	dc.b	$f0,$0f,$00,$01,$00
	dc.b	$00,$0f,$00,$01,$20
	dc.b	$d8,$06,$00,$57,$30
	dc.b	$f0,$05,$00,$53,$30

yukasp1	equ	$
; YUKA5            Ｈサイズ 128 Ｖサイズ 064
	dc.b	$0a

	dc.b	$e0-$10,$0f,$00,$27,$c0
	dc.b	$00-$10+$100,$0d,$00,$37,$c0
	dc.b	$10-$10,$0f,$00,$01,$c0
	dc.b	$d0-$10,$0f,$00,$27,$e0
	dc.b	$f0-$10,$0d,$00,$37,$e0
	dc.b	$00-$10+$100,$0f,$00,$01,$e0
	dc.b	$d0-$10,$0f,$00,$11,$00
	dc.b	$f0-$10,$0f,$00,$01,$00
	dc.b	$d0-$10,$0f,$00,$3f,$20
	dc.b	$f0-$10,$0d,$00,$4f,$20

yukasp2	equ	$
; YUKA5            Ｈサイズ 128 Ｖサイズ 064
	dc.b	$06

	dc.b	$d0,$0f,$00,$11,$e0
	dc.b	$f0,$0f,$00,$01,$e0
	dc.b	$10,$0f,$00,$01,$e0
	dc.b	$d0,$0f,$00,$11,$00
	dc.b	$f0,$0f,$00,$01,$00
	dc.b	$10,$0f,$00,$01,$00

;------------------------------------------------------------------------------
firepat:
	dc.w	firesp0-firepat
	dc.w	firesp1-firepat
	dc.w	firesp2-firepat
	dc.w	firesp3-firepat
	dc.w	firesp4-firepat
	dc.w	firesp5-firepat
*	dc.w	firesp6-firepat
*	dc.w	firesp7-firepat
*	dc.w	firesp8-firepat
*	dc.w	firesp9-firepat

firesp0	equ	$
; FF1              Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$e8,$07,$00,$00,$f8

firesp1	equ	$
; FF2              Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$e8,$07,$00,$08,$f8

firesp2	equ	$
; FF3              Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$06,$00,$10,$f8

firesp3	equ	$
; FS1              Ｈサイズ 032 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$0d,$00,$16,$e8

firesp4	equ	$
; FS2              Ｈサイズ 032 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$0d,$00,$1e,$e8

firesp5	equ	$
; FS3              Ｈサイズ 032 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$09,$00,$26,$f0

	comment				@
firesp6	equ	$
; F1               Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$07,$00,$2c,$f8

firesp7	equ	$
; F2               Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$07,$00,$34,$f8

firesp8	equ	$
; F3               Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$07,$00,$3c,$f8

firesp9	equ	$
; F4               Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$07,$00,$44,$f8
					@
;------------------------------------------------------------------------------
	end
; YUKA4            Ｈサイズ 032 Ｖサイズ 048
	dc.b	$06

	dc.b	$e0,$0f,$00,$27,$e0
	dc.b	$00,$0d,$00,$37,$e0
	dc.b	$10,$0f,$00,$01,$e0
	dc.b	$d0,$0f,$00,$27,$00
	dc.b	$f0,$0d,$00,$37,$00
	dc.b	$00,$0f,$00,$01,$00

; YUKA5            Ｈサイズ 128 Ｖサイズ 064
	dc.b	$0a

	dc.b	$f0,$0f,$00,$11,$c0
	dc.b	$10,$0f,$00,$01,$c0
	dc.b	$e0,$0f,$00,$27,$e0
	dc.b	$00,$0d,$00,$37,$e0
	dc.b	$10,$0f,$00,$01,$e0
	dc.b	$d0,$0f,$00,$27,$00
	dc.b	$f0,$0d,$00,$37,$00
	dc.b	$00,$0f,$00,$01,$00
	dc.b	$d0,$0f,$00,$11,$20
	dc.b	$f0,$0f,$00,$01,$20

;------------------------------------------------------------------------------
	end

	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	move.l	rideontbl(a0),a2
	bsr.w	rideonchk_t
	bsr.w	yukakind
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
*	move.w	#($16+22)/2,d1
	move.w	#$40/2,d2
	bsr.w	atarichk
	beq.b	?jump5
*d0 = 1 ~ $18
	sub.w	d0,xposi(a1)
	move.w	#0,mspeed(a1)
	move.w	#0,xspeed(a1)
	tst.w	d0
	bmi.b	?jump3
	btst.b	#cd_right,cddat(a1)
	bne.b	?jump5
	bra.b	?jump4
?jump3:
	btst.b	#cd_left,cddat(a1)
	beq.b	?jump5
?jump4:
	btst.b	#cd_jump,cddat(a1)
	bne.b	?jump7
	bset.b	#cd_push,cddat(a1)
	bset.b	#cd_push,cddat(a0)
	bra.b	?end
?jump5:
	btst.b	#cd_push,cddat(a0)
	beq.b	?end
	move.w	#$0001,mstno(a1)
?jump7:
	bclr.b	#cd_push,cddat(a0)
	bclr.b	#cd_push,cddat(a1)
?end:
	bsr.w	actionsub
	bra.w	yukafoutchk

yukaride:
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	bsr.w	ridechk
	move.w	xposi(a0),-(sp)
	bsr.w	yukakind
	move.w	(sp)+,d2
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	move.l	rideontbl(a0),a2
*	move.w	xposi(a0),d2
	bsr.w	rideplayset_t
	bsr.w	actionsub
	bra.w	yukafoutchk
	rts
