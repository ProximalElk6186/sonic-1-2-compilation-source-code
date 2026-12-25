;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	pivot,pivotpat
	xref	frameout,speedset2,soundset,frameoutchk,dualmodesub,actionsub

pivot_mode	equ	$2c		;1:
pivot_mode2	equ	$36		;1:

moveflag	equ	$01		;1:
movetimer	equ	$02		;2:
movecnt		equ	$04		;2:
moveadr		equ	$06		;4:

pivottimer	equ	$3c		;2:
pivotdirec	equ	$3e		;1:
patno_m		equ	$3f		;1:

playerflag	equ	$2a		;1: playerflag
jumpflag	equ	$3c		;1: jumpflag
rideactwkno	equ	$3d		;1: ride action work no

auto_framein	equ	2*2
;------------------------------------------------------------------------------
pivot:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	pivot_move_tbl(pc,d0.w),d1
	jsr	pivot_move_tbl(pc,d1.w)
	move.b	pivot_mode(a0),d0
	add.b	pivot_mode2(a0),d0
	beq.w	frameoutchk_	;@@@	beq.w	frameoutchk
	jmp	actionsub	;@@@	bra.w	actionsub
frameoutchk_:			;@@@
	jmp	frameoutchk	;@@@
pivot_move_tbl:
	dc.w	pivotinit-pivot_move_tbl
	dc.w	pivotmove-pivot_move_tbl
pivotinittbl:
	dc.b	$04+0,0	;00 right turn
	dc.b	$04+2,7	;01 right turn
	dc.b	$04+3,0	;02 right turn
	dc.b	$04+1,7	;03 right turn
	dc.b	$04+1,0	;00 left turn
	dc.b	$04+0,7	;01 left turn
	dc.b	$04+2,0	;02 left turn
	dc.b	$04+3,7	;03 left turn
pivotinit:
	addq.b	#word,r_no0(a0)
	move.l	#pivotpat,patbase(a0)
	move.w	#$6368,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	userflag(a0),d0
	andi.w	#$0f,d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	addq.w	#4,d0
?jump:
	add.w	d0,d0
	move.b	pivotinittbl+0(pc,d0.w),actflg(a0)
	move.b	pivotinittbl+1(pc,d0.w),patno_m(a0)
	beq.b	?jump2
	move.b	#1,pivotdirec(a0)
?jump2:
	move.b	patno_m(a0),patno(a0)
	move.b	#$50/2,sprhsize(a0)
	move.b	#1,sprpri(a0)
pivotmove:
	lea	playerwk,a1
	lea	pivot_mode(a0),a4
	moveq	#pivot_mode,d2
	bsr.b	?sub
	lea	playerwk2,a1
	lea	pivot_mode2(a0),a4
	moveq	#pivot_mode2,d2
?sub:
	moveq	#0,d0
	move.b	(a4),d0
	move.w	pivotmove_tbl(pc,d0.w),d0
	jmp	pivotmove_tbl(pc,d0.w)
pivotmove_tbl:
	dc.w	pivotmove00-pivotmove_tbl
	dc.w	pivotmove01-pivotmove_tbl
	dc.w	pivotmove02-pivotmove_tbl
	dc.w	pivotmove03-pivotmove_tbl
pivotmove00:
	tst.w	editmode
	bne.w	?end
	move.w	xposi(a1),d0
	sub.w	xposi(a0),d0
	addi.w	#$10,d0
	cmpi.w	#$20,d0
	bcc.w	?end
	move.w	yposi(a1),d1
	sub.w	yposi(a0),d1
	addi.w	#$10,d1
	cmpi.w	#$20,d1
	bcc.w	?end
	cmpa.w	#playerwk2.and.$ffff,a1	;@@@	cmpa.w	#playerwk2,a1
	bne.b	?jump0
	cmpi.w	#auto_framein,automode
	beq.w	?end
?jump0:
*	tst.b	playerflag(a1)
*	bpl.w	?end
	cmpi.b	#word*3,r_no0(a1)	*playerwk+r_no0
	bcc.w	?end
	tst.w	editmode
	bne.w	?end

	btst.b	#cd_rideon,cddat(a1)
	beq.b	?jump
	moveq	#0,d0
	move.b	rideactwkno(a1),d0
	lsl.w	#6,d0
	addi.l	#actwk,d0
	movea.l	d0,a3
	move.b	#0,(a3,d2.w)		;pivot_mode clear
?jump:
	move.w	a0,d0
	subi.w	#actwk&$ffff,d0
	lsr.w	#6,d0
	andi.w	#$007f,d0
	move.b	d0,rideactwkno(a1)

	addq.b	#word,(a4)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	#$81,playerflag(a1)
	move.b	#2,mstno(a1)
	move.w	#$1000,mspeed(a1)
	move.w	#$000,xspeed(a1)
	move.w	#$000,yspeed(a1)
	bclr.b	#cd_push,cddat(a0)
	bclr.b	#cd_push,cddat(a1)
	bset.b	#cd_jump,cddat(a1)
	bset.b	#cd_rideon,cddat(a1)
	move.b	patno_m(a0),patno(a0)

	move.w	#$be,d0
	jsr	soundset
?end:
	rts
pivotmove01:
	tst.b	pivotdirec(a0)
	bne.b	?jump2
	cmpi.b	#7,patno(a0)
	beq.b	?sub
	subq.w	#1,pattim(a0)
	bpl.b	?jump
	move.w	#8-1,pattim(a0)
	addq.b	#1,patno(a0)
	cmpi.b	#7,patno(a0)
	beq.b	?sub
?jump:
	rts
