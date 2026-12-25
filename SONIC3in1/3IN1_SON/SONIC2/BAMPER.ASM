;;;	addsym
;;;	nolist
	include	equ.lib
	include macro.lib
;;;	list

	xdef	bamper,bamperpat
	xref	frameout,patchg,actwkchk,frameoutchk,dualmodesub
	xref	actionsub,soundset,atan,sinset,scoreup

xposi_l_limit	equ	$30
xposi_r_limit	equ	$32
bamperflag	equ	$34

bamperjump	equ	$0800

jumpflag	equ	$3c		;1: jumpflag
;------------------------------------------------------------------------------
bamper:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bamper_move_tbl(pc,d0.w),d1
	jmp	bamper_move_tbl(pc,d1.w)
bamper_move_tbl:
	dc.w	bamperinit-bamper_move_tbl
	dc.w	bampermove-bamper_move_tbl
bamperinit:
	addq.b	#word,r_no0(a0)
	move.l	#bamperpat,patbase(a0)
	move.w	#$4394,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#1,sprpri(a0)
	move.b	#10+$c0,colino(a0)

	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	move.b	#1,bamperflag(a0)
?jump:
	move.w	xposi(a0),d0
	move.w	d0,d1
	subi.w	#12*8,d0
	move.w	d0,xposi_l_limit(a0)
	addi.w	#12*8,d1
	move.w	d1,xposi_r_limit(a0)
bampermove:
	move.b	colicnt(a0),d0
	beq.w	?end
	lea	playerwk,a1
	bclr.b	#0,colicnt(a0)
	beq.b	?jump00
	bsr.b	?sub
?jump00:
	lea	playerwk2,a1
	bclr.b	#1,colicnt(a0)
	beq.b	?jump01
	bsr.b	?sub
?jump01:
	clr.b	colicnt(a0)
	bra.w	?end
?sub:
	move.w	xposi(a0),d1
	move.w	yposi(a0),d2
	sub.w	xposi(a1),d1
	sub.w	yposi(a1),d2
	jsr	atan
	addi.b	#$20,d0
	andi.w	#$c0,d0
	cmpi.w	#$40,d0
	beq.b	?up
	cmpi.w	#$80,d0
	beq.b	?right
	cmpi.w	#$c0,d0
	beq.b	?down
?left:
	move.w	#-bamperjump,xspeed(a1)
	move.b	#2,mstno(a0)
	bra.b	?jump
?up:
	subi.w	#$200,xspeed(a1)
	tst.w	d1
	bpl.b	?up2
	addi.w	#$200*2,xspeed(a1)
?up2:
	move.w	#-bamperjump,yspeed(a1)
	move.b	#1,mstno(a0)
	bra.b	?jump
?right:
	move.w	#bamperjump,xspeed(a1)
	move.b	#2,mstno(a0)
	bra.b	?jump
?down:
	subi.w	#$200,xspeed(a1)
	tst.w	d1
	bpl.b	?down2
	addi.w	#$200*2,xspeed(a1)
?down2:
	move.w	#bamperjump,yspeed(a1)
	move.b	#1,mstno(a0)
?jump:
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_ballj,cddat(a1)
	bclr.b	#cd_push,cddat(a1)
	clr.b	jumpflag(a1)
	move.w	#$b4,d0
	jmp	soundset
?end:
	lea	bamperchg,a1
	jsr	patchg	;@@@	bsr.w	patchg
bampersub:
	tst.b	userflag(a0)
	beq.w	frameoutchk_	;@@@	beq.w	frameoutchk
	tst.b	bamperflag(a0)
	beq.b	?right
?left:
	move.w	xposi(a0),d0
	subq.w	#1,d0
	cmp.w	xposi_l_limit(a0),d0
	bne.b	?left2
	move.b	#0,bamperflag(a0)
?left2:
	move.w	d0,xposi(a0)
	bra.b	?end
?right:
	move.w	xposi(a0),d0
	addq.w	#1,d0
	cmp.w	xposi_r_limit(a0),d0
	bne.b	?right2
	move.b	#1,bamperflag(a0)
?right2:
	move.w	d0,xposi(a0)
?end:
bamperfoutchk:
	tst.w	dualmode		; dual mode check
	beq.b	?frameoutd
	jmp	actionsub	;@@@	bra.w	actionsub
?frameoutd:
	move.w	xposi_l_limit(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bls.b	?noframeout
	move.w	xposi_r_limit(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.b	?frameout
?noframeout:
	jmp	actionsub
?frameout:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?frameout2
	bclr.b	#7,2(a2,d0.w)
?frameout2:
	jmp	frameout

frameoutchk_:			;@@@
	jmp	frameoutchk	;@@@
;------------------------------------------------------------------------------
bamperchg:
	dc.w	bamperchg0-bamperchg,bamperchg1-bamperchg
	dc.w	bamperchg2-bamperchg
bamperchg0:
	dc.b	16-1	;timer
	dc.b	00,-1
bamperchg1:
	dc.b	04-1	;timer
	dc.b	01,00,01,-3,00
bamperchg2:
	dc.b	04-1	;timer
	dc.b	02,00,02,-3,00
;;;	even
;------------------------------------------------------------------------------
bamperpat:
	dc.w	bampersp00-bamperpat
	dc.w	bampersp01-bamperpat
	dc.w	bampersp02-bamperpat
bampersp00:
; BAMPER           Hsize 048 Vsize 032
	dc.b	$00,$04

	spno	$f0,$09,$0000,$e8
	spno	$f0,$09,$0800,$00
	spno	$00,$09,$1000,$e8
	spno	$00,$09,$1800,$00

bampersp01:
; BAMPER           Hsize 048 Vsize 032
	dc.b	$00,$04

	spno	$f0+4,$09,$0000,$e8
	spno	$f0+4,$09,$0800,$00
	spno	$00+4,$09,$1000,$e8
	spno	$00+4,$09,$1800,$00

bampersp02:
; BAMPER           Hsize 048 Vsize 032
	dc.b	$00,$04

	spno	$f0,$09,$0000,$e8+4
	spno	$f0,$09,$0800,$00+4
	spno	$00,$09,$1000,$e8+4
	spno	$00,$09,$1800,$00+4

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
