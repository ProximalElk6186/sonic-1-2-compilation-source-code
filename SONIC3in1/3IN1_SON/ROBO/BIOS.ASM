;=================================================
;	メガドライブ入出力関連汎用ルーチン
;=================================================
	
	include	macro.inc
	include	symbol.asm
	
	public	vdp_init,	screen
	public	palcls,	palcls_int,	restore,	fade,	fade_step
	public	keyscn,	keyscn_init
	public	vopen,	vdpcom,	vdpcoms
	public	sin,cos
	public	rnd,rnd_max
	public	reverse
	
	public	rotate_init,	rotate
	public	mirage_init
	public	shadow_on,	shadow_off
	public	clear_scroll
	
	extern	make_act,	make_sact
	extern	kill_act,	act_for,	act_next
	extern	tbl_vdpcom
	
;-----------------------------------
;	スクロール値のクリア
;-----------------------------------
clear_scroll:
	move.w	#256*2-1,d0
	lea	line_h+0,a1
?lp:
	clr.w	(a1)+
	dbra	d0,?lp
	
	move.w	#40*2-1,d0
	lea	line_v+0,a1
?lp0:
	clr.w	(a1)+
	dbra	d0,?lp0
	rts
	
;------------------------------------
;	影、ハイライトのＯＮ
;------------------------------------
shadow_on:
	move.w	#($80+12)*$100,d0
	move.b	regsv+12,d0
	ori.b	#00001000b,d0
	;move.w	d0,vdp_control
	move.b	d0,regsv+12
	rts
	
;-------------------------------------
;	影、ハイライトのＯＦＦ
;-------------------------------------
shadow_off:
	move.w	#($80+12)*$100,d0
	move.b	regsv+12,d0
	andi.b	#11110111b,d0
	;move.w	d0,vdp_control
	move.b	d0,regsv+12
	rts
	
;-----------------------------------------------
;	ＶＤＰ汎用コマンドのリクエスト
;	input)	d0.w <- request data number
;	output)	cy <- 1 : buffer full
;	modifies)	d0
;-----------------------------------------------
vdpcom:
	di
	movem.l	d1-d3/a2-a3,-(sp)
	
	move.b	#11111111b,d2
	lea	tbl_vdpcom,a2
	lsl.w	#2,d0
	movea.l	(a2,d0.w),a3
	move.w	(a3)+,d0		; d0.w <- command
	lea	vdpreq,a2		; a2 <- vdp command request buffer
	move.w	(a2),d1			; 今リクエストされている数
	add.w	d0,d1
	cmpi.w	#64+1,d1
	bcs	?nt
	
	clr.b	d2			; buffer full (d2.b <- 0)
	subi.w	#64,d1
	move.w	d1,d0
	move.w	#64,d1
?nt:
	move.w	(a2),d3
	move.w	d1,(a2)+
	lsl.w	#2,d3
	adda.w	d3,a2
	
	subq.w	#1,d0			; counter
	bcs	?nt0
?lp:
	move.l	(a3)+,(a2)+
	dbra	d0,?lp
?nt0:
	move.b	d2,d0
	movem.l	(sp)+,d1-d3/a2-a3
	ei
	subq.b	#1,d0			; set carry flag
	rts
	
;-----------------------------------------------
;	ＶＤＰ専用コマンドのリクエスト
;	input)	d0.l <- request data
;	output)	cy <- 1 : buffer full
;	modifies)	none
;-----------------------------------------------
vdpcoms:
	cmpi.w	#64,vdpreq
	bcs.b	?nt
	stc
	rts
?nt:
	di
	movem.l	d1/a2,-(sp)
	lea	vdpreq,a2
	move.w	(a2),d1
	addi.w	#1,(a2)
	lsl.w	#2,d1
	move.l	d0,2(a2,d1.w)
	movem.l	(sp)+,d1/a2
	ei
	clc
	rts
	
;----------------------------------------------------------
;	グラフィックデータ展開(consm)
;	input)	a0 <- sourse data address(long)
;		d0 <- v-ram data address(word)
;	modifies)	all
;----------------------------------------------------------
write_openbuf	macro			; v-ram にデータを書き込む
	move.b	d4,(a2,d1)
	addq.b	#1,d1
	btst	#2,d1
	beq	?nt#
	
	clr.b	d1
	move.l	(a2),vdp_data
?nt#:
	endm
	
vopen:
	di
	
;------------------------------------------------ set v-ram address ;
	;setstep	2
	move.w	d0,d1
	andi.w	#$3fff,d1
	ori.w	#$4000,d1
	move.w	d1,vdp_control
	lsl.l	#2,d0
	swap	d0
	andi.w	#$0003,d0
	move.w	d0,vdp_control
	
