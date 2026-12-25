	list off
	include	equ.lib
	include macro.lib
	list on

	.PUBLIC	boss5,b5blk
	.XREF	boss1pat,boss1chg,speedset,speedset_m,boss2pat,bossbomb
	.extern	frameout,patchg,sinset,random,actionsub2,speedset2,bgmset
	.extern	actionsub,atariridesub,actwkchk2,soundset,actwkchk,scoreup


xposi_m		equ	$30		;4:
yposi_m		equ	$38		;4:
actwkadr	equ	$34		;4:本体のワークのアドレス。
boss_blk	equ	$34		;2:どのブロックの上にいるのか。
b5blkadr	equ	$36		;2:壊れるブロックのアドレスの下位。
boss_time	equ	$3c		;1:
attack_flag	equ	$3d		;1:連続攻撃を避けるため。本体専用。
boss_flag	equ	$3e		;1:
boss_angle	equ	$3f		;1:
needle_offset	equ	$3c		;2;針専用。本体からのＹオフセット。

screen_l	equ	$2c00		;スクロールのリミット。
xstop_l		equ	screen_l+$08	:移動の左端の限界。
xstop_r		equ	xstop_l+8*(40-1-1)	;右端の限界。
floor_hight	equ	$0572	;床の高さ。
end_scr_limit	equ	$2d40	;最終的なスクロールのリミット。
yp_top		equ	floor_hight-8*19	;高さのマックス

horizon_V	equ	$0140	:通常の横スピード。
rise_V		equ	$0800	:上昇するスピード。
fall_V		equ	$0180	:降下するスピード。

;	.GLOBALS	ON

;------------------------------------------------------------------------------
;
;	ＺＯＮＥ５（ＳＰＲＩＮＧ　ＹＡＲＤ）用　ボスのアクション。
;

boss5:
		moveq	#0,d0		
		move.b	r_no0(a0),d0	
		move.w	?jt(pc,d0.w),d1	
		jmp	?jt(pc,d1.w)	
	?jt:							;r_no0 
		dc.w	boss5init-?jt	;boss5init   初期化	    00
		dc.w	boss5move-?jt	;boss5move   飛行船	    02
		dc.w	bossoyaji-?jt	;bossoyaji  エッグマン	    04
		dc.w	bossfire-?jt	;bossfire   バックファイア 06
		dc.w	bossneedle-?jt	;bossneedle 針　	    08
;---------------------------------------
	boss5_tbl:	;r_no0 mstno sprpri
		dc.b	word*1,0,5	;飛行船
		dc.b	word*2,1,5	;エッグマン
		dc.b	word*3,7,5	;バックファイア
		dc.b	word*4,0,5	;針 mstno はダミー。
;---------------------------------------
;
;	ボス５初期化。
;
boss5init:
		move.w	#screen_l+8*54,xposi(a0)	;出現位置。
		move.w	#yp_top,yposi(a0)		;
		
		move.w	xposi(a0),xposi_m(a0)	;基本ポジションを
		move.w	yposi(a0),yposi_m(a0)	;セット。
		move.b	#$0f,colino(a0)		;
		move.b	#08,colicnt(a0)		;ＨＰ

		lea	boss5_tbl(pc),a2	;初期化データテーブル。
		movea.l	a0,a1		;
		moveq	#4-1,d1		;４つのパーツに分かれる。
		bra.s	?pass0		;
	?lp:
		jsr	actwkchk2		;以下?pass0まで、本体以外用。
		bne.s	?no_work_left		;ここで飛んだら少し困る。
		move.b	#boss5_act,(a1)		;actno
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
;	ボス５のアクション。
;

boss5move:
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
	?jt:			;				     r_no1(a0)
		dc.w	boss5_cutin-?jt		;右端から出てくる。	00
		dc.w	boss5_swing-?jt		;左右に振る。		02
		dc.w	boss5_attack-?jt	;攻撃する。		04
		dc.w	boss5_bomb-?jt		;爆発する。		06
		dc.w	boss5_fall-?jt		;落ちる。		08
		dc.w	boss5_runaway-?jt	;逃げる。		0a

