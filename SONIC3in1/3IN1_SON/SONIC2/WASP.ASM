;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	wasp,wasppat,waspchg

	xref	patchg,frameoutchkd,actwkchk2,frameout
	xref	speedset2,dualmodesub,dualmodesub2

parent		equ 	$2a	;4: the one who birthed me
counter		equ	$2e	;2: the # of pixels to move
timer		equ	$30	;2: a timer
shootflag	equ	$32	;1: flag for shooting
timer2		equ	$34

wasp:
*	bra.w	frameout
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	wasp_move_tbl(pc,d0.w),d1
		jmp	wasp_move_tbl(pc,d1.w)
wasp_move_tbl:
		dc.w	waspinit-wasp_move_tbl
		dc.w	waspmove-wasp_move_tbl
		dc.w	waspafterb-wasp_move_tbl
		dc.w	waspshot-wasp_move_tbl

waspshot:
	jsr	speedset2	;@@@	bsr	speedset2
	lea	waspchg,a1			
	jsr	patchg	;@@@	bsr.w	patchg
	jmp	frameoutchkd	;@@@	bra	frameoutchkd

waspafterb:
	move.l	parent(a0),a1
	tst.b	(a1)
	beq.w	frameout_	;@@@	beq.w	frameout
	tst.w	timer(a1)
	bmi.s	?cnt
	rts
?cnt
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	move.b	cddat(a1),cddat(a0)
	move.b	actflg(a1),actflg(a0)

	lea	waspchg,a1			
	jsr	patchg	;@@@	bsr.w	patchg
	jmp	frameoutchkd	;@@@	bra	frameoutchkd
	

waspinit:
	move.l	#wasppat,patbase(a0)		; our pattern base 
	move.w	#$03d2,sproffset(a0)		; what palette/where in the vdp we are
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)		; in scroll a ????
	move.b	#10,colino(a0)			; change ?	********
	move.b	#4,sprpri(a0)			; our priority
	move.b	#$20/2,sprhsize(a0)		; change	********
	move.b	#16,sprvs(a0)
	move.b	#24,sprhs(a0)
	move.b	#3,sprpri(a0)
	addq.b	#word,r_no0(a0)

    ; The after burner
	jsr	actwkchk2	;@@@	bsr	actwkchk2
	bne.s	?done
	move.b	#wasp_act,actno(a1)
	move.b	#word*2,r_no0(a1)
	move.l	#wasppat,patbase(a1)		; our pattern base 
	move.w	#$03d2,sproffset(a1)		; what palette/where in the vdp we are
	jsr	dualmodesub2	;@@@	bsr.w	dualmodesub2
	move.b	#4,sprpri(a1)			; our priority
	move.b	#$20/2,sprhsize(a1)		; change	********
	move.b	cddat(a0),cddat(a1)
	move.b	actflg(a0),actflg(a1)
	move.b	#1,mstno(a1)
	move.l	a0,parent(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)

	move.w	#256,counter(a0)
	move.w	#-$100,xspeed(a0)
	btst	#af_lrrev,actflg(a0)
	beq.s	?done
	neg.w	xspeed(a0)

?done	
	rts



waspmove:	
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	waspmove_tbl(pc,d0.w),d1
	jsr	waspmove_tbl(pc,d1.w)

	lea	waspchg,a1			
	jsr	patchg	;@@@	bsr.w	patchg
	jmp	frameoutchkd	;@@@	bra	frameoutchkd


waspmove_tbl:
	dc.w	waspfly-waspmove_tbl
	dc.w	waspshoot-waspmove_tbl

waspfly:
	bsr	checkshoot
	subq.w	#1,timer(a0)
	move.w	timer(a0),d0
	cmp.w	#15,d0
	beq.s	?here2
	tst.w	d0
	bpl.s	?end
	subq.w	#1,counter(a0)
	bgt	speedset2_	;@@@	bgt	speedset2
?here
	move.w	#30,timer(a0)
?end
	rts
?here2
	sf	shootflag(a0)
	neg.w	xspeed(a0)
	bchg	#af_lrrev,actflg(a0)
	bchg	#cd_left,cddat(a0)
	move.w	#256,counter(a0)
	rts


checkshoot:
	tst.b	shootflag(a0)
	bne.w	?out
	move.w	xposi(a0),d0
*** yama ************************************************************************
*	sub.w	playerwk+xposi,d0
	lea	playerwk,a1
	btst	#0,systemtimer+3
	beq.b	?100
	lea	playerwk2,a1
?100:
	sub.w	xposi(a1),d0
*********************************************************************************
	move.w	d0,d1
	bpl.s	?cnt
	neg.w	d0
?cnt
	cmp.w	#40,d0
	blt.s	?out
	cmp.w	#48,d0
	bgt.s	?out
	tst.w	d1
	bpl.s	?toleft
	btst	#af_lrrev,actflg(a0)
	beq.s	?out
	bra.s	?sht
