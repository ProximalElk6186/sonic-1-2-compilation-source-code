
	xdef	y_prosio
	xdef	y_proneck
	xdef	prosio_pt

*********************************************************
*							*
*	PROSIO						*
*							*
*********************************************************
init		set	0
move		set	2
wait0		set	4
wait1		set	6
move_time	set	$80
timer_wk	set	$2a	;1:
sav_buf_wk	set	$2c	;2*5
y_prosio:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_prosio_init-?act_tbl
		dc.w	y_prosio_move-?act_tbl
		dc.w	y_prosio_wait0-?act_tbl
		dc.w	y_prosio_wait1-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_prosio_init:
		bsr	y_emy_init
		move.b	#$02,patno(a0)
		move.w	#-$0020,xspeed(a0)
		move.b	#move_time,timer_wk(a0)
		rts

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_prosio_move:
		bsr	chk_pl_dir
		addi.w	#$60,d2
		cmpi.w	#$100,d2
		bcc.b	?100
		bsr	set_pro_neck
	?100:

	*** RIDE ON ***
		move.w	xposi(a0),-(sp)
		bsr	pro_movesub
		move.w	#($20+22)/2,d1
		move.w	#$10/2,d2
		move.w	#$11,d3
		move.w	(sp)+,d4
		jsr	atariridesub	;@@@		bsr	atariridesub
	***************

		jmp	frameoutchk	;@@@		bra	frameoutchk

	pro_movesub:
		subq.b	#$01,timer_wk(a0)
		bpl.b	?200
		move.b	#move_time,timer_wk(a0)
		neg.w	xspeed(a0)
		bchg	#cd_right,actflg(a0)
	?200:
		jsr	speedset2	;@@@		bsr	speedset2
		rts

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_prosio_wait0:
		bsr	chk_pl_dir
		addi.w	#$60,d2
		cmpi.w	#$100,d2
		bcc.b	?100
		bsr	set_pro_neck
	?100:
		bsr	stop_ride
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*** RIDE ON ***
	stop_ride:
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
	y_prosio_wait1:
		bsr	stop_ride
		jmp	frameoutchk	;@@@		bra	frameoutchk



*********************************************************
*							*
*	PROSIO NECK					*
*							*
*********************************************************
init		set	0
wait		set	2
cmup		set	4
move		set	6
fall		set	8

wait_time	set	$08-2
shot_time0	set	$20
shot_time1	set	$7f
timer_wk	set	$2a	;1:
ang_cnt_wk	set	$2b	;1:
oya_adr_wk	set	$2c	;2:
my_num_wk	set	$2e	;2:
cnt_adr_wk	set	$30	;2:
head_adr_wk	set	$32	;2:
cmup_spd_wk	set	$34	;2:
add_spd_wk	set	$36	;2:
ang_add_wk	set	$38	;1:
ang_time_wk	set	$39	;1:
y_proneck:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_proneck_init-?act_tbl
		dc.w	y_proneck_wait-?act_tbl
		dc.w	y_proneck_cmup-?act_tbl
		dc.w	y_proneck_move-?act_tbl
		dc.w	y_proneck_fall-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_proneck_init:
		bsr	y_emy_init
		move.b	#$10/2,sprhsize(a0)

	*** POSITION OFFSET ***
;		moveq	#$00,d0
		moveq	#$28,d0
		btst	#cd_right,actflg(a0)
		bne.b	?100
;		moveq	#$08,d0
		moveq	#-$0018,d0
	?100:
;		lea	?lr_table(pc,d0.w),a1
;		move.w	(a1)+,d0
		add.w	d0,xposi(a0)
		addi.w	#$10,yposi(a0)
;		move.w	(a1)+,cmup_spd_wk(a0)
;		move.w	(a1)+,add_spd_wk(a0)
;		move.w	(a1)+,ang_add_wk(a0)
		move.b	#$01,ang_add_wk(a0)

		movea.w	oya_adr_wk(a0),a1
		lea	sav_buf_wk+2(a1),a1

	*** SET PATTERN NUMBER ***
		move.b	#11,colino(a0)
		moveq	#$00,d0
		move.w	my_num_wk(a0),d0
		cmpi.w	#$08,d0
		beq.b	?200
		move.b	#$01,patno(a0)
		move.b	#11+$80,colino(a0)

	*** SET CONTROL BUFF ADDRESS ***
		move.w	(a1,d0.w),cnt_adr_wk(a0)
	?200:

	*** SET HEAD BUFF ADDRESS ***
		move.w	6(a1),head_adr_wk(a0)

	*** SET WAIT TIMER ***
		lsr.w	#1,d0
		move.b	pro_wait_tbl(pc,d0.w),timer_wk(a0)
		move.b	d0,ang_time_wk(a0)
		rts