;-------------------------------
;
;	ボス５登場。
;	r_no1 == word*0

	boss5_cutin:
		move.w	#-$100,xspeed(a0)	;横スピードを設定。
		cmpi.w	#xstop_r,xposi_m(a0)	;所定の位置まで
		bcc.s	?pass0			;移動したか？
		addq.b	#word,r_no1(a0)		;アクションを進める。
	?pass0:

;-------------------------------
;
;	ボス５の共通部分。
;

	boss5move_common:
		move.b	boss_angle(a0),d0	;上下に小さくフワフワする。
		addq.b	#2,boss_angle(a0)	;
		jsr	sinset			;
		asr.w	#02,d0			;
		move.w	d0,yspeed(a0)		;縦スピードを設定。
	boss5move_common2:
		bsr.w	speedset_m		;マスタポジションで移動。
		move.w	yposi_m(a0),yposi(a0)	;表示用の処置。
		move.w	xposi_m(a0),xposi(a0)	;　　 〃
	boss5move_common3:
		move.w	xposi(a0),d0
		subi.w	#screen_l,d0
		lsr.w	#05,d0			;床の上のどの部分にいるのか？
		move.b	d0,boss_blk(a0)		;ここにいる。

		cmpi.b	#word*3,r_no1(a0)	;爆発中か？
		bcc.s	?jump2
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
	?die:		;やられちゃった。
		moveq	#1000/10,d0
		bsr.w	scoreup
		move.b	#word*3,r_no1(a0)	;爆発のモードへ。
		move.w	#60*3,boss_time(a0)	;爆発時間の設定
		clr.w	xspeed(a0)
		rts
;-------------------------------
;
;	ボス５左右に移動。
;	r_no1 == word*1

	boss5_swing:
		move.w	xposi_m(a0),d0		;横位置を得る。
		move.w	#horizon_V,xspeed(a0)	;左から右へ。
		btst.b	#cd_right,cddat(a0)	;どちらを向いているか？
		bne.s	?right
	;?left:
		neg.w	xspeed(a0)	;右から左へ。
		cmpi.w	#xstop_l,d0	;左端に来たかな？
		bgt.s	?common		;まだ。
		bra.s	?dir_change	;方向転換。
	?right:
		cmpi.w	#xstop_r,d0	;右端へ着いたか？
		blt.s	?common		;まだ。
	?dir_change:
		bchg.b	#cd_right,cddat(a0)	;方向を転換。
		clr.b	attack_flag(a0)		;攻撃していいよ。

	?common:
		subi.w	#screen_l+$10,d0		;攻撃位置にいるのか。
		andi.w	#$1f,d0			;
		subi.w	#$1f,d0			;
		bpl.s	?plus			;中心±１で攻撃
		neg.w	d0			;だからちょっとずれる。
	?plus:					;
		subq.w	#01,d0			;
		bgt.s	?exit
		tst.b	attack_flag(a0)		;
		bne.s	?exit			;攻撃したばっかりなのでダメ。
		move.w	xposi+actwk,d1		;ソニックの位置を得る。
		subi.w	#screen_l,d1
		asr.w	#05,d1			;1/32ブロックのナンバー。
		cmp.b	boss_blk(a0),d1		;同じブロックにいるのか？
		bne.s	?exit			;いないっぴょーん。
	?attack:
		moveq	#00,d0		;うまくいかなかったら消す。
		move.b	boss_blk(a0),d0	;
		asl.w	#05,d0		;
		addi.w	#screen_l+$10,d0	;
		move.w	d0,xposi_m(a0)	;
		
		bsr	break_block		;壊すブロックのアドレス。
		addq.b	#word,r_no1(a0)		;アクションを進める。
		clr.w	userflag(a0)		;r_no2相当。
		clr.w	xspeed(a0)		;横移動は無くなる。
	?exit:
		bra.w	boss5move_common

;-------------------------------
;
;	ボス５攻撃。
;	r_no1 == word*2

	boss5_attack:
		moveq	#00,d0
		move.b	userflag(a0),d0
		move.w	?jt(pc,d0.w),d0
		jmp	?jt(pc,d0.w)
	?jt:
		dc.w	atk_fall-?jt	;落ちる
		dc.w	atk_wait-?jt	;待つ
		dc.w	atk_rise-?jt	;上がる
		dc.w	atk_drop-?jt	;落とす