;------------------------------------------------ register initialize ;
	lea	openbuf,a1		; a1 <- vopen buffer top address
	lea	openbuf+256,a2		; a2 <- v-ram write buffer top address
	clr.w	d0			; d0 <- vopen buffer pointer
	clr.w	d1			; d1 <- v-ram write buffer pointer
	
;------------------------------------------------ main loop ;
lp_vopen:
	move.b	(a0)+,d2
	tst.b	d2
	bmi	vopen_sp
	bne	vopen_nm
	ei
	rts
	
;------------------------------------------------ bit7=0 ;
vopen_nm:
	andi.w	#$007f,d2
	subq.w	#1,d2			; d1 <- count value
?lp:
	move.b	(a0)+,d4		; d4 <- data
	write_openbuf
	move.b	d4,(a1,d0.w)
	addq.b	#1,d0
	dbra	d2,?lp
	
	bra	lp_vopen
	
;------------------------------------------------ bit7=1 ;
vopen_sp:
	andi.w	#$007f,d2
	addq.w	#3-1,d2			; d2 <- count value
	move.w	d0,d3
	sub.b	(a0)+,d3
	subq.b	#1,d3			; d3 <- source position
?lp:
	move.b	(a1,d3.w),d4
	write_openbuf
	move.b	d4,(a1,d0.w)
	addq.b	#1,d0
	addq.b	#1,d3
	dbra	d2,?lp
	
	bra	lp_vopen
	
;---------------------------------------
;	ＶＤＰレジスタの初期化
;---------------------------------------
vdp_init:
	clr.w	d0
	bsr	set_vdpreg
	bsr	palcls_int
	rts
	
;---------------------------------------------
;	ＶＤＰ設定
;	input)	d0.w <- screen number
;---------------------------------------------
screen:
	di
	bsr	set_vdpreg
	tvon
	ei
	rts
	
;-----------------------------------------
;	ＶＤＰレジスタの設定
;	input)	d0.w <- screen number
;-----------------------------------------
set_vdpreg:
	lsl.w	#2,d0
	movea.l	tbl_vdpreg(pc,d0.w),a2
	
	lea	regsv,a3
	move.w	#19-1,d0
?lp:
	move.w	(a2)+,d1
	move.w	d1,vdp_control
	move.b	d1,(a3)+
	dbra	d0,?lp
	
	clr.l	line_v
	clr.l	line_h
	rts

;----------------------------- VDP reg init tbl

tbl_vdpreg:
	dc.l	?sc0,	?sc1,	?sc2,	?sc3
	
;----------------------------
;	タイトル画面
;----------------------------
?sc0:
	dc.w ($80+00)*256+00000100b ; graphic V,h_int on,left side mask
	dc.w ($80+01)*256+00100100b ; VDP off,v_int on,DMA off,28cell
	dc.w ($80+02)*256+((ptn_a.shr.10).and.00111000b)	; scroll_a
	dc.w ($80+03)*256+((ptn_w.shr.10).and.00111110b)	; window
	dc.w ($80+04)*256+((ptn_b.shr.13).and.00000111b)	; scroll_b
	dc.w ($80+05)*256+((sptatr.shr.9).and.01111111b)	; sprite atr.
	dc.w ($80+06)*256+00000000b ; sprite gen. base address = 00000h
	dc.w ($80+07)*256+00000000b ; back ground color = palette 0.0
	dc.w ($80+08)*256+00000000b ; (no use)
	dc.w ($80+09)*256+00000000b ; (no use)
	dc.w ($80+10)*256+00000000b ; h_int. point set
	dc.w ($80+11)*256+00000011b ; h_scroll is all & v_scroll is all
	dc.w ($80+12)*256+10000001b ; 40 cell mode
	dc.w ($80+13)*256+((hscroll.shr.10).and.00111111b) 	; h_scroll
	dc.w ($80+14)*256+00000000b ; pattern gene. base address = 00000h
	dc.w ($80+15)*256+00000010b ; vram address inc. = 2
	dc.w ($80+16)*256+00000011b ; a,b_scroll (v_32,h_128)
	dc.w ($80+17)*256+00000000b ; window
	dc.w ($80+18)*256+00000000b ;
	