?jump2:
	tst.b	patno(a0)
	beq.b	?sub
	subq.w	#1,pattim(a0)
	bpl.b	?jump
	move.w	#8-1,pattim(a0)
	subq.b	#1,patno(a0)
	beq.b	?sub
	rts
?sub:
	addq.b	#word,(a4)
	move.b	userflag(a0),d0
	addq.b	#1,d0
	btst.b	#cd_right,cddat(a0)
	beq.b	?sub2
	subq.b	#2,d0
?sub2:
	andi.w	#3,d0
	add.w	d0,d0
	add.w	d0,d0
	move.w	pivotspdtbl(pc,d0.w),xspeed(a1)
	move.w	pivotspdtbl+2(pc,d0.w),yspeed(a1)
	move.w	#4-1,pattim(a0)
	tst.b	userflag(a0)
	bpl.b	?end
	move.b	#$00,playerflag(a1)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a1)
	move.b	#0,jumpflag(a1)
	move.b	#word,r_no0(a1)
	move.b	#word*3,(a4)
	move.w	#8-1,pivottimer(a0)
?end:
	rts
pivotspdtbl:
	dc.w	$0000,-$1000
	dc.w	$1000,$0000
	dc.w	$0000,$1000
	dc.w	-$1000,$0000

pivotmove02:
	tst.b	actflg(a1)
	bmi.b	?jump
	move.b	#$00,playerflag(a1)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a1)
	move.b	#0,(a4)
	rts
?jump:
	cmpi.b	#2,pivot_mode(a0)
	beq.b	?jump3
	cmpi.b	#2,pivot_mode2(a0)
	beq.b	?jump3
	subq.w	#1,pattim(a0)
	bpl.b	?jump3
	move.w	#2-1,pattim(a0)
	tst.b	pivotdirec(a0)
	beq.b	?jump2
	cmpi.b	#7,patno(a0)
	beq.b	?jump3
	addq.b	#1,patno(a0)
	bra.b	?jump3
?jump2:
	tst.b	patno(a0)
	beq.b	?jump3
	subq.b	#1,patno(a0)
?jump3:
	move.l	xposi(a1),d2
	move.l	yposi(a1),d3
	move.w	xspeed(a1),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d2
	move.w	yspeed(a1),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d3
	move.l	d2,xposi(a1)
	move.l	d3,yposi(a1)
	rts

pivotmove03:
	subq.w	#1,pivottimer(a0)
	bpl.b	?jump
	move.b	#0,(a4)
?jump:
	rts
;------------------------------------------------------------------------------
pivotpat:
	dc.w	pivotsp00-pivotpat
	dc.w	pivotsp01-pivotpat
	dc.w	pivotsp02-pivotpat
	dc.w	pivotsp03-pivotpat
	dc.w	pivotsp04-pivotpat
	dc.w	pivotsp05-pivotpat
	dc.w	pivotsp06-pivotpat
	dc.w	pivotsp07-pivotpat
pivotsp00:
; 1                Hsize 080 Vsize 080
	dc.b	$00,$08

	spno	$d8,$04,$0000,$f0
	spno	$d8,$04,$0800,$00
	spno	$e0,$04,$0002,$f0
	spno	$e0,$04,$0802,$00
	spno	$e8,$0a,$0011,$e8
	spno	$e8,$0a,$0811,$00
	spno	$00,$0a,$1008,$e8
	spno	$00,$0a,$1808,$00

pivotsp01:
; 2                Hsize 080 Vsize 080
	dc.b	$00,$06

	spno	$e0,$04,$0000,$f0
	spno	$e0,$04,$0800,$00
	spno	$e8,$0a,$0011,$e8
	spno	$e8,$0a,$0811,$00
	spno	$00,$0a,$1008,$e8
	spno	$00,$0a,$1808,$00

pivotsp02:
; 3                Hsize 080 Vsize 080
	dc.b	$00,$04

	spno	$e8,$0a,$0011,$e8
	spno	$e8,$0a,$0811,$00
	spno	$00,$0a,$1008,$e8
	spno	$00,$0a,$1808,$00

pivotsp03:
; 4                Hsize 080 Vsize 080
	dc.b	$00,$04

	spno	$e8,$0a,$001a,$e8
	spno	$e8,$0a,$1823,$00
	spno	$00,$0a,$0023,$e8
	spno	$00,$0a,$181a,$00

pivotsp04:
; 5                Hsize 080 Vsize 080
	dc.b	$00,$04

	spno	$e8,$0a,$1023,$e8
	spno	$e8,$0a,$081a,$00
	spno	$00,$0a,$101a,$e8
	spno	$00,$0a,$0823,$00

pivotsp05:
; 6                Hsize 080 Vsize 080
	dc.b	$00,$04

	spno	$e8,$0a,$0008,$e8
	spno	$e8,$0a,$102c,$00
	spno	$00,$0a,$1008,$e8
	spno	$00,$0a,$002c,$00

pivotsp06:
; 7                Hsize 080 Vsize 080
	dc.b	$00,$06

	spno	$e8,$0a,$0008,$e8
	spno	$e8,$0a,$102c,$00
	spno	$00,$0a,$1008,$e8
	spno	$00,$0a,$002c,$00
	spno	$f0,$01,$0006,$18
	spno	$00,$01,$1006,$18

pivotsp07:
; 8                Hsize 080 Vsize 080
	dc.b	$00,$08

	spno	$e8,$0a,$0008,$e8
	spno	$e8,$0a,$102c,$00
	spno	$00,$0a,$1008,$e8
	spno	$00,$0a,$002c,$00
	spno	$f0,$01,$0004,$18
	spno	$00,$01,$1004,$18
	spno	$f0,$01,$0006,$20
	spno	$00,$01,$1006,$20

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
