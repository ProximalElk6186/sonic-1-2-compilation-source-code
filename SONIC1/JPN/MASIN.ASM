	list off
	include	equ.lib
	include macro.lib
	list on

	.public	masin,masinpat
	.extern	frameout,random,actwkchk,patchg,goleset
	.extern	actionsub,atariridesub,soundset

yposi_m		equ	$30	;local assign.
runaway_tm	equ	$36	;2	see friend.asm
animal_num	defl	08	;初めにマシンに乗っている動物の数。

*	globals	on

;------------------------------------------------------------------------------
masin:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	masin_move_tbl(pc,d0.w),d1
	jsr	masin_move_tbl(pc,d1.w)
	move.w	xposi(a0),d0		;スクロールＡに対する相対ポジションを
	andi.w	#$ff80,d0		;計算する。
	move.w	scra_h_posit,d1		;１度セットされた後にソニックが逆に移動
	subi.w	#$0080,d1		;してフレームアウトした場合は、
	andi.w	#$ff80,d1		;２重にセットされないように、
	sub.w	d1,d0			;セットを取り消す。
	cmpi.w	#$280,d0		;xposi > $280+scra_h_posit　??
	bhi.b	?frameout
	jmp	actionsub
?frameout:
	jmp	frameout
masin_move_tbl:					;word*
	dc.w	masininit-masin_move_tbl	;$00 イニシアル。
	dc.w	masinmove-masin_move_tbl	;$01 製造機本体。
	dc.w	masinswitch-masin_move_tbl	;$02 爆破スイッチ。
	dc.w	masincenter-masin_move_tbl	;$03  以下の３つは同一。
	dc.w	masincenter2-masin_move_tbl	;$04  製造機を爆発させる。
	dc.w	masinbomb-masin_move_tbl	;$05 　　　　 〃
	dc.w	masinusagi-masin_move_tbl	;$06 ウサギ等を出す。
	dc.w	masinclear-masin_move_tbl	;$07 ラウンドクリア。
masintbl: ;	r_no0 sprhsize sprpri patno
	dc.b	word*1,$40/2,4,0	;本体
	dc.b	word*2,$18/2,5,1	;スイッチ
	dc.b	word*3,$20/2,4,3	;爆発
	dc.b	word*4,$20/2,3,5	;爆発
masininit:	;ここには本体と爆破スイッチしか来ない。
	move.l	#masinpat,patbase(a0)	;マップテーブルのベースアドレス。
	move.w	#$049d,sproffset(a0)	;ＣＧオフセット。
	move.b	#af_scra,actflg(a0)	;スクロールＡに乗る。
	move.w	yposi(a0),yposi_m(a0)	;基本になる初期位置を設定。
	moveq	#0,d0			;userflagから自分が本体なのか
	move.b	userflag(a0),d0		;スイッチなのかを見分ける。
	lsl.w	#2,d0			;
	lea	masintbl(pc,d0.w),a1	;
	move.b	(a1)+,r_no0(a0)		;４つのデータをセット。
	move.b	(a1)+,sprhsize(a0)	;
	move.b	(a1)+,sprpri(a0)	;
	move.b	(a1)+,patno(a0)		;
	cmpi.w	#2*4,d0			;userflagが２か？？
	bne.b	?end			;
	move.b	#$6,colino(a0)		;userflagが２の場合。
	move.b	#8,colicnt(a0)		;　　　　〃
?end:
	rts


masinmove:	;エネミー製造機のアクション（居るだけ）
	cmpi.b	#2,bossflag		;爆発が終わったか？
	beq.b	?jump			;
	move.w	#($40+22)/2,d1		;コリジョン用のデータセット①
	move.w	#$30/2,d2		;			　 ②
	move.w	#$18,d3			;			　 ③
	move.w	xposi(a0),d4		;			　 ④
	jmp	atariridesub		;コリジョンをとる。
?jump:	;爆発後
	tst.b	r_no1(a0)		;恐らく、いい加減な値が入っている。
	beq.b	?jump2			
	clr.b	r_no1(a0)		
	bclr.b	#cd_rideon,playerwk+cddat	;もうソニックは乗れない。
	bset.b	#cd_jump,playerwk+cddat		;だからジャンプと同じになる。
