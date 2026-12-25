;;;	addsym
;;;	nolist
	include	equ.lib
	include macro.lib
;;;	list

	xdef	break,break2,break2pat,pltfrmpat,colapspat,ochidaipat,kuzurepat
	xref	frameout,frameout2,speedset2,sinset,speedset,soundset,dualmodesub
	xref	actionsub,actionsub2,actwkchk,frameoutchk,ridechksub_t,ridechksub

breakgotbladr	equ	$34
rideon_time	equ	$38
break_flag	equ	$3a
breaktbladr	equ	$3c
*	globals	on

;------------------------------------------------------------------------------
break:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	break_move_tbl(pc,d0.w),d1
	jmp	break_move_tbl(pc,d1.w)
break_move_tbl:
	dc.w	breakinit-break_move_tbl
	dc.w	breakmove-break_move_tbl
	dc.w	breakdie-break_move_tbl
breakinit:
	addq.b	#word,r_no0(a0)
	move.l	#breakpat,patbase(a0)
	move.w	#$4000,sproffset(a0)
	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#07,rideon_time(a0)
	move.b	userflag(a0),patno(a0)
	move.l	#breakgotbl,breakgotbladr(a0)

	cmpi.b	#$08,stageno		;hidden palace
	bne.b	?jump
	move.l	#pltfrmpat,patbase(a0)
	move.w	#$434a,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#$60/2,sprhsize(a0)
	move.l	#pltfrmtbl,breaktbladr(a0)
	move.l	#breakgotbl2,breakgotbladr(a0)
	bra.b	?end
?jump:
	cmpi.b	#$0a,stageno		;oil ocean
	bne.b	?jump2
	move.l	#colapspat,patbase(a0)
	move.w	#$639d,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#$80/2,sprhsize(a0)
	move.l	#colapstbl,breaktbladr(a0)
	bra.b	?end
?jump2:
	move.l	#breaktbl,breaktbladr(a0)
	move.b	#($60+8)/2,sprhsize(a0)
	move.b	#$70/2,sprvsize(a0)
	bset.b	#af_sprvsize,actflg(a0)
?end:
breakmove:
	tst.b	break_flag(a0)
	beq.b	?jump
	tst.b	rideon_time(a0)
	beq.w	breakgo
	subq.b	#1,rideon_time(a0)
?jump:
	move.b	cddat(a0),d0
	andi.b	#$18,d0
	beq.b	?jump2
	move.b	#1,break_flag(a0)
?jump2:
breakmove2:
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	move.l	breaktbladr(a0),a2
	move.w	xposi(a0),d4
	jsr	ridechksub_t	;@@@	bsr.w	ridechksub_t
	bra.w	frameoutchk

breakdie:
	tst.b	rideon_time(a0)
	beq.b	?jump2
	tst.b	break_flag(a0)
	bne.b	?jump0
	subq.b	#1,rideon_time(a0)
	bra.w	actionsub
?jump0:
	bsr.w	breakmove2
	subq.b	#1,rideon_time(a0)
	bne.b	?jump
	lea	playerwk,a1
	bsr.b	?sub
	lea	playerwk2,a1
?sub:
	btst.b	#cd_rideon,cddat(a1)
	beq.b	?jump
	bclr.b	#cd_rideon,cddat(a1)
	bclr.b	#cd_push,cddat(a1)
	move.b	#1,mstno+1(a1)
?jump:
	rts
?jump2:
	bsr.w	speedset
	tst.b	actflg(a0)
	bpl.w	frameout
	bra.w	actionsub

;------------------------------------------------------------------------------
break2:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	break2_move_tbl(pc,d0.w),d1
	jmp	break2_move_tbl(pc,d1.w)
break2_move_tbl:
	dc.w	break2init-break2_move_tbl
	dc.w	break2move-break2_move_tbl
	dc.w	break2die-break2_move_tbl
break2init:
	addq.b	#word,r_no0(a0)
	move.l	#break2pat,patbase(a0)
	move.w	#$42b8,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#4,sprpri(a0)
	move.b	#07,rideon_time(a0)
	move.b	#$40+8/2,sprhsize(a0)

	lea	break2gotbl,a4
	btst.b	#0,userflag(a0)
	beq.b	?jump
	lea	break2gotbl2,a4
