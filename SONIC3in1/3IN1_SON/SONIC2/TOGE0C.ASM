;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	toge0c,toge0cpat
	xref	frameout,frameout2,speedset2
	xref	actionsub,atariridesub,soundset2,dualmodesub
	xref	sinset

	xdef	toge0cpat

c_adr		equ	$2a		; 4 hamano
b_flash		equ	$2e
h_posi		equ	$30		; 4
v_posi		equ	$34		; 4
x_posi		equ	$38
y_posi		equ	$3a
fly_count	equ	$3c		
pl_status	equ	$3e

;------------------------------------------------------------------------------
toge0c:
	moveq	#0,d1
	move.w	x_posi(a0),d1
	swap	d1
	move.l	h_posi(a0),d0
	sub.l	d1,d0
	asr.l	#4,d0
	sub.l	d0,h_posi(a0)
	move.w	h_posi(a0),xposi(a0)
	moveq	#0,d1
	move.w	y_posi(a0),d1
	swap	d1
	move.l	v_posi(a0),d0
	sub.l	d1,d0
	asr.l	#4,d0
	sub.l	d0,v_posi(a0)
	move.w	v_posi(a0),yposi(a0)

	subq.w	#1,fly_count(a0)
	bne.w	actionsub_	;@@@	bne.w	actionsub

	movea.l	c_adr(a0),a1
	subq.w	#1,(a1)

	cmpi.w	#5,p_bonus
	bcs.s	?jmp2
	clr.w	p_bonus

	move.w	#$a6,d0
	jsr	soundset2
?jmp2:
	tst.b	$3f(a0)
	beq.s	?jump

	tst.w	pl2ring
	beq.s	?esc2
	subq.w	#1,pl2ring
	ori.b	#$81,pl2ring_f
?esc2:
	tst.w	dualmode
	bne.s	?esc
?jump:
	tst.w	plring
	beq.s	?esc
	subq.w	#1,plring
	ori.b	#$81,plring_f
?esc:
	jmp	frameout	;@@@	bra.w	frameout

actionsub_:			;@@@
	jmp	actionsub	;@@@
;------------------------------------------------------------------------------
toge0cpat:
	dc.w	toge0csp00-toge0cpat

toge0csp00:
	dc.b	$00,$01
	spno	$f8,$05,$0000,$f8

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