;-----------------------
;
;	ソニックめがけて落ちる。userflag == word*0
;
	atk_fall:
		move.w	#fall_V,yspeed(a0)	;降下スピードをセット。
		move.w	yposi_m(a0),d0		;高さを確認する。
		cmpi.w	#floor_hight-$1c,d0	;
		bcs.s	?exit			;
		move.w	#floor_hight-$1c,yposi_m(a0)	;
	;?falled:
		clr.w	boss_time(a0)
		moveq	#-1,d0
		move.w	b5blkadr(a0),d0
		beq.s	?no_break
		movea.l	d0,a1			;壊れるブロックのアドレス。
		move.b	#-1,userflag+1(a1)	;まず、ついてこい。
		move.b	#-1,userflag+1(a0)	;まず、ついてこい。
		move.l	a0,actwkadr(a1)		;ボスのアドレス。
		move.w	#50,boss_time(a0)	;振動する時間。
	?no_break:
		clr.w	yspeed(a0)		;もう落ちたら困る。
		addq.b	#word,userflag(a0)	;モードを進める。
	?exit:
		bra.w	boss5move_common2

;-----------------------
;
;	落ちたところで揺れる。userflag == word*1
;
	atk_wait:
		subq.w	#01,boss_time(a0)
		bpl.s	?reguler
	?end:
		addq.b	#word,userflag(a0)	;モードを進める。
		move.w	#-rise_V,yspeed(a0)	;次のアクションの初期速度。
		tst.w	b5blkadr(a0)	;ブロックを持っていなければ
		bne.s	?no_blk		;ゆっくり上がる。
		asr.w	yspeed(a0)	;
	?no_blk:
		moveq	#00,d0				;もう振動しない。
		bra.s	?pass

	?reguler:
		moveq	#00,d0
		cmpi.w	#30,boss_time(a0)	;
		bgt.s	?pass
		moveq	#02,d0			;横の振幅。
		btst.b	#01,boss_time+1(a0)	;振動の方向。
		beq.s	?pass
		neg.w	d0
	?pass:
		add.w	yposi_m(a0),d0		
		move.w	d0,yposi(a0)		
		move.w	xposi_m(a0),xposi(a0)	
	?exit:
		bra.w	boss5move_common3

;-----------------------
;
;	元の高さに戻る。userflag == word*2
;
	atk_rise:
		move.w	#yp_top,d0		;元の高さを取り出す。
		tst.w	b5blkadr(a0)	;ブロックがある場合と無い場合では
		beq.s	?pass0		;高さの限界が違う。
		subi.w	#$18,d0		;
	?pass0:
		cmp.w	yposi_m(a0),d0
		blt.s	?reguler
	?rised_up:
		move.w	#08,boss_time(a0)	;ブロックがない場合の待ち時間
		tst.w	b5blkadr(a0)
		beq.s	?no_block
		move.w	#45,boss_time(a0)	;ブロックがある場合の待ち時間
	?no_block:
		addq.b	#word,userflag(a0)	;アクションを進める。
		clr.w	yspeed(a0)		;もう上昇しない。
		bra.s	?exit
	?reguler:
		cmpi.w	#-$0040,yspeed(a0)	
		bge.s	?exit			
		addi.w	#$0c,yspeed(a0)		
	?exit:
		bra.w	boss5move_common2
