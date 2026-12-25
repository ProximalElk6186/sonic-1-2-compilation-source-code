;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	slot_ring			; hamano

	xdef	ring,flyring,ringpat,bigring,ebigring,bigringpat,ringgetsub
	xdef	ringgetsub2
	xref	actionsub,frameout,patchg,actwkchk,soundset2,fastcol_d
	xref	speedset2,emycol_d,sinset,divdevset,dualmodesub,dualmodesub2
	xref	frameoutchkx

yposi_m		equ	$30
xposi_m		equ	$32
ringflag	equ	$34
patno_m		equ	$35
ringtimer	equ	$36
ringtimer2	equ	$38
actwkadr	equ	$3c

plpower		equ	$2b		;1: player power

plpower_bb	equ	0		; player power baria
plpower_mb	equ	1		; player power muteki
plpower_sb	equ	2		; player power speedup
plpower_ab	equ	3		; player power akuarangu

c_adr		equ	$2a		; 4 hamano
b_flash		equ	$2e
h_posi		equ	$30		; 4
v_posi		equ	$34		; 4
x_posi		equ	$38
y_posi		equ	$3a
fly_count	equ	$3c		
pl_status	equ	$3e

;------------------------------------------------------------------------------
ring:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	ring_move_tbl(pc,d0.w),d1
	jmp	ring_move_tbl(pc,d1.w)
ring_move_tbl:
	dc.w	ringinit-ring_move_tbl
	dc.w	ringmove-ring_move_tbl
	dc.w	ringget-ring_move_tbl
	dc.w	ringdie-ring_move_tbl
	dc.w	ringerase-ring_move_tbl
ringinit:
	addq.b	#word,r_no0(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.l	#ringpat,patbase(a0)
	move.w	#$26bc,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#2,sprpri(a0)
	move.b	#$47,colino(a0)
	move.b	#$10/2,sprhsize(a0)
ringmove:
	move.b	sys_patno2,patno(a0)
	move.w	xposi_m(a0),d0
	bra.w	frameoutchkx
ringget:
	addq.b	#word,r_no0(a0)
	move.b	#$00,colino(a0)
	move.b	#1,sprpri(a0)
	bsr.b	ringgetsub0
ringdie:
	lea	ringchg,a1
	bsr.w	patchg
	bra.w	actionsub
ringerase:
	bra.w	frameout

ringgetsub0:
	tst.b	$3f(a0)
	bne.b	ringgetsub2
ringgetsub:
	cmpi.w	#999,plring_t			; hamano
	bcc.s	ringgetsub1			;
	addq.w	#1,plring_t
ringgetsub1:
	move.w	#$b5,d0
	cmpi.w	#999,plring			; hamano
	bcc.s	?jump				;
	addq.w	#1,plring
	ori.b	#1,plring_f
*	cmpi.w	#50,plring
*	bcs.b	?jump
*	bset.b	#0,plring_f2
*	beq.b	?1up
	cmpi.w	#100,plring
	bcs.b	?jump
	bset.b	#1,plring_f2
	beq.b	?1up
	cmpi.w	#200,plring
	bcs.b	?jump
	bset.b	#2,plring_f2
	bne.b	?jump
?1up:
	addq.b	#1,pl_suu
	addq.b	#1,pl_suu_f
	move.w	#$98,d0
?jump:
	jmp	soundset2
h_esc:
	rts
ringgetsub2:
	cmpi.w	#999,pl2ring_t			; hamano
	bcc.s	?jump3				;
	addq.w	#1,pl2ring_t			;
?jump3:						;
	cmpi.w	#999,pl2ring			;
	bcc.s	?jump2				;
	addq.w	#1,pl2ring			;
?jump2:						;
	tst.w	dualmode		; dual mode check
	beq.b	ringgetsub1
	ori.b	#1,pl2ring_f
	move.w	#$b5,d0
*	cmpi.w	#50,pl2ring
*	bcs.b	?jump
*	bset.b	#0,pl2ring_f2
*	beq.b	?1up
	cmpi.w	#100,pl2ring
	bcs.b	?jump
	bset.b	#1,pl2ring_f2
	beq.b	?1up
	cmpi.w	#200,pl2ring
	bcs.b	?jump
	bset.b	#2,pl2ring_f2
	bne.b	?jump
?1up:
	addq.b	#1,pl2_suu
	addq.b	#1,pl2_suu_f
	move.w	#$98,d0
?jump:
	jmp	soundset2

;------------------------------------------------------------------------------
flyring:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	flyring_move_tbl(pc,d0.w),d1
	jmp	flyring_move_tbl(pc,d1.w)
