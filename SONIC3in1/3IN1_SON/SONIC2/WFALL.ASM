;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	wfall,wfallpat
	xref	frameout,actionsub,dualmodesub,dualmodesub2,actwkchk2
	xref	patchg

yposi_m		equ	$34		;2:
yposi_mm	equ	$36		;2:
actwkadr	equ	$38		;4:
actwkadr2	equ	$3c		;4:

;------------------------------------------------------------------------------
wfall:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	wfall_move_tbl(pc,d0.w),d1
	jmp	wfall_move_tbl(pc,d1.w)
wfall_move_tbl:
	dc.w	wfallinit-wfall_move_tbl
	dc.w	wfallmove-wfall_move_tbl
	dc.w	wfallmove2-wfall_move_tbl
wfallinit:
	addq.b	#word,r_no0(a0)
	move.l	#wfallpat,patbase(a0)
	move.w	#$e315,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#1,sprpri(a0)
	move.b	#18,patno(a0)

	bsr.b	?sub
	move.b	#$140/2,sprvsize(a1)
	bset.b	#af_sprvsize,actflg(a1)
	move.l	a1,actwkadr(a0)

	move.w	yposi(a0),yposi_m(a0)
	move.w	yposi(a0),yposi_mm(a0)

	cmpi.b	#16,userflag(a0)
	bcs.b	?end

	bsr.b	?sub
	move.l	a1,actwkadr2(a0)
	move.w	yposi(a0),yposi(a1)
	addi.w	#$098,yposi(a1)
	bra.b	?end
?sub:
	jsr	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#wfall_act,actno(a1)
	addq.b	#word*2,r_no0(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.l	#wfallpat,patbase(a1)
	move.w	#$e315,sproffset(a1)
	jsr	dualmodesub2	;@@@	bsr.w	dualmodesub2
	move.b	#af_scra,actflg(a1)
	move.b	#$20/2,sprhsize(a1)
	move.b	#1,sprpri(a1)
?worknai:
	rts
?end:
	moveq	#0,d1
	move.b	userflag(a0),d1
	move.w	yposi_m(a0),d0
	subi.w	#$80-$08,d0
	lsl.w	#4,d1
	add.w	d1,d0
	move.w	d0,yposi(a0)
	move.w	d0,yposi_m(a0)
wfallmove:
	movea.l	actwkadr(a0),a1
	move.b	#18,patno(a0)
	move.w	yposi_m(a0),d0
	move.w	waterposi,d1
	cmp.w	d0,d1
	bcc.b	?jump
	move.w	d1,d0
?jump:
	move.w	d0,yposi(a0)
	sub.w	yposi_mm(a0),d0
	addi.w	#$80-$08+$08,d0
	bmi.b	?jump3
	lsr.w	#4,d0
	move.w	d0,d1
	cmpi.w	#15,d0
	bcs.b	?jump2
	moveq	#15,d0
?jump2:
	move.b	d0,patno(a1)

	cmpi.b	#16,userflag(a0)
	bcs.b	?jump4
	movea.l	actwkadr2(a0),a1
	subi.w	#15,d1
	bcc.b	?jump5
	moveq	#0,d1
?jump5:
	addi.w	#19,d1
	move.b	d1,patno(a1)
?jump4:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	frameout_	;@@@	bhi.w	frameout
	jmp	actionsub	;@@@	bra.w	actionsub
?jump3:
	moveq	#19,d0
	move.b	d0,patno(a0)
	move.b	d0,patno(a1)

	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	frameout_	;@@@	bhi.w	frameout
	rts
wfallmove2:
*	lea	wfallchg,a1
*	bsr.w	patchg
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	frameout_	;@@@	bhi.w	frameout
	jmp	actionsub	;@@@	bra.w	actionsub

;------------------------------------------------------------------------------
	ifnz	0
wfallchg:
	dc.w	wfallchg0-wfallchg
wfallchg0:
	dc.b	16-1	;timer
	dc.b	00,01,02,03,04,05,06,07,08,09,10,11,12,13,14,15,16,17
	dc.b	16,15,14,13,12,11,10,09,08,07,06,05,04,03,02,01,-1
;;;	even
	endif
;------------------------------------------------------------------------------
wfallpat:
	dc.w	wfallsp00-wfallpat
	dc.w	wfallsp01-wfallpat
	dc.w	wfallsp02-wfallpat
	dc.w	wfallsp03-wfallpat
	dc.w	wfallsp04-wfallpat
	dc.w	wfallsp05-wfallpat
	dc.w	wfallsp06-wfallpat
	dc.w	wfallsp07-wfallpat
	dc.w	wfallsp08-wfallpat
	dc.w	wfallsp09-wfallpat
	dc.w	wfallsp10-wfallpat
	dc.w	wfallsp11-wfallpat
	dc.w	wfallsp12-wfallpat
	dc.w	wfallsp13-wfallpat
	dc.w	wfallsp14-wfallpat
	dc.w	wfallsp15-wfallpat
	dc.w	wfallsp16-wfallpat
	dc.w	wfallsp17-wfallpat

	dc.w	wfallsp18-wfallpat

	dc.w	wfallsp19-wfallpat

	dc.w	wfallsp20-wfallpat
	dc.w	wfallsp21-wfallpat
	dc.w	wfallsp22-wfallpat
	dc.w	wfallsp23-wfallpat
	dc.w	wfallsp24-wfallpat
	dc.w	wfallsp25-wfallpat
	dc.w	wfallsp26-wfallpat
	dc.w	wfallsp27-wfallpat