;-------------------------
;	ゲーム画面
;-------------------------
?sc1:
	dc.w ($80+00)*256+00000100b ; graphic V,h_int off,left side mask
	dc.w ($80+01)*256+00100100b ; VDP off,v_int on,DMA off,28cell
	dc.w ($80+02)*256+((ptn_a.shr.10).and.00111000b)	; scroll_a
	dc.w ($80+03)*256+((ptn_w.shr.10).and.00111110b)	; window
	dc.w ($80+04)*256+((ptn_b.shr.13).and.00000111b)	; scroll_b
	dc.w ($80+05)*256+((sptatr.shr.9).and.01111110b)	; sprite atr.
	dc.w ($80+06)*256+00000000b ; sprite gen. base address = 00000h
	dc.w ($80+07)*256+00000000b ; back ground color = palette 0.0
	dc.w ($80+08)*256+00000000b ; (no use)
	dc.w ($80+09)*256+00000000b ; (no use)
	dc.w ($80+10)*256+00000000b ; h_int. point set
	dc.w ($80+11)*256+00000000b ; h_scroll is all & v_scroll is all
	dc.w ($80+12)*256+10001001b ; 40 cell mode
	dc.w ($80+13)*256+((hscroll.shr.10).and.00111110b)	 ; h_scroll
	dc.w ($80+14)*256+00000000b ; pattern gene. base address = 00000h
	dc.w ($80+15)*256+00000010b ; vram address inc. = 2
	dc.w ($80+16)*256+00010001b ; a,b_scroll (v_64,h_64)
	dc.w ($80+17)*256+00000000b ; window
	dc.w ($80+18)*256+00000000b ;
	
;------------------------------
;	オープニングデモ
;------------------------------
?sc2:
	dc.w ($80+00)*256+00000100b ; graphic V,h_int off,left side mask
	dc.w ($80+01)*256+00100100b ; VDP off,v_int on,DMA off,28cell
	dc.w ($80+02)*256+((ptn_a.shr.10).and.00111000b)	; scroll_a
	dc.w ($80+03)*256+((ptn_w.shr.10).and.00111110b)	; window
	dc.w ($80+04)*256+((ptn_b.shr.13).and.00000111b)	; scroll_b
	dc.w ($80+05)*256+((sptatr.shr.9).and.01111110b)	; sprite atr.
	dc.w ($80+06)*256+00000000b ; sprite gen. base address = 00000h
	dc.w ($80+07)*256+00000000b ; back ground color = palette 0.0
	dc.w ($80+08)*256+00000000b ; (no use)
	dc.w ($80+09)*256+00000000b ; (no use)
	dc.w ($80+10)*256+00000000b ; h_int. point set
	dc.w ($80+11)*256+00000000b ; h_scroll is all & v_scroll is all
	dc.w ($80+12)*256+10000001b ; 40 cell mode
	dc.w ($80+13)*256+((hscroll.shr.10).and.00111110b)	 ; h_scroll
	dc.w ($80+14)*256+00000000b ; pattern gene. base address = 00000h
	dc.w ($80+15)*256+00000010b ; vram address inc. = 2
	dc.w ($80+16)*256+00000001b ; a,b_scroll (v_32,h_64)
	dc.w ($80+17)*256+10001110b ; window
	dc.w ($80+18)*256+10010010b ;
	
;-----------------------
;	中間デモ
;-----------------------
?sc3:
	dc.w ($80+00)*256+00000100b ; graphic V,h_int off,left side mask
	dc.w ($80+01)*256+00100100b ; VDP off,v_int on,DMA off,28cell
	dc.w ($80+02)*256+((ptn_a.shr.10).and.00111000b)	; scroll_a
	dc.w ($80+03)*256+((ptn_w.shr.10).and.00111110b)	; window
	dc.w ($80+04)*256+((ptn_b.shr.13).and.00000111b)	; scroll_b
	dc.w ($80+05)*256+((sptatr.shr.9).and.01111110b)	; sprite atr.
	dc.w ($80+06)*256+00000000b ; sprite gen. base address = 00000h
	dc.w ($80+07)*256+00000000b ; back ground color = palette 0.0
	dc.w ($80+08)*256+00000000b ; (no use)
	dc.w ($80+09)*256+00000000b ; (no use)
	dc.w ($80+10)*256+00000000b ; h_int. point set
	dc.w ($80+11)*256+00000000b ; h_scroll is all & v_scroll is all
	dc.w ($80+12)*256+10000001b ; 40 cell mode
	dc.w ($80+13)*256+((hscroll.shr.10).and.00111110b)	 ; h_scroll
	dc.w ($80+14)*256+00000000b ; pattern gene. base address = 00000h
	dc.w ($80+15)*256+00000010b ; vram address inc. = 2
	dc.w ($80+16)*256+00000011b ; a,b_scroll (v=32,h=128)
	dc.w ($80+17)*256+10010010b ; window
	dc.w ($80+18)*256+10010100b ;
	
;--------------------------------------------------------
;	フェードイン、フェードアウト( act制御 )
;			* ステップ数指定可
;	input)	d0.b <- bank number(0..3)
;		d1.b <- wait (0:最速)
;		d2.b <- step (0..7)	* 0 : 1 step
;		a2 <- palette data address
;--------------------------------------------------------
fade_step:
	lea	fade0,a1
	bsr	make_sact
	bcc	?nt
	rts
?nt:
	andi.b	#00000111b,d2
	addq.b	#1,d2
	move.b	d2,count_2+1(a1)
	bra	nt_fade
	
