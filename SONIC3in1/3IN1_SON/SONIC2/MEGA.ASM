;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	mega,megapat
	xref	actionsub,frameoutchk,speedset2,patchg
	xref	soundsetf,actwkchk2,dualmodesub2

yposi_m		equ	$30
megatimer	equ	$32
yspeed_m	equ	$34
xspeed_add	equ	$36
xposi_m		equ	$38
xoffset		equ	$3a

;------------------------------------------------------------------------------
;
;	mega
;
mega:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	mega_move_tbl(pc,d0.w),d1
	jmp	mega_move_tbl(pc,d1.w)
mega_move_tbl:
	dc.w	megainit-mega_move_tbl
	dc.w	megawait-mega_move_tbl
	dc.w	megamove-mega_move_tbl
	dc.w	megawait-mega_move_tbl
	dc.w	megamove2-mega_move_tbl
megatbl:
;		0     1     2     3    
	dc.w	-$480,-$500,-$600,-$700
megainit:
	addq.b	#word,r_no0(a0)
*	moveq	#0,d0
*	move.b	userflag(a0),d0
*	add.w	d0,d0
*	move.w	megatbl(pc,d0.w),yspeed(a0)

	move.w	#-$480,yspeed(a0)

	moveq	#0,d1
	move.b	userflag(a0),d1
	move.b	d1,d0
	andi.b	#$0f,d1
	moveq	#word,d5
	andi.b	#$f0,d0
	beq.b	?jump0
	moveq	#word*3,d5
?jump0:
	move.b	cddat(a0),d4
	moveq	#0,d2
	movea.l	a0,a1
	bra.b	?jump
?loop:
	jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
?jump:
	move.b	actno(a0),actno(a1)
	move.b	d5,r_no0(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.l	#megapat,patbase(a1)
	move.w	#$643c,sproffset(a1)
	jsr	dualmodesub2	;@@@	bsr.w	dualmodesub2
	move.b	#af_scra,actflg(a1)
	move.b	#3,sprpri(a1)
	move.b	#$8b,colino(a1)
	move.w	xposi(a1),xposi_m(a1)
	move.w	yposi(a1),yposi_m(a1)
	move.w	yspeed(a0),yspeed(a1)
	move.w	yspeed(a1),yspeed_m(a1)
	move.b	#$10/2,sprhsize(a1)
	move.w	#$60,xoffset(a1)
	move.w	#$00b,xspeed_add(a1)
	andi.b	#1,d4
	beq.b	?jump2
	neg.w	xspeed_add(a1)
	neg.w	xoffset(a1)
?jump2:
	move.w	d2,megatimer(a1)
	addq.w	#3,d2
?worknai:
	dbra	d1,?loop
	rts
megawait:
	subq.w	#1,megatimer(a0)
	bpl.b	?jump
	addq.b	#word,r_no0(a0)
	move.w	#1*60-1,megatimer(a0)
	move.w	#$da,d0			;syupopo se
	jsr	soundsetf
?jump:
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
megamove:
	jsr	speedset2	;@@@	bsr.w	speedset2
	move.w	xspeed_add(a0),d0
	add.w	d0,xspeed(a0)
	addi.w	#$0018,yspeed(a0)
	bne.b	?jump
	neg.w	xspeed_add(a0)
?jump:
	move.w	yposi_m(a0),d0
	cmp.w	yposi(a0),d0
	bhi.b	?jump2
	move.w	yspeed_m(a0),yspeed(a0)
	clr.w	xspeed(a0)
	subq.b	#word,r_no0(a0)
?jump2:
	jmp	frameoutchk	;@@@	bra.w	frameoutchk

megamove2:
	jsr	speedset2	;@@@	bsr.w	speedset2
	addi.w	#$0018,yspeed(a0)
	bne.b	?jump
	move.w	xoffset(a0),d0
	add.w	xposi_m(a0),d0
	move.w	d0,xposi(a0)
*	neg.w	xoffset(a0)
?jump:
	cmpi.w	#$0180,yspeed(a0)
	bne.b	?jump1
	move.w	#$da,d0			;syupopo se
	jsr	soundsetf
?jump1:
	move.w	yposi_m(a0),d0
	cmp.w	yposi(a0),d0
	bhi.b	?jump2
	move.w	yspeed_m(a0),yspeed(a0)
	move.w	xposi_m(a0),xposi(a0)
*	addq.b	#word,r_no0(a0)
	move.w	#$da,d0			;syupopo se
	jsr	soundsetf
?jump2:
	jmp	frameoutchk	;@@@	bra.w	frameoutchk

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
megapat:
	dc.w	megasp00-megapat
megasp00:
; MEGA             Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0000,$f8


;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
