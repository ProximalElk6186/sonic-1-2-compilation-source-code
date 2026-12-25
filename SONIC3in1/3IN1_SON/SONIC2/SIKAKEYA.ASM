;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	sikakeya,sikakeyapat
	xref	actionsub,frameout,speedset2,patchg
	xref	soundset,actwkchk,frameoutchk,dualmodesub
	xref	emycol_d,emycol_r,emycol_l,emycol_u,scronchk

yposi_m		equ	$30
sikakeyatimer	equ	$32

*	globals	on
;------------------------------------------------------------------------------
sikakeya:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	sikakeya_move_tbl(pc,d0.w),d1
	jmp	sikakeya_move_tbl(pc,d1.w)
sikakeya_move_tbl:
	dc.w	sikakeyainit-sikakeya_move_tbl
	dc.w	sikakeyamove-sikakeya_move_tbl
	dc.w	sikakeyamove2-sikakeya_move_tbl
	dc.w	sikakeyatama-sikakeya_move_tbl
	dc.w	sikakeyatama2-sikakeya_move_tbl
*sikakeyatbl:
*	dc.b	1*30,2*30,3*30,4*30,5*30,6*30,7*30,8*30
sikakeyainit:
	addq.b	#word,r_no0(a0)
	move.l	#sikakeyapat,patbase(a0)
	move.w	#$0417,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#1,patno(a0)

*	move.b	userflag(a0),d0
*	andi.w	#$0f,d0
*	move.b	sikakeyatbl(pc,d0.w),pattimm(a0)
*	move.b	pattimm(a0),pattim(a0)
	andi.b	#$0f,userflag(a0)
sikakeyamove:
	cmpi.b	#2,mstno(a0)
	beq.b	?jump01
	moveq	#0,d2
	lea	playerwk,a1
	bsr.b	?sub
	lea	playerwk2,a1
	bsr.b	?sub
	tst.b	d2
	bne.b	?jump00
	tst.b	mstno(a0)
	beq.b	?jump00
	moveq	#2,d2
?jump00:
	move.b	d2,mstno(a0)
?jump01:
	lea	sikakeyachg,a1
	jsr	patchg	;@@@	bsr.w	patchg
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
?sub:
	move.w	xposi(a0),d0
	sub.w	xposi(a1),d0
	bcc.b	?jump
	neg.w	d0
?jump:
	cmpi.w	#8*8,d0
	bcc.b	?jump2
	moveq	#1,d2
?jump2:
	rts

sikakeyamove2:
*	bsr.w	scronchk
*	bne.b	?end			;z=0:ok	z=1:no
	jsr	actwkchk	;@@@	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	actno(a0),actno(a1)
	addq.b	#word*3,r_no0(a1)
	move.l	patbase(a0),patbase(a1)
	move.w	sproffset(a0),sproffset(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	actflg(a0),actflg(a1)
	move.b	cddat(a0),cddat(a1)
	move.w	#$db,d0			;sikake ya sound
	jsr	soundset
?worknai:
	subq.b	#word,r_no0(a0)
?end:
	lea	sikakeyachg,a1
	jsr	patchg	;@@@	bsr.w	patchg
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
sikakeyatama:
	addq.b	#word,r_no0(a0)
	move.b	#8,sprvs(a0)
	move.b	#16,sprhs(a0)
	move.b	#4,sprpri(a0)
	move.b	#$80+27,colino(a0)
	move.b	#$10/2,sprhsize(a0)
	move.b	#0,patno(a0)
	move.w	#$400,xspeed(a0)
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	xspeed(a0)
?jump:
	move.w	#$ae,d0
	jsr	soundset
sikakeyatama2:
	jsr	speedset2	;@@@	bsr.w	speedset2
	btst.b	#cd_right,cddat(a0)
	bne.b	sikakeya_right
sikakeya_left:
	moveq	#-8,d3
	bsr.w	emycol_l
	tst.w	d1
	bmi.w	sikakeyaframeout
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
sikakeyaframeout:
*	addq.l	#4,sp
	jmp	frameout	;@@@	bra.w	frameout
sikakeya_right:
	moveq	#8,d3
	bsr.w	emycol_r
	tst.w	d1
	bmi.w	sikakeyaframeout
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
;------------------------------------------------------------------------------
sikakeyachg:
	dc.w	sikakeyachg00-sikakeyachg
	dc.w	sikakeyachg01-sikakeyachg
	dc.w	sikakeyachg02-sikakeyachg
sikakeyachg00:
	dc.b	32-1	;timer
	dc.b	01,-1
sikakeyachg01:
	dc.b	04-1	;timer
	dc.b	01,02,-1
sikakeyachg02:
	dc.b	08-1	;timer
	dc.b	03,04,-4,04,03,01,-3,00

;------------------------------------------------------------------------------
sikakeyapat:
	dc.w	sikakeyasp00-sikakeyapat
	dc.w	sikakeyasp01-sikakeyapat
	dc.w	sikakeyasp02-sikakeyapat
	dc.w	sikakeyasp03-sikakeyapat
	dc.w	sikakeyasp04-sikakeyapat
sikakeyasp00:
; YA               Hsize 032 Vsize 008
	dc.b	$00,$01

	spno	$fc,$0c,$2000,$f0

sikakeyasp01:
; HASHIRA          Hsize 024 Vsize 016
	dc.b	$00,$02

	spno	$f8,$09,$2004,$f0
	spno	$f8,$01,$200b,$08

sikakeyasp02:
; HASHIRA          Hsize 024 Vsize 016
	dc.b	$00,$03

; 1                Hsize 008 Vsize 008
	spno	$fc,$00,$000a,$fc
	spno	$f8,$09,$2004,$f0
; 11               Hsize 008 Vsize 016
	spno	$f8,$01,$200b,$08


sikakeyasp03:
; HASHIRA          Hsize 024 Vsize 016
	dc.b	$00,$02

	spno	$f8,$09,$2004,$f0
; 22               Hsize 008 Vsize 016
	spno	$f8,$01,$200d,$08

sikakeyasp04:
; HASHIRA          Hsize 024 Vsize 016
	dc.b	$00,$02

	spno	$f8,$09,$2004,$f0
; 33               Hsize 008 Vsize 016
	spno	$f8,$01,$200f,$08


;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
