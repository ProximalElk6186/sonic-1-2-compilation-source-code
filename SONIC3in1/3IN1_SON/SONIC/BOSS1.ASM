	list off
	include	equ.lib
	include macro.lib
	list on

	.public	boss1,boss1pat,btama,boss1oyaji,boss_ysub,bossbomb,boss1fire
	.public	speedset_m,boss1chg,bossbomb,boss2pat,boss1sp4,boss1sp3
	.extern	frameout,patchg,sinset,random,bgmset
	.extern	actionsub,atariridesub,actwkchk2,soundset,actwkchk
	.extern	burankoposiset,burankoposiset2,burankopat,ballpat,scoreup

xposi_m		equ	$30		;4:
yposi_m		equ	$38		;4:
actwkadr	equ	$34		;4:本体のワークのアドレス。
boss1_time	equ	$3c		;2:
boss1_flag	equ	$3e		;1:
boss_direc	equ	$3f		;1:

*	globals	on

;------------------------------------------------------------------------------
boss1:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	boss1_move_tbl(pc,d0.w),d1
	jmp	boss1_move_tbl(pc,d1.w)
boss1_move_tbl:	;r_no0 で選択。
	dc.w	boss1init-boss1_move_tbl	;boss1init	初期化
	dc.w	boss1move-boss1_move_tbl	;boss1move	飛行船
	dc.w	boss1oyaji-boss1_move_tbl	;boss1oyaji	エッグマン
	dc.w	boss1fire-boss1_move_tbl	;boss1fire	バックファイア
boss1tbl:	;r_no0 mstno を操作する。
	dc.b	word*1,0	;0: 	飛行船
	dc.b	word*2,1	;1:	エッグマン
	dc.b	word*3,7	;2:	バックファイア
boss1init:
	lea	boss1tbl,a2
	movea.l	a0,a1
	moveq	#3-1,d1
	bra.b	?jump
?loop:
	jsr	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
?jump:
	move.b	(a2)+,r_no0(a1)		
	move.b	#boss1_act,actno(a1)	
	move.w	xposi(a0),xposi(a1)	
	move.w	yposi(a0),yposi(a1)	
	move.l	#boss1pat,patbase(a1)	
	move.w	#$0400,sproffset(a1)	
	move.b	#af_scra,actflg(a1)	
	move.b	#$40/2,sprhsize(a1)	
	move.b	#3,sprpri(a1)		
	move.b	(a2)+,mstno(a1)		
	move.l	a0,actwkadr(a1)		;本体のワークのアドレス。
	dbra	d1,?loop
?worknai:
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.b	#$0f,colino(a0)
	move.b	#8,colicnt(a0)
boss1move:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	boss1move_tbl(pc,d0.w),d1
	jsr	boss1move_tbl(pc,d1.w)
	lea	boss1chg,a1
	jsr	patchg
	move.b	cddat(a0),d0	;cddat のうちの左右のビットと
	andi.b	#3,d0		;（ジャンプ／歩き）のビットを保持。
	andi.b	#$fc,actflg(a0)	;
	or.b	d0,actflg(a0)	;
	jmp	actionsub	;
boss1move_tbl:	;r_no1 から選択。				;　　r_no1
	dc.w	boss1_0-boss1move_tbl	*上からゆっくり降りてくる。	$00
	dc.w	boss1_1-boss1move_tbl	*定位置に進む。			$02
	dc.w	boss1_2-boss1move_tbl	*待っている。			$04
	dc.w	boss1_3-boss1move_tbl	*左右に動く。			$06
	dc.w	boss1_4-boss1move_tbl	*爆発する。			$08
	dc.w	boss1_5-boss1move_tbl	*落ちる。			$0a
	dc.w	boss1_6-boss1move_tbl	*逃げる。			$0c
boss1_0:	*上からゆっくり降りてくる
	move.w	#$100,yspeed(a0)
	bsr.w	speedset_m
	cmpi.w	#$338,yposi_m(a0)	;指定の高さに来たか？
	bne.b	?end
	move.w	#$000,yspeed(a0)	;指定の高さまでの降下が終了したので、
	addq.b	#word,r_no1(a0)		;次のルーチンへ（r_no1を更新）。