;-----------------------
;
;	ブロックを振り落とす。userflag == word*3
;
	atk_drop:
		subq.w	#01,boss_time(a0)
		bgt.s	?reguler
		bmi.s	?wait
	;?break_block:
		moveq	#-1,d0
		move.w	b5blkadr(a0),d0
		beq.s	?no_block
		movea.l	d0,a1			;ブロックのアドレス。
		move.b	#10,userflag+1(a1)	;分裂のスイッチ。
	?no_block:
		clr.w	b5blkadr(a0)		;攻撃はおわった。
		bra.s	?reguler
	?wait:
		cmpi.w	#-30,boss_time(a0)
		bne.s	?reguler
		clr.b	userflag+1(a0)	;ブロック持ってないぞー。
		subq.b	#word,r_no1(a0)		;アクションを戻す。
		move.b	#-1,attack_flag(a0)	;攻撃したよ。
		bra.s	?exit
	?reguler:
		moveq	#01,d0			
		tst.w	b5blkadr(a0)		
		beq.s	?00
		moveq	#02,d0
	?00:
		cmpi.w	#yp_top,yposi_m(a0)	;基本の高さに戻す。
		beq.s	?y_ok			
		blt.s	?y_add			
		neg.w	d0			
	?y_add:					
		tst.w	b5blkadr(a0)		
		add.w	d0,yposi_m(a0)		
	?y_ok:
		moveq	#00,d0			;初期化。
		tst.w	b5blkadr(a0)
		beq.s	?pass
		moveq	#02,d0			;縦の振幅。
		btst.b	#00,boss_time+1(a0)
		beq.s	?pass
		neg.w	d0
	?pass:
		add.w	yposi_m(a0),d0		
		move.w	d0,yposi(a0)		
		move.w	xposi_m(a0),xposi(a0)	
	?exit:
		bra.w	boss5move_common3
		
;-------------------------------
;
;	ブロックをぶっこわす。
;
break_block:
		clr.w	b5blkadr(a0)
		lea	actwk01,a1	;start address.
		moveq	#63-1,d0	;numbers of buffers.
		moveq	#b5blk_act,d1	;action number.
		move.b	boss_blk(a0),d2	;block number.
	?lp:
		cmp.b	(a1),d1		;actno
		bne.s	?next
		cmp.b	userflag(a1),d2
		bne.s	?next
		move.w	a1,b5blkadr(a0)	;これが目的。
		bra.s	?jump
	?next:
		lea	actwide(a1),a1
		dbra	d0,?lp
	?jump:
		rts
;-------------------------------
;
;	ボス５爆発
;	r_no1 == word*3

boss5_bomb:
		subq.w	#1,boss_time(a0)	;?die で設定してある。
		bmi.s	?jump
		bra.w	bossbomb		;in  boss1.asm
	?jump:
		addq.b	#word,r_no1(a0)		;モードを進める。
		clr.w	yspeed(a0)		;落下のため。
		bset.b	#cd_right,cddat(a0)	;右を向く。
		bclr.b	#cd_die,cddat(a0)
		clr.w	xspeed(a0)		;横移動停止。
		move.w	#-1,boss_time(a0)	;落ちるタイマー。
		tst.b	bossflag
		bne.s	?end
		move.b	#1,bossflag		;なにかを伝える。
	?end:
		bra.w	boss5move_common3
;-------------------------------
;
;	ボス５落下
;	r_no1 == word*4

boss5_fall:
		addq.w	#01,boss_time(a0)
		beq.s	?turn		
		bpl.s	?rise_up	
	?falling:
		addi.w	#$18,yspeed(a0)		;加速しながら落ちる。
		bra.s	?exit
	?turn:
		clr.w	yspeed(a0)	
		bra.s	?exit
	?rise_up:
		cmpi.w	#32,boss_time(a0)	;上昇終わりか？
		bcs.s	?go_up			;上昇中
		beq.s	?fire			;アフタバーナー点火
		cmpi.w	#42,boss_time(a0)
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
;		move.b	#yarare2_act,(a1)	;actno
;		move.w	xposi(a0),xposi(a1)
;		move.w	yposi(a0),yposi(a1)
;		addq.w	#07,yposi(a1)
;		subi.w	#34,xposi(a1)
		move.w	#$85,d0		;BGM No.
		jsr	bgmset		;
	?exit:
		bra.w	boss5move_common2

;-------------------------------
;
;	ボス５逃避行
;	r_no1 == word*5

boss5_runaway:
		move.w	#$400,xspeed(a0)	;逃げのスピード。
		move.w	#-$040,yspeed(a0)	;　　　〃
		cmpi.w	#end_scr_limit,scralim_right	;リミッター設定。
		bcc.s	?jump
		addq.w	#2,scralim_right	;リミッターを先に進める。
		bra.s	?jump2
	?jump:
		tst.b	actflg(a0)		;画面内に居るか？
		bpl.b	?frameout		;出たから消しちゃえ！
	?jump2:
		bsr.w	speedset_m		;移動
		bra.w	boss5move_common
	?frameout:
		jmp	frameout

