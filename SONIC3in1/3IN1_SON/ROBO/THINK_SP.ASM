;=============================================================
;
;	“ぷよぷよ”思考プログラム(連鎖組むぞう)
;
;			April 1992 市俄古
;
;=============================================================
	
	include	macro.inc
	include	symbol.asm
	include	.\INC\bios.inc
	
	public	think_sp
	
;-------------------------------------------------------------------- ;
	
;------------------------------------------------------------
;	連鎖を仕組む処理
;	input)	a1 <- next act work address
;		a2 <- monster data address
;		a3 <- block buffer address
;		a4 <- fieldflg address
;		a5 <- thinkflg address
;		a6 <- thinkmode address
;		d3.b <- think mode
;------------------------------------------------------------
think_sp:
	tst.b	6(a2)
	bmi	?nt			; 仕組まないよflag
	tst.b	d3
	bne	?nt			; 防御 mode

	cmpi.b	#8,3(a6)
	bcc	nt_think_sp
	addq.b	#1,3(a6)
?nt:
	rts
	
nt_think_sp:
	tst.b	1(a6)
	beq	think_sp_init
	bra	set_think_sp
	
;-------------------------
;	連鎖を実行
;-------------------------
set_think_sp:
	movea.l	4(a6),a1
	move.b	(a1),d0
	lsr.b	#4,d0
	add.b	2(a6),d0
	move.b	d0,target_loc(a0)
	
	move.b	(a1)+,d0
	andi.b	#00001111b,d0
	move.b	d0,target_angle(a0)
	
	move.l	a1,4(a6)
	tst.b	(a1)
	bpl	?nt
	clr.b	1(a6)
?nt:
	movem.l	(sp)+,a1
	rts
	
;-------------------------------------------------
;	必要なフィールドを確保する
;	output)	cy <- 0 : 確保できた
;		cy <- 1 : 確保できなかった
;-------------------------------------------------
check_field:
	move.b	(a3)+,d1
	move.b	(a3)+,d2
	clr.w	d0
	move.b	#$ff,d4
	clr.b	d5
	
lp_check_field:
	move.b	(a5,d0.w),d6
	cmp.b	d2,d6
	bcs	?nt
	
	addq.b	#1,d5
	cmp.b	d4,d6
	beq	?nt
	
	move.b	d0,8(a6)
	move.b	#1,d5
	move.b	d6,d4
?nt:
	cmp.b	d1,d5
	beq	nt_check_field
	
	addq.b	#2,d0
	cmpi.b	#6*2,d0
	bcs	lp_check_field
	stc
	rts
	
nt_check_field:
	move.b	d0,9(a6)
	bsr	set_target_loc
	move.b	#0,target_angle(a0)
	
	move.b	8(a6),d0
	lsr.b	#1,d0
	move.b	d0,2(a6)		; base location
	clc
	rts
	
;-------------------------------------------
;	トリガぷよを落とす位置を求める
;	input)	8(a6).b <- min*2
;		d0.w    <- max*2
;-------------------------------------------
set_target_loc:
	move.b	8(a6),d1
	clr.w	d2
	clr.b	d3
?lp:
	bsr	?check
	bcs	?nt
	
	move.b	(a5,d2.w),d4
	cmp.b	d3,d4
	bcs	?nt
	
	move.b	d4,d3
	move.b	d2,d4
	lsr.b	#1,d4
	move.b	d4,target_loc(a0)
?nt:
	addq.b	#2,d2
	cmpi.b	#6*2,d2
	bcs	?lp
	rts
?check:
	cmp.b	d1,d2
	bcs	?nt0
	cmp.b	d2,d0
	bcs	?nt0
	stc
	rts
?nt0:
	clc
	rts
	
;-----------------------------------
;	落下シーケンスの設定
;-----------------------------------
tbl_set_sequence:
	dc.b	0,	1,	3,	4,	5
	
set_sequence:
	move.w	#5-1,d0
	lea	thinkbuf_sp,a2
?lp:
	move.b	tbl_set_sequence(pc,d0.w),(a2,d0.w)
	dbra	d0,?lp
	bsr	shuffle
	
;------------------------------------------------ ;
	move.w	#nextclr1,d0
	clr.w	d1
?lp0:
	move.b	(a3),d1
	lsr.b	#4,d1
	move.b	(a2,d1.w),0(a1,d0.w)
	
	move.b	(a3)+,d1
	andi.b	#00001111b,d1
	move.b	(a2,d1.w),1(a1,d0.w)
	
	addq.b	#2,d0
	cmpi.w	#nextclr1+4,d0
	bcs	?lp0
	
;------------------------------------------------ ;
	clr.w	d0
	move.b	player(a0),d0
	lsl.w	#8,d0
	move.b	nextptr(a1),d0
	lea	color_sequence,a4
?lp1:
	move.b	(a3)+,d1
	bmi	?nt
	lsr.b	#4,d1
	move.b	(a2,d1.w),0(a4,d0.w)
	
	move.b	-1(a3),d1
	andi.b	#00001111b,d1
	move.b	(a2,d1.w),1(a4,d0.w)
	addq.b	#2,d0
	bra	?lp1
?nt:
	move.l	a3,4(a6)
	rts
	
;------------------------------------------------ ;
shuffle:
	move.w	#5-1,d1
?lp:
	move.w	#5,d0
	jsr	rnd_max
	move.b	(a2,d0.w),d2
	move.b	(a2,d1.w),(a2,d0.w)
	move.b	d2,(a2,d1.w)
	dbra	d1,?lp
	rts
	