?end:
boss_ysub:	;
	move.b	boss_direc(a0),d0	;上下に小さくフワフワする。
	jsr	sinset			;
	asr.w	#6,d0			;
	add.w	yposi_m(a0),d0		;
	move.w	d0,yposi(a0)		;
	move.w	xposi_m(a0),xposi(a0)	;
	addq.b	#2,boss_direc(a0)	;
	;
	cmpi.b	#word*4,r_no1(a0)	;爆発中か？
	bcc.b	?jump2
	tst.b	cddat(a0)		;ダメージを受けきったか？
	bmi.b	?die
	tst.b	colino(a0)		;ダメージを受けたか？
	bne.b	?jump2
	tst.b	boss1_flag(a0)		;ダメージング中か？
	bne.b	?jump
	move.b	#32,boss1_flag(a0)	;点滅時間の設定。
	move.w	#$ac,d0			;爆発音。
	jsr	soundset
?jump:					;ダメージ中の点滅。
	lea	colorwk+$11*2,a1	
	moveq	#0,d0			;黒。
	tst.w	(a1)
	bne.b	?jump1
	move.w	#$eee,d0		;白。
?jump1:
	move.w	d0,(a1)			;カラー設定。
	subq.b	#1,boss1_flag(a0)
	bne.b	?jump2
	move.b	#$0f,colino(a0)		;コリジョン再開。
?jump2:
	rts
?die:		;やられちゃった。
	moveq	#1000/10,d0
	bsr.w	scoreup
	move.b	#word*4,r_no1(a0)	;爆発中のモードへ。
	move.w	#60*3-1,boss1_time(a0)	;爆発時間の設定
	rts

*	move.w	#$02a0,scralim_right
*	tst.b	bossflag
*	bne.b	?end
*	move.b	#1,bossflag
*?end:
*	rts

bossbomb:	;飛行船の上にランダムに爆発を起こす。
	move.b	systemtimer+3,d0	;８イントごとに、１つ爆発を
	andi.b	#7,d0			;発生する。
	bne.b	?jump
	jsr	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#yarare2_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	jsr	random
	move.w	d0,d1
	moveq	#0,d1
	move.b	d0,d1
	lsr.b	#2,d1
	subi.w	#$40/2,d1
	add.w	d1,xposi(a1)
	lsr.w	#8,d0
	lsr.b	#3,d0
	add.w	d0,yposi(a1)
?worknai:
?jump:
	rts

speedset_m:	;xposi_m & yposi_m を使った移動。
	move.l	xposi_m(a0),d2
	move.l	yposi_m(a0),d3
	move.w	xspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d2
	move.w	yspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d3
	move.l	d2,xposi_m(a0)
	move.l	d3,yposi_m(a0)
	rts

boss1_1:	*定位置に進む
	move.w	#-$100,xspeed(a0)	;スピードを設定。
	move.w	#-$040,yspeed(a0)	;　　　〃
	bsr.w	speedset_m
	cmpi.w	#$2a00,xposi_m(a0)	;所定の位置に着いたか？
*	cmpi.w	#$0200,xposi_m(a0)
	bne.b	?end
	move.w	#$000,xspeed(a0)
	move.w	#$000,yspeed(a0)
	addq.b	#word,r_no1(a0)		;次のモードへ。
*玉を出す
	jsr	actwkchk2		;玉用のワークを確保。
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#btama_act,actno(a1)
	move.w	xposi_m(a0),xposi(a1)
	move.w	yposi_m(a0),yposi(a1)
	move.l	a0,actwkadr(a1)		;本体のワークを格納。
?worknai:
	move.w	#2*60-1,boss1_time(a0)
?end:
	bra.w	boss_ysub
boss1_2:	;待っている。
	subq.w	#1,boss1_time(a0)
	bpl.b	?jump
	addq.b	#word,r_no1(a0)		;次のモードへ。
	move.w	#64-1,boss1_time(a0)
	move.w	#$100,xspeed(a0)
	cmpi.w	#$2a00,xposi_m(a0)
*	cmpi.w	#$0200,xposi_m(a0)
	bne.b	?jump
	move.w	#64*2-1,boss1_time(a0)	;１番最初だけは、ゆっくりと
	move.w	#$040,xspeed(a0)	;左に向かう。
