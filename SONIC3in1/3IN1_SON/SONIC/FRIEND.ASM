	list off
	include	equ.lib
	include macro.lib
	list on

	.public	usagi,tensuu
	.PUBLIC	flicpat,usagipat,pengpat,azarpat,fbutapat,niwapat,risupat
	.PUBLIC	where_is_sonic
	.extern	actionsub,frameout,speedset,speedset2,fcol,patchg,jumpcolchk
	.extern	actwkchk,emycol_d,soundset,random,frameoutchk

friend_no	equ	$30	;2
xspeed_m	equ	$32	;2
yspeed_m	equ	$34	;2
runaway_tm	equ	$36	;2	see masin.asm

emytensuu	equ	$3e

dcwwl	macro	x,y,z
	dc.w	x,y
	dc.l	z
	endm

*	globals	on
;------------------------------------------------------------------------------
usagi:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	usagi_move_tbl(pc,d0.w),d1
	jmp	usagi_move_tbl(pc,d1.w)
usagi_move_tbl:				;     word*??
	dc.w	usagiinit-usagi_move_tbl	;0:イニシアル・種類を選ぶ。
	dc.w	usagimove-usagi_move_tbl	;1:落下中。
	dc.w	usagimove2-usagi_move_tbl	;2:ウサギ
	dc.w	usagimove3-usagi_move_tbl	;3:ニワトリ
	dc.w	usagimove4-usagi_move_tbl	;4:ペンギン
	dc.w	usagimove5-usagi_move_tbl	;5:あざらし
	dc.w	usagimove6-usagi_move_tbl	;6:こぶた
	dc.w	usagimove7-usagi_move_tbl	;7:フリッキー
	dc.w	usagimove8-usagi_move_tbl	;8:リス
	dc.w	usagistay-usagi_move_tbl	;9:マシンから逃げ出すとき。

	dc.w	endfleky_00-usagi_move_tbl	;$0a+00
	dc.w	endfleky_01-usagi_move_tbl	;$0a+01
	dc.w	endfleky_02-usagi_move_tbl	;$0a+02
	dc.w	endusagi_00-usagi_move_tbl	;$0a+03
	dc.w	endusagi_01-usagi_move_tbl	;$0a+04
	dc.w	endpenguin_00-usagi_move_tbl	;$0a+05
	dc.w	endpenguin_01-usagi_move_tbl	;$0a+06
	dc.w	endpig-usagi_move_tbl		;$0a+07
	dc.w	endazarashi-usagi_move_tbl	;$0a+08
	dc.w	endchiken-usagi_move_tbl	;$0a+09
	dc.w	endrisu-usagi_move_tbl		;$0a+10




zonefriend:		;ＺＯＮＥ毎の動物のテーブル。
	dc.b	0,5	;1	ウサギ・フリッキー
	dc.b	2,3	;2	ペンギン・あざらし
	dc.b	6,3	;3	リス・あざらし
	dc.b	4,5	;4	こぶた・フリッキー
	dc.b	4,1	;5	こぶた・鶏
	dc.b	0,1	;6	ウサギ・鶏
friendtbl:	;スピードとマップテーブルアドレス。
	dcwwl	-$200,-$400,usagipat	;0: usagi
	dcwwl	-$200,-$300,niwapat	;1: niwatori
	dcwwl	-$180,-$300,pengpat	;2: pengin   -$200
	dcwwl	-$140,-$180,azarpat	;3: azarasi
	dcwwl	-$1c0,-$300,fbutapat	;4: fbuta
	dcwwl	-$300,-$400,flicpat	;5: flicky
	dcwwl	-$280,-$380,risupat	;6: risu