;------------------------------------------------------
;	フェードイン、フェードアウト( act制御 )
;	input)	d0.b <- bank number(0..3)
;		d1.b <- wait (0:最速)
;		a2 <- palette data address
;------------------------------------------------------
fade:
	lea	fade0,a1
	bsr	make_sact
	bcc	?nt
	rts
?nt:
	move.w	#8,count_2(a1)
	;bra	nt_fade
	
nt_fade:
	andi.w	#$0003,d0
	move.w	d0,fbanknum(a1)		; bank number
	move.b	d1,count_1+1(a1)	; speed
	
	mulu	#fbuf_size,d0
	lea	fadebuf,a3
	adda.l	d0,a3			; a3 <- fade buffer address
	move.l	a3,fbufadr(a1)
	addq.w	#1,(a3)
	move.w	(a3),fadenum(a1)
	
	movem.l	a2,-(sp)
	clr.l	d0
	move.w	fbanknum(a1),d0
	lsl.l	#5,d0			; d0.l <- bank number*32
	lea	palbuf,a2
	adda.l	d0,a2			; a2 <- palette buffer address
	adda.l	#2,a3			; a3 <- fade buffer address+2
	bsr	open_paldat
	movem.l	(sp)+,a2
	
	movea.l	fbufadr(a1),a3
	adda.l	#2+48,a3		; a3 <- fade buffer address+2+48
	bsr	open_paldat
	bsr	get_fadespeed
	rts
	
;---------------------------------------------------
;	フェードイン、フェードアウトのＡＣＴ
;---------------------------------------------------
fade0:
	move.w	fadenum(a0),d0
	movea.l	fbufadr(a0),a2
	cmp.w	(a2),d0
	bne	kill_act
	
;------------------------------------------------ ;
	addq.w	#1,count_0(a0)
	move.w	count_1(a0),d0
	cmp.w	count_0(a0),d0
	bcs	?nt
	rts
?nt:
	clr.w	count_0(a0)
	bsr	set_fade
	subq.w	#1,count_2(a0)
	beq	?nt0
	rts
?nt0:
	movea.l	fbufadr(a0),a2
	clr.w	(a2)
	bra	kill_act
	
;----------------------------------------------
;	現在のパレットデータを設定する
;----------------------------------------------
set_fade:
	movea.l	fbufadr(a0),a2
	movea.l	a2,a3
	adda.l	#2,a2		; a2 <- current data address
	adda.l	#2+48,a3	; a3 <- speed data address
	move.w	#3*16-1,d0	; loop counter
?lp:
	move.b	(a3,d0.w),d1
	add.b	d1,(a2,d0.w)
	dbra	d0,?lp
	
;------------------------------------------------ ;
	adda.l	#48,a3
	bsr	make_paldat
	
	movea.l	fbufadr(a0),a2
	adda.l	#2+48*2,a2
	move.w	fbanknum(a0),d0
	bra	restore
	
;-------------------------------------------
;	フェードするスピードを求める
;	modifies)	a2,a3,d0,d1
;-------------------------------------------
get_fadespeed:
	movea.l	fbufadr(a1),a2
	movea.l	a2,a3
	adda.l	#2,a2		; a2 <- current data address
	adda.l	#2+48,a3	; a3 <- speed data address
	move.w	#3*16-1,d0	; loop counter
?lp:
	move.b	(a3),d1
	sub.b	(a2)+,d1
	asr.b	#3,d1
	move.b	d1,(a3)+
	dbra	d0,?lp
	rts
	
;---------------------------------------------------------
;	パレットデータの展開
;	input)	a2 <- sourse data address
;		a3 <- object data address
;	modifies)	a2,a3,d0,d1
;---------------------------------------------------------
open_paldat:
	move.w	#16-1,d0
?lp:
	move.b	(a2)+,d1
	lsl.b	#3,d1
	andi.b	#01110000b,d1
	move.b	d1,(a3)+		; B
	
	move.b	(a2),d1
	lsl.b	#3,d1
	andi.b	#01110000b,d1
	move.b	d1,(a3)+		; R
	
	move.b	(a2)+,d1
	lsr.b	#1,d1
	andi.b	#01110000b,d1
	move.b	d1,(a3)+		; G
	dbra	d0,?lp
	rts
	
;-----------------------------------------------
;	パレットデータの作成
;	input)	a2 <- sourse data address
;		a3 <- object data address
;	modifies)	a2,a3,d0,d1,d2
;-----------------------------------------------
make_paldat:
	move.w	#16-1,d0
?lp:
	bsr	?sub			; B
	lsr.b	#3,d1
	andi.b	#00001110b,d1
	move.b	d1,(a3)+
	
	bsr	?sub			; R
	move.b	d1,d2
	lsr.b	#3,d2
	andi.b	#00001110b,d2
	
	bsr	?sub			; G
	lsl.b	#1,d1
	andi.b	#11100000b,d1
	or.b	d2,d1
	move.b	d1,(a3)+
	
	dbra	d0,?lp
	rts
	
