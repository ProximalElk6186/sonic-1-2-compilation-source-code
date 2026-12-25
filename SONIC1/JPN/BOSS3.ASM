;%0
	list off
	include	equ.lib
	include macro.lib
	list on

	.PUBLIC	boss3,b3fire

	.XREF	boss1,boss1pat,bossbomb
	.XREF	speedset_m,speedset2
	.XREF	boss1chg,boss2pat
	.XREF	firepat,firechg,emycol_d
	.extern	frameout,patchg,sinset,random,scoreup,bgmset
	.extern	actionsub,atariridesub,actwkchk2,soundset,actwkchk
	.extern	burankoposiset,burankoposiset2,burankopat,ballpat
;ワークアサイン
xposi_m		equ	$30		;4:基本になるポジション。
actwkadr	equ	$34		;4:本体のワークのアドレス。
yposi_m		equ	$38		;4:	　　〃
boss3_time	equ	$3c		;2:汎用タイマー。
boss3_flag	equ	$3e		;1:ダメージングカウント用。
boss_direc	equ	$3f		;1:ＳＩＮムーブ用。
r_no2		equ	userflag	;1:
canon_cnt	equ	$34		;1:沸き上がる火の玉用のタイマー。

;$19f0,xposi(a1)	;ボス３出現位置。
;$0220,yposi(a1)	
x_stop_right	equ	$1910		;振動時の右端と
x_stop_left	equ	$1830		;　　　　左端のポジション。
x_width		equ	x_stop_right-x_stop_left
			;左右の振幅 224($e0)dots.
x_center	equ	(x_stop_left+x_stop_right)/2
			;左右の振幅の中心 $18a0
right_edge	equ	$1940		;火の球を消す位置。

go_up_hight	equ	72		;左右の端で上昇する高さ。(偶数の事！)
y_stop_upper	equ	$022c				;  上限
y_stop_lower	equ	y_stop_upper+go_up_hight	;  下限
up_G		equ	$0004		;振動時の上向きの加速度の大きさ。
down_V		equ	$0100		;　 〃　 下向きの速度の大きさ。
horizon_V	equ	$0200		;振動時の横向きの速度の大きさ。
edge_sp		equ	$0180		;端で上昇する速度。
canon_left	equ	$1878		;沸き上がり火の玉の左の限界。
canon_btm	equ	$02e8		;沸き上がり火の玉の下の限界。
b3_fall_limit	equ	$0270		;ボスが落ちる限界。
;	.GLOBALS	ON
;------------------------------------------------------------------------------
;
;	ＺＯＮＥ３（Ｍａｒｂｌｅ　Ｚｏｎｅ）ボスのアクション。
;
;

boss3:
		moveq	#0,d0		
		move.b	r_no0(a0),d0	
		move.w	?jt(pc,d0.w),d1	
		jmp	?jt(pc,d1.w)	
	?jt:							;r_no0 
		dc.w	boss3init-?jt	;boss3init   初期化	    00
		dc.w	boss3move-?jt	;boss3move   飛行船	    02
		dc.w	boss3oyaji-?jt	;boss3oyaji  エッグマン	    04
		dc.w	boss3fire-?jt	;boss3fire   バックファイア 06
		dc.w	boss3nozzle-?jt	;boss3nozzle ノズル	    08

;---------------------------------------
	boss3_tbl:	;r_no0 mstno sprpri
		dc.b	word*1,0,4	;飛行船
		dc.b	word*2,1,4	;エッグマン
		dc.b	word*3,7,4	;バックファイア
		dc.b	word*4,0,3	;ノズル	mstno はダミー。