endspdtbl:	;エンディング用。スピードテーブ。
;		xsp   ysp   map
	dc.w	-$440,-$400	; 0: flicky
	dc.w	-$440,-$400	; 1: flicky
	dc.w	-$440,-$400	; 2: flicky
	dc.w	-$300,-$400	; 3: usagi
	dc.w	-$300,-$400	; 4: usagi
	dc.w	-$180,-$300	; 5: pengin   -$200
	dc.w	-$180,-$300	; 6: pengin   -$200
	dc.w	-$140,-$180	; 7: azarasi
	dc.w	-$1c0,-$300	; 8: fbuta
	dc.w	-$200,-$300	; 9: niwatori
	dc.w	-$280,-$380	;10: risu

endmap:	;エンディング用。マップテーブルアドレス。
	dc.l	flicpat		; 0: flicky
	dc.l	flicpat		; 1: flicky
	dc.l	flicpat		; 2: flicky
	dc.l	usagipat	; 3: usagi
	dc.l	usagipat	; 4: usagi
	dc.l	pengpat		; 5: pengin
	dc.l	pengpat		; 6: pengin
	dc.l	azarpat		; 7: azarasi
	dc.l	fbutapat	; 8: fbuta
	dc.l	niwapat		; 9: niwatori
	dc.l	risupat		;10: risu
endcg_tbl:
	dc.w	$05a5	;$0e fliccg	0
	dc.w	$05a5	;$0e fliccg	1
	dc.w	$05a5	;$0e fliccg	2
	dc.w	$0553	;$12 usagicg	3
	dc.w	$0553	;$12 usagicg	4
	dc.w	$0573	;$12 pengcg	5
	dc.w	$0573	;$12 pengcg	6
	dc.w	$0585	;$0e azarcg	7
	dc.w	$0593	;$12 fbutacg	8
	dc.w	$0565	;$0e niwacg	9
	dc.w	$05b3	;$12 risucg	10
;	endspdtbl:	;2+2 エンディング用。スピードテーブ。
;	endmap:		; 4  エンディング用。マップテーブルアドレス。
;	endcg_tbl:	; 2  sproffset 用。
;
;	patno == 2　は常に縦のパターン
;

usagiinit:
	tst.b	userflag(a0)	;エンディング用。
	beq	?reguler	;
;?endinit:
		moveq	#00,d0
		move.b	userflag(a0),d0	;10 to 20
		add.w	d0,d0		;*2
		move.b	d0,r_no0(a0)	;種類を設定。
		subi.w	#10*2,d0
		move.w	endcg_tbl(pc,d0.w),sproffset(a0)
		add.w	d0,d0		;*2
		move.l	endmap(pc,d0.w),patbase(a0)
		lea	endspdtbl(pc),a1
		move.w	(a1,d0.w),xspeed_m(a0)		;
		move.w	(a1,d0.w),xspeed(a0)		;スピードを
		move.w	+2(a1,d0.w),yspeed_m(a0)	;設定。
		move.w	+2(a1,d0.w),yspeed(a0)	;
		
		move.b	#12,sprvs(a0)		;全ての動物に共通な
		move.b	#af_scra,actflg(a0)	;ステータスをセット。
		bset.b	#af_lrrev,actflg(a0)	;
		move.b	#6,sprpri(a0)		;
		move.b	#$10/2,sprhsize(a0)	;
		move.b	#8-1,pattim(a0)		;
		bra.w	actionsub
		
		
?reguler:
	addq.b	#word,r_no0(a0)	;モードを進める。
	bsr.w	random			;ＺＯＮＥごとの２匹から
	andi.w	#1,d0			;どちらかを選択する。
	moveq	#0,d1			;
	move.b	stageno,d1		;ＺＯＮＥの番号を得る。
	add.w	d1,d1			;
	add.w	d0,d1			;
	lea	zonefriend(pc),a1	;
	move.b	(a1,d1.w),d0		;
	move.b	d0,friend_no(a0)	;
	lsl.w	#3,d0				;各動物ごとのステータスをセット
	lea	friendtbl(pc),a1		;
	adda.w	d0,a1				;
	move.w	(a1)+,xspeed_m(a0)		;
	move.w	(a1)+,yspeed_m(a0)		;
	move.l	(a1)+,patbase(a0)		;
	move.w	#$0580,sproffset(a0)		;
	btst.b	#0,friend_no(a0)		;
	beq.b	?jump				;
	move.w	#$0592,sproffset(a0)		;