;------------------------------------------------ 四捨五入 ;
?sub:
	move.b	(a2)+,d1
	btst	#1,d1
	beq	?nt2
	
	addi.b	#00000100b,d1
?nt2:
	rts
	
;----------------------------------
;	全パレットの０クリア
;----------------------------------
palcls:
	di
	bsr	palcls_int
	ei
	rts
	
;------------------------------------------------ ;
palcls_int:
	moveq	#0,d0
	lea	palbuf,a2
	move.w	#32-1,d1
?lp:
	move.l	d0,(a2)+
	dbra	d1,?lp
	
nt_palcls:
	lea	palreq,a2
	move.w	#$ffff,(a2)+
	move.l	#palbuf+32*0,(a2)+
	move.w	#$ffff,(a2)+
	move.l	#palbuf+32*1,(a2)+
	move.w	#$ffff,(a2)+
	move.l	#palbuf+32*2,(a2)+
	move.w	#$ffff,(a2)+
	move.l	#palbuf+32*3,(a2)+
	rts
	
;--------------------------------------------
;	パレット反転
;		* 割り込み禁止して呼ぶ
;--------------------------------------------
reverse:
	lea	palbuf,a2
	move.w	#16*4-1,d0
?lp:
	move.w	(a2),d1
	eori.w	#0000111011101110b,d1
	move.w	d1,(a2)+
	dbra	d0,?lp
	bra	nt_palcls
	
;------------------------------------------------------
;	パレット設定
;	input)	d0.b <- bank number(0..3)
;		a2 <- palette data address
;------------------------------------------------------
restore:
	movem.l	a3/d1,-(sp)
	andi.w	#$3,d0
	lsl.w	#1,d0
	move.w	d0,d1
	lsl.w	#1,d0
	add.w	d1,d0		; <- d0 = d0*6
	lea	palreq,a3
	move.l	a2,2(a3,d0.w)
	move.w	#$ffff,0(a3,d0.w)
	movem.l	(sp)+,a3/d1
	rts
	
;----------------------------------------------
;	ＪＯＹＰＡＤ読み込みの初期化
;		割り込み禁止して呼ぶ
;----------------------------------------------
keyscn_init:
	lea	keydt,a1
	moveq	#0,d0
	move.l	d0,(a1)+
	move.l	d0,(a1)+
	move.l	d0,(A1)+

;	move.w	#12-1,d0
;?lp:
;	clr.b	(a1)+
;	dbra	d0,?lp
	
	move.b	#16,keywait+0
	move.b	#03,keywait+1
	
	z80stop
	moveq	#01000000b,d0
	move.b	d0,port_c1		; control register a initial
	move.b	d0,port_c2		; control register b initial
	move.b	d0,port_c3		; control register c initial
	z80start
	rts
	
;------------------------------------
;	ＪＯＹＰＡＤ読み込み
;------------------------------------
keyscn:
	di
	z80stop
	bsr	keyscn0
	z80start
	ei
	rts
	
keyscn0:
	lea	keydt,a0		; a0 <- work area top address
	lea	port_d1,a1		; a1 <- port address#1
	bsr	keyscn1
	
	lea	keydt_b,a0
	lea	port_d2,a1		; a1 <- port address#2
	;bra	keyscn1
	
;-------------------------------------------------
;	指定したパッドの状態を読む
;	input)	a0 <- work area top address
;		a1 <- I/O port address
;-------------------------------------------------
keyscn1:
	move.b	#00000000b,(a1)		; set TH = 0
	nop
	nop
	move.b	(a1),d1
	move.b	d1,d2
	asl.b	#2,d1
	andi.b	#11000000b,d1		; start, trig_a
	
	move.b	#01000000b,(a1)		; set TH = 1
	nop
	nop
	move.b	(a1),d0
	andi.b	#00111111b,d0		; trig_c,trig_b,right,left,down,up
	
	or.b	d1,d0
	not.b	d0			; d0.b <- new key data
	
	andi.b	#00001100b,d2
	beq	?nt
	andi.b	#11001111b,d0		; つながってない,または Mark3 pad
?nt:
	move.b	0(a0),d1		; d1.b <- old key data
	move.b	d0,0(a0)
	
	;andi.b	#00001100b,d0
	;beq	?nt1
	;andi.b	#11111101b,0(a0)	; clear "down"
?nt1:
	move.b	0(a0),1(a0)
	not.b	d1
	and.b	d1,1(a0)
	bsr	get_keydt1_y
	bsr	get_keydt1_x
	rts
	
