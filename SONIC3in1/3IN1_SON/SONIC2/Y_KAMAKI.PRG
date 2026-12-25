
	xdef	y_kamakiri
	xdef	y_kamashot
	xdef	kamakiri_pt


*********************************************************
*							*
*	KAMAKIRI					*
*							*
*********************************************************
init		set	0
move		set	2
wait		set	4
shot		set	6
wait_time	set	60-1
timer_wk	set	$2a	;1:
shot0_wk	set	$3c
shot1_wk	set	$3e
y_kamakiri:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_kamakiri_init-?act_tbl
		dc.w	y_kamakiri_move-?act_tbl
		dc.w	y_kamakiri_wait-?act_tbl
		dc.w	y_kamakiri_shot_wait-?act_tbl
		dc.w	y_kamakiri_shot-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_kamakiri_init:
		bsr	y_emy_init
		move.w	#-$0040,d0
		btst	#af_lrrev,actflg(a0)
		beq.b	?100
		neg.w	d0
	?100:
		move.w	d0,xspeed(a0)
		move.b	#$10,sprvs(a0)
		move.b	#$10,sprhs(a0)
		rts

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_kamakiri_move:
		tst.b	actflg(a0)
		bpl.b	?100
	*** CHECK SHOT ***
		bsr	chk_pl_dir
		btst	#af_lrrev,actflg(a0)
		beq.b	?50
		subq.w	#$02,d0
	?50:
		tst.w	d0
		bne.b	?100
		addi.w	#$80,d2
		cmpi.w	#$80*2,d2
		bcc.b	?100
		addi.w	#$40,d3
		cmpi.w	#$40*2,d3
		bcs.b	?to_shot
	?100:

	*** SET SPEED ***
		jsr	speedset2	;@@@		bsr	speedset2

	*** CHECK FIX COLLISION ***
		jsr	emycol_d
		cmpi.w	#-8,d1
		blt.b	?to_wait
		cmpi.w	#12,d1
		bge.b	?to_wait
		add.w	d1,yposi(a0)

	*** CHANGE PATTERN ***
		lea	kamakiri_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	frameoutchk	;@@@		bra	frameoutchk

	?to_wait:
		addq.b	#word,r_no0(a0)
		move.b	#wait_time,timer_wk(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	?to_shot:
		addq.b	#word*2,r_no0(a0)
		move.b	#$03,patno(a0)
		move.b	#$08,timer_wk(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_kamakiri_wait:
		subq.b	#$01,timer_wk(a0)
		bmi.b	?to_move
		jmp	frameoutchk	;@@@		bra	frameoutchk

	?to_move:
		subq.b	#word,r_no0(a0)
		neg.w	xspeed(a0)
		bchg	#cd_right,cddat(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	SHOT WAIT				*
	*						*
	*************************************************
	y_kamakiri_shot_wait:
		subq.b	#$01,timer_wk(a0)
		bmi.b	?set_shot
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?set_shot:
		addq.b	#word,r_no0(a0)
		move.b	#$04,patno(a0)
		bsr	set_kamashot
		jmp	frameoutchk	;@@@		bra	frameoutchk


	*************************************************
	*						*
	*	SHOT					*
	*						*
	*************************************************
	y_kamakiri_shot:
		jmp	frameoutchk	;@@@		bra	frameoutchk




*********************************************************
*							*
*	KAMAKIRI'S KAMA					*
*							*
*********************************************************
init		set	0
move		set	2
fall		set	4
move_time	set	60*2

timer_wk	set	$2a	;2:
oya_adr_wk	set	$2c	;2:
my_num_wk	set	$2e	;2:
y_kamashot:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_kamashot_init-?act_tbl
		dc.w	y_kamashot_move-?act_tbl
		dc.w	y_kamashot_fall-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_kamashot_init:
		bsr	y_emy_init
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_kamashot_move:
		tst.b	actflg(a0)
		bpl.w	frameout_	;@@@		bpl.w	frameout
	*** DEC MOVEING COUNTER ***
		subq.w	#$01,timer_wk(a0)
		bmi.b	fall_ini

	*** CHECK OYA ADDRESS ***
		movea.w	oya_adr_wk(a0),a1
		cmpi.b	#y_kamakiri_act,(a1)
		bne.b	fall_ini

		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)

	*** SET SPEED ***
		jsr	speedset2	;@@@		bsr	speedset2

	*** CHANGE PATTERN ***
		lea	kamashot_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	frameoutchk	;@@@		bra	frameoutchk

	?act_tbl:
		dc.w	y_kamashot_homing-?act_tbl

	y_kamashot_homing:
		
	*** CHECK DIRECTION ***
		bsr	chk_pl_dir

	*** ADD SPEED ***
		move.w	?speed_tbl(pc,d0.w),d2
		add.w	d2,xspeed(a0)
		move.w	?speed_tbl(pc,d1.w),d2
		add.w	d2,yspeed(a0)
		move.w	#$0200,d0
		move.w	d0,d1
		bra	chk_max_speed

	
	?speed_tbl:
		dc.w	-$0010,$0010

	fall_ini:
		addq.b	#word,r_no0(a0)
		move.w	#$60,timer_wk(a0)
	*************************************************
	*						*
	*	FALL					*
	*						*
	*************************************************
	y_kamashot_fall:
		subq.w	#$01,timer_wk(a0)
		bmi.w	frameout_	;@@@		bmi.w	frameout
		jsr	speedset	;@@@		bsr	speedset
	*** CHANGE PATTERN ***
		lea	kamashot_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	frameoutchk	;@@@		bra	frameoutchk