?jump2:
	move.b	#2,patno(a0)		;爆発し終ったらpatnoを変更。
	rts


masinswitch:	;爆破スイッチのアクション。
	move.w	#($18+22)/2,d1		;コリジョン作業。	始め
	move.w	#$10/2,d2		;
	move.w	#$08,d3			;
	move.w	xposi(a0),d4		;
	jsr	atariridesub		;コリジョン作業。	終り
	lea	masinchg,a1		;パターンチェンジ①
	jsr	patchg			;		 ②
	move.w	yposi_m(a0),yposi(a0)	
	tst.b	r_no1(a0)		;恐らく、いい加減な値が入っている。
	beq.b	?jump			
	addq.w	#8,yposi(a0)		;位置を８ドット下げる。
	move.b	#word*5,r_no0(a0)	;masinbomb に移行。
	move.w	#60*1,pattim(a0)	;タイマー設定（１秒）
	clr.b	pltime_f		
	clr.b	bossstart
	move.b	#1,plautoflag
	move.w	#$0800,swdata
	clr.b	r_no1(a0)		
	bclr.b	#cd_rideon,playerwk+cddat	;ソニックはもう乗れない。
	bset.b	#cd_jump,playerwk+cddat		;落ちる。
?jump:
	rts


masincenter:
masincenter2:

masinbomb:	;爆発パターンを８イント毎に出す。
	moveq	#07,d0
	and.b	systemtimer+3,d0	
	bne.b	?jump
	jsr	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#yarare2_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	jsr	random
	moveq	#0,d1
	move.b	d0,d1
	lsr.b	#2,d1		;(00 to 255)/4 = (00 to 63)
	subi.w	#$40/2,d1	;-32
	add.w	d1,xposi(a1)
	lsr.w	#8,d0
	lsr.b	#3,d0
	add.w	d0,yposi(a1)
?worknai:
?jump:
	subq.w	#1,pattim(a0)		;
	beq.b	?bombend		;
?end:
	rts

	?bombend:
		move.b	#2,bossflag		;爆発が終わった。
		move.b	#word*6,r_no0(a0)	;モードを進める（masinusagi）
		move.b	#6,patno(a0)		;パターンナンバーを変更。
		move.w	#30*5,pattim(a0)	;タイマーを設定。
		addi.w	#$20,yposi(a0)		;ポジションを下げる。

		moveq	#animal_num-1,d6	;はじめにｎ匹出す。
		move.w	#82+09*animal_num,d5	;留まるタイマー。
		moveq	#-28,d4			;ｘ方向オフセット。(+-28)
	?lp:
		jsr	actwkchk	;z=0:ok	z=1:no
		bne.s	?no_work_left	;ワークが残っていなかった場合。
		move.b	#usagi_act,actno(a1)	
		move.w	xposi(a0),xposi(a1)	
		move.w	yposi(a0),yposi(a1)	
		add.w	d4,xposi(a1)	;横に並べる位置をずらす。
		addq.w	#07,d4		;	　 〃
		move.w	d5,runaway_tm(a1)	;特殊タイマーセット。
		subq.w	#8,d5			;タイマーを変える。
		dbra	d6,?lp
	?no_work_left:
		rts


masinusagi:	;ウサギ達を逃がす。
	moveq	#07,d0			;８イント毎に１匹出す。
	and.b	systemtimer+3,d0	;（ウサギは１羽２羽です。念のため。）
	bne.b	?jump			
	jsr	actwkchk		
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#usagi_act,actno(a1)	
	move.w	xposi(a0),xposi(a1)	
	move.w	yposi(a0),yposi(a1)	
	jsr	random		;出現位置をずらす
	andi.w	#$1f,d0		;幅　32(0～31)
	subq.w	#06,d0		;幅　26(0～25)
	tst.w	d1
	bpl.s	?pass
	neg.w	d0		;
?pass:
	add.w	d0,xposi(a1)	;
	move.w	#12,runaway_tm(a1)	;特殊タイマーセット。