;---------------------------------------
;
;	ボス３初期化。
;
boss3init:
		move.w	xposi(a0),xposi_m(a0)	;基本ポジションを
		move.w	yposi(a0),yposi_m(a0)	;セット。
		move.b	#$0f,colino(a0)		;
		move.b	#8,colicnt(a0)		;

		lea	boss3_tbl(pc),a2	;初期化データテーブル。
		movea.l	a0,a1		;
		moveq	#4-1,d1		;４つのパーツに分かれる。
		bra.s	?pass0		;
	?lp:
		jsr	actwkchk2		;以下?pass0まで、本体以外用。
		bne.s	?no_work_left		;ここで飛んだら少し困る。
		move.b	#boss3_act,actno(a1)	
		move.w	xposi(a0),xposi(a1)	;本体ポジションをコピー。
		move.w	yposi(a0),yposi(a1)	;
	?pass0:
		bclr.b	#cd_right,cddat(a0)	;左を向く。
		clr.b	r_no1(a1)		;ステータスをセット。
		move.b	(a2)+,r_no0(a1)		
		move.b	(a2)+,mstno(a1)		
		move.b	(a2)+,sprpri(a1)	
		move.l	#boss1pat,patbase(a1)	
		move.w	#$0400,sproffset(a1)	
		move.b	#af_scra,actflg(a1)	
		move.b	#$40/2,sprhsize(a1)	
		move.l	a0,actwkadr(a1)		;本体のワークのアドレス。
		dbra	d1,?lp
	?no_work_left:				;イニシアルの終了。
;---------------------------------------
;
;	ボス３のアクション。
;

boss3move:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	boss3_jt(pc,d0.w),d1
		jsr	boss3_jt(pc,d1.w)
		lea	boss1chg,a1	;パターンチェンジ。
		jsr	patchg		;
		moveq	#03,d0		;cddat のうちの左右のビットと
		and.b	cddat(a0),d0	;（ジャンプ／歩き）のビットを保持。
		andi.b	#$fc,actflg(a0)	;
		or.b	d0,actflg(a0)	;
		jmp	actionsub	;
	boss3_jt:			;		     r_no1(a0)
		dc.w	boss3_cutin-boss3_jt	;右端から出てくる。	00
		dc.w	boss3_swing-boss3_jt	;左右に振る。		02
		dc.w	boss3_bomb-boss3_jt	;爆発する。		04
		dc.w	boss3_fall-boss3_jt	;落ちる。		06
		dc.w	boss3_runaway-boss3_jt	;逃げる。		08
;-------------------------------
;
;	ボス３登場。
;	r_no1 == word*0

	boss3_cutin:
		move.b	boss_direc(a0),d0	;上下に小さくフワフワする。
		addq.b	#2,boss_direc(a0)	;
		jsr	sinset			;
		asr.w	#02,d0			;
		move.w	d0,yspeed(a0)		;縦スピードを設定。
		move.w	#-$100,xspeed(a0)	;横スピードを設定。
		bsr.w	speedset_m		;マスタポジションで移動。
		cmpi.w	#x_stop_right,xposi_m(a0)	;所定の位置まで
		bne.s	?pass0				;移動したか？
		addq.b	#word,r_no1(a0)		;アクションを進める。
		clr.b	r_no2(a0)		;次のアクション（振り子）用。
		clr.l	xspeed(a0)		;スピードをクリア。
	?pass0:
		jsr	random
		move.b	d0,canon_cnt(a0)	;飛び上がる火の玉発生用。
;-------------------------------
;
;	ボス３の共通部分。
;

	boss3move_common:
		move.w	yposi_m(a0),yposi(a0)	;表示用の処置。
		move.w	xposi_m(a0),xposi(a0)	;　　 〃
	boss3move_common2:
		cmpi.b	#word*2,r_no1(a0)	;爆発中か？
		bcc.s	?jump2
		tst.b	cddat(a0)		;ダメージを受けきったか？
		bmi.s	?die
		tst.b	colino(a0)		;ダメージを受けたか？
		bne.s	?jump2
		tst.b	boss3_flag(a0)		;ダメージング中か？
		bne.s	?jump
		move.b	#40,boss3_flag(a0)	;点滅時間の設定。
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
		subq.b	#1,boss3_flag(a0)
		bne.b	?jump2
		move.b	#$0f,colino(a0)		;コリジョン再開。
	?jump2:
		rts
	?die:		;やられちゃった。
		moveq	#1000/10,d0
		bsr.w	scoreup
		move.b	#word*2,r_no1(a0)	;爆発のモードへ。
		move.w	#60*3,boss3_time(a0)	;爆発時間の設定
		clr.w	xspeed(a0)
		rts