?jump:
	btst.b	#cd_right,cddat(a0)	;方向を確認して、スピードの
	bne.b	?jump2			;符号を変える。
	neg.w	xspeed(a0)		;
?jump2:
	bra.w	boss_ysub

boss1_3:	*左右に動く
	subq.w	#1,boss1_time(a0)	;移動カウントダウン。
	bmi.b	?jump2			;
	bsr.w	speedset_m
	bra.b	?end
?jump2:
	bchg.b	#cd_right,cddat(a0)
	move.w	#64-1,boss1_time(a0)
*	cmpi.w	#-$080,xspeed(a0)
*	bne.b	?jump3
*	move.w	#64*2-1,boss1_time(a0)
*?jump3:
	subq.b	#word,r_no1(a0)		;端で待つモードへ。
	move.w	#$000,xspeed(a0)
?end:
	bra.w	boss_ysub

boss1_4:	*爆発する
	subq.w	#1,boss1_time(a0)
	bmi.b	?jump
	bra.w	bossbomb		;（上にある）
?jump:
	bset.b	#cd_right,cddat(a0)	;右を向く。
	bclr.b	#cd_die,cddat(a0)
	clr.w	xspeed(a0)		;横移動停止。
	addq.b	#word,r_no1(a0)		;モードを進める。
	move.w	#-38,boss1_time(a0)	;落ちるタイマー。
	tst.b	bossflag
	bne.b	?end
	move.b	#1,bossflag
?end:
	rts


boss1_5:
		addq.w	#01,boss1_time(a0)
		beq.s	?turn		
		bpl.s	?rise_up	
	?falling:
		addi.w	#$18,yspeed(a0)		;加速しながら落ちる。
		bra.s	?exit
	?turn:
		clr.w	yspeed(a0)
		bra.s	?exit
	?rise_up:
		cmpi.w	#48,boss1_time(a0)	;上昇終わりか？
		bcs.s	?go_up	;上昇中
		beq.s	?fire	;アフタバーナー点火
		cmpi.w	#56,boss1_time(a0)
		bcs.s	?exit
		addq.b	#word,r_no1(a0)		;モードを進める。
		bra.s	?exit
	?go_up:
		subi.w	#$08,yspeed(a0)		;加速しながら上がる。
		bra.s	?exit
	?fire:
		clr.w	yspeed(a0)		;上昇終了。
;		jsr	actwkchk		;アフターバーナー
;		bne.b	?exit			;ワークの空きが無かった。
;		move.b	#yarare2_act,actno(a1)	;アクションをセット。
;		move.w	xposi(a0),xposi(a1)
;		move.w	yposi(a0),yposi(a1)
;		addq.w	#07,yposi(a1)
;		subi.w	#34,xposi(a1)
		move.w	#$81,d0
		jsr	bgmset
	?exit:
		bsr.w	speedset_m		;移動
		bra.w	boss_ysub


boss1_6:	*逃げる
	move.w	#$400,xspeed(a0)	;逃げのスピード。
	move.w	#-$040,yspeed(a0)	;　　　〃
	cmpi.w	#$2ac0,scralim_right	;
*	cmpi.w	#$02c0,scralim_right
	beq.b	?jump
	addq.w	#2,scralim_right	;リミッターの方を先に進める。
	bra.b	?jump2
?jump:
	tst.b	actflg(a0)		;画面内に居るか？
*	bpl.w	frameout		;出たから消しちゃえ！
	bpl.b	?frameout
?jump2:
	bsr.w	speedset_m		;移動
	bra.w	boss_ysub
?frameout:
	jmp	frameout


boss1oyaji:	;飛行船に乗っているＭｒ．エッグマンのアクション。
	moveq	#00,d0
	moveq	#01,d1		;マスタナンバー。
	movea.l	actwkadr(a0),a1	;本体のワークを探し出す。
	move.b	r_no1(a1),d0	;本体の状態。

	subq.b	#word*2,d0		;玉が出るのを待っているのか？？
	bne.s	?pass0			;
	cmpi.w	#$2a00,xposi_m(a1)	;１ステージの場合。
	bne.s	?pass1			
	moveq	#04,d1			;笑うエッグマン。