?jump:
	move.l	a4,breakgotbladr(a0)

	cmpi.b	#$0a,stageno		;oil ocean
	bne.b	?jump3
	move.l	#colapspat,patbase(a0)
	move.w	#$639d,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#$80/2,sprhsize(a0)
	move.l	#break2gotbl3,breakgotbladr(a0)
?jump3:
	cmpi.b	#$0b,stageno		;dust hill
	bne.b	?jump4
	move.l	#ochidaipat,patbase(a0)
	move.w	#$63f4,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#$40/2,sprhsize(a0)
	move.l	#break2gotbl4,breakgotbladr(a0)
?jump4:
	cmpi.b	#$0f,stageno		;neo green hill
	bne.b	?jump5
	move.l	#kuzurepat,patbase(a0)
	move.w	#$4000,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#$40/2,sprhsize(a0)
	move.l	#break2gotbl5,breakgotbladr(a0)
?jump5:
break2move:
	tst.b	break_flag(a0)
	beq.b	?jump
	tst.b	rideon_time(a0)
	beq.w	break2go
	subq.b	#1,rideon_time(a0)
?jump:
	move.b	cddat(a0),d0
	andi.b	#$18,d0
	beq.b	?jump2
	move.b	#1,break_flag(a0)
?jump2:
break2move2:
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	move.w	#$10,d3
	move.w	xposi(a0),d4
	jsr	ridechksub	;@@@	bsr.w	ridechksub
	bra.w	frameoutchk

break2die:
	tst.b	rideon_time(a0)
	beq.b	?jump2
	tst.b	break_flag(a0)
	bne.b	?jump0
	subq.b	#1,rideon_time(a0)
	bra.w	actionsub
?jump0:
	bsr.w	break2move2
	subq.b	#1,rideon_time(a0)
	bne.b	?jump
	lea	playerwk,a1
	bsr.b	?sub
	lea	playerwk2,a1
?sub:
	btst.b	#cd_rideon,cddat(a1)
	beq.b	?jump
	bclr.b	#cd_rideon,cddat(a1)
	bclr.b	#cd_push,cddat(a1)
	move.b	#1,mstno+1(a1)
?jump:
	rts
?jump2:
	bsr.w	speedset
	tst.b	actflg(a0)
	bpl.w	frameout
	bra.w	actionsub

;------------------------------------------------------------------------------
break2go:
	addq.b	#1,patno(a0)
	bra.b	breakgosub
breakgo:
	addq.b	#2,patno(a0)
breakgosub:
	movea.l	breakgotbladr(a0),a4
	moveq	#0,d0
	move.b	patno(a0),d0
	add.w	d0,d0
	move.l	patbase(a0),a3
	adda.w	(a3,d0.w),a3
	move.w	(a3)+,d1
	subq.w	#1,d1
	bset.b	#af_onespr,actflg(a0)
	move.b	actno(a0),d4
	move.b	actflg(a0),d5
	movea.l	a0,a1
	bra.b	?jump
