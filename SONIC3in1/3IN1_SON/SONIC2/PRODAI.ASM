;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	prodai,prodaipat
	xref	frameout,frameoutchk,dualmodesub
	xref	actionsub,soundset,sinset
	xref	ridechksub

prodaitimer	equ	$30
prodaitimer_m	equ	$32
prodaiflag	equ	$34
prodaistarttim	equ	$36
prodaiand	equ	$38
prodaiyposi_m	equ	$3a
prodaidir	equ	$3c
prodaidir2	equ	$3d
prodaicnt	equ	$3e
prodaicnt_m	equ	$3f

*	globals	on
;------------------------------------------------------------------------------
prodai:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	prodai_move_tbl(pc,d0.w),d1
	jmp	prodai_move_tbl(pc,d1.w)
prodai_move_tbl:
	dc.w	prodaiinit-prodai_move_tbl
	dc.w	prodaimove-prodai_move_tbl
prodaiinit:
*	move.b	#$70,userflag(a0)

	addq.b	#word,r_no0(a0)
	move.l	#prodaipat,patbase(a0)
	move.w	#$e418,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	move.w	yposi(a0),d0
	subi.w	#$10,d0
	move.w	d0,prodaiyposi_m(a0)

	moveq	#0,d0
	move.b	userflag(a0),d0
	andi.w	#$f0,d0
	addi.w	#$10,d0
	move.w	d0,d1
	subq.w	#1,d0
	move.w	d0,prodaitimer(a0)
	move.w	d0,prodaitimer_m(a0)
*0   1   2   3   4   5   6   7    8 .... 15
*128 256 384 512 640 768 869 1024   .... 2048
	moveq	#0,d0
	move.b	userflag(a0),d0
	andi.w	#$0f,d0
	move.b	d0,prodaicnt(a0)
	move.b	d0,prodaicnt_m(a0)
prodaimove:
	move.b	prodaidir(a0),d0
	beq.b	?jump
	cmpi.b	#$80,d0
	bne.b	?jump2
*top
	move.b	prodaidir2(a0),d1
	bne.b	?jump0
	subq.b	#1,prodaicnt(a0)
	bpl.b	?jump0
	move.b	prodaicnt_m(a0),prodaicnt(a0)
	bra.b	?jump2
?jump0:
	addq.b	#1,prodaidir2(a0)
	move.b	d1,d0
	jsr	sinset	;@@@	bsr.w	sinset
	addi.w	#$0008,d0
	asr.w	#6,d0
	subi.w	#$10,d0
	add.w	prodaiyposi_m(a0),d0
	move.w	d0,yposi(a0)
	bra.b	?jump4
?jump:
*bottom
	move.w	systemtimer+2,d1
	andi.w	#$3ff,d1
	bne.b	?jump3
	move.b	#1,prodaidir2(a0)
?jump2:
	addq.b	#1,prodaidir(a0)
?jump3:
	jsr	sinset	;@@@	bsr.w	sinset
	addi.w	#$0008,d1
	asr.w	#4,d1
	add.w	prodaiyposi_m(a0),d1
	move.w	d1,yposi(a0)
?jump4:
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	moveq	#08+1,d3
	move.w	xposi(a0),d4
	bsr.w	ridechksub
	jmp	frameoutchk	;@@@	bra.w	frameoutchk

;------------------------------------------------------------------------------
prodaipat:
	dc.w	prodaisp0-prodaipat
prodaisp0:
; DAI1             Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0000,$f0

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
