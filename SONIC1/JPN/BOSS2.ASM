	list off
	include	equ.lib
	include macro.lib
	list on

	.PUBLIC	boss2
	.XREF	boss1pat,boss1chg,speedset,speedset_m,boss2pat,bossbomb
	.XREF	frameout,patchg,sinset,random,actionsub2,speedset2,bgmset
	.XREF	actionsub,atariridesub,actwkchk2,soundset,actwkchk,scoreup

;ワークアサイン。
xposi_m		equ	$30		;4:基本になるＸ位置。
yposi_m		equ	$38		;4:基本になるＹ位置。
actwkadr	equ	$34		;4:本体のワークのアドレス。
boss_time	equ	$3c		;1:汎用タイマー。
bomb_flag	equ	$3d		;1:爆発用タイマー。
boss_flag	equ	$3e		;1:汎用(主にダメージングカウント)。
boss_angle	equ	$3f		;1:ｓｉｎ関数用。

;ヴァリューアサイン。

init_H	equ	$1e10	;初期位置		
init_V	equ	$05c0	;			
h_01	equ	$1e48	;移動先①		dH=$026( 38)
v_01	equ	$0500	;			dV=$0a0(160)
h_02	equ	$1e70	;移動先②		dH=$028( 40)
v_02	equ	$04c0	;			dV=$040( 64)
h_03	equ	$1e70	;移動先③Ｈは、ダミー。	dH=$000(  0)
v_03	equ	$0100	;			dV=$3c0(960)
h_04	equ	$1f4c	;最終移動先。		dH=$0dc(220)
v_04	equ	$00c0	;			dV=$07e(126)

waitposi_H0	equ	$1da0	;移動を始めるきっかけ。

waitposi_H1	equ	$1ec8	;画面外に逃げるきっかけ。
waitposi_V1	equ	$00f0	;
end_scr_limit	equ	$2030


;	.GLOBALS	ON

;------------------------------------------------------------------------------
;
;	ＺＯＮＥ２（ＬＡＢＹＲＩＮＴＨ ＺＯＮＥ）のボスのアクション。
;

boss2:
		moveq	#0,d0		
		move.b	r_no0(a0),d0	
		move.w	?jt(pc,d0.w),d1	
		jmp	?jt(pc,d1.w)	
	?jt:						;r_no0 
		dc.w	boss2init-?jt	;   初期化	    00
		dc.w	boss2move-?jt	;   飛行船	    02
		dc.w	bossoyaji-?jt	;   エッグマン	    04
		dc.w	bossfire-?jt	;   バックファイア 06
;---------------------------------------
;  初期化用のテーブル。

	init_tbl:	;r_no0 mstno
		dc.b	word*1,0	;飛行船
		dc.b	word*2,1	;エッグマン
		dc.b	word*3,7	;バックファイア

;---------------------------------------
;
;	ボス２初期化。
;
boss2init:
		move.w	#init_H,xposi(a0)
		move.w	#init_V,yposi(a0)
		move.w	xposi(a0),xposi_m(a0)	;基本ポジションを
		move.w	yposi(a0),yposi_m(a0)	;セット。
		move.b	#$0f,colino(a0)		;
		move.b	#08,colicnt(a0)
		move.b	#04,sprpri(a0)

		lea	init_tbl(pc),a2	;初期化データテーブル。
		movea.l	a0,a1		;
		moveq	#3-1,d1		;３つのパーツに分かれる。
		bra.s	?pass0		;
	?lp:
		jsr	actwkchk2		;以下?pass0まで、本体以外用。
		bne.s	?no_work_left		;ここで飛んだら少し困る。
		move.b	#boss2_act,actno(a1)	
		move.w	xposi(a0),xposi(a1)	;本体ポジションをコピー。
		move.w	yposi(a0),yposi(a1)	;
	?pass0:
		bclr.b	#cd_right,cddat(a0)	;左を向く。
		clr.b	r_no1(a1)		;各種ステータスをセット。
		move.b	(a2)+,r_no0(a1)		
		move.b	(a2)+,mstno(a1)		
		move.b	sprpri(a0),sprpri(a1)	
		move.l	#boss1pat,patbase(a1)	
		move.w	#$0400,sproffset(a1)	
		move.b	#af_scra,actflg(a1)	
		move.b	#$40/2,sprhsize(a1)	
		move.l	a0,actwkadr(a1)		;本体のワークのアドレス。
		dbra	d1,?lp
						;イニシアルの終了。
	?no_work_left:
