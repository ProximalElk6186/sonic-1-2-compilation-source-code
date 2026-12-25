;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

CAGEPAT		equ	64
*** yama ************************************************************************
	xdef	billbombpat
*********************************************************************************

	xdef	billbomb,boss_ysub,bosschkhit,speedset_m,bosspatchg
	xdef	bossbomb

	xref	soundset,frameout,actionsub,dualmodesub,sinset,scoreup
	xref	actwkchk,random,divdevset

********************************************************************************
********************************************************************************
boss1_flag	equ	$14		;1
boss_direc	equ	$1a		;1
r_no1_ms	equ	$26		;1
bflag2		equ	$2c		;1
colicnt_ms	equ	$32		;1
variable1	equ	$38		;1
variable2	equ	$3e		;1


billbomb
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	billbomb_tbl(pc,d0.w),d1
	jmp	billbomb_tbl(pc,d1.w)
billbomb_tbl:
	dc.w	billbombinit-billbomb_tbl
	dc.w	billbombmove-billbomb_tbl
billbombinit:
	addq.b	#word,r_no0(a0)
	move.l	#billbombpat,patbase(a0)
	move.w	#$8580,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#0,sprpri(a0)
	move.b	#0,colino(a0)
	move.b	#$18/2,sprhsize(a0)
	move.b	#8-1,pattim(a0)
	move.b	#0,patno(a0)
	move.w	#$c4,d0
	jmp	soundset
	rts

billbombmove:
	subq.b	#1,pattim(a0)
	bpl.b	?jump
	move.b	#8-1,pattim(a0)
	addq.b	#1,patno(a0)
	cmpi.b	#7,patno(a0)
	beq.w	frameout_	;@@@	beq.w	frameout
?jump:
	jmp	actionsub	;@@@	bra.w	actionsub
frameout_:			;@@@
	jmp	frameout	;@@@
billbombpat:
	dc.w	bossbmsp00-billbombpat
	dc.w	bossbmsp01-billbombpat
	dc.w	bossbmsp02-billbombpat
	dc.w	bossbmsp03-billbombpat
	dc.w	bossbmsp04-billbombpat
	dc.w	bossbmsp05-billbombpat
	dc.w	bossbmsp06-billbombpat
;
;	Map table
;
bossbmsp00:
; 1                Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0000,$f8

bossbmsp01:
; 2                Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0004,$f0

bossbmsp02:
; 3                Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0014,$f0

bossbmsp03:
; 4                Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0024,$f0

bossbmsp04:
; 5                Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0034,$f0

bossbmsp05:
; 6                Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0044,$f0

bossbmsp06:
; 7                Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0054,$f0


********************************************************************************
********************************************************************************

boss_ysub:	;
	move.b	boss_direc(a0),d0	
	jsr	sinset			
	asr.w	#6,d0			
	add.w	byposi_m,d0		
	move.w	d0,yposi(a0)		
	move.w	bxposi_m,xposi(a0)	
	addq.b	#2,boss_direc(a0)	
bosschkhit:	;
	cmpi.b	#word*4,r_no1_ms(a0)	
	bcc.b	?jump2
	tst.b	colicnt_ms(a0)
	beq.s	?die
	tst.b	colino(a0)		
	bne.b	?jump2
	tst.b	boss1_flag(a0)		
	bne.b	?jump

	move.b	#32,boss1_flag(a0)	
	move.w	#$ac,d0			
	jsr	soundset
?jump:					
	lea	colorwk+$11*2,a1	
	moveq	#0,d0			
	tst.w	(a1)
	bne.b	?jump1
	move.w	#$eee,d0		
?jump1:
	move.w	d0,(a1)			
	subq.b	#1,boss1_flag(a0)
	bne.b	?jump2
	move.b	#$0f,colino(a0)		
?jump2:
	rts
?die:		
	moveq	#1000/10,d0
	jsr	scoreup	;@@@	bsr.w	scoreup
	move.w	#60*3-1,btimer_ms	
	move.b	#word*4,r_no1_ms(a0)	
	moveq	#CAGEPAT,d0		; cage pattern
	jsr	divdevset	;@@@	bsr	divdevset		; unpack cage charactor
	rts
