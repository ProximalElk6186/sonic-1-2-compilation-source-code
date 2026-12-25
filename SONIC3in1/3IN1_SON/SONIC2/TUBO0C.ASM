;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	tubo0c,tubo0cpat
	xref	frameoutchk,frameout2,speedset2,patchg,actwkchk
	xref	actionsub,atariridesub3,soundset,dualmodesub,scoreups
	xref	dualmodesub2,ringpat,sinset,toge0cpat

tuboflag	equ	$30
tubotimer	equ	$32
tuboflag2	equ	$34
tubotimer2	equ	$36

playerflag	equ	$2a		;1: playerflag

c_adr		equ	$2a		; 4 hamano
b_flash		equ	$2e
h_posi		equ	$30		; 4
v_posi		equ	$34		; 4
x_posi		equ	$38
y_posi		equ	$3a
h_ring_count	equ	$2c
r_count		equ	$2e
fly_count	equ	$3c		
pl_status	equ	$3e

;------------------------------------------------------------------------------
tubo0c:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	tubo0c_move_tbl(pc,d0.w),d1
	jmp	tubo0c_move_tbl(pc,d1.w)
tubo0c_move_tbl:
	dc.w	tubo0cinit-tubo0c_move_tbl
	dc.w	tubo0cmove-tubo0c_move_tbl
tubo0cinit:
	addq.b	#word,r_no0(a0)
	move.l	#tubo0cpat,patbase(a0)
	move.w	#$0388,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#$30/2,sprhsize(a0)
	move.b	#1,sprpri(a0)
tubo0cmove:
	move.w	#($30+22)/2,d1
	move.w	#$20/2,d2
	move.w	#$11,d3
	move.w	xposi(a0),d4

	lea	tuboflag(a0),a2
	lea	playerwk,a1
	moveq	#cd_rideon,d6
	movem.l	d1-d4,-(sp)
	bsr.w	tubo0csub
	movem.l	(sp)+,d1-d4

	lea	tuboflag2(a0),a2
	lea	playerwk2,a1
	moveq	#cd_rideon2,d6
	bsr.w	tubo0csub

	lea	tubo0cchg,a1
	jsr	patchg	;@@@	bsr.w	patchg
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
tubo0csub:
	move.w	(a2),d0
	move.w	tubo0ckindtbl(pc,d0.w),d0
	jmp	tubo0ckindtbl(pc,d0.w)
tubo0ckindtbl:
	dc.w	tubo0c_colchk-tubo0ckindtbl	;0
	dc.w	tubo0c_flash-tubo0ckindtbl	;2
	dc.w	tubo0c_wait-tubo0ckindtbl	;8
tubo0c_colchk:
	tst.b	playerflag(a1)
	bne.w	?end
	tst.b	userflag(a0)
	beq.s	?jump
	tst.w	slot_sts
	bne.s	?end
?jump:
	jsr	atariridesub3	;@@@	bsr.w	atariridesub3
	tst.w	d4
	bpl.b	?end
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.w	#$0,xspeed(a1)
	move.w	#$0,yspeed(a1)
	move.w	#$0,mspeed(a1)
*	move.b	#1,ballmode(a1)
	move.b	#$81,playerflag(a1)
	bset.b	#cd_ball,cddat(a1)
	move.b	#14,sprvs(a1)
	move.b	#07,sprhs(a1)
	move.b	#2,mstno(a1)
*	move.w	#$be,d0
*	jsr	soundset
	move.b	#1,mstno(a0)
	addq.w	#word,(a2)+
	move.w	#2*60,(a2)
	move.w	a1,pl_status(a0)
	tst.b	userflag(a0)
	beq.b	?end
	cmpi.b	#$18,slotwk
	bne.b	?end
	move.b	#$08,slotwk
	clr.w	r_count(a0)
	move.w	#-1,slot_sts
	move.w	#-1,c_adr(a0)
?end:
	rts
;---------------------------------------------------------------
ham_slot_chk:
	move.w	slotwk+4,d0
	bpl.w	hsc0
	tst.w	c_adr(a0)
	bpl.s	?jmp
	move.w	#100,c_adr(a0)
?jmp:
	tst.w	c_adr(a0)
	beq.w	?jump
	btst	#0,gametimer+1
	beq.w	?esc
	cmpi.w	#16,h_ring_count(a0)
	bcc.w	?esc
	jsr	actwkchk	;@@@	bsr.w	actwkchk
	bne.w	?esc

	move.b	#toge0c_act,actno(a1)			; iron ball
	move.l	#toge0cpat,patbase(a1)
	move.w	#$0380,sproffset(a1)
	jsr	dualmodesub2	;@@@	bsr.w	dualmodesub2
	move.b	#af_scra,actflg(a1)
	move.b	#$20/2,sprhsize(a1)
	move.b	#4,sprpri(a1)
	move.w	#30,fly_count(a1)
	move.w	r_count(a0),b_flash(a1)
	addi.w	#$90,r_count(a0)
	move.w	xposi(a0),x_posi(a1)
	move.w	yposi(a0),y_posi(a1)
	move.w	b_flash(a1),d0
	jsr	sinset	;@@@	bsr.w	sinset
	asr.w	#1,d1
	add.w	x_posi(a1),d1
	move.w	d1,h_posi(a1)
	move.w	d1,xposi(a1)
	asr.w	#1,d0
	add.w	y_posi(a1),d0
	move.w	d0,v_posi(a1)
	move.w	d0,yposi(a1)
	lea	h_ring_count(a0),a2
	move.l	a2,c_adr(a1)
	move.w	pl_status(a0),pl_status(a1)

	addq.w	#1,h_ring_count(a0)
	subq.w	#1,c_adr(a0)