;-------------------------------
;
;	振り子の動き。
;	r_no1 == word*1
;
;	r_no2(a0) == word*0	右から左へ。
;		  == word*1	上昇する。
;		  == word*2	左から右へ。
;		  == word*3	上昇する。

	boss3_swing:
		moveq	#00,d0
		move.b	r_no2(a0),d0
		move.w	?jt(pc,d0.w),d0
		jsr	?jt(pc,d0.w)
		andi.b	#word*3,r_no2(a0)	;要らないかもしれない。
		bra	boss3move_common

	?jt:				;		word*??
		dc.w	swing-?jt	;右から左へ。	 00
		dc.w	go_up_edge-?jt	;上昇する。	 01
		dc.w	swing-?jt	;左から右へ。	 02
		dc.w	go_up_edge-?jt	;上昇する。	 03
;-----------------------
;	左右に振る
;	r_no2 == 00 & 02

	swing:
		tst.w	xspeed(a0)		;初回か？
		bne.s	?reguler
	;check_hight
		moveq	#$40,d0		;調整用スピード。（下向き）
		cmpi.w	#y_stop_upper,yposi_m(a0)
		beq.s	?set_speed
		bcs.s	?over
	;under
		neg.w	d0		;スピードは上向き。
	?over:
		move.w	d0,yspeed(a0)	;
		bra.w	speedset_m		;位置補正用の移動。
	?set_speed:
		move.w	#horizon_V,xspeed(a0)	;初めてのスピード設定。(右)
		move.w	#down_V,yspeed(a0)	;基本になる降下スピード。
		btst.b	#cd_right,cddat(a0)
		bne.s	?reguler
		neg.w	xspeed(a0)		;左向きスピード。

	?reguler:
		cmpi.b	#40-16,boss3_flag(a0)	;ダメージ中か？
		bcc.s	?damage			;ダメージ中。
		bsr.w	speedset_m		;アクションの移動。
		subi.w	#up_G,yspeed(a0)	;加速度をセット。
	?damage:
	;?pop_up_canon:
		subq.b	#01,canon_cnt(a0)	;ここで下の溶岩から
		bcc.s	?pass0			;火の玉を発生させる。
		jsr	actwkchk		;
		bne.s	?no_work_left		;
		move.b	#fire_act,actno(a1)	;
		move.w	#canon_btm,yposi(a1)	;
		jsr	random
		andi.l	#$0000ffff,d0
		divu	#$50,d0
		swap	d0
		addi.w	#canon_left,d0
		move.w	d0,xposi(a1)
		lsr.b	#07,d1		;get 00 or 01
		move.w	#$00ff,userflag(a1)	;
	?no_work_left:
		jsr	random
		andi.b	#$1f,d0
		addi.b	#$40,d0
		move.b	d0,canon_cnt(a0)	;次回発生用。
	?pass0:
		btst.b	#cd_right,cddat(a0)	;方向を判断。
		beq.s	?right_to_left

	;?left_to_right:
		cmpi.w	#x_stop_right,xposi_m(a0)	;右端に到達したのか。
		blt.s	?exit				;
		move.w	#x_stop_right,xposi_m(a0)	;
		bra.s	?mode_change

	?right_to_left:
		cmpi.w	#x_stop_left,xposi_m(a0)	;左端に到達したのか。
		bgt.s	?exit				;
		move.w	#x_stop_left,xposi_m(a0)	;
	?mode_change:
		clr.w	xspeed(a0)		;到達したので次のモードへ。
		move.w	#-edge_sp,yspeed(a0)	;
		cmpi.w	#y_stop_upper,yposi_m(a0)	;通りすぎたか？
		bcc.s	?pass1
		neg.w	yspeed(a0)
	?pass1:
		addq.b	#word,r_no2(a0)		;速度設定。
	?exit:
		rts

