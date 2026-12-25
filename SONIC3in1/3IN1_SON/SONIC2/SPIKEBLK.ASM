;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	spikeblk,spikeblkpat,spike
	xref	frameoutchk,frameoutchkx,actwkchk2
	xref	actionsub,atariridesub,soundset,dualmodesub

xposi_m		equ	$30
yposi_m		equ	$32
length		equ	$34
spikeblk_flag	equ	$36
spikeblk_timerf	equ	$38
;------------------------------------------------------------------------------
spikeblk:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	spikeblk_move_tbl(pc,d0.w),d1
	jmp	spikeblk_move_tbl(pc,d1.w)
spikeblk_move_tbl:
	dc.w	spikeblkinit-spikeblk_move_tbl
	dc.w	spikeblkmove-spikeblk_move_tbl
	dc.w	spikeblkmove2-spikeblk_move_tbl
spikeblkinit:
	addq.b	#word,r_no0(a0)
	move.l	#spikeblkpat,patbase(a0)
	move.w	#$6414,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#4,sprpri(a0)

	jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	actno(a0),actno(a1)
	addq.b	#word*2,r_no0(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.w	xposi(a1),xposi_m(a1)
	move.w	yposi(a1),yposi_m(a1)
	move.l	patbase(a0),patbase(a1)
	move.w	#$241c,sproffset(a1)
	ori.b	#af_scra,actflg(a1)
	move.b	#$20/2,sprhsize(a1)
	move.b	#4,sprpri(a1)

	move.w	gametimer,d0
	lsr.w	#6,d0
	move.w	d0,d1
	andi.w	#$0001,d0
	move.w	d0,spikeblk_flag(a1)
*	move.w	#1,spikeblk_timerf(a1)
	lsr.w	#1,d1
	add.b	userflag(a0),d1
	andi.w	#3,d1
	move.b	d1,r_no1(a1)
	move.b	d1,patno(a1)
	lea	spikeblk_coltbl,a2
	move.b	(a2,d1.w),colino(a1)
?worknai:
	move.b	#4,patno(a0)
spikeblkmove:
	move.w	#($20+22)/2,d1
	move.w	#$20/2,d2
	move.w	#$11,d3
	move.w	xposi(a0),d4
	jsr	atariridesub	;@@@	bsr.w	atariridesub
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
spikeblkmove2:
	bsr.w	spikeblk_sub
	moveq	#0,d0
	move.b	r_no1(a0),d0
	add.w	d0,d0
	move.w	spikeblkkindtbl(pc,d0.w),d1
	jsr	spikeblkkindtbl(pc,d1.w)
	move.w	xposi_m(a0),d0
	jmp	frameoutchkx	;@@@	bra.w	frameoutchkx
spikeblkkindtbl:
	dc.w	spikeblk_ymove-spikeblkkindtbl		;0
	dc.w	spikeblk_xmove-spikeblkkindtbl		;1
	dc.w	spikeblk_ymover-spikeblkkindtbl		;2
	dc.w	spikeblk_xmover-spikeblkkindtbl		;3
spikeblk_ymove:
	moveq	#0,d0
	move.b	length(a0),d0
	neg.w	d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
	rts
spikeblk_xmove:
	moveq	#0,d0
	move.b	length(a0),d0
	add.w	xposi_m(a0),d0
	move.w	d0,xposi(a0)
	rts
spikeblk_ymover:
	moveq	#0,d0
	move.b	length(a0),d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
	rts
spikeblk_xmover:
	moveq	#0,d0
	move.b	length(a0),d0
	neg.w	d0
	add.w	xposi_m(a0),d0
	move.w	d0,xposi(a0)
	rts

spikeblk_sub:
	tst.w	spikeblk_timerf(a0)
	beq.b	?jump
	move.b	gametimer+1,d0
	andi.b	#$3f,d0
	bne.b	?end
	clr.w	spikeblk_timerf(a0)
	tst.b	actflg(a0)
	bpl.b	?jump
	move.w	#$b6,d0
	jsr	soundset