;---------------------------
;	ウエイト処理
;---------------------------
get_keydt1_x:
	andi.b	#11110011b,2(a0)
	move.b	0(a0),d0		; d0.b <- keydt
	move.b	3(a0),d1		; d1.b <- keybuf
	move.b	d1,d2			; d2.b <- keybuf
	
	ror.b	#4,d1
	eor.b	d0,d1
	andi.b	#00001100b,d1
	bne.b	?nt
	
;------------------------------------------------ 前回と同じ状態 ;
	andi.b	#00111111b,d2
	beq.b	?nt0
	
	subi.b	#1,3(a0)
	rts
	
?nt0:
	andi.b	#00001100b,d0
	or.b	d0,2(a0)
	move.b	keywait+1,d0
	or.b	d0,3(a0)
	rts
	
;------------------------------------------------ 前回と違う状態 ;
?nt:
	andi.b	#00001100b,d0
	or.b	d0,2(a0)		; keydt1 <- d0.b
	rol.b	#4,d0
	andi.b	#11000000b,d0
	or.b	keywait+0,d0
	move.b	d0,3(a0)
	rts
	
;---------------------------
;	ウエイト処理
;---------------------------
get_keydt1_y:
	andi.b	#11111100b,2(a0)
	move.b	0(a0),d0		; d0.b <- keydt
	move.b	4(a0),d1		; d1.b <- keybuf+1
	move.b	d1,d2			; d2.b <- keybuf+1
	
	ror.b	#6,d1
	eor.b	d0,d1
	andi.b	#00000011b,d1
	bne.b	?nt
	
;------------------------------------------------ 前回と同じ状態 ;
	andi.b	#00111111b,d2
	beq.b	?nt0
	
	subi.b	#1,4(a0)
	rts
	
?nt0:
	andi.b	#00000011b,d0
	or.b	d0,2(a0)
	move.b	keywait+1,d0
	or.b	d0,4(a0)
	rts
	
;------------------------------------------------ 前回と違う状態 ;
?nt:
	andi.b	#00000011b,d0
	or.b	d0,2(a0)
	rol.b	#6,d0
	andi.b	#11000000b,d0
	or.b	keywait+0,d0
	move.b	d0,4(a0)
	rts
	
;----------------------------------------------
;	１ワードの乱数を求める
;	output)	d0.w <- random number
;	modifies)	only d0
;----------------------------------------------
rnd:
	movem.l	d1,-(sp)
	move.l	rndwk,d1
	bne.b	?nt
	move.l	#$2a6d365a,d1
	
?nt:
	move.l	d1,d0
	asl.l	#2,d1
	add.l	d0,d1
	asl.l	#3,d1
	add.l	d0,d1
	move.w	d1,d0
	swap	d1
	add.w	d1,d0
	move.w	d0,d1
	swap	d1
	move.l	d1,rndwk
	movem.l	(sp)+,d1
	rts
	
;-----------------------------------------------
;	指定した範囲の乱数を求める
;	input)	d0.w <- random max value+1
;	output)	d0.w <- random number
;	modifies)	only d0
;-----------------------------------------------
rnd_max:
	movem.l	d1,-(sp)
	move.l	d0,d1
	bsr	rnd
	mulu	d1,d0
	swap	d0
	movem.l	(sp)+,d1
	rts
	
;---------------------------------------------
;	三角関数(cos)
;	input)	d0.b <- angle
;		d1.w <- dist
;	output) d2.l <- cos(angle)*dist
;			* 疑似小数1byte
;	modifies)	only d2
;---------------------------------------------
cos:
	addi.b	#$40,d0
	;bra	sin
	
;---------------------------------------------
;	三角関数(sin)
;	input)	d0.b <- angle
;		d1.w <- dist
;	output)	d2.l <- sin(angle)*dist
;			* 疑似小数1byte
;	modifies)	only d2
;---------------------------------------------
sin:
	movem.w	d0,-(sp)
	and.w	#$007f,d0
	lsl.w	#1,d0
	move.w	tbl_sin(pc,d0.w),d2
	mulu	d1,d2
	movem.w	(sp)+,d0
	
	or.b	d0,d0
	bpl	?nt
	neg.l	d2
?nt:
	rts
	