?toleft
	btst	#af_lrrev,actflg(a0)
	bne.s	?out
?sht
	st	shootflag(a0)
	addq.b	#word,r_no1(a0)
	move.b	#3,mstno(a0)
	move.w	#50,timer2(a0)
?out
	rts

waspshoot:
	move.w	timer2(a0),d0
	subq.w	#1,d0
	blt.s	?done
	move.w	d0,timer2(a0)
	cmp.w	#20,d0
	beq.s	?here
	rts
?done
	subq.b	#word,r_no1(a0)
	rts
?here
	jsr	actwkchk2
	bne.s	?out
	move.b	#wasp_act,actno(a1)
	move.b	#word*3,r_no0(a1)		; shot routine
	move.l	#wasppat,patbase(a1)		; our pattern base 
	move.w	#$03d2,sproffset(a1)		; what palette/where in the vdp we are
	jsr	dualmodesub2	;@@@	bsr.w	dualmodesub2
	move.b	#4,sprpri(a1)			; our priority
	move.b	#$80+24,colino(a1)
	move.b	#$20/2,sprhsize(a1)		; change	********
	move.b	cddat(a0),cddat(a1)
	move.b	actflg(a0),actflg(a1)
	move.b	#2,mstno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	add.w	#$18,yposi(a1)
	move.w	#$0d,d0
	move.w	#$180,yspeed(a1)
	move.w	#-$180,xspeed(a1)
	btst	#af_lrrev,actflg(a1)
	beq.s	?out
	neg.w	xspeed(a1)
	neg.w	d0
?out
	add.w	d0,xposi(a1)
	rts

waspchg:
	dc.w	waspchg00-waspchg
	dc.w	waspchg01-waspchg
	dc.w	waspchg02-waspchg	
	dc.w	waspchg03-waspchg

waspchg00:
	dc.b	16-1
	dc.b	00,-1

waspchg01:
	dc.b	3-1
	dc.b	03,04,-1

waspchg02:
	dc.b	4-1
	dc.b	05,06,-1

waspchg03:
	dc.b	10-1
	dc.b	01,01,01,01,01,-3,00
;;;	even

wasppat:
	dc.w	waspsp00-wasppat
	dc.w	waspsp01-wasppat
	dc.w	waspsp02-wasppat
	dc.w	waspsp03-wasppat
	dc.w	waspsp04-wasppat
	dc.w	waspsp05-wasppat
	dc.w	waspsp06-wasppat


waspsp00:
	dc.b	$00,$02
	spno	$f8,$09,$0000,$e8		; head
	spno	$f8,$09,$0006,$00		; tail1

waspsp01:
	dc.b	$00,$03
	spno	$f8,$09,$0000,$e8		; head
	spno	$f8,$05,$000c,$00		; tail2
	spno	$08,$05,$0010,$02		; tail3

 ; Not used						
waspsp02:
	dc.b	$00,$03			
	spno	$f8,$09,$0000,$e8		; head
	spno	$f8,$05,$000c,$00		; tail2
	spno	$08,$05,$0014,$02		; tail4
 ; End
waspsp03:
	dc.b	$00,$01				
	spno	$f0,$01,$0014,$04		; rocket 0

waspsp04:
	dc.b	$00,$01
	spno	$f0,$01,$0016,$04		; rocket 1

waspsp05:					
	dc.b	$00,$01
	spno	$f8,$01,$0018,$f4		; shot 0

waspsp06:
	dc.b	$00,$01				
	spno	$f8,$01,$001a,$f4		; shot 1


 IFNZ 0
	1st pass
;
;	Map table
;
waspsp00:
; HEAD             Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8,$09,$0000,$f4

waspsp01:
; TAIL?01          Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8,$09,$0006,$f4

waspsp02:
; TAIL?02          Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$000c,$f8

waspsp03:
; TAIL?03          Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0010,$f8

waspsp04:
; TAIL?04          Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0014,$f8

waspsp05:
; ROCKET?01        Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$0018,$fc

waspsp06:
; ROCKET?02        Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$001a,$fc

waspsp07:
; SHOT?01          Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$001c,$f8

waspsp08:
; SHOT?02          Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0020,$f8





;
;	Map table
;
waspsp0:
; HEAD             Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8,$09,$0000,$f4

waspsp1:
; TAIL?01          Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8,$09,$0006,$f4

waspsp2:
; TAIL?02          Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$000c,$f8

waspsp3:
; TAIL?03          Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0010,$f8

waspsp4:
; ROCKET?01        Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$0014,$fc

waspsp5:
; ROCKET?02        Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$0016,$fc

waspsp6:
; SHOT?1           Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$0018,$fc

waspsp7:
; SHOT?2           Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$001a,$fc


 ENDIF
frameout_:
	jmp	frameout
speedset2_:
	jmp	speedset2