?jump:
	move.b	#12,sprvs(a0)		;全ての動物に共通なステータスをセット。
	move.b	#af_scra,actflg(a0)	;
	bset.b	#af_lrrev,actflg(a0)	;
	move.b	#6,sprpri(a0)		;
	move.b	#$10/2,sprhsize(a0)	;
	move.b	#8-1,pattim(a0)		;
	move.b	#2,patno(a0)		;
	move.w	#-$400,yspeed(a0)	;
	tst.b	bossflag			;ボスを倒したのか？
	bne.b	?machine		;ボスを倒した場合。すぐに飛ぶ。
	bsr.w	actwkchk		;
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#tensuu_act,actno(a1)	;普通のモンスターを倒した時は点数を
	move.w	xposi(a0),xposi(a1)	;出す。
	move.w	yposi(a0),yposi(a1)	;
	move.w	emytensuu(a0),d0
	lsr.w	#1,d0
	move.b	d0,patno(a1)
?worknai:
	bra.w	actionsub

?machine:
	move.b	#word*9,r_no0(a0)	;脱出待ちのアクション。
	clr.w	xspeed(a0)		;縦も横もスピードを消す。
	bra.w	actionsub

usagimove:	;落下中の判定
	tst.b	actflg(a0)	;表示範囲の判定。
	bpl.w	frameout	;
	bsr.w	speedset	;yspeedに加速度を加えてから新位置を計算。
	tst.w	yspeed(a0)
	bmi.b	usagimove_e
	jsr	emycol_d	;地形とのコリジョン（地面を見ている）
	tst.w	d1		;ｙ方向のスピードが入っている。
	bpl.b	usagimove_e
	add.w	d1,yposi(a0)
usagisub:	;落下終了。
	move.w	xspeed_m(a0),xspeed(a0)	;移動スピードをセット。
	move.w	yspeed_m(a0),yspeed(a0)	;
	move.b	#1,patno(a0)		;
	move.b	friend_no(a0),d0	;
	add.b	d0,d0			;
	addq.b	#word*2,d0		;
	move.b	d0,r_no0(a0)		;動物ごとのr_no0をセット。
	tst.b	bossflag		;ボスから助けられた者か？
	beq.b	?end			;
	btst.b	#4,systemtimer+3		;ボスから助けられた者は
	beq.b	?end				;たまに右に進む。
	neg.w	xspeed(a0)			;スピードを反転。
	bchg.b	#af_lrrev,actflg(a0)		;方向フラグをセット。
?end:
usagimove_e:
	bra.w	actionsub

usagimove2:	;ウサギ		５種類に共通のアクション。
usagimove4:	;ペンギン
usagimove5:	;あざらし
usagimove6:	;こぶた
usagimove8:	;リス
	bsr.w	speedset	
	move.b	#1,patno(a0)	;ジャンプで上がっている間。
	tst.w	yspeed(a0)
	bmi.b	?jump
	move.b	#0,patno(a0)	;ジャンプで落ちている間。
	jsr	emycol_d
	tst.w	d1
	bpl.b	?jump
	add.w	d1,yposi(a0)
	move.w	yspeed_m(a0),yspeed(a0)	;ジャンプする。
?jump:
	tst.b	userflag(a0)
	bne.s	ending_fout_chk
	tst.b	actflg(a0)
	bpl.w	frameout
	bra.w	actionsub

usagimove3:	;ニワトリ
usagimove7:	;フリッキー
	bsr.w	speedset2		;自由落下をしない。
	addi.w	#$0018,yspeed(a0)	;ここでゆっくり自由落下をさせる。
	tst.w	yspeed(a0)
	bmi.b	?jump
	jsr	emycol_d
	tst.w	d1
	bpl.b	?jump
	add.w	d1,yposi(a0)
	move.w	yspeed_m(a0),yspeed(a0)
	tst.b	userflag(a0)
	beq.s	?jump
	cmpi.b	#10,userflag(a0)
	beq.s	?jump
	neg.w	xspeed(a0)		;方向変換
	bchg.b	#af_lrrev,actflg(a0)		;方向フラグをセット。