?pass0:
	subq.b	#word*(5-2),d0	;爆発中か？
	bmi.s	?pass1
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
	
	subq.b	#word*(6-5),d0	;逃げている最中か？
	bne.b	?jump0
	move.b	#06,mstno(a0)	;マスタナンバーをセット。
	tst.b	actflg(a0)	;画面外まで逃げ切ったのか？
*	bpl.w	frameout	;逃げきった。
	bpl.b	?frameout
?jump0:
	bra.b	boss1sub
?frameout:
	jmp	frameout
;?oyaji_mstno:
;	r_no1	00,02,04,06,08,0a,0c
;	dc.b	01,01,04,01,10,01,
	


boss1fire:	;飛行船のバックファイア。
	move.b	#7,mstno(a0)
	movea.l	actwkadr(a0),a1
	cmpi.b	#word*6,r_no1(a1)	;逃げて居る最中か？
	bne.b	?jump0
	move.b	#11,mstno(a0)
	tst.b	actflg(a0)	;逃げの処理。
*	bpl.w	frameout	;　　〃
	bpl.b	?frameout
	bra.s	?jump
?jump0:
	move.w	xspeed(a1),d0	;横に移動しないときは、
	beq.b	?jump		;出さない。
	move.b	#08,mstno(a0)
?jump:
	bra.b	boss1sub
?frameout:
	jmp	frameout
boss1sub:	;飛行船とＭｒ．エッグマン・砲丸・鎖を同調させる。
	movea.l	actwkadr(a0),a1
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	move.b	cddat(a1),cddat(a0)
	lea	boss1chg,a1
	jsr	patchg
	move.b	cddat(a0),d0
	andi.b	#3,d0
	andi.b	#$fc,actflg(a0)
	or.b	d0,actflg(a0)
	jmp	actionsub

;------------------------------------------------------------------------------
yposi_plus	equ	$32
yposi_mm	equ	$38
xposi_mm	equ	$3a
length		equ	$3c
buranko_flag	equ	$3d
dirspeed	equ	$3e
kusarisuu	equ	userflag

;------------------------------------------------------------------------------
btama:		;ボス用の球のアクション。
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	btama_move_tbl(pc,d0.w),d1
	jmp	btama_move_tbl(pc,d1.w)
btama_move_tbl:
	dc.w	btamainit-btama_move_tbl	;btamainit	00
	dc.w	btamamove-btama_move_tbl	;btamamove	02
	dc.w	btamamove2-btama_move_tbl	;btamamove2	04
	dc.w	btamakusari-btama_move_tbl	;btamakusari	06
	dc.w	btamatama-btama_move_tbl	;btamatama	08
btamainit:
	addq.b	#word,r_no0(a0)		;これが鎖の本体になる
	move.w	#$4080,direc(a0)	;飛行船とのジョイント。
	move.w	#-$200,dirspeed(a0)	
	move.l	#boss2pat,patbase(a0)	
	move.w	#$046c,sproffset(a0)	
	lea	kusarisuu(a0),a2	
	move.b	#0,(a2)+		
	moveq	#6-1,d1			
	movea.l	a0,a1			
	bra.b	?jump			
?loop:
	jsr	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	#btama_act,actno(a1)
	move.b	#word*3,r_no0(a1)	;r_no0 = 06 は鎖のアクション。
	move.l	#burankopat,patbase(a1)	;鎖のパターン
	move.w	#$0380,sproffset(a1)
	move.b	#1,patno(a1)
	addq.b	#1,kusarisuu(a0)
?jump:
	move.w	a1,d5			;自分のアドレス。
	subi.w	#actwk.and.$ffff,d5
	lsr.w	#6,d5
	andi.w	#$007f,d5
	move.b	d5,(a2)+		;本体のワークに自分をプッシュ。
	move.b	#af_scra,actflg(a1)
	move.b	#$10/2,sprhsize(a1)
	move.b	#6,sprpri(a1)
	move.l	actwkadr(a0),actwkadr(a1)	;本体のアドレスをプッシュ。
*	move.b	(a3)+,length(a1)
	dbra	d1,?loop
