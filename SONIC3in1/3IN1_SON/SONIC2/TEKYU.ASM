;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	tekyu,tekyupat
	xref	frameout,frameout2,speedset2,sinset,atariridesub,frameoutchk
	xref	actionsub,actwkchk2,dualmodesub,actionsub3

xposi_m		equ	$30
yposi_m		equ	$32
dirspeed	equ	$34
actwkadr	equ	$3c

;------------------------------------------------------------------------------
tekyu:
	btst.b	#af_manyspr,actflg(a0)
	bne.w	?jump
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	tekyu_move_tbl(pc,d0.w),d1
	jmp	tekyu_move_tbl(pc,d1.w)
?jump:
	move.w	#$500/2,d0
	jmp	actionsub3	;@@@	bra.w	actionsub3
tekyu_move_tbl:
	dc.w	tekyuinit-tekyu_move_tbl
	dc.w	tekyumove-tekyu_move_tbl
	dc.w	tekyumove2-tekyu_move_tbl
tekyuinit:
	addq.b	#word,r_no0(a0)
	move.l	#tekyupat,patbase(a0)
	move.w	#$2000,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#5,sprpri(a0)
	move.b	#$20/2,sprhsize(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)

	move.b	userflag(a0),d1
	move.b	d1,d0
	andi.w	#$0f,d1
	andi.b	#$f0,d0
	ext.w	d0
	asl.w	#3,d0
	move.w	d0,dirspeed(a0)
	move.b	cddat(a0),d0
	ror.b	#2,d0
	andi.b	#$c0,d0
	move.b	d0,direc(a0)

	cmpi.b	#$0f,d1
	bne.b	?jump
	addq.b	#word,r_no0(a0)
	move.b	#4,sprpri(a0)
	move.b	#2,patno(a0)
	rts
?jump:
	move.b	#$80+26,colino(a0)	;$18*$18

	jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no

	move.b	actno(a0),actno(a1)
	move.l	patbase(a0),patbase(a1)
	move.w	sproffset(a0),sproffset(a1)
	move.b	#af_scra,actflg(a1)
	bset.b	#af_manyspr,actflg(a1)

	move.b	#$080/2,sprhsize_ms(a1)

	move.w	xposi(a0),d2
	move.w	yposi(a0),d3

	move.b	d1,manysprcnt(a1)
	subq.w	#1,d1
	lea	sprpositbl(a1),a2
?loop:
	move.w	d2,(a2)+
	move.w	d3,(a2)+
	move.w	#$0001,(a2)+
	dbra	d1,?loop

*	move.b	#2,sprpositbl+5(a1)
	move.w	d2,xposi(a1)
	move.w	d3,yposi(a1)
	move.b	#0,patno_ms(a1)
	move.l	a1,actwkadr(a0)

	move.b	#$080/2,sprvsize_ms(a1)
	bset.b	#af_sprvsize,actflg(a1)
?worknai:
?end:
tekyumove:
	moveq	#0,d0
	moveq	#0,d1
	move.w	dirspeed(a0),d0
	add.w	d0,direc(a0)
	move.b	direc(a0),d0
	jsr	sinset	;@@@	bsr.w	sinset
	move.w	yposi_m(a0),d2
	move.w	xposi_m(a0),d3
*	moveq	#0,d4
*	move.b	length(a0),d4
*	move.w	#$80,d4
*	move.l	d4,d5
*	muls	d0,d4
*	asr.l	#8,d4
*	muls	d1,d5
*	asr.l	#8,d5
*	add.w	d2,d4
*	add.w	d3,d5
*	move.w	d4,yposi(a0)
*	move.w	d5,xposi(a0)

	moveq	#0,d6
	movea.l	actwkadr(a0),a1
	move.b	manysprcnt(a1),d6
	subq.w	#1,d6
	bcs.b	?end
	swap	d0
	swap	d1
	asr.l	#4,d0
	asr.l	#4,d1

	moveq	#0,d4
	moveq	#0,d5