;-----------------------
;	上昇する
;	r_no2 == word* 01 & 03

	go_up_edge:
		bsr.w	speedset_m	
		move.w	yposi_m(a0),d0	
		subi.w	#y_stop_upper,d0	;上昇しきったか？
		bgt.s	?exit
	;?stay:
		move.w	#y_stop_upper,d0	;上昇しきった。
		tst.w	yspeed(a0)
		beq.s	?wait
		clr.w	yspeed(a0)			;静止する。
		move.w	#80,boss3_time(a0)		;静止する時間。
		bchg.b	#cd_right,cddat(a0)		;向きを反転。
	;shot_canon

		jsr	actwkchk		;火の玉を落とす。
		bne.s	?no_work_left		;
		move.w	xposi_m(a0),xposi(a1)	;
		move.w	yposi_m(a0),yposi(a1)	;
		addi.w	#$18,yposi(a1)		;
		move.b	#b3fire_act,(a1)	;actno
		move.b	#$01,userflag(a1)	;
	?no_work_left:

	?wait:
		subq.w	#01,boss3_time(a0)	;タイマー減算。
		bne.s	?exit
		add.b	#word,r_no2(a0)
	?exit:
		rts

;-------------------------------
;
;	ボス３爆発
;	r_no1 == word*2

boss3_bomb:
		subq.w	#1,boss3_time(a0)	;?die で設定してある。
		bmi.s	?jump
		bra.w	bossbomb		;in  boss1.asm
	?jump:
		bset.b	#cd_right,cddat(a0)	;右を向く。
		bclr.b	#cd_die,cddat(a0)
		clr.w	xspeed(a0)		;横移動停止。
		addq.b	#word,r_no1(a0)		;モードを進める。
		move.w	#-38,boss3_time(a0)	;落ちるタイマー。
		tst.b	bossflag
		bne.s	?end
		move.b	#1,bossflag	;なにかを伝える。
		clr.w	yspeed(a0)	;落下のため。
	?end:
		rts

;-------------------------------
;
;	ボス３落下
;	r_no1 == word*3

boss3_fall:
		addq.w	#01,boss3_time(a0)
		beq.s	?turn		
		bpl.s	?rise_up	
	?falling:
		cmpi.w	#b3_fall_limit,yposi_m(a0)	;落ちる限界か？
		bcc.s	?turn				
		addi.w	#$18,yspeed(a0)		;加速しながら落ちる。
		bra.s	?exit
	?turn:
		clr.w	yspeed(a0)	
		clr.w	boss3_time(a0)	
		bra.s	?exit
	?rise_up:
		cmpi.w	#48,boss3_time(a0)	;上昇終わりか？
		bcs.s	?go_up			;上昇中
		beq.s	?fire			;アフタバーナー点火
		cmpi.w	#56,boss3_time(a0)
		bcs.s	?exit
		addq.b	#word,r_no1(a0)		;モードを進める。
		bra.s	?exit
	?go_up:
		subi.w	#$08,yspeed(a0)		;加速しながら上がる。
		bra.s	?exit
	?fire:
		clr.w	yspeed(a0)		;上昇終了。
;		jsr	actwkchk		;アフターバーナー
;		bne.s	?exit			;ワークの空きが無かった。
;		move.b	#yarare2_act,actno(a1)	;アクションをセット。
;		move.w	xposi(a0),xposi(a1)
;		move.w	yposi(a0),yposi(a1)
;		addq.w	#07,yposi(a1)
;		subi.w	#34,xposi(a1)
		move.w	#$83,d0		;BGM No.
		jsr	bgmset		;
	?exit:
		bsr.w	speedset_m		;移動
		bra.w	boss3move_common

;-------------------------------
;
;	ボス３逃避行
;	r_no1 == word*4

boss3_runaway:
		move.w	#$500,xspeed(a0)	;逃げのスピード。
		move.w	#-$040,yspeed(a0)	;　　　〃
		cmpi.w	#$1960,scralim_right	;リミッター設定。
		bcc.s	?jump
		addq.w	#2,scralim_right	;リミッターの方を先に進める。
		bra.s	?jump2
	?jump:
		tst.b	actflg(a0)		;画面内に居るか？