;------------------------------------------------------------------------------
;
;	飛行船に乗っているＭｒ．エッグマンのアクション。
;

bossoyaji:
		moveq	#01,d1		;デフォルトのマスタナンバー。
		movea.l	actwkadr(a0),a1	;本体のワークを探し出す。
		moveq	#00,d0
		move.b	r_no1(a1),d0	;本体の状態。
		move.w	?jt(pc,d0.w),d0
		jsr	?jt(pc,d0.w)
		move.b	d1,mstno(a0)	;マスタナンバーをセット。

		move.b	(a0),d0
		cmp.b	(a1),d0		;画面外まで逃げ切ったのか？
		bne.b	?frameout
		bra.b	parts_sub
	?frameout:
		jmp	frameout
	?jt:
		dc.w	?cutin-?jt	;右端から出てくる。	00
		dc.w	?swing-?jt	;左右に振る。		02
		dc.w	?attack-?jt	;攻撃する。		04
		dc.w	?bomb-?jt	;爆発する。		06
		dc.w	?fall-?jt	;落ちる。		08
		dc.w	?runaway-?jt	;逃げる。		0a
	?bomb:	;爆発中
	?fall:	;落ちる
		moveq	#10,d1		;黒こげエッグマン。
		rts
	?runaway:
		moveq	#06,d1		;汗かきエッグマン。
		rts
	?attack:
		moveq	#00,d0
		move.b	userflag(a1),d0
		move.w	?a_jt(pc,d0.w),d0
		jmp	?a_jt(pc,d0.w)
	?a_jt:
		dc.w	?atk_fall-?a_jt	;落ちる
		dc.w	?atk_wait-?a_jt	;待つ
		dc.w	?atk_rise-?a_jt	;上がる
		dc.w	?atk_drop-?a_jt	;落とす
	?atk_fall:	;落ちる
	?atk_rise:	;上がる
	?atk_drop:	;落とす
		bra.s	?reguler
	?atk_wait:	;待つ
		moveq	#06,d1		;汗かきエッグマン。
;		bra.s	?reguler
	?reguler:
	?cutin:
	?swing:
		tst.b	colino(a1)	;ダメージングの最中か？？
		bne.s	?pass2
		moveq	#05,d1		;びっくりエッグマン。
		rts
	?pass2:
		cmpi.b	#word*2,actwk+r_no0	;ソニックはダメージ中か？
		bcs.s	?jump
		moveq	#04,d1		;笑うエッグマン。
	?jump:
		rts

;------------------------------------------------------------------------------
;
;	飛行船のバックファイア。
;

bossfire:
		move.b	#7,mstno(a0)
		movea.l	actwkadr(a0),a1
		cmpi.b	#word*5,r_no1(a1)	;逃げて居る最中か？
		bne.b	?jump0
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
		bra.s	parts_sub
	?frameout:
		jmp	frameout
;-------------------------------
;
;	飛行船とＭｒ．エッグマン・針を同調させる。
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
;-------------------------------
;
;	飛行船の針。
;	攻撃時の本体	r_no1 == word * 2
;	降下中	userflag == word * 0
;	待機中			   1
;	上昇中			   2
;	振動中			   3