;---------------------------------------
;
;	ボス２のアクション。
;

boss2move:
		lea	actwk,a1	;ソニックのアドレス。
		moveq	#0,d0		
		move.b	r_no1(a0),d0	
		move.w	?jt(pc,d0.w),d1	
		jsr	?jt(pc,d1.w)	
		lea	boss1chg,a1	;パターンチェンジ。
		jsr	patchg		;
		moveq	#03,d0		;cddat のうちの左右のビットと
		and.b	cddat(a0),d0	;（ジャンプ／歩き）のビットを保持。
		andi.b	#$fc,actflg(a0)	;
		or.b	d0,actflg(a0)	;
		jmp	actionsub	;
	?jt:				;		     r_no1(a0)
		dc.w	b2_wait0-?jt	;待ち①		  word*	00
		dc.w	b2_goup0-?jt	;逃げ①			01
		dc.w	b2_goup1-?jt	;逃げ②			02
		dc.w	b2_goup2-?jt	;逃げ③	くねくね	03
		dc.w	b2_goup3-?jt	;逃げ④			04
		dc.w	b2_wait1-?jt	;待ち②			05
		dc.w	b2_goup4-?jt	;逃げ⑤			06
		dc.w	b2_goup5-?jt	;逃げ⑥			07

;---------------------------------------
;
;	ソニックを待つ。	r_no1 == word* 0
;
	b2_wait0:
		move.w	xposi(a1),d0	;プレイヤーポジション。
		cmpi.w	#waitposi_H0,d0
		bcs.s	?exit
		move.w	#-$0180,yspeed(a0)	;速度をセット。
		move.w	#+$0060,xspeed(a0)	;
		addq.b	#word,r_no1(a0)		;アクションを進める。
	?exit:

;---------------------------------------
;
;	ボス本体の共通部分。
;
	boss2move_common:
		bsr.w	speedset_m		;マスタポジションで移動。
		move.w	yposi_m(a0),yposi(a0)	;表示用の処置。
		move.w	xposi_m(a0),xposi(a0)	;　　 〃
	boss2move_common2:
		tst.b	bomb_flag(a0)		;爆発中か？
		bne.s	?bomb
		tst.b	cddat(a0)		;ダメージを受けきったか？
		bmi.s	?die
		tst.b	colino(a0)		;ダメージを受けたか？
		bne.s	?jump2
		tst.b	boss_flag(a0)		;ダメージング中か？
		bne.s	?jump
		move.b	#32,boss_flag(a0)	;点滅時間の設定。
		move.w	#$ac,d0			;爆発音。
		jsr	soundset
	?jump:					;ダメージ中の点滅。
		lea	colorwk+$11*2,a1	
		moveq	#0,d0			;黒。
		tst.w	(a1)
		bne.s	?jump1
		move.w	#$eee,d0		;白。
	?jump1:
		move.w	d0,(a1)			;カラー設定。
		subq.b	#1,boss_flag(a0)
		bne.b	?jump2
		move.b	#$0f,colino(a0)		;コリジョン再開。
	?jump2:
		rts
	?bomb:
		bra.w	bossbomb		;in  boss1.asm
	?die:		;やられちゃった。
		moveq	#1000/10,d0
		bsr.w	scoreup
		move.b	#-1,bomb_flag(a0)	;爆発の設定
		rts
;---------------------------------------
;
;	移動①		r_no1 == word* 1
;
	b2_goup0:
		moveq	#-2,d0
		cmpi.w	#h_01,xposi_m(a0)
		bcs.s	?pass0
		move.w	#h_01,xposi_m(a0)
		clr.w	xspeed(a0)
		addq.w	#01,d0
	?pass0:
		cmpi.w	#v_01,yposi_m(a0)
		bgt.s	?pass1
		move.w	#v_01,yposi_m(a0)
		clr.w	yspeed(a0)
		addq.w	#01,d0
	?pass1:
		bne.s	?exit
		move.w	#+$0140,xspeed(a0)	;移動スピード。
		move.w	#-$0200,yspeed(a0)	;
		addq.b	#word,r_no1(a0)
	?exit:
		bra.w	boss2move_common