*	movem.l	d4-d5,-(sp)
*	swap	d4
*	swap	d5
*	add.w	d2,d4
*	add.w	d3,d5
*	move.w	d5,xposi(a0)
*	move.w	d4,yposi(a0)
*	movem.l	(sp)+,d4-d5
*	add.l	d0,d4
*	add.l	d1,d5

	lea	sprpositbl(a1),a2
?loop:
	movem.l	d4-d5,-(sp)
	swap	d4
	swap	d5
	add.w	d2,d4
	add.w	d3,d5
	move.w	d5,(a2)+	;xposi(a1)
	move.w	d4,(a2)+	;yposi(a1)
	movem.l	(sp)+,d4-d5
	add.l	d0,d4
	add.l	d1,d5
	addq.w	#2,a2
	dbra	d6,?loop
	swap	d4
	swap	d5
	add.w	d2,d4
	add.w	d3,d5
	move.w	d5,xposi(a0)
	move.w	d4,yposi(a0)

	move.w	sprpositbl+4*6+0(a1),xposi(a1)
	move.w	sprpositbl+4*6+2(a1),yposi(a1)
?end:
*	moveq	#0,d2
*	move.b	direc(a0),d2
*	add.w	d2,d2
*	add.w	d2,d2
*	add.w	d2,d2
*	lea	$fe0000,a1
*	lea	(a1,d2.w),a1
*	move.l	d0,(a1)+
*	move.l	d1,(a1)
tekyufoutchk:
	tst.w	dualmode		; dual mode check
	beq.b	?frameoutd
	jmp	actionsub	;@@@	bra.w	actionsub