?worknai:
	move.b	#word*4,r_no0(a1)	;r_no0 = 08は鉄球。
	move.l	#ballpat,patbase(a1)	;鉄球のパターン。
	move.w	#$43aa,sproffset(a1)
	move.b	#1,patno(a1)
	move.b	#5,sprpri(a1)
	move.b	#$81,colino(a1)
	rts

btamalentbl:	;本体からの距離のテーブル。
	dc.b	$00,$10,$20,$30,$40,$60


btamamove:	;鎖を降ろす。
	lea	btamalentbl,a3
	lea	kusarisuu(a0),a2
	moveq	#0,d6
	move.b	(a2)+,d6
?loop:
	moveq	#0,d4		;ワークアドレスの再生。
	move.b	(a2)+,d4	;
	lsl.w	#6,d4		;
	addi.l	#actwk,d4	;
	movea.l	d4,a1		;
	move.b	(a3)+,d0		;鎖を伸ばす。
	cmp.b	length(a1),d0		;
	beq.b	?jump			;
	addq.b	#1,length(a1)		;
?jump:
	dbra	d6,?loop
	cmp.b	length(a1),d0
	bne.b	?jump2
	movea.l	actwkadr(a0),a1		;鎖が伸びきった。
	cmpi.b	#word*3,r_no1(a1)	;
	bne.b	?jump2			;
	addq.b	#word,r_no0(a0)		;
?jump2:
	cmpi.w	#$20,yposi_plus(a0)	;
	beq.b	?jump3			
	addq.w	#1,yposi_plus(a0)	
?jump3:
	bsr.w	btamasub
	move.b	direc(a0),d0
	jsr	burankoposiset2		;初回に呼ぶ。
	jmp	actionsub


btamamove2:
	bsr.w	btamasub
	jsr	burankoposiset		;レギュラーで呼ぶ
	jmp	actionsub
btamasub:
	movea.l	actwkadr(a0),a1		;飛行船のアドレス
	addi.b	#$20,patcnt(a0)
	bcc.s	?pass
	bchg.b	#00,patno(a0)		;点滅
?pass:
	move.w	xposi(a1),xposi_mm(a0)
	move.w	yposi(a1),d0
	add.w	yposi_plus(a0),d0	;支点のオフセットを足す。
	move.w	d0,yposi_mm(a0)
	move.b	cddat(a1),cddat(a0)	;本体のcddatをコピー。
	tst.b	cddat(a1)
	bpl.b	?jump
	move.b	#yarare2_act,actno(a0)	;死んでいたら爆発する。
	move.b	#0,r_no0(a0)		;
?jump:
	rts


btamakusari:		;鎖のアクション
	movea.l	actwkadr(a0),a1		;本体は死んでいるのか？
	tst.b	cddat(a1)		;それしか見ていない。
	bpl.b	?jump			;移動などの処理は
	move.b	#yarare2_act,actno(a0)	;本体に依って行われている。
	move.b	#0,r_no0(a0)
?jump:
	jmp	actionsub


btamatama:		;鉄球のアクション
	moveq	#0,d0
	tst.b	patno(a0)
	bne.b	?jump0
	addq.b	#1,d0
?jump0:
	move.b	d0,patno(a0)
	movea.l	actwkadr(a0),a1
	tst.b	cddat(a1)
	bpl.s	?jump
	move.b	#0,colino(a0)		;やられちゃった場合の処理。
	bsr.w	bossbomb		;
	subq.b	#1,boss1_time(a0)	;lengthと重なっているので流用して
	bpl.s	?jump			;バイトで使う。
	move.b	#yarare2_act,(a0)	;actno
	move.b	#0,r_no0(a0)		;
?jump:
	jmp	actionsub
;------------------------------------------------------------------------------
boss1chg:	;mstno で選ぶ。
	dc.w	boss1chg0-boss1chg,boss1chg1-boss1chg	
	dc.w	boss1chg2-boss1chg,boss1chg3-boss1chg	
	dc.w	boss1chg4-boss1chg,boss1chg5-boss1chg	
	dc.w	boss1chg6-boss1chg,boss1chg7-boss1chg	
	dc.w	boss1chg8-boss1chg,boss1chg9-boss1chg	
	dc.w	boss1chg10-boss1chg,boss1chg11-boss1chg	
