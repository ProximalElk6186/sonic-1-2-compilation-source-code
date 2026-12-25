
	xdef	y_hitode
	xdef	hitode_pt


*********************************************************
*							*
*	HITODE						*
*							*
*********************************************************
init		set	0
wait		set	2
move		set	4
expl		set	6
move_time	set	$40
timer_wk	set	$2a	;1:
y_hitode:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_hitode_init-?act_tbl
		dc.w	y_hitode_wait-?act_tbl
		dc.w	y_hitode_move-?act_tbl
		dc.w	y_hitode_expl-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_hitode_init:
		bra	y_emy_init

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_hitode_wait:
		bsr	chk_pl_dir
	*** H POSITION CHECK ***
		addi.w	#$60,d2
		cmpi.w	#$60*2,d2
		bcc.b	?100
	*** V POSITION CHECK ***
		addi.w	#$40,d3
		cmpi.w	#$40*2,d3
		bcs.b	?to_move
	?100:
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_move:
		addq.b	#word,r_no0(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_hitode_move:
		bsr	chk_pl_dir

	*** H POSITION CHECK ***
		tst.w	d2
		bpl.b	?100
		neg.w	d2
	?100:
		cmpi.w	#$10,d2
		bcs.b	?200
		cmpi.w	#$60,d2
		bcc.b	?200
		move.w	?speed_tbl(pc,d0.w),xspeed(a0)
		bsr	?to_move
	?200:
	*** V POSITION CHECK ***
		tst.w	d3
		bpl.b	?300
		neg.w	d3
	?300:
		cmpi.w	#$10,d3
		bcs.b	?400
		cmpi.w	#$60,d3
		bcc.b	?400
		move.w	?speed_tbl(pc,d1.w),yspeed(a0)
		bsr	?to_move
	?400:
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?speed_tbl:
		dc.w	-$0040,$0040
	?to_move:
		move.b	#expl,r_no0(a0)
		move.b	#move_time,timer_wk(a0)
		rts

	*************************************************
	*						*
	*	EXPLOSION				*
	*						*
	*************************************************
	y_hitode_expl:
		subq.b	#$01,timer_wk(a0)
		bmi.b	?to_baku
		jsr	speedset2	;@@@		bsr	speedset2
		lea	hitode_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_baku:
		move.b	#bakuhatu_act,actno(a0)
		move.b	#$02,r_no0(a0)
		bsr	set_hitoge
		jmp	frameoutchk	;@@@		bra	frameoutchk


*********************************************************
*							*
*	HITOGE						*
*							*
*********************************************************
set_hitoge:
		move.b	#hitoge_ia,d2
		moveq	#$05-1,d6
		lea	hitoge_etc_tbl,a2
		bra	set_manyshot

	hitoge_etc_tbl:
	; H OFFSET , V OFFSET , H SPEED , V SPEED , PATTERN NUMBER , REVERCE DATA
		dc.b	$00,-$08,$00,-$04,$02,$00
		dc.b	$08,-$04,$03,-$01,$03,$01
		dc.b	$08,$08,$03,$03,$04,$01
		dc.b	-$08,$08,-$03,$03,$04,$00
		dc.b	-$08,-$04,-$03,-$01,$03,$00


*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_hitode_init_tbl:
	dc.l	hitode_pt	; PATTERN DATA ADDRESS
	dc.w	hitode_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$20/2		; SPRITE H SIZE
	dc.b	11		; COLLISION DATA

*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
hitode_pg:
	dc.w	hitode_pg00-hitode_pg
hitode_pg00:
	dc.b	2-1	;timer
	dc.b	00,01,-1
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
hitode_pt:
	dc.w	hitode_pt00-hitode_pt
	dc.w	hitode_pt01-hitode_pt
	dc.w	hitoge_pt00-hitode_pt
	dc.w	hitoge_pt01-hitode_pt
	dc.w	hitoge_pt02-hitode_pt

hitode_pt00:
; BODY             Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$07,$0000,$f0
	spno	$f0,$07,$0800,$00

hitode_pt01:
; BODY             Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$fd,$00,$200e,$fc
	spno	$f0,$07,$0000,$f0
	spno	$f0,$07,$0800,$00

hitoge_pt00:
; TOGE1            Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$0008,$fc

hitoge_pt01:
; TOGE2            Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$fc,$04,$000a,$f8

hitoge_pt02:
; TOGE3            Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$000c,$fc