?jump:
	subq.b	#1,pattim(a0)	;羽をパタパタ・パターンチェンジ。
	bpl.b	?jump2		
	move.b	#2-1,pattim(a0)	
	addq.b	#1,patno(a0)	
	andi.b	#1,patno(a0)	
?jump2:
	tst.b	userflag(a0)	
	bne.s	ending_fout_chk		
	tst.b	actflg(a0)
	bpl.w	frameout
	bra.w	actionsub

;	エンディング専用のフレームアウト確認。

ending_fout_chk:
		move.w	xposi(a0),d0
		sub.w	xposi+actwk00,d0
		bcs.s	?exit
		subi.w	#08*48,d0
		bpl.s	?exit
		tst.b	actflg(a0)
		bpl.w	frameout
	?exit:
		bra.w	actionsub


usagistay:		;マシンから逃げ出すとき。
		tst.b	actflg(a0)	;表示範囲内に存在するか？
		bpl.w	frameout	;
		subq.w	#01,runaway_tm(a0)
		bne.w	?exit
	?fall:
		move.b	#word*1,r_no0(a0)	;通常の落下をさせる。
		move.b	#03,sprpri(a0)		;プライオリティーを上げる。
	?exit:
		bra.w	actionsub

;---------------------------------------
endfleky_00:	;$0a+00	通常のフリッキー
;		clr.b	userflag(a0)	;こいつは、本当に普通のフリッキー。
;---------------------------------------
endfleky_01:	;$0a+01	行ったり来たりのフリッキー
		bsr	where_is_sonic
		bcc.s	?wait
		move.w	xspeed_m(a0),xspeed(a0)
		move.w	yspeed_m(a0),yspeed(a0)
		move.b	#word*7,r_no0(a0)
		bra	usagimove7		;フリッキー
	?wait:
		bra.w	ending_fout_chk
;---------------------------------------
endfleky_02:	;$0a+02	垂直ジャンプ。フリッキー
		bsr	where_is_sonic
		bpl.s	?jump2
		clr.w	xspeed(a0)
		clr.w	xspeed_m(a0)
		bsr.w	speedset2		;自由落下をしない。
		addi.w	#$0018,yspeed(a0)	;ゆっくり自由落下をさせる。
		bsr	vjump_common
		bsr	look_sonic
		subq.b	#1,pattim(a0)	;羽をパタパタ・パターンチェンジ。
		bpl.b	?jump2		
		move.b	#2-1,pattim(a0)	
		addq.b	#1,patno(a0)	
		andi.b	#1,patno(a0)	
	?jump2:
		bra.w	ending_fout_chk
;---------------------------------------
endusagi_00:	;$0a+03	２回ジャンプのウサギ
		bsr	where_is_sonic
		bpl.s	xjump
		move.w	xspeed_m(a0),xspeed(a0)
		move.w	yspeed_m(a0),yspeed(a0)
		move.b	#word*2,r_no0(a0)
		bra	usagimove2

endrisu:	;$0a+10	２回ジャンプのリス
		bsr.w	speedset	
		move.b	#1,patno(a0)	;ジャンプで上がっている間。
		tst.w	yspeed(a0)
		bmi.b	?jump
		move.b	#0,patno(a0)	;ジャンプで落ちている間。
		jsr	emycol_d
		tst.w	d1
		bpl.b	?jump
		not.b	userflag+1(a0)
		bne.s	?pass
		neg.w	xspeed(a0)
		bchg.b	#af_lrrev,actflg(a0)	;反対を向く。
	?pass:
		add.w	d1,yposi(a0)
		move.w	yspeed_m(a0),yspeed(a0)	;ジャンプする。
	?jump:
	xjump:
		bra.w	ending_fout_chk