;---------------------------------------
;	三角関数のデータテーブル
;---------------------------------------
tbl_sin:
	dc.w	0000H,0006H,000DH,0013H,0019H,001FH,0026H,002CH	;00   0:C0 270
	dc.w	0032H,0038H,003EH,0044H,004AH,0050H,0056H,005CH	;
	dc.w	0062H,0068H,006DH,0073H,0079H,007EH,0084H,0089H	;
	dc.w	008EH,0093H,0098H,009DH,00A2H,00A7H,00ACH,00B1H	;
	dc.w	00B5H,00B9H,00BEH,00C2H,00C6H,00CAH,00CEH,00D1H	;20  45:E0 315
	dc.w	00D5H,00D8H,00DCH,00DFH,00E2H,00E5H,00E7H,00EAH	;
	dc.w	00EDH,00EFH,00F1H,00F3H,00F5H,00F7H,00F8H,00FAH	;
	dc.w	00FBH,00FCH,00FDH,00FEH,00FFH,00FFH,0100H,0100H	;
	dc.w	0100H,0100H,0100H,00FFH,00FFH,00FEH,00FDH,00FCH	;40  90:00   0
	dc.w	00FBH,00FAH,00F8H,00F7H,00F5H,00F3H,00F1H,00EFH	;
	dc.w	00EDH,00EAH,00E7H,00E5H,00E2H,00DFH,00DCH,00D8H	;
	dc.w	00D5H,00D1H,00CEH,00CAH,00C6H,00C2H,00BEH,00B9H	;
	dc.w	00B5H,00B1H,00ACH,00A7H,00A2H,009DH,0098H,0093H	;60 135:20  45
	dc.w	008EH,0089H,0084H,007EH,0079H,0073H,006DH,0068H	;
	dc.w	0062H,005CH,0056H,0050H,004AH,0044H,003EH,0038H	;
	dc.w	0032H,002CH,0026H,001FH,0019H,0013H,000DH,0006H	;
	
;--------------------------------------------
;	ラスタスクロールのリクエスト
;--------------------------------------------
mirage_init:
	lea	mirage,a1
	bsr	make_sact
	bcc	?nt
	rts
?nt:
	move.w	#($80+11)*$100,d0
	move.b	regsv+11,d0
	ori.b	#00000011b,d0
	;move.w	d0,vdp_control
	move.b	d0,regsv+11
	rts
	
;---------------------------------------
;	ラスタスクロールのＡＣＴ
;---------------------------------------
mirage:
	lea	line_h+4*8*14,a2
	move.b	angle(a0),d0		; angle
	clr.w	d1			; dist
	move.w	#8*14-1,d4
	
	move.w	line_v+2,d3
	subi.w	#-8*20-1,d3
	bcs	lp_mirage
	cmpi.w	#8*14,d3
	bcc	nt_mirage
	
	sub.w	d3,d4
?lp:
	clr.w	-(a2)			; scroll_b
	clr.w	-(a2)			; scroll_a
	dbra	d3,?lp
	
	subq.w	#1,d4
	bcc	lp_mirage
	rts
	
lp_mirage:
	bsr	sin
	swap	d2
	asl.w	#1,d2
	move.w	d2,-(a2)		; scroll_b
	clr.w	-(a2)			; scroll_a
	addq.b	#2,d0
	addi.w	#$100,d1
	dbra	d4,lp_mirage
	
	addq.b	#1,angle(a0)
	rts
	
nt_mirage:
	move.w	#($80+11)*$100,d0
	move.b	regsv+11,d0
	andi.b	#11111100b,d0
	;move.w	d0,vdp_control
	move.b	d0,regsv+11
	clr.b	mirage_req
	
	clr.w	line_h+2
	bra	kill_act
	
;------------------------------------------
;	ジェネレータの回転初期設定
;------------------------------------------
rotate_init:
	rts
	
	if	0
	lea	work_free,a1
	move.w	#$8000/2-1,d0
?lp:
	clr.w	(a1)+
	dbra	d0,?lp
	
	bsr	set_rotatebuf		; source data の作成
	
;------------------------------------------------ ;
	lea	rotate,a1
	bsr	make_act
	bcc	?nt
	rts
?nt:
	move.w	#7*$100,dist(a1)
	rts
	
;---------------------------------
;	回転元データの作成
;---------------------------------
set_rotatebuf:
	di
	rdvram	32*$80
	
	lea	work_rotate,a2
	move.w	#16*64-1,d0		; counter
	clr.w	d1			; address pointer
	clr.w	d2			; pointer
?lp:
;---------------------------------------------- 1 word の展開
	move.w	vdp_data,d3
	move.w	#4-1,d4
?lp0:
	rol.l	#4,d3
	swap	d3
	andi.b	#00001111b,d3
	move.b	d3,(a2,d1.w)
	swap	d3
	addq.w	#1,d1
	dbra	d4,?lp0
	
;------------------------------------------------ ;
	addq.w	#1,d2
	btst	#0,d2
	bne	?nt
	
	move.b	d2,d3
	andi.b	#01111111b,d3
	beq	?nt
	
	addi.w	#64-8,d1
	move.b	d2,d3
	andi.b	#00001111b,d3
	bne	?nt
	
	subi.w	#64*8-8,d1
?nt:
	dbra	d0,?lp
	
	ei
	rts
	endif
	
