
	xdef	y_coockdai
	xdef	y_coock
	xdef	coock_pt


*********************************************************
*							*
*	COOCK DAI					*
*							*
*********************************************************
init		set	0
wait0		set	2
wait1		set	4
y_coockdai:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_coockdai_init-?act_tbl
		dc.w	y_coockdai_wait0-?act_tbl
*		dc.w	y_coockdai_wait1-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_coockdai_init:
		bsr	y_emy_init
		move.b	#12,patno(a0)
		rts

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_coockdai_wait0:
		move.w	#($20+22)/2,d1
		move.w	#$10/2,d2
		move.w	#$08,d3
		move.w	xposi(a0),d4
		jsr	atariridesub	;@@@		bsr	atariridesub
		jmp	frameoutchk	;@@@		bra	frameoutchk

	ifnz	0

		bsr	coockdai_ride

;		bsr	chk_pl_dir
;		addi.w	#$60,d2
;		cmpi.w	#$60*2,d2
;		bcs.w	set_coock

		tst.b	actflg(a0)
		bmi.w	set_coock
		jmp	frameoutchk	;@@@		bra	frameoutchk

	coockdai_ride:
		move.w	#($20+22)/2,d1
		move.w	#$10/2,d2
		move.w	#$08,d3
		move.w	xposi(a0),d4
		jmp	atariridesub	;@@@		bra	atariridesub
	
	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_coockdai_wait1:
		bsr	coockdai_ride
		jmp	frameoutchk	;@@@		bra	frameoutchk
	endif



*********************************************************
*							*
*	COOCK						*
*							*
*********************************************************
init		set	0
wait0		set	2
cmup		set	4
canon		set	6
wait1		set	8
shot		set	10
wait_init	set	12

timer_wk	set	$2a	;1:
oya_adr_wk	set	$2c	;2:
y_coock:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_coock_init-?act_tbl
		dc.w	y_coock_wait0-?act_tbl
		dc.w	y_coock_cmup-?act_tbl
		dc.w	y_coock_canon-?act_tbl
		dc.w	y_coock_wait1-?act_tbl
		dc.w	y_coock_shot-?act_tbl
		dc.w	y_coock_wait_init-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_coock_init:
		bsr	y_emy_init
		move.b	#21,patno(a0)
		btst	#af_lrrev,actflg(a0)
		beq.b	?ret
		bset	#af_lrrev,cddat(a0)
	?ret:
		rts

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_coock_wait0:
		bsr	chk_pl_dir
		addi.w	#$80,d2
		cmpi.w	#$80*2,d2
		bcs.b	?to_cmup
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_cmup:
		addq.b	#word,r_no0(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	COOCK COMES UP				*
	*						*
	*************************************************
	y_coock_cmup:
		move.b	r_no0(a0),d2
		lea	coock_cmup_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		cmp.b	r_no0(a0),d2
		bne.b	?to_canon
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_canon:
		lea	patno(a0),a1
		clr.l	(a1)
		clr.w	4(a1)
		move.b	#08,(a1)
		move.b	#$06,colino(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	COOCK'S CANNON  COMES UP		*
	*						*
	*************************************************
	y_coock_canon:
		lea	coock_canon_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	frameoutchk	;@@@		bra	frameoutchk
	
	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_coock_wait1:
		tst.b	timer_wk(a0)
		beq.b	?to_shot
		subq.b	#$01,timer_wk(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_shot:
		addq.b	#word,r_no0(a0)
		lea	patno(a0),a1
		clr.l	(a1)
		clr.w	4(a1)
		move.b	#11,(a1)
		bsr	set_eggshot
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	SHOT					*
	*						*
	*************************************************
	y_coock_shot:
		lea	coock_shot_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	WAIT INITIAL				*
	*						*
	*************************************************
	y_coock_wait_init:
		move.b	#wait1,r_no0(a0)
		move.b	#$40,timer_wk(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk


	ifnz	0