?worknai:
?jump:
	subq.w	#1,pattim(a0)		;もう出さなくていいのかな？
	bne.b	?end
	addq.b	#word,r_no0(a0)		;モードを進める。
	move.w	#60*3,pattim(a0)	;タイマーをセット。
?end:
	rts


masinclear:
		moveq	#63-1,d0	;ワーク数
		moveq	#usagi_act,d1	;アクションナンバー
		moveq	#$40,d2		;レングス
		lea	actwk01,a1	;スタートアドレス
	?lp:
		cmp.b	(a1),d1
		beq.s	?end
		adda.w	d2,a1
		dbra	d0,?lp
;	subq.w	#1,pattim(a0)		;もう終わったかな？
;	bne.b	?end
*	move.b	#1,clearflag
	jsr	goleset
	jmp	frameout		;さようなら。
?end:
	rts

;------------------------------------------------------------------------------
masinchg:
	dc.w	masinchg0-masinchg,masinchg1-masinchg
masinchg0:
masinchg1:
	dc.b	03-1	;timer
	dc.b	01,03,-1
;------------------------------------------------------------------------------
masinpat:
	dc.w	masinsp0-masinpat
	dc.w	masinsp1-masinpat
	dc.w	masinsp2-masinpat
	dc.w	masinsp3-masinpat
	dc.w	masinsp4-masinpat
	dc.w	masinsp5-masinpat
	dc.w	masinsp6-masinpat

masinsp0	equ	$
; M01              Ｈサイズ 064 Ｖサイズ 064
	dc.b	$07

	dc.b	$e0,$0c,$20,$00,$f0
	dc.b	$e8,$0d,$20,$04,$e0
	dc.b	$e8,$0d,$20,$0c,$00
	dc.b	$f8,$0e,$20,$14,$e0
	dc.b	$f8,$0e,$20,$20,$00
	dc.b	$10,$0d,$20,$2c,$e0
	dc.b	$10,$0d,$20,$34,$00

*	dc.b	$00,$07,$20,$6d,$d0

masinsp1	equ	$
; M02              Ｈサイズ 024 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$09,$00,$3c,$f4

masinsp2	equ	$
; M03              Ｈサイズ 064 Ｖサイズ 032
	dc.b	$06

	dc.b	$00,$08,$20,$42,$e0
	dc.b	$08,$0c,$20,$45,$e0
	dc.b	$00,$04,$20,$49,$10
	dc.b	$08,$0c,$20,$4b,$00
	dc.b	$10,$0d,$20,$2c,$e0
	dc.b	$10,$0d,$20,$34,$00

masinsp3	equ	$
; M04              Ｈサイズ 024 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$09,$00,$4f,$f4

masinsp4	equ	$
; M05              Ｈサイズ 032 Ｖサイズ 048
	dc.b	$02

	dc.b	$e8,$0e,$20,$55,$f0
	dc.b	$00,$0e,$20,$61,$f0

masinsp5	equ	$
; M06              Ｈサイズ 016 Ｖサイズ 032
	dc.b	$01

	dc.b	$f0,$07,$20,$6d,$f8

masinsp6	equ	$
	dc.b	$00

;------------------------------------------------------------------------------
	end
masincenter:
	moveq	#0,d0
	move.b	colicnt(a0),d0
	subq.w	#8,d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
	tst.b	colino(a0)
	bne.b	?jump2
	tst.b	r_no1(a0)
	bne.b	?jump
	move.b	#word,r_no1(a0)
	move.w	#$ac,d0
	jmp	soundset
?jump:
	lea	masinchg,a1
	jsr	patchg
	tst.b	r_no1(a0)
	bne.b	?jump2
	move.b	#6,colino(a0)
?jump2:
	tst.b	cddat(a0)
	bmi.b	?die
	rts
?die:
	move.w	#$1fbf,scralim_right
	tst.b	bossflag
	bne.b	?end
	move.b	#1,bossflag
?end:
	rts
masincenter2:
	tst.b	bossflag
	bne.b	?end
	move.b	#1,mstno(a0)
	lea	masinchg,a1
	jmp	patchg
?end:
	rts