bossneedle:
		move.l	#boss2pat,patbase(a0)	;スプライト表示用。
		move.w	#$246c,sproffset(a0)	;
		move.b	#05,patno(a0)		;針。
		movea.l	actwkadr(a0),a1		;本体の状態。
		cmpi.b	#word*5,r_no1(a1)	;逃げて居る最中か？
		bne.b	?jump0
		tst.b	actflg(a0)	;逃げの処理。
		bpl.b	?frameout	;　　〃
	?jump0:
		move.w	xposi(a1),xposi(a0)	;
		move.w	yposi(a1),yposi(a0)	;

		move.w	needle_offset(a0),d0	;本体からのオフセット。
		cmpi.b	#word*2,r_no1(a1)	;攻撃中か？
		bne.s	?go_up2
	?attack:
		cmpi.b	#word*3,userflag(a1)	;振動中か？
		beq.s	?go_up			;振動中。

		tst.b	userflag(a1)		;降下中か？
		bne.s	?in_out_common		;ちがう。
	?fall:					;降下中。
		cmpi.w	#$25*4,d0		;出きったか？
		bge.s	?in_out_common
		addq.w	#07,d0			;まだ出す。
		bra.s	?in_out_common
	?go_up:
		tst.w	boss_time(a1)
		bpl.s	?in_out_common
	?go_up2:
		tst.w	d0			;引っ込みきったか？
		ble.s	?in_out_common		;
		subq.w	#05,d0			;まだ引き込む
	?in_out_common:
		move.w	d0,needle_offset(a0)	;新オフセット。
		asr.w	#02,d0
		add.w	d0,yposi(a0)		;突き出し位置。
	?pass0:
		move.b	#$10/2,sprhsize(a0)	;
		move.b	#$18/2,sprvsize(a0)	;
		clr.b	colino(a0)		;コリジョンデータ。
		movea.l	actwkadr(a0),a1		;本体のポジションをもらう。

		tst.b	colino(a1)
		beq.s	?damaging
		tst.b	userflag+1(a1)
		bne.s	?damaging
		move.b	#$84,colino(a0)		;コリジョンデータ。
	?damaging:

		bra.w	parts_sub2
	?frameout:
		jmp	frameout

;------------------------------------------------------------------------------
;
;	ボスのアタックで崩れるブロック。
;

b5blk:
		moveq	#00,d0		
		move.b	r_no0(a0),d0	
		move.w	?jt(pc,d0.w),d1	
		jmp	?jt(pc,d1.w)	
	?jt:			;      r_no0
		dc.w	b5blk_init-?jt	;0
		dc.w	b5blk_move-?jt	;1
		dc.w	b5blk_down-?jt	;2

;-----------------------------------------------
;
;	一気に１０個ブロックを置くぞ！
;
	b5blk_init:
		moveq	#00,d4			;ブロックの番号
		move.w	#screen_l+$10,d5	;左端。
		moveq	#10-1,d6
		lea	(a0),a1
		bra.s	?special
	?loop:
		jsr	actwkchk
		bne.s	?no_work_left
	?special:
		move.b	#b5blk_act,(a1)		;actno
		move.l	#b5blk_pat,patbase(a1)	;スプライト表示用。
		move.w	#$4000,sproffset(a1)	;	〃
		move.b	#af_scra,actflg(a1)	;スクロールに乗る。
		move.b	#$20/2,sprhsize(a1)	;横の大きさ。
		move.b	#$20/2,sprvsize(a1)	;縦の大きさ。
		move.b	#03,sprpri(a1)		;スプライトプライオリティ。

		move.w	d5,xposi(a1)			;横位置。
		move.w	#floor_hight+$10,yposi(a1)	;縦位置。

		move.w	d4,userflag(a1)		;二桁使うぞ！
		addi.w	#$0101,d4		;だから$0101だ。
		addi.w	#$20,d5			;次の奴のポジション。
		addq.b	#word,r_no0(a1)		;アクションを進める。
		dbra	d6,?loop
	?no_work_left:
		rts

;---------------------------------------
;
;	通常のアクションだ。
;	①プレイヤーとコリジョンをとる。
;	②ボスからフラグを受け取って、アクションを進める。
;

	b5blk_move:
		move.b	userflag+1(a0),d0	;
		cmp.b	userflag(a0),d0		;ボスに操作されたか？
		beq.s	?reguler		;
		tst.b	d0
		bmi.s	?follow
	?make_break:			;分割。
		bsr	break_work
		bra.s	?exit
	?follow:
		movea.l	actwkadr(a0),a1		;
		tst.b	colicnt(a1)		;
		beq.s	?make_break
		move.w	xposi(a1),xposi(a0)	;
		move.w	yposi(a1),yposi(a0)	;
		addi.w	#8*5+4,yposi(a0)		;オフセット。
		cmpa.w	a0,a1		;
		bcs.s	?exit		;
		move.w	yspeed(a1),d0	;
		ext.l	d0		;
		asr.l	#08,d0		;
		add.w	d0,yposi(a0)	;
		bra.s	?exit		;
	?reguler:
		move.w	#($20+22)/2,d1		;コリジョンをとる。
		move.w	#$20/2,d2		;
		move.w	#$11,d3			;
		move.w	xposi(a0),d4		;
		jsr	atariridesub		;
	?exit:
		jmp	actionsub