wfallsp19:
	dc.b	$00,$00
wfallsp00:
; FALL_TOP         Hsize 032 Vsize 008
	dc.b	$00,$01

	spno	$80,$0c,$0010,$f0

wfallsp01:
; FALL_TOP         Hsize 032 Vsize 008
	dc.b	$00,$02

	spno	$80,$0c,$0010,$f0
; wfall            Hsize 032 Vsize 032
	spno	$88,$0d,$002d,$f0

wfallsp02:
; FALL_TOP         Hsize 032 Vsize 008
	dc.b	$00,$02

	spno	$80,$0c,$0010,$f0
; wfall            Hsize 032 Vsize 032
	spno	$88,$0f,$0000,$f0

wfallsp03:
; FALL_TOP         Hsize 032 Vsize 008
	dc.b	$00,$03

	spno	$80,$0c,$0010,$f0
; wfall            Hsize 032 Vsize 032
	spno	$88,$0f,$0000,$f0
	spno	$a8,$0d,$002d,$f0

wfallsp04:
; FALL_TOP         Hsize 032 Vsize 008
	dc.b	$00,$03

	spno	$80,$0c,$0010,$f0
; wfall            Hsize 032 Vsize 032
	spno	$88,$0f,$0000,$f0
	spno	$a8,$0f,$0000,$f0

wfallsp05:
; FALL_TOP         Hsize 032 Vsize 008
	dc.b	$00,$04

	spno	$80,$0c,$0010,$f0
; wfall            Hsize 032 Vsize 032
	spno	$88,$0f,$0000,$f0
	spno	$a8,$0f,$0000,$f0
	spno	$c8,$0d,$002d,$f0

wfallsp06:
; FALL_TOP         Hsize 032 Vsize 008
	dc.b	$00,$04

	spno	$80,$0c,$0010,$f0
; wfall            Hsize 032 Vsize 032
	spno	$88,$0f,$0000,$f0
	spno	$a8,$0f,$0000,$f0
	spno	$c8,$0f,$0000,$f0

wfallsp07:
; FALL_TOP         Hsize 032 Vsize 008
	dc.b	$00,$05

	spno	$80,$0c,$0010,$f0
; wfall            Hsize 032 Vsize 032
	spno	$88,$0f,$0000,$f0
	spno	$a8,$0f,$0000,$f0
	spno	$c8,$0f,$0000,$f0
	spno	$e8,$0d,$002d,$f0

wfallsp08:
; FALL_TOP         Hsize 032 Vsize 008
	dc.b	$00,$05

	spno	$80,$0c,$0010,$f0
; wfall            Hsize 032 Vsize 032
	spno	$88,$0f,$0000,$f0
	spno	$a8,$0f,$0000,$f0
	spno	$c8,$0f,$0000,$f0
	spno	$e8,$0f,$0000,$f0

wfallsp09:
; FALL_TOP         Hsize 032 Vsize 008
	dc.b	$00,$06

	spno	$80,$0c,$0010,$f0
; wfall            Hsize 032 Vsize 032
	spno	$88,$0f,$0000,$f0
	spno	$a8,$0f,$0000,$f0
	spno	$c8,$0f,$0000,$f0
	spno	$e8,$0f,$0000,$f0
	spno	$08,$0d,$002d,$f0

wfallsp10:
; FALL_TOP         Hsize 032 Vsize 008
	dc.b	$00,$06

	spno	$80,$0c,$0010,$f0
; wfall            Hsize 032 Vsize 032
	spno	$88,$0f,$0000,$f0
	spno	$a8,$0f,$0000,$f0
	spno	$c8,$0f,$0000,$f0
	spno	$e8,$0f,$0000,$f0
	spno	$08,$0f,$0000,$f0

wfallsp11:
; FALL_TOP         Hsize 032 Vsize 008
	dc.b	$00,$07

	spno	$80,$0c,$0010,$f0
; wfall            Hsize 032 Vsize 032
	spno	$88,$0f,$0000,$f0
	spno	$a8,$0f,$0000,$f0
	spno	$c8,$0f,$0000,$f0
	spno	$e8,$0f,$0000,$f0
	spno	$08,$0f,$0000,$f0
	spno	$28,$0d,$002d,$f0

wfallsp12:
; FALL_TOP         Hsize 032 Vsize 008
	dc.b	$00,$07

	spno	$80,$0c,$0010,$f0
; wfall            Hsize 032 Vsize 032
	spno	$88,$0f,$0000,$f0
	spno	$a8,$0f,$0000,$f0
	spno	$c8,$0f,$0000,$f0
	spno	$e8,$0f,$0000,$f0
	spno	$08,$0f,$0000,$f0
	spno	$28,$0f,$0000,$f0