flyring_move_tbl:
	dc.w	flyringinit-flyring_move_tbl
	dc.w	flyringmove-flyring_move_tbl
	dc.w	flyringget-flyring_move_tbl
	dc.w	flyringdie-flyring_move_tbl
	dc.w	flyringerase-flyring_move_tbl
flyringinit:
	movea.l	a0,a1
	moveq	#0,d5
	move.w	plring,d5
	tst.b	$3f(a0)
	beq.b	?jump00
	move.w	pl2ring,d5
?jump00:
	moveq	#32,d0			*48,d0
	cmp.w	d0,d5
	bcs.b	?jump0
	move.w	d0,d5
?jump0:
	subq.w	#1,d5
	move.w	#$0288,d4
	bra.b	?jump
?loop:
	bsr.w	actwkchk
	bne.w	?worknai		;z=0:ok	z=1:no
?jump:
	move.b	#flyring_act,actno(a1)
	addq.b	#word,r_no0(a1)
	move.b	#08,sprvs(a1)
	move.b	#08,sprhs(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.l	#ringpat,patbase(a1)
	move.w	#$26bc,sproffset(a1)
	bsr.w	dualmodesub2
	move.b	#af_scra+$80,actflg(a1)
	move.b	#3,sprpri(a1)
	move.b	#$47,colino(a1)
	move.b	#$10/2,sprhsize(a1)
*	move.w	#$800,ringtimer2(a1)
	move.b	#$ff,sys_pattim4
	tst.w	d4
	bmi.b	?jump2
	move.w	d4,d0
	jsr	sinset	;@@@	bsr.w	sinset
*d0=31($0~$100) d1=fb($100~$0)
*d0=$ffcf($0~$100) d1=$ff05($100~$0)
	move.w	d4,d2
	lsr.w	#8,d2
	asl.w	d2,d0
	asl.w	d2,d1
	move.w	d0,d2
	move.w	d1,d3
	addi.b	#$10,d4
	bcc.b	?jump2
	subi.w	#$80,d4
	bcc.b	?jump2
	move.w	#$0288,d4
?jump2:
	move.w	d2,xspeed(a1)
	move.w	d3,yspeed(a1)
	neg.w	d2
	neg.w	d4
	dbra	d5,?loop
?worknai:
	move.w	#$c6,d0
	jsr	soundset2
	tst.b	$3f(a0)
	bne.b	?jump3
	move.w	#0,plring
	move.b	#$80,plring_f
	move.b	#0,plring_f2
	bra.b	?jump4
?jump3:
	move.w	#0,pl2ring
	move.b	#$80,pl2ring_f
	move.b	#0,pl2ring_f2
?jump4:
flyringmove:
	move.b	sys_patno4,patno(a0)
	bsr.w	speedset2
	addi.w	#$0018,yspeed(a0)
	bmi.b	?jump
	move.b	systemtimer+3,d0
	add.b	d7,d0
	andi.b	#7,d0
	bne.b	?jump
	tst.b	actflg(a0)
	bpl.b	?jump2
	jsr	fastcol_d
	tst.w	d1
	bpl.b	?jump
	add.w	d1,yposi(a0)
	move.w	yspeed(a0),d0
	asr.w	#2,d0
	sub.w	d0,yspeed(a0)
	neg.w	yspeed(a0)
?jump:
	tst.b	sys_pattim4
	beq.b	flyringerase
	move.w	scralim_down,d0
	addi.w	#$00e0,d0
	cmp.w	yposi(a0),d0
	bcs.b	flyringerase
	bra.w	actionsub
?jump2:
	tst.w	dualmode		; dual mode check
	bne.w	flyringerase
	bra.b	?jump
flyringget:
	addq.b	#word,r_no0(a0)
	move.b	#$00,colino(a0)
	move.b	#1,sprpri(a0)
	bsr.w	ringgetsub0
flyringdie:
	lea	ringchg,a1
	bsr.w	patchg
	bra.w	actionsub
flyringerase:
	bra.w	frameout

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
bigring:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bigring_move_tbl(pc,d0.w),d1
	jmp	bigring_move_tbl(pc,d1.w)
bigring_move_tbl:
	dc.w	bigringinit-bigring_move_tbl
	dc.w	bigringmove-bigring_move_tbl
	dc.w	bigringget-bigring_move_tbl
	dc.w	bigringdie-bigring_move_tbl
bigringinit:
	move.l	#bigringpat,patbase(a0)
	move.w	#$2400,sproffset(a0)
	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#$80/2,sprhsize(a0)
	tst.b	actflg(a0)
	bpl.b	?jump2
	cmpi.b	#6,chaoscnt
	beq.w	bigringdie
	cmpi.w	#50,plring
	bcc.b	?jump
	rts
