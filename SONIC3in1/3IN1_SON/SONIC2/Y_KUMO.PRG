
	xdef	y_kumobody
	xdef	y_kumofoot
	xdef	y_kumotire
	xdef	y_kumoito
	xdef	y_kumoshot
	xdef	kumo_pt


*********************************************************
*							*
*	KUMO'S BODY					*
*							*
*********************************************************
init		set	0
move		set	2

move0		set	0
wait		set	2
down		set	4
caup		set	6
catch		set	8
leave		set	10

move_time	set	$100-1
wait_time	set	$10
down_time	set	$40

timer_wk	set	$2a	;2:
timer1_wk	set	$2c	;1:
ko_cnt_wk	set	$2d	;1:
sav_x_spd	set	$2e	;2:
catch_flg	set	$30	;1:
leave_flg	set	$31	;1:
catch_wk	set	$32	;2:
swdata_wk	set	$34	;2:
swback_wk	set	$36	;1:
swcnt_wk	set	$37	;1:
swnum_wk	set	$38	;1:
ito_wk		set	$3a	;2:
foot_wk		set	$3c	;2:
tire_wk		set	$3e	;2:

playerflag	equ	$2a		;1: playerflag

y_kumobody:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_kumobody_init-?act_tbl
		dc.w	y_kumobody_move-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_kumobody_init:
		bsr	y_emy_init
		move.w	#-$0040,d0
		btst	#af_lrrev,actflg(a0)
		beq.b	?100
		neg.w	d0
	?100:
		move.w	d0,xspeed(a0)
		move.w	#move_time,timer_wk(a0)
		move.b	#$03-1,ko_cnt_wk(a0)
		lea	kumotire_set_tbl,a2
		bsr	set_actwk2
		lea	kumofoot_set_tbl,a2
		bsr	set_actwk2
		lea	kumoito_set_tbl,a2
		bra	set_actwk2

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_kumobody_move:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)

		jsr	speedset2	;@@@		bsr	speedset2

		moveq	#$00,d0
		moveq	#$10,d1
		movea.w	foot_wk(a0),a1
		bsr	set_ko_posi

		movea.w	tire_wk(a0),a1
		move.w	xposi(a0),xposi(a1)

		movea.w	ito_wk(a0),a1
		move.w	xposi(a0),xposi(a1)

		lea	ito_wk(a0),a2
		bra	kumo_frameout

	?act_tbl:
		dc.w	y_kumobody_move0-?act_tbl
		dc.w	y_kumobody_wait-?act_tbl
		dc.w	y_kumobody_down-?act_tbl
		dc.w	y_kumobody_caup-?act_tbl
		dc.w	y_kumobody_catch-?act_tbl
		dc.w	y_kumobody_leave-?act_tbl


	y_kumobody_move0:
		bsr	chk_pl_dir
		addi.w	#$40,d2
		cmpi.w	#$40*2,d2
		bcc.b	?100
		cmpi.w	#-$80,d3
		bhi.b	?to_wait
	?100:
		subq.w	#$01,timer_wk(a0)
		bpl.b	?ret
		move.w	#move_time,timer_wk(a0)
		neg.w	xspeed(a0)
		bchg	#af_lrrev,actflg(a0)
		bchg	#af_lrrev,cddat(a0)
	?ret:
		rts
	?to_wait:
		addq.b	#word,r_no1(a0)
		move.w	xspeed(a0),sav_x_spd(a0)
		clr.w	xspeed(a0)
		move.b	#wait_time,timer1_wk(a0)
		rts

	y_kumobody_wait:
		subq.b	#$01,timer1_wk(a0)
		bmi.b	?to_down
		rts
	?to_down:
		addq.b	#word,r_no1(a0)
		move.w	#$0200,yspeed(a0)
		move.b	#down_time,timer1_wk(a0)
		rts

	y_kumobody_down:
		tst.b	catch_flg(a0)
		bne.b	?to_caup
		subq.b	#$01,timer1_wk(a0)
		beq.b	?to_move0
		cmpi.b	#down_time/2,timer1_wk(a0)
		bne.b	?100
		neg.w	yspeed(a0)
	?100:
		lea	kumo_pg,a1
		jmp	patchg	;@@@		bra	patchg
	?to_move0:
		move.b	#move0,r_no1(a0)
		clr.w	yspeed(a0)
		move.w	sav_x_spd(a0),xspeed(a0)
		move.b	#$00,patno(a0)
		rts
	?to_caup:
		addq.b	#word,r_no1(a0)
		movea.w	catch_wk(a0),a1
		move.b	#$81,playerflag(a1)
		clr.w	xspeed(a1)
		clr.w	yspeed(a1)
		move.b	#14,mstno(a1)
		move.b	#$01,patno(a0)
		tst.w	yspeed(a0)
		bmi.b	?200
		neg.w	yspeed(a0)
		move.b	timer1_wk(a0),d0
		subi.b	#down_time,d0
		neg.w	d0
		addq.b	#$01,d0
		move.b	d0,timer1_wk(a0)
	?200:
		move.b	#$01,timer_wk(a0)
		move.b	#$10,timer_wk+1(a0)
		move.b	#$20,swcnt_wk(a0)
		rts

	y_kumobody_caup:
		bsr	kumo_flash
		bsr	leave_sub
		subq.b	#$01,timer1_wk(a0)
		beq.b	?to_catch
		rts
	?to_catch:
		addq.b	#word,r_no1(a0)
		clr.w	yspeed(a0)
		rts

	y_kumobody_catch:
		bsr	kumo_flash
		bra	leave_sub
		rts

	y_kumobody_leave:
		bra	kumo_flash