*********************************************************
*							*
*	SET KAMA					*
*							*
*********************************************************
set_kamashot:
		lea	shot0_wk(a0),a2
		moveq	#$00,d1
		moveq	#$02-1,d6
	?loop0:
		jsr	actwkchk2	;@@@		bsr.w	actwkchk2
		bne.b	?ret
		move.b	#y_kamashot_act,actno(a1)
		move.b	#kamashot_ia,userflag(a1)
		move.b	actflg(a0),actflg(a1)
		move.b	#$05,patno(a1)
		move.b	#$04,sprpri(a1)
		move.w	#move_time,timer_wk(a1)
		move.w	a0,oya_adr_wk(a1)
		move.w	a1,(a2)+

	*** SET INITIAL SPEED ***
		move.w	#-$0200,d0
		btst	#af_lrrev,actflg(a1)
		beq.b	?100
		neg.w	d0
		bset	#cd_right,cddat(a1)
	?100:
		move.w	d0,xspeed(a1)

	*** SET POSITION ***
		lea	?posi_tbl(pc,d1.w),a3
		move.b	(a3)+,d0
		ext.w	d0
		btst	#af_lrrev,actflg(a1)
		beq.b	?200
		neg.w	d0
	?200:
		add.w	xposi(a0),d0
		move.w	d0,xposi(a1)
		move.b	(a3)+,d0
		ext.w	d0
		add.w	yposi(a0),d0
		move.w	d0,yposi(a1)

		addq.w	#word,d1
		dbra	d6,?loop0
	?ret:
		rts

	?posi_tbl:
		dc.b	$06,$00
		dc.b	$f0,$00


*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_kamakiri_init_tbl:
	dc.l	kamakiri_pt	; PATTERN DATA ADDRESS
	dc.w	kamakiri_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	5		; PRIORITY LEVEL
	dc.b	$20/2		; SPRITE H SIZE
	dc.b	6		; COLLISION DATA

y_kamashot_init_tbl:
	dc.l	kamakiri_pt	; PATTERN DATA ADDRESS
	dc.w	kamakiri_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$20/2		; SPRITE H SIZE
	dc.b	26+$80		; COLLISION DATA

*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
kamakiri_pg:
	dc.w	kamakiri_pg00-kamakiri_pg
kamakiri_pg00:
	dc.b	20-1	;timer
*	dc.b	00,00,01,02,02,01,-1
	dc.b	00,02,-1
;;;	even
kamashot_pg:
	dc.w	kamashot_pg00-kamashot_pg
kamashot_pg00:
	dc.b	4-1	;timer
	dc.b	05,06,07,08,-1
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
kamakiri_pt:
	dc.w	kamakiri_pt00-kamakiri_pt
	dc.w	kamakiri_pt01-kamakiri_pt
	dc.w	kamakiri_pt02-kamakiri_pt
	dc.w	kamakiri_pt03-kamakiri_pt
	dc.w	kamakiri_pt04-kamakiri_pt
	dc.w	kamashot_pt00-kamakiri_pt
	dc.w	kamashot_pt01-kamakiri_pt
	dc.w	kamashot_pt02-kamakiri_pt
	dc.w	kamashot_pt03-kamakiri_pt

kamakiri_pt00:
; BODY1            Hsize 032 Vsize 032
	dc.b	$00,$07

	spno	$f9,$04,$001a,$f4
	spno	$01,$00,$001c,$f4

	spno	$f0,$09,$0000,$f0
	spno	$00,$09,$0006,$f0
	spno	$00,$01,$000c,$08

	spno	$f7,$04,$001a,$e0
	spno	$ff,$00,$001c,$e0

kamakiri_pt01:
; BODY2            Hsize 032 Vsize 032
	dc.b	$00,$07

	spno	$f8,$04,$001a,$f4
	spno	$00,$00,$001c,$f4

	spno	$f0,$09,$0000,$f0
	spno	$00,$09,$000e,$f0
	spno	$00,$01,$000c,$08

	spno	$f8,$04,$001a,$e0
	spno	$00,$00,$001c,$e0

kamakiri_pt02:
; BODY3            Hsize 032 Vsize 032
	dc.b	$00,$07

	spno	$f7,$04,$001a,$f4
	spno	$ff,$00,$001c,$f4

	spno	$f0,$09,$0000,$f0
	spno	$00,$09,$0014,$f0
	spno	$00,$01,$000c,$08

	spno	$f9,$04,$001a,$e0
	spno	$01,$00,$001c,$e0

kamakiri_pt03:
; BODY3            Hsize 032 Vsize 032
	dc.b	$00,$07

	spno	$e0,$04,$181e,$f4
	spno	$e8,$00,$181d,$fc

	spno	$f0,$09,$0000,$f0
	spno	$00,$09,$0006,$f0
	spno	$00,$01,$000c,$08

	spno	$e0,$04,$181e,$e0
	spno	$e8,$00,$181d,$e8

kamakiri_pt04:
; BODY1            Hsize 032 Vsize 032
	dc.b	$00,$03

	spno	$f0,$09,$0000,$f0
	spno	$00,$09,$0006,$f0
	spno	$00,$01,$000c,$08


kamashot_pt00:
; 1                Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$04,$001a,$f0
	spno	$f8,$00,$001c,$f0

kamashot_pt01:
; 2                Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$00,$00,$001d,$f0
	spno	$08,$04,$001e,$f0

kamashot_pt02:
; 3                Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$00,$00,$181c,$08
	spno	$08,$04,$181a,$00

kamashot_pt03:
; 4                Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$04,$181e,$00
	spno	$f8,$00,$181d,$08