*		bpl.w	frameout		;出たから消しちゃえ！
		bpl.b	?frameout
	?jump2:
		bsr.w	speedset_m		;移動
		bra.w	boss3move_common
	?frameout:
		jmp	frameout

;------------------------------------------------------------------------------
;
;	飛行船に乗っているＭｒ．エッグマンのアクション。
;

boss3oyaji:
		moveq	#00,d0
		moveq	#01,d1		;マスタナンバー。
		movea.l	actwkadr(a0),a1	;本体のワークを探し出す。
		move.b	r_no1(a1),d0	;本体の状態。

		subq.w	#word*1,d0	;移動中か？
		bne.s	?pass0
		btst.b	#01,r_no2(a1)	;端で上昇中か？
		beq.s	?pass1		;
		tst.w	yspeed(a1)	;しかも最上位点で待っているのか？
		bne.s	?pass1
		moveq	#04,d1		;笑うエッグマン。
		bra.s	?jump
	?pass0:
		subq.b	#word*(2-1),d0	;爆発中か？
		bmi.s	?pass1
		moveq	#10,d1		;黒こげエッグマン。
		bra.s	?jump
	?pass1:
		tst.b	colino(a1)	;ダメージングの最中か？？
		bne.s	?pass2
		moveq	#05,d1		;びっくりエッグマン。
		bra.s	?jump
	?pass2:
		cmpi.b	#word*2,actwk+r_no0	;ソニックはダメージ中か？
		bcs.s	?jump
		moveq	#04,d1			;笑うエッグマン。
	?jump:
		move.b	d1,mstno(a0)	;マスタナンバーをセット。

		subq.b	#word*(4-2),d0	;逃げている最中か？
		bne.b	?jump0
		move.b	#06,mstno(a0)	;マスタナンバーをセット。
		tst.b	actflg(a0)	;画面外まで逃げ切ったのか？
*		bpl.w	frameout	;逃げきった。
		bpl.b	?frameout
	?jump0:
		bra.s	boss3sub
	?frameout:
		jmp	frameout

;------------------------------------------------------------------------------
;
;	飛行船のバックファイア。
;

boss3fire:
		move.b	#7,mstno(a0)		;デフォルト
		movea.l	actwkadr(a0),a1
		cmpi.b	#word*4,r_no1(a1)	;逃げて居る最中か？
		blt.b	?jump0
		move.b	#11,mstno(a0)
		tst.b	actflg(a0)	;逃げの処理。
*		bpl.w	frameout	;　　〃
		bpl.b	?frameout
		bra.s	?jump
	?jump0:
		tst.w	xspeed(a1)	;横に移動しないときは、
		beq.b	?jump		;出さない。
		move.b	#08,mstno(a0)
	?jump:
		bra.s	boss3sub
	?frameout:
		jmp	frameout
;-------------------------------
;
;	飛行船とＭｒ．エッグマン・ノズルを同調させる。
;

boss3sub:
		lea	boss1chg,a1	;Ｍｒ．エッグマンとバックファイアは
		jsr	patchg		;パターンチェンジをする。
boss3sub2:
		movea.l	actwkadr(a0),a1		;本体のポジションをもらう。
		move.w	xposi(a1),xposi(a0)	;
		move.w	yposi(a1),yposi(a0)	;
		move.b	cddat(a1),cddat(a0)	;
		moveq	#03,d0		;本体のステータスをもらう。
		and.b	cddat(a0),d0	;
		andi.b	#$fc,actflg(a0)	;
		or.b	d0,actflg(a0)	;
		jmp	actionsub
;-------------------------------
;
;	飛行船のノズル。
;

boss3nozzle:
		movea.l	actwkadr(a0),a1
		cmpi.b	#word*4,r_no1(a1)	;逃げて居る最中か？
		bne.b	?jump0
		tst.b	actflg(a0)	;逃げの処理。
*		bpl.w	frameout	;　　〃
		bpl.b	?frameout
	?jump0:
		move.l	#boss2pat,patbase(a0)	;スプライト表示用。
		move.w	#$246c,sproffset(a0)	;
		move.b	#04,patno(a0)		;
		bra.s	boss3sub2
	?frameout:
		jmp	frameout