boss1chg0:
	dc.b	16-1	;timer
	dc.b	00,-1
boss1chg1:
	dc.b	06-1	;timer
	dc.b	01,02,-1
boss1chg2:
	dc.b	04-1	;timer
	dc.b	01,02,-1
boss1chg3:
	dc.b	02-1	;timer
	dc.b	01,02,-1
boss1chg4:
	dc.b	05-1	;timer
	dc.b	03,04,-1
boss1chg5:	;
	dc.b	32-1	;timer
	dc.b	05,01,-1
boss1chg6:	;汗かきエッグマン。
	dc.b	04-1	;timer
	dc.b	06,01,-1
boss1chg7:	;表示せず（バーナー用）
	dc.b	16-1	;timer
	dc.b	10,-1
boss1chg8:	;バーナー①
	dc.b	04-1	;timer
	dc.b	08,09,-1
boss1chg9:	;バーナー②
	dc.b	02-1	;timer
	dc.b	08,09,-1
boss1chg10:	;黒こげ
	dc.b	16-1	;timer
	dc.b	07,-1
boss1chg11:	;バーナー③
	dc.b	03-1	;timer
	dc.b	09,08,11,12,11,12,09,08,-2,02
;------------------------------------------------------------------------------
boss1pat:				;解説
	dc.w	boss1sp0-boss1pat	;ノーマルな飛行船①。
	dc.w	boss1sp1-boss1pat	;ノーマルなエッグマン②。
	dc.w	boss1sp2-boss1pat	;ノーマルエッグマン。
	dc.w	boss1sp3-boss1pat	;笑うエッグマン①
	dc.w	boss1sp4-boss1pat	;笑うエッグマン②
	dc.w	boss1sp5-boss1pat	;驚くエッグマン③
	dc.w	boss1sp6-boss1pat	;汗とノーマルエッグマン。
	dc.w	boss1sp7-boss1pat	;黒こげ
	dc.w	boss1sp8-boss1pat	;バーナー①
	dc.w	boss1sp9-boss1pat	;バーナー②
	dc.w	boss1sp10-boss1pat	;無表示
	dc.w	boss1sp11-boss1pat	;バーナー③
	dc.w	boss1sp12-boss1pat	;バーナー④

boss1sp0	equ	$
; B01              Ｈサイズ 064 Ｖサイズ 056
	dc.b	$06

*	dc.b	$e4,$04,$00,$00,$f0+4
*	dc.b	$ec,$0d,$00,$02,$e8+4
	dc.b	$ec,$01,$00,$0a,$e0+4
	dc.b	$ec,$05,$00,$0c,$08+4
	dc.b	$fc,$0e,$20,$10,$e0+4
	dc.b	$fc,$0e,$20,$1c,$00+4
	dc.b	$14,$0c,$20,$28,$e8+4
	dc.b	$14,$00,$20,$2c,$08+4

boss1sp1	equ	$
; B01              Ｈサイズ 056 Ｖサイズ 024
	dc.b	$02

	dc.b	$e4,$04,$00,$00,$f0+4
	dc.b	$ec,$0d,$00,$02,$e8+4

boss1sp2	equ	$
; B04              Ｈサイズ 056 Ｖサイズ 024
	dc.b	$02

	dc.b	$e4,$04,$00,$00,$f4
	dc.b	$ec,$0d,$00,$35,$ec

boss1sp3	equ	$
; B05              Ｈサイズ 056 Ｖサイズ 024
	dc.b	$03

	dc.b	$e4,$08,$00,$3d,$f4
	dc.b	$ec,$09,$00,$40,$ec
	dc.b	$ec,$05,$00,$46,$04

boss1sp4	equ	$
; B06              Ｈサイズ 056 Ｖサイズ 024
	dc.b	$03

	dc.b	$e4,$08,$00,$4a,$f4
	dc.b	$ec,$09,$00,$4d,$ec
	dc.b	$ec,$05,$00,$53,$04

boss1sp5	equ	$
; B07              Ｈサイズ 056 Ｖサイズ 024
	dc.b	$03

	dc.b	$e4,$08,$00,$57,$f4
	dc.b	$ec,$09,$00,$5a,$ec
	dc.b	$ec,$05,$00,$60,$04