*********************************************************
*							*
*	KUMO'S FOOT					*
*							*
*********************************************************
init		set	0
wait		set	2
oya_adr_wk	set	$2c	;2:
y_kumofoot:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_kumofoot_init-?act_tbl
		dc.w	y_kumofoot_wait-?act_tbl
		dc.w	y_kumofoot_catch-?act_tbl
		dc.w	y_kumofoot_leave-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_kumofoot_init:
		bsr	y_emy_init
		move.b	#$03,patno(a0)
		rts

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_kumofoot_wait:
		movea.w	oya_adr_wk(a0),a1
		cmpi.b	#y_kumobody_act,(a1)
		bne.w	frameout_	;@@@		bne.w	frameout

	*** SET ACTFLG ***
		bsr	set_actflg	;NEED a1

	*** SET PATTERN NUMBER ***
		movea.w	oya_adr_wk(a0),a1
		move.b	patno(a1),d0
		addq.b	#$03,d0
		move.b	d0,patno(a0)

	*** CHECK COLLISION ***
		move.b	colicnt(a0),d0
		beq.b	?100
		clr.b	colicnt(a0)
;		cmpi.b	#$04,d0
;		bne.b	?chk
;	?loop0:
;		nop
;		bra	?loop0	
;
;	?chk:
		cmpi.b	#$04,r_no1(a1)
		bne.b	?100

	*** COLLISION ***
		andi.b	#$03,d0
		beq.b	?100
		clr.b	colino(a0)
		addq.b	#word,r_no0(a0)
		add.w	d0,d0
		st.b	catch_flg(a1)
		move.w	?ram_tbl-2(pc,d0.w),catch_wk(a1)
		move.w	?swdata_tbl-2(pc,d0.w),swdata_wk(a1)
	?100:
		jmp	actionsub	;@@@		bra	actionsub

	?ram_tbl:
		dc_3w	playerwk,playerwk2,playerwk
;;;@@@		dc.w	playerwk,playerwk2,playerwk
	?swdata_tbl:
		dc_3w	swdata1,swdata2,swdata1