;---------------------------------------
;
;	移動②		r_no1 == word* 2
;
	b2_goup1:
		moveq	#-2,d0
		cmpi.w	#h_02,xposi_m(a0)
		bcs.s	?pass0
		move.w	#h_02,xposi_m(a0)
		clr.w	xspeed(a0)
		addq.w	#01,d0
	?pass0:
		cmpi.w	#v_02,yposi_m(a0)
		bgt.s	?pass1
		move.w	#v_02,yposi_m(a0)
		clr.w	yspeed(a0)
		addq.w	#01,d0
	?pass1:
		bne.s	?exit
		move.w	#-$0180,yspeed(a0)	;移動スピード。
		addq.b	#word,r_no1(a0)
		clr.b	boss_angle(a0)
	?exit:
		bra.w	boss2move_common
;---------------------------------------
;
;	移動③		r_no1 == word* 3
;
	b2_goup2:
		cmpi.w	#v_03,yposi_m(a0)
		bgt.s	?exit
		move.w	#v_03,yposi_m(a0)
		move.w	#+$0140,xspeed(a0)	;移動スピード。
		move.w	#-$0080,yspeed(a0)	;移動スピード。
		tst.b	bomb_flag(a0)
		beq.s	?pass2
		asl.w	xspeed(a0)
		asl.w	yspeed(a0)
	?pass2:
		addq.b	#word,r_no1(a0)		;モードを進める。
		bra.w	boss2move_common
	?exit:
		bset.b	#cd_right,cddat(a0)	;右を向く。
		addq.b	#02,boss_angle(a0)	;左右に揺れるはず。
		move.b	boss_angle(a0),d0	;
		jsr	sinset			;
		tst.w	d1
		bpl.s	?pass0
		bclr.b	#cd_right,cddat(a0)	;左を向く。
	?pass0:
		asr.w	#04,d0			;
		swap	d0			;
		clr.w	d0			;
		add.l	xposi_m(a0),d0		;
		swap	d0
		move.w	d0,xposi(a0)		;

		move.w	yspeed(a0),d0		
		move.w	yposi+actwk00,d1	;ソニックの縦位置。
		sub.w	yposi(a0),d1
		bcs.s	?00
		subi.w	#09*8,d1	;9 cells distance.
		bcs.s	?00
		asr.w	#01,d0		;スピードを半分に。
		subi.w	#(14-9)*8,d1
		bcs.s	?00
		asr.w	#01,d0		;さらにスピードを半分に。
		subi.w	#(19-14)*8,d1
		bcs.s	?00
		moveq	#00,d0		;止まってていいよ
	?00:
		ext.l	d0			
		asl.l	#08,d0			
		tst.b	bomb_flag(a0)		
		beq.s	?pass1			
		add.l	d0,d0			
	?pass1:
		add.l	d0,yposi_m(a0)		
		move.w	yposi_m(a0),yposi(a0)	;
		bra.w	boss2move_common2
;---------------------------------------
;
;	移動④		r_no1 == word* 4
;
	b2_goup3:
		moveq	#-2,d0
		cmpi.w	#h_04,xposi_m(a0)
		bcs.s	?pass0
		move.w	#h_04,xposi_m(a0)
		clr.w	xspeed(a0)
		addq.w	#01,d0
	?pass0:
		cmpi.w	#v_04,yposi_m(a0)
		bgt.s	?pass1
		move.w	#v_04,yposi_m(a0)
		clr.w	yspeed(a0)
		addq.w	#01,d0
	?pass1:
		bne.s	?exit
		addq.b	#word,r_no1(a0)
		bclr.b	#cd_right,cddat(a0)
	?exit:
		bra.w	boss2move_common
;---------------------------------------
;
;	再びソニックを待つ。r_no1 == word* 5
;
	b2_wait1:
		tst.b	bomb_flag(a0)
		bne.s	?bomb_exit
		cmpi.w	#waitposi_H1,xposi(a1)	;プレイヤーポジション。
		blt.s	?exit
		cmpi.w	#waitposi_V1,yposi(a1)
		bgt.s	?exit
		move.b	#50,boss_time(a0)	;ウエイトタイマー。
	?bomb_exit:
;		jsr	actwkchk		;アフターバーナー
;		bne.s	?exit			;ワークの空きが無かった。
;		move.b	#yarare2_act,(a1)	;actno
;		move.w	xposi(a0),xposi(a1)
;		move.w	yposi(a0),yposi(a1)
;		addq.w	#07,yposi(a1)
;		subi.w	#34,xposi(a1)
		move.w	#$82,d0
		jsr	bgmset
		clr.b	bossstart
		bset.b	#cd_right,cddat(a0)	;右を向く。
		addq.b	#word,r_no1(a0)		;アクションを進める。
	?exit:
		bra.w	boss2move_common