boss1sp6	equ	$
; B08              Ｈサイズ 016 Ｖサイズ 008
	dc.b	$03

	dc.b	$e4,$04,$00,$64,$04		;汗！！
; B04              Ｈサイズ 056 Ｖサイズ 024
	dc.b	$e4,$04,$00,$00,$f4
	dc.b	$ec,$0d,$00,$35,$ec

boss1sp7	equ	$
; B09              Ｈサイズ 024 Ｖサイズ 016
	dc.b	$01+3

	dc.b	$e4,$09,$00,$66,$f4		;黒こげ
; B07              Ｈサイズ 056 Ｖサイズ 024
	dc.b	$e4,$08,$00,$57,$f4
	dc.b	$ec,$09,$00,$5a,$ec
	dc.b	$ec,$05,$00,$60,$04

boss1sp8	equ	$
; B02              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$04,$05,$00,$2d,$20+4-2

boss1sp9	equ	$
; B03              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$04,$05,$00,$31,$20+4-2

boss1sp10	equ	$
	dc.b	$00

;
;追加のバックファイア
;
boss1sp11	equ	$	; BA01             Ｈサイズ 024 Ｖサイズ 016
	dc.b	$02
	dc.b	$00,$08,$00+1,$00+$2a,$20+4-2
	dc.b	$08,$08,$10+1,$00+$2a,$20+4-2

boss1sp12	equ	$	; BA02             Ｈサイズ 032 Ｖサイズ 032

	dc.b	$02
	dc.b	$00-$08,$0b,$00+1,$03+$2a,$20+4-2
	dc.b	$08-$08,$01,$00+1,$0f+$2a,$18+$20+4-2

;------------------------------------------------------------------------------
boss2pat:				;			     patno
	dc.w	boss2sp0-boss2pat	;鎖のジョイント ①		00
	dc.w	boss2sp1-boss2pat	;		②		01
	dc.w	boss2sp2-boss2pat	;絆創膏。			02
	dc.w	boss2sp3-boss2pat	;シーソー爆弾のノズル。		03
	dc.w	boss2sp4-boss2pat	;火の玉のノズル。		04
	dc.w	boss2sp5-boss2pat	;針。				05
	dc.w	boss2sp6-boss2pat	;脚のつけね。			06
	dc.w	boss2sp7-boss2pat	;脚。				07

boss2sp0:	;鎖のジョイント①
; B01              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01
	dc.b	$f8,$05,$00,$00,$f8

boss2sp1:	;鎖のジョイント②
; B02              Ｈサイズ 016 Ｖサイズ 008
	dc.b	$02
	dc.b	$fc,$04,$00,$04,$f8
	dc.b	$f8,$05,$00,$00,$f8

boss2sp2:	;絆創膏
; B03              Ｈサイズ 008 Ｖサイズ 008
	dc.b	$01
	dc.b	$fc,$00,$00,$06,$fc

boss2sp3:	;シーソーの爆弾のノズル
; B04              Ｈサイズ 024 Ｖサイズ 016
	dc.b	$01
	dc.b	$14,$09,$00,$07,$f4

boss2sp4:	;火の球のノズル
; B05              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01
	dc.b	$14,$05,$00,$0d,$f8

boss2sp5:	;針
; B08              Ｈサイズ 016 Ｖサイズ 032
	dc.b	$04
	dc.b	$f0,$04,$00,$11,$f8
	dc.b	$f8,$01,$00,$13,$f8
	dc.b	$f8,$01,$08,$13,$00
	dc.b	$08,$04,$00,$15,$f8

boss2sp6:	;脚の付け根
; B09              Ｈサイズ 024 Ｖサイズ 016
	dc.b	$02
	dc.b	$00,$05,$00,$17,$00
	dc.b	$00,$00,$00,$1b,$10

boss2sp7:	;脚
; B10              Ｈサイズ 040 Ｖサイズ 032
	dc.b	$02
	dc.b	$18,$04,$00,$1c,$00
	dc.b	$00,$0b,$00,$1e,$10

;------------------------------------------------------------------------------