;;;@@@		dc.w	swdata1,swdata2,swdata1

	*************************************************
	*						*
	*	CATCH					*
	*						*
	*************************************************
	y_kumofoot_catch:
		movea.w	oya_adr_wk(a0),a1
		move.w	catch_wk(a1),d0
		beq.b	?to_leave
		movea.w	d0,a2
		cmpi.b	#y_kumobody_act,(a1)
		bne.b	?frameout
		move.w	xposi(a0),xposi(a2)
		move.w	yposi(a0),yposi(a2)
		jmp	actionsub	;@@@		bra	actionsub
	?frameout:
		move.b	#$00,playerflag(a2)
		bset	#cd_jump,cddat(a2)
		bra	frameout_	;@@@		bra	frameout
	?to_leave:
		addq.b	#word,r_no0(a0)
		jmp	actionsub	;@@@		bra	actionsub

	*************************************************
	*						*
	*	LEAVE					*
	*						*
	*************************************************
	y_kumofoot_leave:
		movea.w	oya_adr_wk(a0),a1
		cmpi.b	#y_kumobody_act,(a1)
		bne.w	frameout_	;@@@		bne.w	frameout
		jmp	actionsub	;@@@		bra	actionsub


*********************************************************
*							*
*	KUMO'S TIRE					*
*							*
*********************************************************
init		set	0
wait		set	2
y_kumotire:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_kumotire_init-?act_tbl
		dc.w	y_kumotire_wait-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_kumotire_init:
		bsr	y_emy_init
		move.b	#$02,patno(a0)
		subi.w	#$0c,yposi(a0)
		rts

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_kumotire_wait:
		movea.w	oya_adr_wk(a0),a1
		cmpi.b	#y_kumobody_act,(a1)
		bne.w	frameout_	;@@@		bne.w	frameout
		jmp	actionsub	;@@@		bra	actionsub
	
*********************************************************
*							*
*	KUMO'S ITO					*
*							*
*********************************************************
init		set	0
wait		set	2
y_kumoito:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_kumoito_init-?act_tbl
		dc.w	y_kumoito_wait-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_kumoito_init:
		bsr	y_emy_init
		subq.w	#$08,yposi(a0)
		rts

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_kumoito_wait:
		movea.w	oya_adr_wk(a0),a1

		cmpi.b	#y_kumobody_act,(a1)
		bne.w	frameout_	;@@@		bne.w	frameout

		move.w	yposi(a1),d0
		sub.w	yposi(a0),d0
		bmi.b	?100
		lsr.w	#4,d0
		move.b	d0,patno(a0)
	?100:
		jmp	actionsub	;@@@		bra	actionsub
	
*********************************************************
*							*
*	KUMO'S SHOT					*
*							*
*********************************************************
init		set	0
wait		set	2
y_kumoshot:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_kumoshot_init-?act_tbl
		dc.w	y_kumoshot_wait-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_kumoshot_init:
		bra	y_emy_init

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_kumoshot_wait:
		jmp	frameoutchk	;@@@		bra	frameoutchk
	


*********************************************************
*							*
*	LEAVE SUBRUTIN					*
*							*
*********************************************************
leave_sub:
		movea.w	swdata_wk(a0),a1
		move.w	(a1),d0
		tst.b	leave_flg(a0)
		beq.b	?no_switch
		subq.b	#$01,swcnt_wk(a0)
		beq.b	?chk_leave
		move.b	swback_wk(a0),d1
		andi.b	#$000c,d0
		beq.b	?ret
		cmp.b	d1,d0
		beq.b	?ret
		move.b	d0,swback_wk(a0)
		addq.b	#$01,swnum_wk(a0)
	?ret:
		rts

	?no_switch:
		andi.b	#$000c,d0
		beq.b	?ret
		nop
		st.b	leave_flg(a0)
		move.b	d0,swback_wk(a0)
		nop
		rts

	?chk_leave:
		cmpi.b	#$04,swnum_wk(a0)
		bcs.b	?100
		move.b	#leave,r_no1(a0)
		clr.w	yspeed(a0)
		clr.b	colino(a0)
		movea.w	catch_wk(a0),a2
		move.b	#$00,playerflag(a2)
		bset	#cd_jump,cddat(a2)
		move.b	#$00,mstno(a2)
		clr.w	catch_wk(a0)
	?100:
		move.b	#$20,swcnt_wk(a0)
		clr.b	leave_flg(a0)
		clr.b	swnum_wk(a0)
		rts