wfallsp13:
; FALL_TOP         Hsize 032 Vsize 008
	dc.b	$00,$08

	spno	$80,$0c,$0010,$f0
; wfall            Hsize 032 Vsize 032
	spno	$88,$0f,$0000,$f0
	spno	$a8,$0f,$0000,$f0
	spno	$c8,$0f,$0000,$f0
	spno	$e8,$0f,$0000,$f0
	spno	$08,$0f,$0000,$f0
	spno	$28,$0f,$0000,$f0
	spno	$48,$0d,$002d,$f0

wfallsp14:
; FALL_TOP         Hsize 032 Vsize 008
	dc.b	$00,$08

	spno	$80,$0c,$0010,$f0
; wfall            Hsize 032 Vsize 032
	spno	$88,$0f,$0000,$f0
	spno	$a8,$0f,$0000,$f0
	spno	$c8,$0f,$0000,$f0
	spno	$e8,$0f,$0000,$f0
	spno	$08,$0f,$0000,$f0
	spno	$28,$0f,$0000,$f0
	spno	$48,$0f,$0000,$f0

wfallsp15:
; FALL_TOP         Hsize 032 Vsize 008
	dc.b	$00,$09

	spno	$80,$0c,$0010,$f0
; wfall            Hsize 032 Vsize 032
	spno	$88,$0f,$0000,$f0
	spno	$a8,$0f,$0000,$f0
	spno	$c8,$0f,$0000,$f0
	spno	$e8,$0f,$0000,$f0
	spno	$08,$0f,$0000,$f0
	spno	$28,$0f,$0000,$f0
	spno	$48,$0f,$0000,$f0
	spno	$68,$0d,$002d,$f0

wfallsp16:
	ifnz	0
; FALL_TOP         Hsize 032 Vsize 008
	dc.b	$00,$09

	spno	$80,$0c,$0010,$f0
; wfall            Hsize 032 Vsize 032
	spno	$88,$0f,$0000,$f0
	spno	$a8,$0f,$0000,$f0
	spno	$c8,$0f,$0000,$f0
	spno	$e8,$0f,$0000,$f0
	spno	$08,$0f,$0000,$f0
	spno	$28,$0f,$0000,$f0
	spno	$48,$0f,$0000,$f0
	spno	$68,$0f,$0000,$f0
	endif
wfallsp17:
	ifnz	0
; FALL_TOP         Hsize 032 Vsize 008
	dc.b	$00,$0a

	spno	$80,$0c,$0010,$f0
; wfall            Hsize 032 Vsize 032
	spno	$88,$0f,$0000,$f0
	spno	$a8,$0f,$0000,$f0
	spno	$c8,$0f,$0000,$f0
	spno	$e8,$0f,$0000,$f0
	spno	$08,$0f,$0000,$f0
	spno	$28,$0f,$0000,$f0
	spno	$48,$0f,$0000,$f0
	spno	$68,$0d,$002d,$f0
	spno	$78,$0f,$0000,$f0
	endif
wfallsp18:
; SLSH             Hsize 024 Vsize 024
	dc.b	$00,$02

	spno	$f0,$0a,$0018,$e8
	spno	$f0,$0a,$0818,$00



wfallsp20:
; wfall            Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$e0,$0d,$002d,$f0

wfallsp21:
; wfall            Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$e0,$0f,$0000,$f0

wfallsp22:
; wfall            Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$e0,$0f,$0000,$f0
	spno	$00,$0d,$002d,$f0

wfallsp23:
; wfall            Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$e0,$0f,$0000,$f0
	spno	$00,$0f,$0000,$f0

wfallsp24:
; wfall            Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$e0,$0f,$0000,$f0
	spno	$00,$0f,$0000,$f0
	spno	$20,$0d,$002d,$f0

wfallsp25:
; wfall            Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$e0,$0f,$0000,$f0
	spno	$00,$0f,$0000,$f0
	spno	$20,$0f,$0000,$f0

wfallsp26:
; wfall            Hsize 032 Vsize 032
	dc.b	$00,$04

	spno	$e0,$0f,$0000,$f0
	spno	$00,$0f,$0000,$f0
	spno	$20,$0f,$0000,$f0
	spno	$40,$0d,$002d,$f0

wfallsp27:
; wfall            Hsize 032 Vsize 032
	dc.b	$00,$04

	spno	$e0,$0f,$0000,$f0
	spno	$00,$0f,$0000,$f0
	spno	$20,$0f,$0000,$f0
	spno	$40,$0f,$0000,$f0


	ifnz	0
wfallsp00:
; F1               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0000,$f0

wfallsp01:
; TOP              Hsize 032 Vsize 008
	dc.b	$00,$01

	spno	$fc,$0c,$0010,$f0

wfallsp02:
; END              Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0014,$f8

wfallsp03:
; SLSH             Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$0018,$f4

wfallsp04:
; SIDFAL           Hsize 024 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0b,$0021,$f4

	endif
;------------------------------------------------------------------------------

frameout_:			;@@@
	jmp	frameout	;@@@

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