?jump:
	tst.w	h_ring_count(a0)
	beq.w	tubo0c_f0
?esc:
	addq.w	#1,p_bonus				; tmp memory
	rts
hsc0:
	beq.w	?jump
	btst	#0,gametimer+1
	beq.w	?esc
	cmpi.w	#16,h_ring_count(a0)
	bcc.w	?esc
	jsr	actwkchk	;@@@	bsr.w	actwkchk
	bne.w	?esc

	move.b	#slot_ring_act,actno(a1)		; ring set
	move.l	#ringpat,patbase(a1)
	move.w	#$26bc,sproffset(a1)
	jsr	dualmodesub2	;@@@	bsr.w	dualmodesub2
	move.b	#af_scra,actflg(a1)
	move.b	#3,sprpri(a1)
	move.b	#$10/2,sprhsize(a1)
	move.w	#26,fly_count(a1)
	move.w	r_count(a0),b_flash(a1)
	addi.w	#$89,r_count(a0)
	move.w	xposi(a0),x_posi(a1)
	move.w	yposi(a0),y_posi(a1)
	move.w	b_flash(a1),d0
	jsr	sinset	;@@@	bsr.w	sinset
	asr.w	#1,d1
	add.w	x_posi(a1),d1
	move.w	d1,h_posi(a1)
	move.w	d1,xposi(a1)
	asr.w	#1,d0
	add.w	y_posi(a1),d0
	move.w	d0,v_posi(a1)
	move.w	d0,yposi(a1)
	lea	h_ring_count(a0),a2
	move.l	a2,c_adr(a1)
	move.w	pl_status(a0),pl_status(a1)

	addq.w	#1,h_ring_count(a0)
	subq.w	#1,slotwk+4
?jump:
	tst.w	h_ring_count(a0)
	beq.s	tubo0c_f0
?esc:
	rts
;---------------------------------------------------------------
tubo0c_flash:
	tst.b	actflg(a0)
	bpl.b	tubo0c_f0
	tst.b	userflag(a0)
	beq.b	?jump
	move.w	a1,pl_status(a0)
	cmpi.b	#$18,slotwk
	beq.w	ham_slot_chk
	move.b	systemtimer+3,d0
	andi.w	#15,d0
	bne.b	?jump0
	move.w	#$c0,d0
	jsr	soundset
?jump0:
	rts
?jump:
	subq.w	#1,2(a2)
	bpl.b	tubo0c_f1
tubo0c_f0:
	move.w	#0,h_ring_count(a0)
	move.b	#0,mstno(a0)
	move.b	#$00,playerflag(a1)
	bclr.b	d6,cddat(a0)
	bclr.b	#cd_rideon,cddat(a1)
	bset.b	#cd_jump,cddat(a1)
	move.w	#$400,yspeed(a1)
	addq.w	#word,(a2)+
	move.w	#1*30,(a2)
	rts
tubo0c_f1:
	move.w	2(a2),d0
	andi.w	#15,d0
	bne.b	?end

	move.w	#$c0,d0
	jsr	soundset

	moveq	#100/10,d0
	movea.w	a1,a3			;scoreups use
	jsr	scoreups
	jsr	actwkchk	;@@@	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#tensuu_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	#0,patno(a1)
?worknai:
?end:
	rts

tubo0c_wait:
	subq.w	#1,2(a2)
	bpl.b	?jump
	clr.w	(a2)
	tst.b	userflag(a0)
	beq.s	?jump
	clr.w	slot_sts
?jump:
	rts
;------------------------------------------------------------------------------
tubo0cchg:
	dc.w	tubo0cchg0-tubo0cchg,tubo0cchg1-tubo0cchg
tubo0cchg0:
	dc.b	16-1	;timer
	dc.b	00,-1
tubo0cchg1:
	dc.b	02-1	;timer
	dc.b	01,00,-1
;;;	even
;------------------------------------------------------------------------------
tubo0cpat:
	dc.w	tubo0csp00-tubo0cpat
	dc.w	tubo0csp01-tubo0cpat

tubo0csp00:
; TUBO1            Hsize 048 Vsize 016
	dc.b	$00,$06

	spno	$ec,$09,$0000,$e8
	spno	$ec,$09,$0800,$00
	spno	$fc,$09,$0000,$e8
	spno	$fc,$09,$0800,$00
	spno	$0c,$09,$0000,$e8
	spno	$0c,$09,$0800,$00

tubo0csp01:
; TUBO2            Hsize 048 Vsize 016
	dc.b	$00,$06

	spno	$ec,$09,$2006,$e8
	spno	$ec,$09,$2806,$00
	spno	$fc,$09,$2006,$e8
	spno	$fc,$09,$2806,$00
	spno	$0c,$09,$2006,$e8
	spno	$0c,$09,$2806,$00

;------------------------------------------------------------------------------
	include	slot.lib
;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