;---------------------------------
;	連鎖を仕組む初期化
;---------------------------------
think_sp_init:
	movem.l	a3,-(sp)
	clr.w	d0
	move.b	6(a2),d0
	jsr	rnd_max
	lsl.w	#2,d0
	movea.l	tbl_think_sp(pc,d0.w),a3
	bsr	check_field
	bcc	?nt
	
	movem.l	(sp)+,a3
	clr.b	d3				; 防御 mode
	rts
?nt:
	bsr	set_sequence
	move.b	#$ff,1(a6)
	movem.l	(sp)+,a3
	
	movem.l	(sp)+,a3
	rts
	
;------------------------------------
;	連鎖パターンのテーブル
;------------------------------------
tbl_think_sp:
	dc.l	?tbl0,	?tbl1,	?tbl2,	?tbl3
	dc.l	?tbl4,	?tbl5,	?tbl6,	?tbl7
	dc.l	?tbl8,	?tbl9,	?tbl10,	?tbl11
?tbl11:
	dc.b	3,	4+1
	
	dc.b	0*16+0,	2*16+2
	dc.b	1*16+0,	1*16+0
	dc.b	1*16+1
	dc.b	$ff
	
	dc.b	1*16+0,	0*16+0
	dc.b	1*16+3,	2*16+3
	dc.b	2*16+2
	dc.b	$ff
?tbl10:
	dc.b	3,	5+1
	
	dc.b	2*16+2,	0*16+1
	dc.b	1*16+0,	3*16+1
	dc.b	0*16+0,	2*16+1
	dc.b	$ff
	
	dc.b	1*16+1,	0*16+1
	dc.b	2*16+3,	1*16+3
	dc.b	0*16+2,	2*16+2
	dc.b	$ff
?tbl9:
	dc.b	3,	5+1
	
	dc.b	0*16+0,	0*16+1
	dc.b	1*16+2,	3*16+4
	dc.b	1*16+0,	1*16+2
	dc.b	$ff
	
	dc.b	0*16+2,	1*16+0
	dc.b	1*16+1,	2*16+2
	dc.b	1*16+0,	0*16+0
	dc.b	$ff
?tbl8:
	dc.b	3,	5+1
	
	dc.b	0*16+0,	2*16+3
	dc.b	1*16+2,	1*16+0
	dc.b	1*16+0,	3*16+1
	dc.b	$ff
	
	dc.b	0*16+0,	1*16+3
	dc.b	2*16+2,	1*16+0
	dc.b	2*16+3,	1*16+1
	dc.b	$ff
?tbl4:
	dc.b	3,	4+1
	
	dc.b	0*16+0,	1*16+1
	dc.b	0*16+2,	3*16+1
	dc.b	1*16+0
	dc.b	$ff
	
	dc.b	1*16+1,	2*16+2
	dc.b	0*16+0,	0*16+1
	dc.b	2*16+3
	dc.b	$ff
?tbl5:
	dc.b	3,	4+1
	
	dc.b	1*16+1,	2*16+1
	dc.b	0*16+0,	0*16+3
	dc.b	4*16+0,	2*16+1
	dc.b	$ff
	
	dc.b	1*16+1,	1*16+1
	dc.b	0*16+0,	1*16+3
	dc.b	0*16+1,	2*16+0
	dc.b	$ff
?tbl6:
	dc.b	3,	4+1
	
	dc.b	0*16+0,	2*16+1
	dc.b	0*16+1,	0*16+1
	dc.b	3*16+0,	1*16+4
	dc.b	$ff
	
	dc.b	0*16+1,	1*16+3
	dc.b	1*16+1,	1*16+1
	dc.b	0*16+2,	0*16+0
	dc.b	$ff
?tbl7:
	dc.b	3,	4+1
	
	dc.b	0*16+1,	2*16+2
	dc.b	1*16+0,	0*16+1
	dc.b	1*16+0
	dc.b	$ff
	
	dc.b	2*16+3,	2*16+2
	dc.b	0*16+1,	1*16+3
	dc.b	0*16+0
	dc.b	$ff
?tbl0:
	dc.b	2,	5+1
	
	dc.b	0*16+1,	0*16+1
	dc.b	0*16+0,	1*16+1
	dc.b	$ff
	
	dc.b	0*16+0,	0*16+1
	dc.b	0*16+0,	1*16+0
	dc.b	$ff
?tbl1:
	dc.b	2,	5+1
	
	dc.b	2*16+0,	1*16+0
	dc.b	0*16+1,	0*16+1
	dc.b	1*16+3
	dc.b	$ff
	
	dc.b	1*16+2,	1*16+3
	dc.b	0*16+1,	0*16+2
	dc.b	1*16+3
	dc.b	$ff
?tbl2:
	dc.b	2,	5+1
	
	dc.b	0*16+0,	0*16+1
	dc.b	1*16+2,	1*16+3
	dc.b	1*16+0
	dc.b	$ff
	
	dc.b	0*16+2,	0*16+0
	dc.b	1*16+2,	1*16+3
	dc.b	1*16+0
	dc.b	$ff
?tbl3:
	dc.b	2,	5+1
	
	dc.b	0*16+0,	1*16+1
	dc.b	0*16+0,	2*16+1
	dc.b	1*16+3
	dc.b	$ff
	
	dc.b	0*16+1,	1*16+0
	dc.b	1*16+3,	1*16+3
	dc.b	0*16+0
	dc.b	$ff
	
;-------------------------------------------------------------------- ;