*	bra.b	?end
?jump:
	tst.w	spikeblk_flag(a0)
	beq.b	?jump2
	subi.w	#$800,length(a0)
	bcc.b	?end
	move.w	#$000,length(a0)
	move.w	#0,spikeblk_flag(a0)
	move.w	#1,spikeblk_timerf(a0)
	addq.b	#1,r_no1(a0)
	andi.b	#3,r_no1(a0)
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.b	d0,patno(a0)
	move.b	spikeblk_coltbl(pc,d0.w),colino(a0)
	rts
?jump2:
	addi.w	#$800,length(a0)
	cmpi.w	#$2000,length(a0)
	bcs.b	?end
	move.w	#$2000,length(a0)
	move.w	#1,spikeblk_flag(a0)
	move.w	#1,spikeblk_timerf(a0)
?end:
	rts
spikeblk_coltbl:
	dc.b	$80+04,$80+38,$80+04,$80+38

;------------------------------------------------------------------------------
spikeblkpat:
	dc.w	spikeblksp00-spikeblkpat
	dc.w	spikeblksp01-spikeblkpat
	dc.w	spikeblksp02-spikeblkpat
	dc.w	spikeblksp03-spikeblkpat
	dc.w	spikeblksp04-spikeblkpat

spikeblksp00:
; VSPIKE.DS        Hsize 008 Vsize 032
	dc.b	$00,$01

	spno	$f0,$03,$1000,$fc

spikeblksp01:
; HSPIKE.DS        Hsize 032 Vsize 008
	dc.b	$00,$01

	spno	$fc,$0c,$0004,$f0

spikeblksp02:
; VSPIKE.DS        Hsize 008 Vsize 032
	dc.b	$00,$01

	spno	$f0,$03,$0000,$fc

spikeblksp03:
; HSPIKE.DS        Hsize 032 Vsize 008
	dc.b	$00,$01

	spno	$fc,$0c,$0804,$f0

spikeblksp04:
; SPIKEBLK.DS      Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$07,$0000,$f0
	spno	$f0,$07,$0800,$00

;------------------------------------------------------------------------------
spike_flag	equ	$36
spike_timerf	equ	$38
spike_timer	equ	$3a
;------------------------------------------------------------------------------
spike:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	spike_move_tbl(pc,d0.w),d1
	jmp	spike_move_tbl(pc,d1.w)
spike_move_tbl:
	dc.w	spikeinit-spike_move_tbl
	dc.w	spikemove-spike_move_tbl
spikeinit:
	addq.b	#word,r_no0(a0)
	move.l	#spikeblkpat,patbase(a0)
	move.w	#$241c,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#$08/2,sprhsize(a0)
	move.b	#4,sprpri(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.b	#$80+4,colino(a0)
spikemove:
	bsr.w	spike_sub

	moveq	#0,d0
	move.b	length(a0),d0
	neg.w	d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)

	move.w	xposi_m(a0),d0
	jmp	frameoutchkx	;@@@	bra.w	frameoutchkx
spike_sub:
	tst.w	spike_timer(a0)
	beq.b	?jump0
	subq.w	#1,spike_timer(a0)
	rts
?jump0:
	tst.w	spike_timerf(a0)
	beq.b	?jump
	move.b	gametimer+1,d0
	sub.b	userflag(a0),d0
	andi.b	#$7f,d0
	bne.b	?end
	clr.w	spike_timerf(a0)
?jump:
	tst.w	spike_flag(a0)
	beq.b	?jump2
	subi.w	#$400,length(a0)
	bcc.b	?end
	move.w	#$000,length(a0)
	move.w	#0,spike_flag(a0)
	move.w	#1,spike_timerf(a0)
	rts
?jump2:
	addi.w	#$400,length(a0)
	cmpi.w	#$2000,length(a0)
	bcs.b	?end
	move.w	#$2000,length(a0)
	move.w	#1,spike_flag(a0)
	move.w	#4-1,spike_timer(a0)
?end:
	rts

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