;------------------------------------------------------------------------------
;%0
;	ＺＯＮＥ３（Ｍａｒｂｌｅ　Ｚｏｎｅ）ボスの落とす火の玉。
;
;

b3fire:
		moveq	#0,d0		
		move.b	r_no0(a0),d0	
		move.w	?jt(pc,d0.w),d0	
		jsr	?jt(pc,d0.w)	
		jmp	actionsub	
	?jt:					;		r_no0
		dc.w	b3fireinit-?jt		;初期設定。	 0
		dc.w	b3fire_mother-?jt	;走る炎。	 2
		dc.w	b3fire_child-?jt	;燃え移る炎。	 4
		dc.w	b3fire_erase-?jt	;消滅		 5
;-------------------------------
	b3fireinit:	;発生
		move.b	#8,sprvs(a0)		;ステータスセット。
		move.b	#8,sprhs(a0)		;
		move.l	#firepat,patbase(a0)	;パターンベースアドレス	。
		move.w	#$0345,sproffset(a0)	;
		move.b	#af_scra,actflg(a0)	;
		move.b	#05,sprpri(a0)		;
		move.w	yposi(a0),yposi_m(a0)	;恐らく要らない。
		move.b	#$10/2,sprhsize(a0)	;横のサイズ。
		
		addq.b	#word,r_no0(a0)	;for r_no0 of mother
		tst.b	userflag(a0)
		bne.s	?mother
	;?child:
		move.b	#$8b,colino(a0)		;
		addq.b	#word,r_no0(a0)	;for r_no0 of child
		bra.w	b3fire_child
	?mother:
		move.b	#30,userflag+1(a0)	;ちろちろ用。
		move.w	#$ae,d0		;シュボッ。
		jsr	soundset	;
;-------------------------------
;		走る炎
;
	b3fire_mother:
		moveq	#0,d0		
		move.b	r_no1(a0),d0	
		move.w	?jt(pc,d0.w),d0	
		jsr	?jt(pc,d0.w)	
		jsr	speedset2	;加速度に影響されない移動。
		lea	firechg,a1		;パターンチェンジ。
		jsr	patchg			;
	?fire_frame_out_check:		;フレームアウトのチェック。
		cmpi.w	#canon_btm,yposi(a0)
*		bhi.w	frameout	;
		bhi.b	?frameout
		rts
	?frameout:
		jmp	frameout

	?jt:	; b3f == "boss 3 fire".
		dc.w	b3f_fall-?jt	;0	落ちる。
		dc.w	b3f_dupe-?jt	;1	左右に分かれる。
		dc.w	b3f_walk-?jt	;2	子を生みながら走る。
		dc.w	b3f_gone-?jt	;3	再び落ちる。そして消える

;-----------------------
;	落ちる。
;	r_no1 == 0

	b3f_fall:
		bset.b	#cd_up,cddat(a0)	;上向きだ！！
		subq.b	#01,userflag+1(a0)
		bpl.s	?exit
		move.b	#$8b,colino(a0)		;コリジョン発生。
		clr.b	userflag(a0)
		addi.w	#$0018,yspeed(a0)	;加速だ！！
		bclr.b	#cd_down,cddat(a0)	;下向きだ！！
		bsr.w	emycol_d	;地面とのコリジョンだ
		tst.w	d1		;
		bpl.b	?exit		;
		addq.b	#word,r_no1(a0)	;モードチェンジ。
	?exit:
		rts