*********************************************************
*							*
*	SET COOCK					*
*							*
*********************************************************
set_coock:
		addq.b	#word,r_no0(a0)
		jsr	actwkchk2	;@@@		bsr	actwkchk2
		bne.b	?ret
		move.b	#y_coock_act,actno(a1)
		move.b	#coock_ia,userflag(a1)
		move.w	a0,oya_adr_wk(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		subi.w	#$18,yposi(a1)
	?ret:
		rts
	endif


*********************************************************
*							*
*	SET COOCK					*
*							*
*********************************************************
set_eggshot:
		jsr	actwkchk2	;@@@		bsr	actwkchk2
		bne.b	?ret
		move.b	#y_shot_act,actno(a1)
		move.b	#13,patno(a1)
		move.b	#eggshot_ia,userflag(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		addi.w	#$000b,yposi(a1)
		move.w	#-$0200,d0
		move.w	#-$0008,d1
		btst	#af_lrrev,actflg(a0)
		beq.b	?100
		neg.w	d0
		neg.w	d1
	?100:
		move.w	d0,xspeed(a1)
		add.w	d1,xposi(a1)
		lea	eggshot_move_sub,a2
		move.l	a2,move_prg_wk(a1)
	?ret:
		rts


*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_coockdai_init_tbl:
	dc.l	coock_pt	; PATTERN DATA ADDRESS
	dc.w	coock_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$30/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

y_coock_init_tbl:
	dc.l	coock_pt	; PATTERN DATA ADDRESS
	dc.w	coock_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	5		; PRIORITY LEVEL
	dc.b	$20/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
coock_cmup_pg:
	dc.w	coock_pg00-coock_cmup_pg
coock_pg00:
	dc.b	2-1	;timer
	dc.b	00,01,02,03,04,05,06,07,-4
;;;	even

coock_canon_pg:
	dc.w	coock_pg01-coock_canon_pg
coock_pg01:
	dc.b	2-1	;timer
	dc.b	08,09,10,11,11,11,11,-4
;;;	even

coock_shot_pg:
	dc.w	coock_pg02-coock_shot_pg
coock_pg02:
	dc.b	4-1	;timer
	dc.b	10,11,-4
;;;	even

eggshot_pg:
	dc.w	eggshot_pg00-eggshot_pg
eggshot_pg00:
	dc.b	4-1	;timer
	dc.b	13,14,15,16,17,18,19,20,-1
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
coock_pt:
	dc.w	coock_pt00-coock_pt
	dc.w	coock_pt01-coock_pt
	dc.w	coock_pt02-coock_pt
	dc.w	coock_pt03-coock_pt
	dc.w	coock_pt04-coock_pt
	dc.w	coock_pt05-coock_pt
	dc.w	coock_pt06-coock_pt
	dc.w	coock_pt07-coock_pt
	dc.w	coock_pt08-coock_pt
	dc.w	coock_pt09-coock_pt
	dc.w	coock_pt10-coock_pt
	dc.w	coock_pt11-coock_pt
	dc.w	coockdai_pt00-coock_pt
	dc.w	eggshot_pt00-coock_pt
	dc.w	eggshot_pt01-coock_pt
	dc.w	eggshot_pt02-coock_pt
	dc.w	eggshot_pt03-coock_pt
	dc.w	eggshot_pt04-coock_pt
	dc.w	eggshot_pt05-coock_pt
	dc.w	eggshot_pt06-coock_pt
	dc.w	eggshot_pt07-coock_pt
	dc.w	coock_pt12-coock_pt



coock_pt00:
; BODY             Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$0c,$0d,$2000,$f0

coock_pt01:
; BODY             Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$08,$0d,$2000,$f0

coock_pt02:
; BODY             Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$04,$0d,$2000,$f0

coock_pt03:
; BODY             Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$00,$0d,$2000,$f0
	spno	$10,$0d,$2008,$f0

coock_pt04:
; BODY             Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$fc,$0d,$2000,$f0
	spno	$0c,$0d,$2008,$f0

coock_pt05:
; BODY             Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f8,$0d,$2000,$f0
	spno	$08,$0d,$2008,$f0

coock_pt06:
; BODY             Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f4,$0d,$2000,$f0
	spno	$04,$0d,$2008,$f0

coock_pt07:
; BODY             Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$0d,$2000,$f0
	spno	$00,$0d,$2008,$f0

coock_pt08:
; BODY             Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0,$0d,$2000,$f0
	spno	$00,$0d,$2008,$f0
	spno	$07,$00,$2010,$ee

coock_pt09:
; BODY             Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0,$0d,$2000,$f0
	spno	$00,$0d,$2008,$f0
	spno	$07,$00,$2010,$ec

coock_pt10:
; BODY             Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0,$0d,$2000,$f0
	spno	$00,$0d,$2008,$f0
	spno	$07,$00,$2010,$ea

coock_pt11:
; BODY             Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0,$0d,$2000,$f0
	spno	$00,$0d,$2008,$f0
	spno	$07,$00,$2010,$e8

coockdai_pt00:
; DAI              Hsize 048 Vsize 016
	dc.b	$00,$02

	spno	$f8,$09,$6011,$e8
	spno	$f8,$09,$6811,$00

eggshot_pt00:
; E1               Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$0017,$fc

eggshot_pt01:
; E2               Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$0018,$fc

eggshot_pt02:
; E3               Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$0019,$fc

eggshot_pt03:
; E4               Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$1018,$fc

eggshot_pt04:
; E5               Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$1017,$fc

eggshot_pt05:
; E6               Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$1818,$fc

eggshot_pt06:
; E7               Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$0819,$fc

eggshot_pt07:
; E8               Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$0818,$fc

coock_pt12:
; BODY             Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$10,$0d,$2000,$f0