;---------------------------------------
endusagi_01:	;$0a+04	垂直ジャンプのウサギ
endpenguin_01:	;$0a+06	垂直ジャンプのペンギン
endazarashi:	;$0a+08	垂直ジャンプのアザラシ
		bsr	where_is_sonic
		bpl.s	?jump
		clr.w	xspeed(a0)
		clr.w	xspeed_m(a0)
		bsr.w	speedset	
		bsr	vjump_common
		bsr	look_sonic
	?jump:
		bra.w	ending_fout_chk
;---------------------------------------
endpenguin_00:	;$0a+05	行ったり来たりのペンギン
endpig:		;$0a+07	行ったり来たりのブタ
		bsr	where_is_sonic
		bpl.s	?jump
		bsr.w	speedset	
		move.b	#1,patno(a0)	;ジャンプで上がっている間。
		tst.w	yspeed(a0)
		bmi.b	?jump
		move.b	#0,patno(a0)	;ジャンプで落ちている間。
		jsr	emycol_d
		tst.w	d1
		bpl.b	?jump
		neg.w	xspeed(a0)
		bchg.b	#af_lrrev,actflg(a0)	;反対を向く。
		add.w	d1,yposi(a0)
		move.w	yspeed_m(a0),yspeed(a0)	;ジャンプする。
	?jump:
		bra.w	ending_fout_chk
;---------------------------------------
	endchiken:	;$0a+09	２回ジャンプのニワトリ
		bsr	where_is_sonic
		bpl.s	?jump2
		bsr.w	speedset2		;自由落下をしない。
		addi.w	#$0018,yspeed(a0)	;ゆっくり自由落下をさせる。
		tst.w	yspeed(a0)
		bmi.b	?jump

		jsr	emycol_d
		tst.w	d1
		bpl.b	?jump
		not.b	userflag+1(a0)
		bne.s	?pass
		neg.w	xspeed(a0)
		bchg.b	#af_lrrev,actflg(a0)	;反対を向く。
	?pass:
		add.w	d1,yposi(a0)
		move.w	yspeed_m(a0),yspeed(a0)	;ジャンプする。
	?jump:
		subq.b	#1,pattim(a0)	;羽をパタパタ・パターンチェンジ。
		bpl.b	?jump2		
		move.b	#2-1,pattim(a0)	
		addq.b	#1,patno(a0)	
		andi.b	#1,patno(a0)	
	?jump2:
		bra.w	ending_fout_chk
;------------------------------------------------------------------------------
;
;	垂直ジャンプの共通部分。
;

vjump_common:
		move.b	#1,patno(a0)	;ジャンプで上がっている間。
		tst.w	yspeed(a0)
		bmi.b	?jump
		move.b	#0,patno(a0)	;ジャンプで落ちている間。
		jsr	emycol_d
		tst.w	d1
		bpl.b	?jump
		add.w	d1,yposi(a0)
		move.w	yspeed_m(a0),yspeed(a0)
	?jump:
		rts
;------------------------------------------------------------------------------
;
;	ソニック・ザ・ヘッジホッグを見つめる。
;

look_sonic:
		bset.b	#af_lrrev,actflg(a0)	;反対を向く。
		move.w	xposi(a0),d0
		sub.w	xposi+actwk00,d0
		bcc.s	?ok
		bclr.b	#af_lrrev,actflg(a0)	;反対を向く。
	?ok:
		rts
;------------------------------------------------------------------------------
;
;	ソニック・ザ・ヘッジホッグの位置から移動開始を判断。
;
;	Carry Set	Go
;	Carry Clear	Wait
	where_is_sonic:
		move.w	xposi+actwk00,d0
		sub.w	xposi(a0),d0
		subi.w	#08*23,d0
		rts
;------------------------------------------------------------------------------
tensuu:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	tensuu_move_tbl(pc,d0.w),d1
	jsr	tensuu_move_tbl(pc,d1.w)
	bra.w	actionsub