;-----------------------
;	左右に分かれる。
;	r_no1 == 1

	b3f_dupe:
		subq.w	#02,yposi(a0)
		bset.b	#07,sproffset(a0)	;プライオリティを上げる。
		move.w	#$00a0,xspeed(a0)	;横の移動速度	＋
		clr.w	yspeed(a0)		;
		move.w	xposi(a0),xposi_m(a0)	;基本位置を保持。
		move.w	yposi(a0),yposi_m(a0)	;
		move.b	#03,userflag+1(a0)	;３回落ちる。
		jsr	actwkchk2		;分身を発生させる。
		bne.s	?exit			;
		lea	(a1),a3		;distination
		lea	(a0),a2		;source
		moveq	#04-1,d0
	?lp:
		move.l	(a2)+,(a3)+	;ステータスを
		move.l	(a2)+,(a3)+	;そっくり
		move.l	(a2)+,(a3)+	;コピーする。
		move.l	(a2)+,(a3)+	;
		dbra	d0,?lp
		neg.w	xspeed(a1)		;横の移動速度	－
		addq.b	#word,r_no1(a1)		;分身もモードチェンジ。
	?exit:
		addq.b	#word,r_no1(a0)		;モードチェンジ。
		rts

;-----------------------
;	子どもを作る。
;
	make_child:
		jsr	actwkchk2		;火の玉を残す。
		bne.s	?exit			;
		move.w	xposi(a0),xposi(a1)	;
		move.w	yposi(a0),yposi(a1)	;
		move.b	#b3fire_act,(a1)	;actno
		move.w	#103,userflag(a1)	;上位$00　下位$34
	?exit:
		rts

;-----------------------
;	子を生みながら走る。
;	r_no1 == 2
	b3f_walk:
		bsr.w	emycol_d	;地面とのコリジョンだ
		tst.w	d1		;
		bpl.s	?gone		;ブロックの上から落ちた。
	;?on_the_block:
		move.w	xposi(a0),d0	;画面外に出たかを判断。
		cmpi.w	#right_edge,d0	
		bgt.s	?erase		

		move.w	xposi_m(a0),d1	
		cmp.w	d0,d1		;基本ポジションと現在のポジションを比較
		beq.s	?exit		;して、違っていて、かつ
		andi.w	#$0010,d0	;16ドットの倍数ならば落とす。
		andi.w	#$0010,d1	
		cmp.w	d0,d1		;
		beq.s	?exit
		bsr.s	make_child
		move.w	xposi(a0),xposi_m+2(a0)	;最落下用。
	?exit:
		move.w	xposi(a0),xposi_m(a0)	;
		rts
	?gone:
		addq.b	#word,r_no1(a0)		;モードチェンジ。
		rts
	?erase:
		addq.b	#word,r_no0(a0)		;こいつは子供と同じになる。
		rts
;-----------------------
;	再び落ちる。そして消える
;	r_no1 == 3
	b3f_gone:
		bclr.b	#cd_down,cddat(a0)	;下向きだ！！
		addi.w	#$0024,yspeed(a0)	;加速だ！！
		move.w	xposi(a0),d0
		sub.w	xposi_m+2(a0),d0
		bpl.s	?pass0
		neg.w	d0
	?pass0:
		cmpi.w	#$12,d0
		bne.s	?pass1
		bclr.b	#07,sproffset(a0)	;プライオリティを戻す。
	?pass1:
		bsr.w	emycol_d		;コリジョンだ
		tst.w	d1			;
		bpl.b	?jump			;
		subq.b	#01,userflag+1(a0)	;もう何回落ちたかな？
		beq.s	?end			;
		clr.w	yspeed(a0)		;縦には動かさない。
		move.w	xposi_m+2(a0),xposi(a0)	;
		move.w	yposi_m(a0),yposi(a0)	;
		bset.b	#07,sproffset(a0)	;プライオリティを上げる。
		subq.b	#word,r_no1(a0)		;もう一度落ちろ！
	?jump:
		rts
	?end:
		jmp	frameout

;-----------------------
;	子のアクション。
;	r_no0 == 4
b3fire_child:
		bset.b	#07,sproffset(a0)	;プライオリティを上げる。
		subq.b	#01,userflag+1(a0)
		bne.s	?exit
		move.b	#1,mstno(a0)		;燃えつきの後 r_no0+=2
		subq.w	#04,yposi(a0)		;位置の調整。
		clr.b	colino(a0)		;コリジョンを無くす。
	?exit:
		lea	firechg,a1		;パターンチェンジ。
		jmp	patchg			;

b3fire_erase:	;消滅。
		jmp	frameout

