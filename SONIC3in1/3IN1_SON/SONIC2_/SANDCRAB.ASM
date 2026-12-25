;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	sandcrab,sandcrabpat

	xref	patchg,frameoutchk,actwkchk

timer	equ	$2a

*	The userflag contains a value in frames to wait before the
* 	process actually begins.

sandcrab:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	sandcrab_move_tbl(pc,d0.w),d1
		jmp	sandcrab_move_tbl(pc,d1.w)
sandcrab_move_tbl:
		dc.w	sandcrabinit-sandcrab_move_tbl
		dc.w	sandcrabdirt-sandcrab_move_tbl
		dc.w	sandcrabmove-sandcrab_move_tbl
sandcrabinit:
	sub.b	#1,userflag(a0)
	bpl.w	.done
;    The dirt
	move.l	#sandcrabpat,patbase(a0)		; our pattern base 
	move.w	#$0347,sproffset(a0)		; what palette/where in the vdp we are
	ori.b	#af_scra,actflg(a0)		; in scroll a ????
	move.b	#4,sprpri(a0)			; our priority
	move.b	#$20/2,sprhsize(a0)		; change	********
	move.b	#16,sprvs(a0)
	move.b	#8,sprhs(a0)
	addq.b	#word,r_no0(a0)

;    The crab
	bsr	actwkchk
	bne.s	.done
	move.b	#sandcrab_act,actno(a1)
	move.b	#word*2,r_no0(a1)
	move.l	#sandcrabpat,patbase(a1)		; our pattern base 
	move.w	#$0347,sproffset(a1)		; what palette/where in the vdp we are
	move.b	#4,sprpri(a1)			; our priority
	move.b	#10,colino(a0)			; change ?	********
	move.b	#$20/2,sprhsize(a1)		; change	********
	move.b	cddat(a0),cddat(a1)
	move.b	actflg(a0),actflg(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	sub.w	#8,yposi(a1)
	move.w	#114,timer(a1)
	move.w	playerwk+xposi,d0
	sub.w	xposi(a1),d0
	bmi.s	.done
	bset	#cd_left,cddat(a1)
	bset	#af_lrrev,actflg(a1)
.done
	rts

sandcrabdirt:
	lea	sandcrabchg,a1
	bsr	patchg
	bra	frameoutchk

sandcrabmove:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	sandcrabmove_tbl(pc,d0.w),d1
	jmp	sandcrabmove_tbl(pc,d1.w)
sandcrabmove_tbl:
	dc.w	sandcrabwait-sandcrabmove_tbl
	dc.w	sandcrabrise-sandcrabmove_tbl
	dc.w	sandcrablook-sandcrabmove_tbl

sandcrabwait:
	sub.w	#1,timer(a0)
	bne	.done
	addq.b	#word,r_no1(a0)
	move.b	#1,mstno(a0)
	move.w	#32,timer(a0)
.done
	rts

sandcrabrise:
	sub.w	#1,timer(a0)
	bmi.s	.done
.join
	lea	sandcrabchg,a1
	bsr	patchg
	bra	frameoutchk
.done
	addq.b	#word,r_no1(a0)
	bra.s	.join

sandcrablook:
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	bmi.s	.clear
	bset	#cd_left,cddat(a0)
	bset	#af_lrrev,actflg(a0)
	bra.s	.join
.clear
	bclr	#cd_left,cddat(a0)
	bclr	#af_lrrev,actflg(a0)
.join
	move.b	#2,mstno(a0)
	move.w	yposi(a0),d0
	sub.w	playerwk+yposi,d0
	cmp.w	#30,d0
	blt.s	.cnt
	add.b	#1,mstno(a0)
.cnt
	lea	sandcrabchg,a1
	bsr	patchg
	bra	frameoutchk

sandcrabchg:
	dc.w	sandcrabchg0-sandcrabchg
	dc.w	sandcrabchg1-sandcrabchg
	dc.w	sandcrabchg2-sandcrabchg
	dc.w	sandcrabchg3-sandcrabchg

sandcrabchg0:
	dc.b	6-1
	dc.b	0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,2
	dc.b	3,-2,1

sandcrabchg1:
	dc.b	8-1
	dc.b	4,5,6,7,-3,2

sandcrabchg2:
	dc.b	16-1
	dc.b	7,-1

sandcrabchg3:
	dc.b	16-1
	dc.b	8,-1

	even

sandcrabpat:
	dc.w	sandcrabsp0-sandcrabpat
	dc.w	sandcrabsp1-sandcrabpat
	dc.w	sandcrabsp2-sandcrabpat
	dc.w	sandcrabsp3-sandcrabpat
	dc.w	sandcrabsp4-sandcrabpat
	dc.w	sandcrabsp5-sandcrabpat
	dc.w	sandcrabsp6-sandcrabpat
	dc.w	sandcrabsp7-sandcrabpat
	dc.w	sandcrabsp8-sandcrabpat
;
;	Map table
;
sandcrabsp0:
	dc.b	$00,$01				; dirt 0
	spno	$f8,$01,$0000,$fc

sandcrabsp1:
	dc.b	$00,$01				; dirt 1
	spno	$f8,$05,$0002,$f8

sandcrabsp2:
	dc.b	$00,$03
	spno	$f8,$05,$0002,$f4
	spno	$f8,$05,$0002,$fc
	spno	$f5,$01,$0000,$fc

sandcrabsp3:
	dc.b	$00,$03
	spno	$f8,$05,$0002,$f0
	spno	$f8,$05,$0002,$00
	spno	$f7,$05,$0002,$f8

sandcrabsp4:
	dc.b	$00,$01
	spno	$08,$04,$0006,$fc
sandcrabsp5:
	dc.b	$00,$03
	spno	$00,$04,$0006,$fc
	spno	$08,$0c,$0008,$ec
	spno	$08,$00,$000c,$0c
sandcrabsp6:
	dc.b	$00,$05
	spno	$f8,$04,$0006,$fc
	spno	$00,$0c,$0008,$ec
	spno	$00,$00,$000c,$0c
	spno	$08,$0c,$000d,$ec
	spno	$08,$00,$0011,$0c
sandcrabsp7:
	dc.b	$00,$07		
	spno	$f0,$04,$0006,$fc
	spno	$f8,$0c,$0008,$ec
	spno	$f8,$00,$000c,$0c
	spno	$00,$0c,$000d,$ec
	spno	$00,$00,$0011,$0c
	spno	$08,$0c,$0012,$ec
	spno	$08,$00,$0016,$0c

sandcrabsp8:
	dc.b	$00,$02
	spno	$f0,$0f,$0017,$ec
	spno	$f8,$02,$0027,$0c

 IFNE 0
sandcrabsp2:
; CRAB.1           Hsize 040 Vsize 032
	dc.b	$00,$07

	spno	$f0,$04,$0006,$fc
	spno	$f8,$0c,$0008,$ec
	spno	$f8,$00,$000c,$0c
	spno	$00,$0c,$000d,$ec
	spno	$00,$00,$0011,$0c
	spno	$08,$0c,$0012,$ec
	spno	$08,$00,$0016,$0c

sandcrabsp3:
; CRAB.2           Hsize 040 Vsize 032
	dc.b	$00,$02

	spno	$f0,$0f,$0017,$ec
	spno	$f8,$02,$0027,$0c
 ENDC