tensuu_move_tbl:
	dc.w	tensuuinit-tensuu_move_tbl
	dc.w	tensuumove-tensuu_move_tbl
tensuuinit:
	addq.b	#word,r_no0(a0)
	move.l	#tensuupat,patbase(a0)
	move.w	#$2797,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	move.b	#1,sprpri(a0)
	move.b	#$10/2,sprhsize(a0)
	move.w	#-$300,yspeed(a0)
tensuumove:
	tst.w	yspeed(a0)
	bpl.w	frameout
	bsr.w	speedset2
	addi.w	#$0018,yspeed(a0)
	rts
;------------------------------------------------------------------------------
pengpat:
usagipat:
	dc.w	usagisp1-usagipat
	dc.w	usagisp2-usagipat
	dc.w	usagisp0-usagipat

usagisp0	equ	$
; U01              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$06,$00,$00,$f8

usagisp1	equ	$
; U02              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$06,$00,$06,$f8

usagisp2	equ	$
; U03              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$06,$00,$0c,$f8

;------------------------------------------------------------------------------
niwapat:
azarpat:
flicpat:
	dc.w	flickysp1-flicpat
	dc.w	flickysp2-flicpat
	dc.w	flickysp0-flicpat
flickysp0	equ	$
; F01              Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$06,$00,$00,$f8

flickysp1	equ	$
; F02              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$fc,$05,$00,$06,$f8

flickysp2	equ	$
; F03              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$fc,$05,$00,$0a,$f8

;------------------------------------------------------------------------------
risupat:
fbutapat:
	dc.w	fbutasp1-fbutapat
	dc.w	fbutasp2-fbutapat
	dc.w	fbutasp0-fbutapat
fbutasp0	equ	$
; BUTA1            Ｈサイズ 016 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$06,$00,$00,$f8

fbutasp1	equ	$
; BUTA2            Ｈサイズ 024 Ｖサイズ 016
	dc.b	$01

	dc.b	$fc,$09,$00,$06,$f4

fbutasp2	equ	$
; BUTA3            Ｈサイズ 024 Ｖサイズ 016
	dc.b	$01

	dc.b	$fc,$09,$00,$0c,$f4

;------------------------------------------------------------------------------
tensuupat:
	dc.w	tensuusp0-tensuupat
	dc.w	tensuusp1-tensuupat
	dc.w	tensuusp2-tensuupat
	dc.w	tensuusp3-tensuupat
	dc.w	tensuusp4-tensuupat
	dc.w	tensuusp5-tensuupat
	dc.w	tensuusp6-tensuupat

tensuusp0	equ	$
; 100              Ｈサイズ 016 Ｖサイズ 008
	dc.b	$01

	dc.b	$fc,$04,$00,$00,$f8

tensuusp1	equ	$
; 200              Ｈサイズ 016 Ｖサイズ 008
	dc.b	$01

	dc.b	$fc,$04,$00,$02,$f8

tensuusp2	equ	$
; 500              Ｈサイズ 016 Ｖサイズ 008
	dc.b	$01

	dc.b	$fc,$04,$00,$04,$f8

tensuusp3	equ	$
; 1000             Ｈサイズ 024 Ｖサイズ 008
	dc.b	$01

	dc.b	$fc,$08,$00,$06,$f4+4

tensuusp4	equ	$
; 10               Ｈサイズ 024 Ｖサイズ 008
	dc.b	$01

	dc.b	$fc,$00,$00,$06,$fc

tensuusp5	equ	$
; 10000            Ｈサイズ 024 Ｖサイズ 008
	dc.b	$02

	dc.b	$fc,$08,$00,$06,$f4
	dc.b	$fc,$04,$00,$07,$f4+13-$100

tensuusp6	equ	$
; 100000           Ｈサイズ 024 Ｖサイズ 008
	dc.b	$02

	dc.b	$fc,$08,$00,$06,$f4
	dc.b	$fc,$04,$00,$07,$f4+18-$100

;------------------------------------------------------------------------------
	end
