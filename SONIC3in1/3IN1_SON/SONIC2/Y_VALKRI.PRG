
	xdef	y_valkrie
	xdef	valkrie_pt


*********************************************************
*							*
*	VALKRIE						*
*							*
*********************************************************
init		set	0
wait		set	2
pg_adr_wk	set	$2e	;4:
y_valkrie:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_valkrie_init-?act_tbl
		dc.w	y_valkrie_wait-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_valkrie_init:
		bsr	y_emy_init
		move.b	#$01,patno(a0)
		move.w	#-$0300,xspeed(a0)
		bclr	#af_udrev,actflg(a0)
		beq.b	?100
		move.w	#-$0500,xspeed(a0)
	?100:
		lea	val_jet_pg,a1
		move.l	a1,pg_adr_wk(a0)
		bra	set_jet

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_valkrie_wait:
		jsr	speedset2	;@@@		bsr	speedset2
		bsr	speedset_10
		bra	foutchk_10
	



*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_valkrie_init_tbl:
	dc.l	valkrie_pt	; PATTERN DATA ADDRESS
	dc.w	valkrie_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$40/2		; SPRITE H SIZE
	dc.b	8		; COLLISION DATA

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
valkrie_pt:
	dc.w	valkrie_pt00-valkrie_pt
	dc.w	valkrie_pt01-valkrie_pt

valkrie_pt00:
; V1               Hsize 072 Vsize 040
	dc.b	$00,$04

	spno	$f4,$0d,$8000,$dc
	spno	$ec,$04,$8008,$0c
	spno	$f4,$0d,$800a,$fc
	spno	$04,$08,$8012,$fc

valkrie_pt01:
; V2               Hsize 072 Vsize 040
	dc.b	$00,$05

	spno	$f4,$0d,$8000,$dc
	spno	$ec,$04,$8008,$0c
	spno	$f4,$0d,$800a,$fc
	spno	$04,$08,$8015,$0c
	spno	$0c,$00,$8018,$1c