;---------------------------------------
;
;	分割された後のアクション。
;

	b5blk_down:
		tst.b	actflg(a0)	;画面外に出るまで、落下を続ける。
		bpl.b	?frameout
		jsr	speedset	;
		jmp	actionsub	;
	?frameout:
		jmp	frameout
;---------------------------------------
;
;	分割してステータスを増やす。
;
	break_work:
		lea	b5blkspdtbl(pc),a4	;
		lea	b5blk_offset(pc),a5	;
		moveq	#01,d4		;patno.
		moveq	#04-1,d1	;loop_counter
		moveq	#$0038,d2	;additional Y speed.
	;?make_original_status:
		addq.b	#word,r_no0(a0)	;アクションを進める。
		move.b	#$10/2,sprhsize(a0)
		move.b	#$10/2,sprvsize(a0)
		lea	(a0),a1
		bra.b	?pass0
	?loop:
		jsr	actwkchk2
		bne.b	?no_work_left		;z=0:ok	z=1:no
	?pass0:
		lea	(a0),a2	;source
		lea	(a1),a3	;distination
		moveq	#04-1,d3	;copy original status.
	?lp:				;
		move.l	(a2)+,(a3)+	;
		move.l	(a2)+,(a3)+	;
		move.l	(a2)+,(a3)+	;
		move.l	(a2)+,(a3)+	;
		dbra	d3,?lp		;copy original status.

;		move.b	sprpri(a0),sprpri(a1)
		move.w	(a4)+,xspeed(a1)	;initial speed.
		move.w	(a4)+,yspeed(a1)	;
		move.w	(a5)+,d3		;offset position
		add.w	d3,xposi(a1)		;  against origin.
		move.w	(a5)+,d3		;
		add.w	d3,yposi(a1)		;
		move.b	d4,patno(a1)		;
		addq.w	#01,d4			;パターンナンバーを進める
		dbra	d1,?loop
	?no_work_left:
		move.w	#$cb,d0			*b9,d0
		jmp	soundset
;---------------------------------------
;	バラけるスピード。		

b5blkspdtbl:	;  h0    v0    h1    v1    h2    v2   h3     h3
	dc.w	-$180,-$200,$0180,-$200,-$100,-$100,$0100,-$100
;	dc.w	-$200,-$200,$0200,-$200,-$100,-$100,$0100,-$100
;---------------------------------------
;	オリジナルからのオフセット。
b5blk_offset:	;  h    v    h    v    h    v    h    v
	dc.w	00-8,00-8,08+8,08-8,08-8,08+8,08+8,08+8

;------------------------------------------------------------------------------
;
;	マップ　テーブル
;

b5blk_pat:
	dc.w	b5blk_big-b5blk_pat	;完全	0
	dc.w	b5blk_small0-b5blk_pat	;左上	1
	dc.w	b5blk_small1-b5blk_pat	;右上	2
	dc.w	b5blk_small2-b5blk_pat	;左下	3
	dc.w	b5blk_small3-b5blk_pat	;右下	4


b5blk_big:	; BROCK            Ｈサイズ 032 Ｖサイズ 032
	dc.b	$02
	dc.b	$f0,$0d,$00,$71,$f0
	dc.b	$00,$0d,$00,$79,$f0

b5blk_small0:	;H16,V16	;左上
	dc.b	$01
	dc.b	$f8,$05,$00,$71,$f8

b5blk_small1:	;H16,V16	;右上
	dc.b	$01
	dc.b	$f8,$05,$00,$75,$f8

b5blk_small2:	;H16,V16	;左下
	dc.b	$01
	dc.b	$f8,$05,$00,$79,$f8

b5blk_small3:	;H16,V16	;右下
	dc.b	$01
	dc.b	$f8,$05,$00,$7d,$f8