;--------------------------------------
;	ジェネレータの回転計算
;--------------------------------------
rotate:
	rts
	
	if	0
	tst.b	drvstp
	beq	kill_act
	
	move.b	angle(a0),d0
	clr.w	d1
	move.w	dist(a0),d1
	bsr	sin
	asr.l	#8,d2
	move.l	d2,d3
	bsr	cos
	asr.l	#8,d2
	move.l	d3,d0			; d0.l <- sin(a)*$100
	move.l	d2,d1			; d1.l <- cos(a)*$100
	
	move.l	#-32*$100,d2		; d2.l <- location_x*$100
	move.l	#-32*$100,d3		; d3.l <- location_y*$100
	
	move.w	d2,d5
	muls	d1,d5			; d5.l <- x*cos(a)
	move.w	d3,d6
	muls	d0,d6			; d6.l <- y*sin(a)
	sub.l	d6,d5			; d5.l <- x*cos(a)-y*sin(a)
	
	muls	d0,d2			; d2.l <- x*sin(a)
	muls	d1,d3			; d3.l <- y*cos(a)
	add.l	d2,d3			; d3.l <- x*sin(a)+y*cos(a) : Y*$10000
	move.l	d5,d2			; d2.l <- x*cos(a)-y*sin(a) : X*$10000
	
	move.l	d2,px_h(a0)		; px_h(a0) <- X*$10000
	lsl.l	#6,d3
	move.l	d3,py_h(a0)		; py_h(a0) <- Y*$10000*64
	
	lsl.l	#8,d0			; d0.l <- sin(a)*$10000
	lsl.l	#8,d1			; d1.l <- cos(a)*$10000
	
	move.l	d0,sdx(a0)		; sdx(a0) <- sin(a)*$10000
	lsl.l	#6,d0
	move.l	d0,dy_h(a0)		; dy_h(a0) <- sin(a)*$10000*64
	
	move.l	d1,dx_h(a0)		; dx_h(a0) <- cos(a)*$10000
	lsl.l	#6,d1
	move.l	d1,scx(a0)		; scx(a0) <- cos(a)*$10000*64
	
	lea	work_rotate+$1000,a2	; 転送データ
	le	work_rotate,a1		; 回転元データ
	move.	#64,count_0(a0)		; counter
	move.l	#$ffc0*$10000,d4	; address pointer (上位はMASK用)

	move.l	dx_h(a0),d0
	move.l	dy_h(a0),d1
	
lp_rotate:
	bsr	get_rotate
	
	move.l	sdx(a0),d5
	sub.l	d5,px_h(a0)
	
	move.l	scx(a0),d5
	add.l	d5,py_h(a0)
	
	subi.w	#32*8-4,d4
	move.b	d4,d5
	andi.b	#00011111b,d5
	bne	?nt
	
	addi.w	#32*7,d4
?nt:
	subi.w	#1,count_0(a0)
	bne	lp_rotate
	
;------------------------------------------------ ;
	addi.b	#13,angle(a0)
	
	subi.w	#$100/6,dist(a0)
	cmpi.w	#256-16,dist(a0)
	bcc	?nt0
	move.w	#7*$100,dist(a0)
?nt0:
	lea	work_rotate+$1000,a1
	lea	work_free,a2
	move.w	count_1(a0),d0
	mulu	#$800,d0
	adda.l	d0,a2
	move.w	#$400-1,d0
?lp:
	move.w	(a1)+,(a2)+
	dbra	d0,?lp
	
	addq.b	#1,count_1+1(a0)
	andi.b	#00001111b,count_1+1(a0)
	
	move.w	#$ff00,d0
	move.b	count_1+1(a0),d0
	move.w	d0,rotatereq
	rts
	
;------------------------------------------------------
;	１ライン分の転送データを求める
;	input)	d0.l <- sin(a)*$100
;		d1.l <- cos(a)*$100
;		d3.l <- location_y(-32..31)*$100
;		d4.w <- address pointer
;				* 全て破壊可
;------------------------------------------------------
rotcalc	macro
	lsl.l	#4,d5
	cmpi.l	#64*$10000,d2
	bcc	?nt#			; flame out
	
	move.l	d3,d6
	and.l	d4,d6
	add.l	d2,d6
	swap	d6
	
	addi.w	#64*32,d6
	cmpi.w	#64*64,d6
	bcc	?nt#			; flame out
	
	or.b	(a1,d6.w),d5
?nt#:
	add.l	d0,d2
	add.l	d1,d3
	endm
	
get_rotate:
	move.l	px_h(a0),d2
	addi.l	#32*$10000,d2
	move.l	py_h(a0),d3
	moveq	#8-1,d7
	
lp_get_rotate:
	rotcalc
	rotcalc
	rotcalc
	rotcalc
	rotcalc
	rotcalc
	rotcalc
	rotcalc
	
	move.l	d5,(a2,d4.w)
	addi.w	#32,d4
	dbra	d7,lp_get_rotate
	rts
	endif
	
;-------------------------------------------------------------------- ;