********************************************************************************
********************************************************************************

speedset_m:	;xposi_m & yposi_m 
	move.l	bxposi_m,d2
	move.l	byposi_m,d3
	move.w	bxspeed_m,d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d2
	move.w	byspeed_m,d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d3
	move.l	d2,bxposi_m
	move.l	d3,byposi_m
	rts

********************************************************************************
********************************************************************************
bosspatchg:
	moveq	#0,d6
	move.l	a1,a4
	lea	bossanimbuffer,a2
	lea	patno_ms(a0),a3
	tst.b	(a3)			; if patno_ms = 0, nothing to display
	bne.s	?here
	addq	#2,a2
	bra.s	?skip
?here
	bsr	?loop
?skip
	moveq	#0,d6
	move.b	manysprcnt(a0),d6
	subq	#1,d6
	bmi.s	?out
;;;;	lea	bossanimbuffer,a2
	lea	sprpositbl+5(a0),a3
?loop
	move.l	a4,a1
	moveq	#0,d0
	moveq	#0,d1
	moveq	#0,d2
	moveq	#0,d4
	move.b	(a2)+,d0		; last mstno / mstno
	move.b	d0,d1
	lsr.b	#4,d1			; d1 = last
	and.b	#$0f,d0			; d0 = current
	move.b	d0,d2
	cmp.b	d0,d1
	beq.s	?jump0
	st	d4
?jump0
	move.b	d0,d5
	lsl.b	#4,d5
	or.b	d0,d5			; d5 = last mstno / mstno

	move.b	(a2)+,d0		; counter / timer
	move.b	d0,d1			; d1 = counter
	lsr.b	#4,d1
	tst.b	d4
	beq.s	?cc
	moveq	#0,d0
	moveq	#0,d1
?cc	and.b	#$f,d0			; d0 = timer
	sub.b	#1,d0	
	bpl.s	?end
	add.w	d2,d2			; d2 = mstno
	adda.w	(a1,d2.w),a1
	move.b	(a1),d0			; timer
	move.b	1(a1,d1.w),d2
	bmi.s	?sub
?send	
	and.b	#$7f,d2
	move.b	d2,(a3)
?send2
	add.b	#1,d1
?end
	lsl.b	#4,d1
	or.b	d1,d0
	move.b	d0,-1(a2)		; counter/ timer
	move.b	d5,-2(a2)		; last mstno/ mstno
	add.w	#6,a3
	dbra	d6,?loop
?out
	rts

?sub	addq.b	#1,d2
	bne.s	?sub2
	move.b	#0,d1		; counter
	move.b	1(a1),d2	; patno
	bra.s	?send
?sub2:
	addq.b	#1,d2
	bne.b	?sub3
;-2 add 1 to routine
	add.b	#word,r_no1_ms(a0)	; set the routine number
	rts
?sub3
	addq.b	#1,d2
	bne.b	?sub4
;-3 change mstno to next number in list
	and.b	#$f0,d5
	or.b	2(a1,d1.w),d5
	bra.s	?end
?sub4
	addq.b	#1,d2
	bne.b	?sub5
;-4 loop back to next number in list (not to beginning)
	moveq	#0,d3
	move.b	2(a1,d1.w),d1		; counter
	move.b	1(a1,d1.w),d2		; patno
	bra.s	?send
?sub5
	rts
********************************************************************************
********************************************************************************
bossbomb:	
	move.b	systemtimer+3,d0	
	andi.b	#7,d0			
	bne.b	?jump
	jsr	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#billbomb_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	jsr	random
	move.w	d0,d1
	moveq	#0,d1
	move.b	d0,d1
	lsr.b	#2,d1
	subi.w	#$40/2,d1
	add.w	d1,xposi(a1)
	lsr.w	#8,d0
	lsr.b	#2,d0
	subi.w	#$40/2,d0
	add.w	d0,yposi(a1)
?worknai:
?jump:	
	rts