;	?lr_table:
;		dc.w	$0018,$0120,-$0010,$0001
;		dc.w	-$0018,-$0120,$0010,$0001

	pro_wait_tbl:
		dc.b	wait_time*5
		dc.b	wait_time*4
		dc.b	wait_time*3
		dc.b	wait_time*2
		dc.b	wait_time*1
	;;;	even

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_proneck_wait:
		subq.b	#$01,timer_wk(a0)
		bmi.b	?to_cmup
		bsr	chk_head
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_cmup:
		addq.b	#word,r_no0(a0)
;		move.w	cmup_spd_wk(a0),xspeed(a0)
		move.w	#-$0120,xspeed(a0)

		move.w	#-$0200,yspeed(a0)
		move.w	my_num_wk(a0),d0
		subi.w	#$08,d0
		neg.w	d0
		lsr.w	#1,d0
		move.b	pro_wait_tbl(pc,d0.w),timer_wk(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk

	*************************************************
	*						*
	*	COMES UP				*
	*						*
	*************************************************
	y_proneck_cmup:
;		move.w	add_spd_wk(a0),d0
		moveq	#$0010,d0
		add.w	d0,xspeed(a0)
		subq.b	#$01,timer_wk(a0)
		bmi.b	?to_move
		bsr	chk_head
		jsr	speedset2	;@@@		bsr	speedset2
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?to_move:
		addq.b	#word,r_no0(a0)
		bsr	clr_speed
		move.b	#shot_time0,timer_wk(a0)
		move.w	my_num_wk(a0),d0
		lsr.w	#1,d0
;		btst	#cd_right,actflg(a0)
;		beq.b	?100
;		addq.w	#$01,d0
;	?100:
		move.b	?init_ang_tbl(pc,d0.w),ang_cnt_wk(a0)
		jmp	frameoutchk	;@@@		bra	frameoutchk
	?init_ang_tbl:
		dc.b	$24
		dc.b	$20
		dc.b	$1c
		dc.b	$1a


	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_proneck_move:
		bsr	chk_head

		cmpi.w	#$08,my_num_wk(a0)
		bne.b	?100
		subq.b	#$01,timer_wk(a0)
		bpl.b	?100
		bsr	set_pro_shot
	?100:
		move.b	ang_time_wk(a0),d0
		addq.b	#$01,d0
		move.b	d0,ang_time_wk(a0)
		andi.b	#$03,d0
		bne.b	?not_ang
		bsr	chk_ang_set
		bsr	ct15_cnt
	?not_ang:
		jmp	frameoutchk	;@@@		bra	frameoutchk


	*************************************************
	*						*
	*	FALL					*
	*						*
	*************************************************
	y_proneck_fall:
		move.w	scralim_down,d0
		addi.w	#$00e0,d0
		cmp.w	yposi(a0),d0
		bcs.w	frameout_	;@@@		bcs.w	frameout
		jsr	speedset	;@@@		bsr	speedset
		jmp	frameoutchk	;@@@		bra	frameoutchk














	*************************************************
	*						*
	*	CHECK HEAD				*
	*						*
	*************************************************
	chk_head:
		movea.w	head_adr_wk(a0),a1
		cmpi.b	#y_proneck_act,(a1)
		beq.b	?ret
		move.b	#fall,r_no0(a0)
		move.w	my_num_wk(a0),d0
		move.w	?spd_tbl(pc,d0.w),xspeed(a0)
	?ret:
		rts
	?spd_tbl:
		dc.w	$0080
		dc.w	-$0100
		dc.w	$0100
		dc.w	-$0080
		dc.w	$0080


	*************************************************
	*						*
	*	SET PROSIO SHOT				*
	*						*
	*************************************************
	set_pro_shot:
		move.b	#shot_time1,timer_wk(a0)
		jsr	actwkchk2	;@@@		bsr	actwkchk2
		bne.b	?ret
		move.b	#y_shot_act,actno(a1)
		move.b	#$03,patno(a1)
		move.b	#proshot_ia,userflag(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		lea	speedset2,a2
		move.l	a2,move_prg_wk(a1)
		moveq	#$01,d0
		moveq	#$10,d1
		btst	#cd_right,actflg(a0)
		bne.b	?100
		neg.w	d0
		neg.w	d1
	?100:
		move.b	d0,xspeed(a1)
		add.w	d1,xposi(a1)
		addq.w	#$04,yposi(a1)
		move.b	#$80,yspeed+1(a1)
	?ret:
		rts


	*************************************************
	*						*
	*	CHECK ANGLE SET				*
	*						*
	*************************************************
	chk_ang_set:
		move.b	ang_cnt_wk(a0),d0
		move.b	ang_add_wk(a0),d1
		add.b	d1,d0
		move.b	d0,ang_cnt_wk(a0)
		sub.b	#$18,d0
		beq.b	?100
		bcs.b	?100
		cmp.b	#$10,d0
		bcs.b	?200
	?100:
		neg.b	ang_add_wk(a0)
	?200:
;		addq.b	#$01,d0
;		andi.b	#$3f,d0
		rts

	*************************************************
	*						*
	*	SET PROSIO'S NECK			*
	*						*
	*************************************************
	set_pro_neck:
		move.b	#wait1,r_no0(a0)
	*** CHECK REVERCE ***
		bclr	#cd_right,actflg(a0)
		tst.w	d0
		beq.b	?100
		bset	#cd_right,actflg(a0)
	?100:
		bsr	clr_speed

		lea	sav_buf_wk(a0),a2
		moveq	#$00,d1
		moveq	#$05-1,d6
	?loop0:
		jsr	actwkchk	;@@@		bsr	actwkchk
		bne.b	?end
		move.b	#y_proneck_act,actno(a1)
		move.b	actflg(a0),actflg(a1)
		move.b	userflag(a0),userflag(a1)
		move.w	a0,oya_adr_wk(a1)
		move.w	a1,(a2)+
		move.w	d1,my_num_wk(a1)
		move.w	xposi(a0),xposi(a1)
		move.w	yposi(a0),yposi(a1)
		addq.w	#word,d1
		dbra	d6,?loop0
	?end:
		rts


*********************************************************
*							*
*	CIRCLE CNTROL					*
*							*
*********************************************************
ct15_cnt:
		move.w	cnt_adr_wk(a0),d0
		beq.b	?ret
		movea.w	d0,a1
		lea	ct15_tbl(pc),a2
		moveq	#$00,d0
		move.b	ang_cnt_wk(a0),d0
		andi.b	#$7f,d0
		move.w	d0,d1

		andi.w	#$001f,d0
		add.w	d0,d0
		move.b	(a2,d0.w),d2
		ext.w	d2
		move.b	1(a2,d0.w),d3
		ext.w	d3

		lsr.w	#4,d1
		andi.w	#$0006,d1
		move.w	?jmp_tbl(pc,d1.w),d1
		jsr	?jmp_tbl(pc,d1.w)

		move.w	xposi(a0),d4
		add.w	d2,d4
		move.w	d4,xposi(a1)
		move.b	yposi+1(a0),d5
		add.b	d3,d5
		move.b	d5,yposi+1(a1)
	?ret:
		rts

	?jmp_tbl:
		dc.w	?ct_ru-?jmp_tbl
		dc.w	?ct_lu-?jmp_tbl
		dc.w	?ct_ld-?jmp_tbl
		dc.w	?ct_rd-?jmp_tbl

	?ct_ru:
		rts
	?ct_lu:
		exg	d2,d3
		neg.w	d3
		rts
	?ct_ld:
		neg.w	d2
		neg.w	d3
		rts
	?ct_rd:
		exg	d2,d3
		neg.w	d2
		rts


*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_prosio_init_tbl:
	dc.l	prosio_pt	; PATTERN DATA ADDRESS
	dc.w	prosio_vram	; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	4		; PRIORITY LEVEL
	dc.b	$20/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
prosio_pt:
	dc.w	prosio_pt00-prosio_pt
	dc.w	prosio_pt01-prosio_pt
	dc.w	prosio_pt02-prosio_pt
	dc.w	proshot_pt00-prosio_pt

prosio_pt00:
; HEAD             Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$fa,$09,$0000,$ec

prosio_pt01:
; NECK             Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0006,$f8

prosio_pt02:
; BODY             Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$000a,$f0

proshot_pt00:
; TAMA             Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$0012,$fc


*********************************************************
*							*
*	CIRCLE TABLE					*
*							*
*********************************************************
;;;	even
ct15_tbl:
	dc.b	$0f,$00		; $00
	dc.b	$0f,-$01	; $01
	dc.b	$0f,-$01	; $02
	dc.b	$0f,-$02	; $03
	dc.b	$0f,-$03	; $04
	dc.b	$0f,-$04	; $05
	dc.b	$0e,-$04	; $06
	dc.b	$0e,-$05	; $07
	dc.b	$0e,-$06	; $08
	dc.b	$0e,-$06	; $09
	dc.b	$0d,-$07	; $0a
	dc.b	$0d,-$08	; $0b
	dc.b	$0c,-$08	; $0c
	dc.b	$0c,-$09	; $0d
	dc.b	$0c,-$0a	; $0e
	dc.b	$0b,-$0a	; $0f
	dc.b	$0b,-$0b	; $10
	dc.b	$0a,-$0b	; $11
	dc.b	$0a,-$0c	; $12
	dc.b	$09,-$0c	; $13
	dc.b	$08,-$0c	; $14
	dc.b	$08,-$0d	; $12
	dc.b	$07,-$0d	; $16
	dc.b	$06,-$0e	; $17
	dc.b	$06,-$0e	; $18
	dc.b	$05,-$0e	; $19
	dc.b	$04,-$0e	; $1a
	dc.b	$04,-$0f	; $1b
	dc.b	$03,-$0f	; $1c
	dc.b	$02,-$0f	; $1d
	dc.b	$01,-$0f	; $1e
	dc.b	$01,-$0f	; $1f