*********************************************************
*							*
*	KUMO FLASH					*
*							*
*********************************************************
kumo_flash:
		subq.b	#$01,timer_wk(a0)
		bne.b	?100
		move.b	timer_wk+1(a0),timer_wk(a0)
		subq.b	#$01,timer_wk+1(a0)
		beq.b	?200
		bchg	#5,sproffset(a0)
	?100:
		rts
	?200:
		move.b	#bakuhatu_act,actno(a0)
		move.b	#$02,r_no0(a0)
		bset	#5,sproffset(a0)
		move.w	catch_wk(a0),d0
		beq.b	?ret
		movea.w	d0,a2
		move.b	#$00,playerflag(a2)
		bset	#cd_jump,cddat(a2)
		move.b	#11,colino(a0)
	?ret:
		rts


*********************************************************
*							*
*	FRAMEOUT KO ACTWK				*
*							*
*********************************************************
kumo_frameout:
		tst.w	dualmode		; dual mode check
		beq.b	?frameoutd
		jmp	actionsub	;@@@		bra.w	actionsub
	?frameoutd:
		move.w	xposi(a0),d0
		andi.w	#$ff80,d0
		sub.w	scrahposit,d0
		cmpi.w	#$280,d0
		bhi.w	?frameout
		jmp	actionsub	;@@@		bra.w	actionsub
	?frameout:
		lea	flagworkcnt,a3
		moveq	#0,d0
		move.b	cdsts(a0),d0
		beq.b	?100
		bclr.b	#7,2(a3,d0.w)
	?100:
		tst.b	catch_flg(a0)
		beq.b	?200
		movea.w	catch_wk(a0),a3
		move.b	#$00,playerflag(a3)
		bset	#cd_jump,cddat(a3)
	?200:
		moveq	#$00,d6
		move.b	ko_cnt_wk(a0),d6
	?loop0:
		movea.w	(a2)+,a1
		jsr	frameout2	;@@@		bsr.w	frameout2
		dbra	d6,?loop0
		bra.w	frameout_	;@@@		bra.w	frameout


*********************************************************
*							*
*	SET TABLE					*
*							*
*********************************************************
kumotire_set_tbl:
		dc.w	tire_wk
		dc.b	y_kumotire_act,kumotire_ia
kumofoot_set_tbl:
		dc.w	foot_wk
		dc.b	y_kumofoot_act,kumofoot_ia
kumoito_set_tbl:
		dc.w	ito_wk
		dc.b	y_kumoito_act,kumoito_ia

*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_kumobody_init_tbl:
	dc.l	kumo_pt		; PATTERN DATA ADDRESS
	dc.w	kumo_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$20/2		; SPRITE H SIZE
	dc.b	11		; COLLISION DATA

y_kumofoot_init_tbl:
	dc.l	kumo_pt		; PATTERN DATA ADDRESS
	dc.w	kumo_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	1		; PRIORITY LEVEL
	dc.b	$20/2		; SPRITE H SIZE
	dc.b	23+$c0		; COLLISION DATA

y_kumotire_init_tbl:
	dc.l	kumo_pt		; PATTERN DATA ADDRESS
	dc.w	kumo_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$08/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

y_kumoito_init_tbl:
	dc.l	kumoito_pt		; PATTERN DATA ADDRESS
	dc.w	kumo_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	5		; PRIORITY LEVEL
	dc.b	$08/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
kumo_pg:
	dc.w	kumo_pg00-kumo_pg
