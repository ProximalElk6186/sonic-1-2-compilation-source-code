;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xref	logo,adva,game,spgame,continue,result,select,ending,enddemo
	xref	option,rdselect
	xref	vdpinit,v_int,h_int,ioinit,soundinit
	xdef	start

cs_endadr	equ	$1a4
cs_dataadr	equ	$18e
cs_startadr	equ	$200

; Hardware exceptions
SCSITrap	equ	$208008
SCSIExcept	equ	$20800C

;-------------------------------------------------------
;	vector ( manual p97 )
;-------------------------------------------------------

	dc.l	stack,start
	dc.l	$02<<24+SCSIExcept
	dc.l	$03<<24+SCSIExcept
	dc.l	$04<<24+SCSIExcept
	dc.l	$05<<24+SCSIExcept
	dc.l	$06<<24+SCSIExcept
	dc.l	$07<<24+SCSIExcept
	dc.l	$08<<24+SCSIExcept
	dc.l	$09<<24+SCSIExcept
*	blkl	23,error		;blkl = assembler's macro (size,value)
*	dc.l	buserr_pro,adderr_pro,illins_pro,zerdiv_pro,chkins_pro
*	dc.l	trpins_pro,privio_pro,trace_pro,line10_pro,line11_pro
*	blkl	13,error_pro
*	dc.l	error_pro,error_pro,error_pro,error_pro,error_pro,error_pro,error_pro
*	dc.l	error_pro,error_pro,error_pro,error_pro,error_pro,error_pro
;	dc.l	error,error,error,error,error,error,error,error
	dc.l	error,error
	dc.l	error,error,error,error,error,error,error,error,error,error
	dc.l	error,error,error

	dc.l	nouse_int,nouse_int,nouse_int,h_int,nouse_int,v_int,nouse_int
*	blkl	16,trap
	dc.l	$20<<24+SCSITrap
	dc.l	trap,trap,trap,trap,trap,trap,trap
	dc.l	trap,trap,trap,trap,trap,trap,trap,trap
*	blkl	16,error
	dc.l	error,error,error,error,error,error,error,error
	dc.l	error,error,error,error,error,error,error,error
;------------------------------------------------------------------------------
	dc.b	'SEGA GENESIS    '	;100
	dc.b	'(C)SEGA 1992.SEP'	;110
	dc.b	'SONIC THE       '	;120
	dc.b	'      HEDGEHOG 2'	;130
	dc.b	'                '	;140
	dc.b	'SONIC THE       '	;150
	dc.b	'      HEDGEHOG 2'	;160
	dc.b	'                '	;170
	dc.b	'GM 00001051-02',$8c,$3e	;180 good number & check sum
	dc.b	'J               '		;190 controller
	dc.l	$00000000,$000fffff,$00ff0000,$00ffffff		;1a0
*	blkb	$40,' '				;1b0 - 1ef memo
	dc.b	'                '	;1b0 memo
	dc.b	'                '	;1c0
	dc.b	'                '	;1d0
	dc.b	'                '	;1e0
	dc.b	'JUE             '	;1f0
;------------------------------------------------------------------------------
error:
nouse_int:
trap:
	nop
	nop
	bra	error
;------------------------------------------------------------------------------
start:
	lea	stack,a7

	ifne	0
	lea	$ff0000,a0
	move.w	#$8000/2-1,d1
	moveq	#0,d0
.loop:
	move.w	(a0),d0
	andi.w	#$3ff,d0
	cmpi.w	#294,d0
	bcs.s	.jump
	cmpi.w	#700,d0
	bcc.s	.jump
	addi.w	#10,(a0)
.jump:
	addq.w	#2,a0
	dbra	d1,.loop
.jump2:
	nop
	nop
	nop
	jmp	.jump2
	endc

	ifne	0
	lea	$ff0000,a0
	lea	$fe0000,a1
	move.w	#$800*4-1,d1
	moveq	#0,d0
.loop:
	move.b	(a0)+,d0
	move.w	d0,(a1)+
	dbra	d1,.loop
	move.w	#$4000-$800*4*2-1,d1
.loop2:
	clr.w	(a1)+
	dbra	d1,.loop2
.jump:
	nop
	nop
	nop
	jmp	.jump
	endc

	include	"icd_blk4.prg"		; bill uncommented
dmacheckloop:
	move.w	vdp_cmd,d1
	btst.l	#1,d1
	bne.s	dmacheckloop

	btst.b	#6,cont_c		; control register c reset check
	beq.s	startinit
	cmpi.l	#'init',resetflg
	beq.w	resetinit
startinit:			;power_on initial
	movea.l	#cs_startadr,a0
	movea.l	#cs_endadr,a1
	move.l	(a1),d0
	moveq	#0,d1
.loop0:
	add.w	(a0)+,d1
	cmp.l	a0,d0
;	bcc.s	.loop0
	nop
	nop
	movea.l	#cs_dataadr,a1
	cmp.w	(a1),d1
;	bne.w	cs_error
	nop
	nop

	lea	ramfe,a6		;first page ram clear
	moveq	#0,d7
	move.w	#$200/4-1,d6
.loop:
	move.l	d7,(a6)+
	dbra	d6,.loop
					;first page ram set
	move.b	vdpstatus,d0		; vdp status (version no,etc..)
	andi.b	#%11000000,d0		; (Jp or Us,NTSC or PAL)
	move.b	d0,mdstatus		; mega drive status

	move.l	#'init',resetflg
resetinit:			;reset initial
	lea	$ff0000,a6		;left ram clear
	moveq	#0,d7
	move.w	#($10000-$200)/4-1,d6
.loop:
	move.l	d7,(a6)+
	dbra	d6,.loop

	bsr.w	vdpinit			;vdp register initial
	bsr.w	soundinit		;sound initial
	bsr.w	ioinit			;io port initial

	move.b	#logomd,gmmode
*	move.b	#advamd,gmmode
mainloop:
	move.b	gmmode,d0
	and.w	#%0000000000111100,d0
	jsr	gmtbl(pc,d0.w)
	bra.s	mainloop
	opt	os-
gmtbl:
	bra.w	logo
	bra.w	adva
	bra.w	game
	bra.w	game
	bra.w	spgame
	bra.w	continue
	bra.w	result
	bra.w	select_
	bra.w	ending_
	bra.w	option_
	bra.w	rdselect_
*	bra.w	enddemo
	opt	os+

select_:
	jmp	select
ending_:
	jmp	ending
option_:
	jmp	option
rdselect_:
	jmp	rdselect
;------------------------------------------------------------------------------
;-------------------------------------------------------
;	check_sum error
;-------------------------------------------------------
cs_error:
	move.l	d1,-(sp)
	bsr.w	vdpinit			;vdp register initial
	move.l	(sp)+,d1
	scram	0
	moveq	#64-1,d7
.loop0:
	move.w	#$00e,vdp_data
	dbra	d7,.loop0
.loop1:
	bra.s	.loop1

*	include	"mdice.asm"

;------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
	end