?jump:
	addq.b	#word,r_no0(a0)
	move.b	#2,sprpri(a0)
	move.b	#$52,colino(a0)
	move.w	#$c40,bigringcnt
?jump2:
bigringmove:
	move.b	sys_patno2,patno(a0)
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	bra.w	actionsub
bigringget:
	subq.b	#word,r_no0(a0)
	move.b	#$00,colino(a0)
	bsr.w	actwkchk
	bne.w	?worknai		;z=0:ok	z=1:no
*	move.b	#ebigring_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.l	a0,actwkadr(a1)
	move.w	playerwk+xposi,d0
	cmp.w	xposi(a0),d0
	bcs.b	?jump
	bset.b	#af_lrrev,actflg(a1)
?jump:
?worknai:
	move.w	#$c3,d0
	jsr	soundset2
	bra.b	bigringmove
bigringdie:
	bra.w	frameout

;------------------------------------------------------------------------------
ebigring:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	ebigring_move_tbl(pc,d0.w),d1
	jmp	ebigring_move_tbl(pc,d1.w)
ebigring_move_tbl:
	dc.w	ebigringinit-ebigring_move_tbl
	dc.w	ebigringmove-ebigring_move_tbl
	dc.w	ebigringdie-ebigring_move_tbl
ebigringinit:
	addq.b	#word,r_no0(a0)
	move.l	#ebigringpat,patbase(a0)
	move.w	#$2462,sproffset(a0)
	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#0,sprpri(a0)
	move.b	#$40/2,sprhsize(a0)
	move.b	#-1,patno(a0)
ebigringmove:
	bsr.b	?sub
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	bra.w	actionsub
?sub:
	subq.b	#1,pattim(a0)
	bpl.b	?end
	move.b	#2-1,pattim(a0)
	addq.b	#1,patno(a0)
	cmpi.b	#8,patno(a0)
	bcc.b	?jump
	cmpi.b	#3,patno(a0)
	bne.b	?end
	movea.l	actwkadr(a0),a1
	move.b	#word*3,r_no0(a1)
	move.b	#28,playerwk+mstno
	move.b	#1,specflag
	lea	playerwk,a1
	bclr.b	#plpower_mb,plpower(a1)	*player power muteki
	bclr.b	#plpower_bb,plpower(a1)	*player power baria
?end:
	rts
?jump:
	addq.b	#word,r_no0(a0)
	move.w	#0,playerwk+actno
*	move.w	#120-1,ringtimer(a0)
	addq.l	#4,sp
	rts
ebigringdie:
	bra.w	frameout

;------------------------------------------------------------------------------
ringchg:
	dc.w	ringchg0-ringchg
ringchg0:
	dc.b	06-1	;timer
	dc.b	04,05,06,07,-4
;;;	even
ringpat:
	dc.w	ringsp0-ringpat
	dc.w	ringsp1-ringpat
	dc.w	ringsp2-ringpat
	dc.w	ringsp3-ringpat
	dc.w	ringsp4-ringpat
	dc.w	ringsp5-ringpat
	dc.w	ringsp6-ringpat
	dc.w	ringsp7-ringpat
	dc.w	ringsp8-ringpat
ringsp0:
	dc.b	00,$01

	spno	$f8,$05,$0000,$f8

ringsp1:
	dc.b	00,$01

	spno	$f8,$05,$0004,$f8

ringsp2:
	dc.b	00,$01

	spno	$f8,$01,$0008,$fc

ringsp3:
	dc.b	00,$01

	spno	$f8,$05,$0804,$f8

ringsp4:
	dc.b	00,$01

	spno	$f8,$05,$000a,$f8

ringsp5:
	dc.b	00,$01

	spno	$f8,$05,$180a,$f8

ringsp6:
	dc.b	00,$01

	spno	$f8,$05,$080a,$f8

ringsp7:
	dc.b	00,$01

	spno	$f8,$05,$100a,$f8

ringsp8:
	dc.b	00,$00

;------------------------------------------------------------------------------
bigringpat:
	dc.w	bigringsp0-bigringpat
	dc.w	bigringsp1-bigringpat
	dc.w	bigringsp2-bigringpat
	dc.w	bigringsp3-bigringpat
bigringsp0:
; BR01		064 064
	dc.b	00,$0a

	spno	$e0,$08,$0000,$e8
	spno	$e0,$08,$0003,$00
	spno	$e8,$0c,$0006,$e0
	spno	$e8,$0c,$000a,$00
	spno	$f0,$07,$000e,$e0
	spno	$f0,$07,$0016,$10
	spno	$10,$0c,$001e,$e0
	spno	$10,$0c,$0022,$00
	spno	$18,$08,$0026,$e8
	spno	$18,$08,$0029,$00

