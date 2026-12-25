	list off
	include	equ.lib
	include macro.lib
	list on

	.extern	logo,adva,game,spgame,continue,ending,enddemo
	.extern	vdpinit,v_int,h_int,ioinit,soundinit
	.public stack,start

;;;cs_endadr	equ	$1a4	;@@@
;;;cs_dataadr	equ	$18e
;;;cs_startadr	equ	$200

error		equ	$200	;@@@
nouse_int	equ	$200
trap		equ	$200
;-------------------------------------------------------
;	vector ( manual p97 )
;-------------------------------------------------------

	dc.l	stack,start
*	blkl	23,error		;blkl = assembler's macro (size,value)
	dc.l	buserr_pro,adderr_pro,illins_pro,zerdiv_pro,chkins_pro
	dc.l	trpins_pro,privio_pro,trace_pro,line10_pro,line11_pro
	blkl	13,error_pro

	dc.l	nouse_int,nouse_int,nouse_int,h_int,nouse_int,v_int,nouse_int
	blkl	16,trap
	blkl	16,error
;------------------------------------------------------------------------------
	dc.b	'SEGA MEGA DRIVE '	;100
	dc.b	'(C)SEGA 1991.APR'	;110
	dc.b	'SONIC THE       '	;120
	dc.b	'        HEDGEHOG'	;130
	dc.b	'                '	;140
	dc.b	'SONIC THE       '	;150
	dc.b	'        HEDGEHOG'	;160
	dc.b	'                '	;170
	dc.b	'GM 00001009-00',$26,$4a	;180 good number & check sum
*	dc.b	'GM 00004049-00',$00,$00	;180 good number & check sum
	dc.b	'J               '		;190 controller
	dc.l	$00000000,$0007ffff,$00ff0000,$00ffffff		;1a0
	blkb	$40,' '				;1b0 - 1ef memo
	dc.b	'JUE             '	;1f0
;------------------------------------------------------------------------------
;;;error:		;@@@
;;;nouse_int:
;;;trap:
;;;	nop
;;;	nop
;;;	bra	error
;------------------------------------------------------------------------------
start:
	include	icd_blk4.prg

VECTOR_PR_ID	EQU	$1000000-4-6-6-6-6	; SELECTOR\EQU.ASS
		CMP.L	#"SEGA",(VECTOR_PR_ID)	;@@@ Å©ïœçX ; power on check cntl_A,cntl_B
		BEQ	resetinit		; reset hot_start
		MOVE.L	#"SEGA",(VECTOR_PR_ID)	;@@@ Å©ïœçX

;;;	btst.b	#6,cont_c		; control register c reset check
;;;	beq.b	startinit
;;;	cmpi.l	#'init',resetflg
;;;	beq.w	resetinit
startinit:			;power_on initial
;;;	movea.l	#cs_startadr,a0	;@@@
;;;	movea.l	#cs_endadr,a1
;;;	move.l	(a1),d0
;;;	moveq	#0,d1
;;;?loop0:
;;;	add.w	(a0)+,d1
;;;	cmp.l	a0,d0
;;;	bcc.b	?loop0
;;;	movea.l	#cs_dataadr,a1
;;;	cmp.w	(a1),d1
;;;	bne.w	cs_error
*	nop
*	nop

	lea	ramfe,a6		;first page ram clear
	moveq	#0,d7
	move.w	#($200-$20)/4-1,d6	;@@@	move.w	#$200/4-1,d6
?loop:
	move.l	d7,(a6)+
	dbra	d6,?loop
					;first page ram set
	move.b	vdpstatus,d0		; vdp status (version no,etc..)
	andi.b	#%11000000,d0		; (Jp or Us,NTSC or PAL)
	move.b	d0,mdstatus		; mega drive status

;;;	move.l	#'init',resetflg
resetinit:			;reset initial
	lea	$ff0000,a6		;left ram clear
	moveq	#0,d7
	move.w	#($10000-$200)/4-1,d6
?loop:
	move.l	d7,(a6)+
	dbra	d6,?loop

	bsr.w	vdpinit			;vdp register initial
	bsr.w	soundinit		;sound initial
	bsr.w	ioinit			;io port initial

	move.b	#logomd,gmmode
mainloop:
	move.b	gmmode,d0
	and.w	#0000000000011100b,d0
	jsr	gmtbl(pc,d0.w)
	bra.b	mainloop
gmtbl:
	bra.w	logo
	bra.w	adva
*	bra.w	demo
	bra.w	game
	bra.w	game
	bra.w	spgame
	bra.w	continue
	bra.w	ending
	bra.w	enddemo
demo:
	rts
;------------------------------------------------------------------------------
;;;;-------------------------------------------------------
;;;;	check_sum error		@@@
;;;;-------------------------------------------------------
;;;cs_error:
;;;	bsr.w	vdpinit			;vdp register initial
;;;	scram	0
;;;	moveq	#64-1,d7
;;;?loop0:
;;;	move.w	#$00e,vdp_data
;;;	dbra	d7,?loop0
;;;?loop1:
;;;	bra.b	?loop1
;;;
	include	mdice.asm
;;;
;;;	end