?loop:
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	addq.w	#8,a3
?jump:
	move.b	#word*2,r_no0(a1)
	move.b	d4,actno(a1)
	move.l	a3,patbase(a1)
	move.b	d5,actflg(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.w	sproffset(a0),sproffset(a1)
	move.b	sprpri(a0),sprpri(a1)
	move.b	sprhsize(a0),sprhsize(a1)
	move.b	sprvsize(a0),sprvsize(a1)
	move.b	(a4)+,rideon_time(a1)
	cmpa.l	a0,a1
	bcc.b	?jump2
	bsr.w	actionsub2
?jump2:
	dbra	d1,?loop
?worknai:
	bsr.w	actionsub
	move.w	#$b9,d0
	jmp	soundset
breakgotbl:
	dc.b	14*2,12*2,10*2,08*2	*,06*2,04*2
	dc.b	13*2,11*2,09*2,07*2,05*2,03*2
	dc.b	12*2,10*2,08*2,06*2,04*2,02*2
	dc.b	11*2,09*2,07*2,05*2,03*2,01*2
	dc.b	10*2,08*2,06*2
breakgotbl2:
	dc.b	12*2,14*2,16*2,15*2,13*2,11*2
	dc.b	03*2,07*2,10*2,09*2,05*2,01*2

break2gotbl:
	dc.b	15*2,11*2,07*2,03*2
	dc.b	13*2,09*2,05*2,01*2
*	dc.b	08*2,06*2,04*2,02*2
*	dc.b	07*2,05*2,03*2,01*2
break2gotbl2:
	dc.b	11*2,15*2,13*2,09*2
	dc.b	03*2,07*2,05*2,01*2
*	dc.b	06*2,08*2,07*2,05*2
*	dc.b	02*2,04*2,03*2,01*2
break2gotbl3:
	dc.b	13*2,09*2,05*2,01*2
	dc.b	11*2,07*2,03*2
break2gotbl4:
	dc.b	13*2,11*2,09*2,07*2
	dc.b	05*2,01*2
break2gotbl5:
	dc.b	11*2,13*2,12*2,09*2
	dc.b	03*2,07*2,05*2,01*2
;;;	even
;------------------------------------------------------------------------------
breaktbl:
	dc.b	16+16,16+16,16+16,16+16,16+16,16+16,16+16,16+16
	dc.b	17+16,17+16,18+16,18+16,19+16,19+16,20+16,20+16
	dc.b	21+16,21+16,22+16,22+16,23+16,23+16,24+16,24+16
	dc.b	25+16,25+16,26+16,26+16,27+16,27+16,28+16,28+16
	dc.b	29+16,29+16,30+16,30+16,31+16,31+16,32+16,32+16
	dc.b	32+16,32+16,32+16,32+16,32+16,32+16,32+16,32+16
;;;	even
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
breakpat:
	dc.w	breaksp0-breakpat
	dc.w	breaksp1-breakpat
	dc.w	breaksp2-breakpat
	dc.w	breaksp3-breakpat

breaksp0:
; breakE_A         ÇgÉTÉCÉY 096 ÇuÉTÉCÉY 088
	dc.b	$00,$10

	spno	$c8,$0e,$0057,$10
	spno	$d0,$0d,$0063,$f0
	spno	$e0,$0d,$006b,$10
	spno	$e0,$0d,$0073,$f0
	spno	$d8,$06,$007b,$e0
	spno	$d8,$06,$0081,$d0
	spno	$f0,$0d,$0087,$10
	spno	$f0,$0d,$008f,$f0
	spno	$f0,$05,$0097,$e0
	spno	$f0,$05,$009b,$d0
	spno	$00,$0d,$009f,$10
	spno	$00,$05,$00a7,$00
	spno	$00,$0d,$00ab,$e0
	spno	$00,$05,$00b3,$d0
	spno	$10,$0d,$00ab,$10
	spno	$10,$05,$00b7,$00

breaksp1:
; breakE_B         ÇgÉTÉCÉY 096 ÇuÉTÉCÉY 088
	dc.b	$00,$10

	spno	$c8,$0e,$0057,$10
	spno	$d0,$0d,$0063,$f0
	spno	$e0,$0d,$006b,$10
	spno	$e0,$0d,$0073,$f0
	spno	$d8,$06,$007b,$e0
	spno	$d8,$06,$00bb,$d0
	spno	$f0,$0d,$0087,$10
	spno	$f0,$0d,$008f,$f0
	spno	$f0,$05,$0097,$e0
	spno	$f0,$05,$00c1,$d0
	spno	$00,$0d,$009f,$10
	spno	$00,$05,$00a7,$00
	spno	$00,$0d,$00ab,$e0
	spno	$00,$05,$00b7,$d0
	spno	$10,$0d,$00ab,$10
	spno	$10,$05,$00b7,$00

breaksp2:
; breakE_A         ÇgÉTÉCÉY 096 ÇuÉTÉCÉY 088
	dc.b	$00,$19

	spno	$c8,$06,$005d,$20
	spno	$c8,$06,$0057,$10
	spno	$d0,$05,$0067,$00
	spno	$d0,$05,$0063,$f0
	spno	$e0,$05,$006f,$20
	spno	$e0,$05,$006b,$10
	spno	$e0,$05,$0077,$00
	spno	$e0,$05,$0073,$f0
	spno	$d8,$06,$007b,$e0
	spno	$d8,$06,$0081,$d0
	spno	$f0,$05,$008b,$20
	spno	$f0,$05,$0087,$10
	spno	$f0,$05,$0093,$00
	spno	$f0,$05,$008f,$f0
	spno	$f0,$05,$0097,$e0
	spno	$f0,$05,$009b,$d0
	spno	$00,$05,$008b,$20
	spno	$00,$05,$008b,$10
	spno	$00,$05,$00a7,$00
	spno	$00,$05,$00ab,$f0
	spno	$00,$05,$00ab,$e0
	spno	$00,$05,$00b3,$d0
	spno	$10,$05,$00ab,$20
	spno	$10,$05,$00ab,$10
	spno	$10,$05,$00b7,$00

breaksp3:
; breakE_B         ÇgÉTÉCÉY 096 ÇuÉTÉCÉY 088
	dc.b	$00,$19

	spno	$c8,$06,$005d,$20
	spno	$c8,$06,$0057,$10
	spno	$d0,$05,$0067,$00
	spno	$d0,$05,$0063,$f0
	spno	$e0,$05,$006f,$20
	spno	$e0,$05,$006b,$10
	spno	$e0,$05,$0077,$00
	spno	$e0,$05,$0073,$f0
	spno	$d8,$06,$007b,$e0
	spno	$d8,$06,$00bb,$d0
	spno	$f0,$05,$008b,$20
	spno	$f0,$05,$0087,$10
	spno	$f0,$05,$0093,$00
	spno	$f0,$05,$008f,$f0
	spno	$f0,$05,$0097,$e0
	spno	$f0,$05,$00c1,$d0
	spno	$00,$05,$008b,$20
	spno	$00,$05,$008b,$10
	spno	$00,$05,$00a7,$00
	spno	$00,$05,$00ab,$f0
	spno	$00,$05,$00ab,$e0
	spno	$00,$05,$00b7,$d0
	spno	$10,$05,$00ab,$20
	spno	$10,$05,$00ab,$10
	spno	$10,$05,$00b7,$00
;;;	even
;------------------------------------------------------------------------------
break2pat:
	dc.w	break2sp0-break2pat	*ÇyÇnÇmÇdÇRóp
	dc.w	break2sp1-break2pat	*ÇyÇnÇmÇdÇRóp
	dc.w	break2sp2-break2pat	*ÇyÇnÇmÇdÇSóp
	dc.w	break2sp3-break2pat	*ÇyÇnÇmÇdÇSóp
*ÇyÇnÇmÇdÇRóp
break2sp0:
; BLOCK1           ÇgÉTÉCÉY 032 ÇuÉTÉCÉY 016
	dc.b	$00,$04

	spno	$f8,$0d,$0000,$e0
	spno	$08,$0d,$0000,$e0
	spno	$f8,$0d,$0000,$00
	spno	$08,$0d,$0000,$00

break2sp1:
; BLOCK1           ÇgÉTÉCÉY 032 ÇuÉTÉCÉY 016
	dc.b	$00,$08

	spno	$f8,$05,$0000,$e0
	spno	$f8,$05,$0000,$f0
	spno	$f8,$05,$0000,$00
	spno	$f8,$05,$0000,$10
	spno	$08,$05,$0000,$e0
	spno	$08,$05,$0000,$f0
	spno	$08,$05,$0000,$00
	spno	$08,$05,$0000,$10

*ÇyÇnÇmÇdÇSóp
break2sp2:
; BLOCK1           ÇgÉTÉCÉY 032 ÇuÉTÉCÉY 016
	dc.b	$00,$04

	spno	$f8,$0d,$0000,$e0
	spno	$08,$0d,$0008,$e0
	spno	$f8,$0d,$0000,$00
	spno	$08,$0d,$0008,$00

break2sp3:
; BLOCK1           ÇgÉTÉCÉY 032 ÇuÉTÉCÉY 016
	dc.b	$00,$08

	spno	$f8,$05,$0000,$e0
	spno	$f8,$05,$0004,$f0
	spno	$f8,$05,$0000,$00
	spno	$f8,$05,$0004,$10
	spno	$08,$05,$0008,$e0
	spno	$08,$05,$000c,$f0
	spno	$08,$05,$0008,$00
	spno	$08,$05,$000c,$10

;------------------------------------------------------------------------------
colapstbl:
	dc.b	16,16,16,16,16,16,16,16
	dc.b	16,16,16,16,16,16,16,16
pltfrmtbl:
	dc.b	16,16,16,16,16,16,16,16
	dc.b	16,16,16,16,16,16,16,16
	dc.b	16,16,16,16,16,16,16,16
	dc.b	16,16,16,16,16,16,16,16
	dc.b	16,16,16,16,16,16,16,16
	dc.b	16,16,16,16,16,16,16,16

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
pltfrmpat:
	dc.w	pltfrmsp0-pltfrmpat
	dc.w	pltfrmsp1-pltfrmpat
	dc.w	pltfrmsp1-pltfrmpat

pltfrmsp0:
; PLTFRM_1         Hsize 032 Vsize 032
	dc.b	$00,$08

	spno	$f0,$0d,$0000,$d0
	spno	$00,$0d,$0008,$d0
	spno	$f0,$05,$0004,$f0
	spno	$f0,$05,$0804,$00
	spno	$00,$05,$000c,$f0
	spno	$00,$05,$080c,$00
	spno	$f0,$0d,$0800,$10
	spno	$00,$0d,$0808,$10

pltfrmsp1:
; PLTFRM_1         Hsize 032 Vsize 032
	dc.b	$00,$0c

	spno	$f0,$05,$0000,$d0
	spno	$f0,$05,$0004,$e0
	spno	$f0,$05,$0004,$f0
	spno	$f0,$05,$0804,$00
	spno	$f0,$05,$0804,$10
	spno	$f0,$05,$0800,$20
	spno	$00,$05,$0008,$d0
	spno	$00,$05,$000c,$e0
	spno	$00,$05,$000c,$f0
	spno	$00,$05,$080c,$00
	spno	$00,$05,$080c,$10
	spno	$00,$05,$0808,$20

;------------------------------------------------------------------------------
colapspat:
	dc.w	colapssp00-colapspat
	dc.w	colapssp00-colapspat
	dc.w	colapssp00-colapspat
colapssp00:
	dc.b	$00,$07
	spno	$f0,$0f,$0810,$c0
	spno	$f0,$0f,$0810,$e0
	spno	$f0,$0f,$0810,$00
	spno	$f0,$0f,$0800,$20
	spno	$10,$0d,$0820,$c0
	spno	$10,$0d,$0820,$e0
	spno	$10,$0d,$0820,$00

;------------------------------------------------------------------------------
ochidaipat:
	dc.w	ochidaisp00-ochidaipat
	dc.w	ochidaisp01-ochidaipat
ochidaisp00:
; OCHIDAI          Hsize 064 Vsize 048
	dc.b	$00,$04

	spno	$f0,$0d,$0000,$e0
	spno	$f0,$0d,$0800,$00
	spno	$00,$09,$0008,$f0
	spno	$00,$0b,$000e,$08

ochidaisp01:
; OCHIDAI          Hsize 064 Vsize 048
	dc.b	$00,$06

	spno	$f0,$05,$0000,$e0
	spno	$f0,$05,$0004,$f0
	spno	$f0,$05,$0804,$00
	spno	$f0,$05,$0800,$10
	spno	$00,$09,$0008,$f0
	spno	$00,$0b,$000e,$08

;------------------------------------------------------------------------------
kuzurepat:
	dc.w	kuzuresp00-kuzurepat
	dc.w	kuzuresp01-kuzurepat
kuzuresp00:
; KUZURE           Hsize 064 Vsize 032
	dc.b	$00,$04

	spno	$f0,$0d,$0055,$e0
	spno	$f0,$0d,$0855,$00
	spno	$00,$0d,$00a3,$e0
	spno	$00,$0d,$08a3,$00

kuzuresp01:
; KUZURE           Hsize 064 Vsize 032
	dc.b	$00,$08

	spno	$f0,$05,$0055,$e0
	spno	$f0,$05,$0059,$f0
	spno	$f0,$05,$0859,$00
	spno	$f0,$05,$0855,$10
	spno	$00,$05,$00a3,$e0
	spno	$00,$05,$00a7,$f0
	spno	$00,$05,$08a7,$00
	spno	$00,$05,$08a3,$10

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