?frameoutd:
	move.w	xposi_m(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	?frameout
	jmp	actionsub	;@@@	bra.w	actionsub
?frameout:
	movea.l	actwkadr(a0),a1
	jsr	frameout2	;@@@	bsr.w	frameout2
	jmp	frameout	;@@@	bra.w	frameout

tekyumove2:
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	move.w	#$20/2,d2
	move.w	#$11,d3
	move.w	xposi(a0),d4
	jsr	atariridesub	;@@@	bsr.w	atariridesub
	jmp	frameoutchk	;@@@	bra.w	frameoutchk

;------------------------------------------------------------------------------
tekyupat:
	dc.w	tekyusp00-tekyupat
	dc.w	tekyusp01-tekyupat
	dc.w	tekyusp02-tekyupat
tekyusp00:
; FE               Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$0d,$007a,$f0
	spno	$00,$0d,$187a,$f0

tekyusp01:
; WA               Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$4066,$f8

tekyusp02:
; NEMOTO2          Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$07,$4040,$f0
	spno	$f0,$07,$4840,$00

;------------------------------------------------------------------------------
	ifnz	0
roleaddtbl:
	dc.l	$00000000,$00006000,$0000c000,$00012000
	dc.l	$00019000,$0001f000,$00025000,$0002b000
	dc.l	$00031000,$00038000,$0003e000,$00044000
	dc.l	$0004a000,$00050000,$00056000,$0005c000
	dc.l	$00061000,$00067000,$0006d000,$00073000
	dc.l	$00078000,$0007e000,$00083000,$00088000
	dc.l	$0008e000,$00093000,$00098000,$0009d000
	dc.l	$000a2000,$000a7000,$000ab000,$000b0000
	dc.l	$000b5000,$000b9000,$000bd000,$000c1000
	dc.l	$000c5000,$000c9000,$000cd000,$000d1000
	dc.l	$000d4000,$000d8000,$000db000,$000de000
	dc.l	$000e1000,$000e4000,$000e7000,$000ea000
	dc.l	$000ec000,$000ee000,$000f1000,$000f3000
	dc.l	$000f4000,$000f6000,$000f8000,$000f9000
	dc.l	$000fb000,$000fc000,$000fd000,$000fe000
	dc.l	$000fe000,$000ff000,$000ff000,$000ff000
	dc.l	$00100000,$000ff000,$000ff000,$000ff000
	dc.l	$000fe000,$000fe000,$000fd000,$000fc000
	dc.l	$000fb000,$000f9000,$000f8000,$000f6000
	dc.l	$000f4000,$000f3000,$000f1000,$000ee000
	dc.l	$000ec000,$000ea000,$000e7000,$000e4000
	dc.l	$000e1000,$000de000,$000db000,$000d8000
	dc.l	$000d4000,$000d1000,$000cd000,$000c9000
	dc.l	$000c5000,$000c1000,$000bd000,$000b9000
	dc.l	$000b5000,$000b0000,$000ab000,$000a7000
	dc.l	$000a2000,$0009d000,$00098000,$00093000
	dc.l	$0008e000,$00088000,$00083000,$0007e000
	dc.l	$00078000,$00073000,$0006d000,$00067000
	dc.l	$00061000,$0005c000,$00056000,$00050000
	dc.l	$0004a000,$00044000,$0003e000,$00038000
	dc.l	$00031000,$0002b000,$00025000,$0001f000
	dc.l	$00019000,$00012000,$0000c000,$00006000
	dc.l	$00000000,$ffffa000,$ffff4000,$fffee000
	dc.l	$fffe7000,$fffe1000,$fffdb000,$fffd5000
	dc.l	$fffcf000,$fffc8000,$fffc2000,$fffbc000
	dc.l	$fffb6000,$fffb0000,$fffaa000,$fffa4000
	dc.l	$fff9f000,$fff99000,$fff93000,$fff8b000
	dc.l	$fff88000,$fff82000,$fff7d000,$fff78000
	dc.l	$fff72000,$fff6d000,$fff68000,$fff63000
	dc.l	$fff5e000,$fff59000,$fff55000,$fff50000
	dc.l	$fff4b000,$fff47000,$fff43000,$fff3f000
	dc.l	$fff3b000,$fff37000,$fff33000,$fff2f000
	dc.l	$fff2c000,$fff28000,$fff25000,$fff22000
	dc.l	$fff1f000,$fff1c000,$fff19000,$fff16000
	dc.l	$fff14000,$fff12000,$fff0f000,$fff0d000
	dc.l	$fff0c000,$fff0a000,$fff08000,$fff07000
	dc.l	$fff05000,$fff04000,$fff03000,$fff02000
	dc.l	$fff02000,$fff01000,$fff01000,$fff01000
	dc.l	$fff00000,$fff01000,$fff01000,$fff01000
	dc.l	$fff02000,$fff02000,$fff03000,$fff04000
	dc.l	$fff05000,$fff07000,$fff08000,$fff0a000
	dc.l	$fff0c000,$fff0d000,$fff0f000,$fff12000
	dc.l	$fff14000,$fff16000,$fff19000,$fff1c000
	dc.l	$fff1f000,$fff22000,$fff25000,$fff28000
	dc.l	$fff2c000,$fff2f000,$fff33000,$fff37000
	dc.l	$fff3b000,$fff3f000,$fff43000,$fff47000
	dc.l	$fff4b000,$fff50000,$fff55000,$fff59000
	dc.l	$fff5e000,$fff63000,$fff68000,$fff6d000
	dc.l	$fff72000,$fff78000,$fff7d000,$fff82000
	dc.l	$fff88000,$fff8b000,$fff93000,$fff99000
	dc.l	$fff9f000,$fffa4000,$fffaa000,$fffb0000
	dc.l	$fffb6000,$fffbc000,$fffc2000,$fffc8000
	dc.l	$fffcf000,$fffd5000,$fffdb000,$fffe1000
	dc.l	$fffe7000,$fffee000,$ffff4000,$ffffa000
	endif
;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