bigringsp1:
; BR02		048 064
	dc.b	00,$08

	spno	$e0,$0c,$002c,$f0
	spno	$e8,$08,$0030,$e8
	spno	$e8,$09,$0033,$00
	spno	$f0,$07,$0039,$e8
	spno	$f8,$05,$0041,$08
	spno	$08,$09,$0045,$00
	spno	$10,$08,$004b,$e8
	spno	$18,$0c,$004e,$f0

bigringsp2:
; BR03		024 064
	dc.b	00,$04

	spno	$e0,$07,$0052,$f4
	spno	$e0,$03,$0852,$04
	spno	$00,$07,$005a,$f4
	spno	$00,$03,$085a,$04

bigringsp3:
; BR02		048 064
	dc.b	00,$08

	spno	$e0,$0c,$082c,$f0
	spno	$e8,$08,$0830,$00
	spno	$e8,$09,$0833,$e8
	spno	$f0,$07,$0839,$08
	spno	$f8,$05,$0841,$e8
	spno	$08,$09,$0845,$e8
	spno	$10,$08,$084b,$00
	spno	$18,$0c,$084e,$f0

;------------------------------------------------------------------------------
ebigringpat:
	dc.w	ebigringsp0-ebigringpat
	dc.w	ebigringsp1-ebigringpat
	dc.w	ebigringsp2-ebigringpat
	dc.w	ebigringsp3-ebigringpat
	dc.w	ebigringsp4-ebigringpat
	dc.w	ebigringsp5-ebigringpat
	dc.w	ebigringsp6-ebigringpat
	dc.w	ebigringsp7-ebigringpat
ebigringsp0:
; SP1		064 064
	dc.b	00,$02

	spno	$e0,$0f,$0000,$00
	spno	$00,$0f,$1000,$00

ebigringsp1:
; SP2		064 064
	dc.b	00,$04

	spno	$e0,$0f,$0010,$f0
	spno	$e0,$07,$0020,$10
	spno	$00,$0f,$1010,$f0
	spno	$00,$07,$1020,$10

ebigringsp2:
; SP3		064 064
	dc.b	00,$04

	spno	$e0,$0f,$0028,$e8
	spno	$e0,$0b,$0038,$08
	spno	$00,$0f,$1028,$e8
	spno	$00,$0b,$1038,$08

ebigringsp3:
; SP4		064 064
	dc.b	00,$04

	spno	$e0,$0f,$0834,$e0
	spno	$e0,$0f,$0034,$00
	spno	$00,$0f,$1834,$e0
	spno	$00,$0f,$1034,$00

ebigringsp4:
; SP5		064 064
	dc.b	00,$04

	spno	$e0,$0b,$0838,$e0
	spno	$e0,$0f,$0828,$f8
	spno	$00,$0b,$1838,$e0
	spno	$00,$0f,$1828,$f8

ebigringsp5:
; SP6		064 064
	dc.b	00,$04

	spno	$e0,$07,$0820,$e0
	spno	$e0,$0f,$0810,$f0
	spno	$00,$07,$1820,$e0
	spno	$00,$0f,$1810,$f0

ebigringsp6:
; SP7		064 064
	dc.b	00,$02

	spno	$e0,$0f,$0800,$e0
	spno	$00,$0f,$1800,$e0

ebigringsp7:
; SP8		064 064
	dc.b	00,$04

	spno	$e0,$0f,$0044,$e0
	spno	$e0,$0f,$0844,$00
	spno	$00,$0f,$1044,$e0
	spno	$00,$0f,$1844,$00

;------------------------------------------------------------------------------
slot_ring:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	slot_ring_move_tbl(pc,d0.w),d1
	jmp	slot_ring_move_tbl(pc,d1.w)
slot_ring_move_tbl:
	dc.w	slot_ring_move-slot_ring_move_tbl
	dc.w	slot_ring_get-slot_ring_move_tbl
	dc.w	slot_ring_clr-slot_ring_move_tbl
slot_ring_move:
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

	lea	sringchg(pc),a1
	bsr.w	patchg

	subq.w	#1,fly_count(a0)
	bne.w	actionsub

	movea.l	c_adr(a0),a1
	subq.w	#1,(a1)
	bsr.w	ringgetsub0
	addi.b	#word,r_no0(a0)
slot_ring_get:
	lea	ringchg(pc),a1
	bsr.w	patchg
	bra.w	actionsub
slot_ring_clr:
	bra.w	frameout

sringchg:
	dc.w	sringchg0-sringchg
sringchg0:
	dc.b	1,0,1,2,3,-1
;;;	even
;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