kumo_pg00:
	dc.b	08-1	;timer
	dc.b	00,01,-1
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
kumo_pt:
	dc.w	kumo_pt00-kumo_pt
	dc.w	kumo_pt01-kumo_pt
	dc.w	kumo_pt02-kumo_pt
	dc.w	kumo_pt03-kumo_pt
	dc.w	kumo_pt04-kumo_pt
	dc.w	kumo_pt05-kumo_pt
	dc.w	kumo_pt06-kumo_pt

kumoito_pt:
	dc.w	kumoito_pt00-kumoito_pt
	dc.w	kumoito_pt01-kumoito_pt
	dc.w	kumoito_pt02-kumoito_pt
	dc.w	kumoito_pt03-kumoito_pt
	dc.w	kumoito_pt04-kumoito_pt
	dc.w	kumoito_pt06-kumoito_pt
	dc.w	kumoito_pt05-kumoito_pt
	dc.w	kumoito_pt07-kumoito_pt
	dc.w	kumoito_pt07-kumoito_pt

kumo_pt00:
; BODY1            Hsize 040 Vsize 016
	dc.b	$00,$03

	spno	$f8,$01,$0000,$e5
	spno	$f8,$0d,$0002,$ed
	spno	$08,$09,$001d,$f1

kumo_pt01:
; BODY1            Hsize 040 Vsize 016
	dc.b	$00,$03

	spno	$f8,$01,$0000,$e5
	spno	$f8,$0d,$0002,$ed
	spno	$08,$0d,$0023,$f1

kumo_pt02:
; TIYA             Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$000a,$fc

kumo_pt03:
; ASHI_A1          Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$09,$000f,$f9

kumo_pt04:
; ASHI_A2          Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0015,$f9

kumo_pt05:
; TAMA1            Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$002b,$fc

kumo_pt06:
; TAMA2            Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$002c,$fc


kumoito_pt00:
; ITO              Hsize 008 Vsize 032
	dc.b	$00,$01

	spno	$00,$01,$000b,$fc

kumoito_pt01:
; ITO              Hsize 008 Vsize 032
	dc.b	$00,$01

	spno	$00,$03,$000b,$fc

kumoito_pt02:
; ITO              Hsize 008 Vsize 032
	dc.b	$00,$02

	spno	$00,$01,$000b,$fc
	spno	$10,$03,$000b,$fc

kumoito_pt03:
; ITO              Hsize 008 Vsize 032
	dc.b	$00,$02

	spno	$00,$03,$000b,$fc
	spno	$20,$03,$000b,$fc

kumoito_pt04:
; ITO              Hsize 008 Vsize 032
	dc.b	$00,$03

	spno	$00,$01,$000b,$fc
	spno	$10,$03,$000b,$fc
	spno	$30,$03,$000b,$fc

kumoito_pt05:
; ITO              Hsize 008 Vsize 032
	dc.b	$00,$03

	spno	$00,$03,$000b,$fc
	spno	$20,$03,$000b,$fc
	spno	$40,$03,$000b,$fc

kumoito_pt06:
; ITO              Hsize 008 Vsize 032
	dc.b	$00,$04

	spno	$00,$01,$000b,$fc
	spno	$10,$03,$000b,$fc
	spno	$30,$03,$000b,$fc
	spno	$50,$03,$000b,$fc

kumoito_pt07:
; ITO              Hsize 008 Vsize 032
	dc.b	$00,$04

	spno	$00,$03,$000b,$fc
	spno	$20,$03,$000b,$fc
	spno	$40,$03,$000b,$fc
	spno	$60,$03,$000b,$fc

kumoito_pt08
; ITO              Hsize 008 Vsize 032
	dc.b	$00,$05

	spno	$00,$01,$000b,$fc
	spno	$10,$03,$000b,$fc
	spno	$30,$03,$000b,$fc
	spno	$50,$03,$000b,$fc
	spno	$70,$03,$000b,$fc