;---------------------------------------
;
;	移動⑤	止まってる。r_no1 == word* 6
;
	b2_goup4:
		tst.b	bomb_flag(a0)
		bne.s	?bomb_exit
		subq.b	#01,boss_time(a0)
		bne.s	?exit
	?bomb_exit:
		clr.b	boss_time(a0)
		move.w	#$400,xspeed(a0)	;逃げのスピード。
		move.w	#-$040,yspeed(a0)	;　　　〃
		clr.b	bomb_flag(a0)		;爆発終わり
		addq.b	#word,r_no1(a0)		;アクションを進める。
	?exit:
		bra.w	boss2move_common
;---------------------------------------
;
;	移動⑥		r_no1 == word* 7
;
	b2_goup5:
		cmpi.w	#end_scr_limit,scralim_right	;リミッター設定。
		bcc.s	?jump
		addq.w	#2,scralim_right	;リミッターを先に進める。
		bra.s	?jump2
	?jump:
		tst.b	actflg(a0)		;画面内に居るか？
*		bpl.w	frameout		;出たから消しちゃえ！
		bpl.b	?frameout
	?jump2:
		bra.w	boss2move_common
	?frameout:
		jmp	frameout
;------------------------------------------------------------------------------
;
;	飛行船に乗っているＭｒ．エッグマンのアクション。
;

bossoyaji:
		movea.l	actwkadr(a0),a1	;本体のワークを探し出す。
		move.b	(a1),d0
		cmp.b	(a0),d0
		bne.s	?frameout
		moveq	#00,d0
		move.b	r_no1(a1),d0	;本体の状態。
		moveq	#01,d1		;デフォルとのマスタナンバー。

		tst.b	bomb_flag(a0)
		beq.s	?pass1
		moveq	#10,d1		;黒こげエッグマン。
		bra.s	?jump
	?pass1:
		tst.b	colino(a1)	;ダメージングの最中か？？
		bne.b	?pass2
		moveq	#05,d1		;びっくりエッグマン。
		bra.s	?jump
	?pass2:
		cmpi.b	#word*2,actwk+r_no0	;ソニックはダメージ中か？
		bcs.s	?jump
		moveq	#04,d1			;笑うエッグマン。
	?jump:
		move.b	d1,mstno(a0)	;マスタナンバーをセット。

		cmpi.b	#word*7,d0	;逃げている最中か？
		bne.b	?jump0
		move.b	#06,mstno(a0)	;マスタナンバーをセット。
		tst.b	actflg(a0)	;画面外まで逃げ切ったのか？
*		bpl.w	frameout	;逃げきった。
		bpl.b	?frameout
	?jump0:
		bra.b	parts_sub
	?frameout:
		jmp	frameout

;------------------------------------------------------------------------------
;
;	飛行船のバックファイア。
;

bossfire:
		move.b	#07,mstno(a0)	;デフォルト
		movea.l	actwkadr(a0),a1
		move.b	(a1),d0
		cmp.b	(a0),d0
		bne.s	?frameout
		cmpi.b	#word*7,r_no1(a1)	;逃げて居る最中か？
		bne.b	?jump
		move.b	#11,mstno(a0)
		tst.b	actflg(a0)	;逃げの処理。
		bpl.b	?frameout
		bra.s	?jump
	?pass:
		tst.w	xspeed(a1)	;横に移動しないときは、
		beq.b	?jump		;出さない。
		move.b	#08,mstno(a0)
	?jump:
		bra.s	parts_sub
	?frameout:
		jmp	frameout
;-------------------------------
;
;	飛行船とＭｒ．エッグマン・バックファイアを同調させる。
;

parts_sub:
		lea	boss1chg,a1	;Ｍｒ．エッグマンとバックファイアは
		jsr	patchg		;パターンチェンジをする。
		movea.l	actwkadr(a0),a1		;本体のポジションをもらう。
		move.w	xposi(a1),xposi(a0)	;
		move.w	yposi(a1),yposi(a0)	;
parts_sub2:
		move.b	cddat(a1),cddat(a0)	;
		moveq	#03,d0		;本体のステータスをもらう。
		and.b	cddat(a0),d0	;
		andi.b	#$fc,actflg(a0)	;
		or.b	d0,actflg(a0)	;
		jmp	actionsub
