;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	sisoo,sisoopat
	xref	frameout,actionsub,ridechksub_t,frameoutchkx
	xref	speedset,actwkchk2,soundset,dualmodesub

xposi_m		equ	$30	;4:
yposi_m		equ	$34	;4:
yspeed_m	equ	$38	;4:
rideon_time	equ	$38	;2:
sisoo_flag	equ	$3a	;1:左下０，水平１，右下２
				;　パターンナンバーとイコールになる。
actwkadr	equ	$3c	;4:
jumpflag	equ	$3c	;1: jumpflag

*	globals	on

;------------------------------------------------------------------------------
sisoo:
	moveq	#0,d0				
	move.b	r_no0(a0),d0			
	move.w	sisoo_move_tbl(pc,d0.w),d1	
	jsr	sisoo_move_tbl(pc,d1.w)		
	move.w	xposi_m(a0),d0
	jmp	frameoutchkx	;@@@	bra.w	frameoutchkx
sisoo_move_tbl:				;	r_no0
	dc.w	sisooinit-sisoo_move_tbl	; 0	シーソーイニシアル。
	dc.w	sisoomove-sisoo_move_tbl	; 1	通常動作。
	dc.w	sisooride-sisoo_move_tbl	; 2	ソニック搭載時の動作。

	dc.w	sballinit-sisoo_move_tbl	; 3	スパイクイニシアル。
	dc.w	sballwait-sisoo_move_tbl	; 4	止まっているとき。
	dc.w	sballmove-sisoo_move_tbl	; 5	飛んでいるとき。
sisooinit:
	addq.b	#word,r_no0(a0)		;アクションを進める。
	move.l	#sisoopat,patbase(a0)	;パターンベースアドレス。
	move.w	#$03c6,sproffset(a0)	;スプライトオフセット。
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)	;スクロールに乗る。
	move.b	#4,sprpri(a0)		;プライオリティをセット。
	move.b	#$60/2,sprhsize(a0)	;横サイズ。
	move.w	xposi(a0),xposi_m(a0)	;基本位置。

		tst.b	userflag(a0)	;ボス４用の物か？
		bne.s	?worknai	;そうだ。

	jsr	actwkchk2	;@@@	bsr.w	actwkchk2		;鉄球を産む。
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#sisoo_act,actno(a1)	;鉄球のステータス。
	addq.b	#word*3,r_no0(a1)	;
	move.w	xposi(a0),xposi(a1)	;
	move.w	yposi(a0),yposi(a1)	;
	move.b	cddat(a0),cddat(a1)	;
	move.l	a0,actwkadr(a1)		;シーソーのアドレスを鉄球に記録。
?worknai:
	btst.b	#cd_right,cddat(a0)		;向きを設定する。
	beq.b	?jump				;
	move.b	#2,patno(a0)			;
?jump:						;
	move.b	patno(a0),sisoo_flag(a0)	;パターンナンバーをセット。

;-------------------------------
;
;	シーソーの動き。
;

sisoomove:
	move.b	sisoo_flag(a0),d1
	btst.b	#cd_rideon,cddat(a0)
	beq.b	?noride
?rideon:
	moveq	#2,d1
	lea	playerwk,a1
	move.w	xposi(a0),d0
	sub.w	xposi(a1),d0
	bcc.b	?jump
	neg.w	d0
	moveq	#0,d1
?jump:
	cmpi.w	#$8,d0
	bcc.b	?jump2
	moveq	#1,d1
?jump2:
	btst.b	#cd_rideon2,cddat(a0)
	beq.b	?jump7
	moveq	#2,d2
	lea	playerwk2,a1
	move.w	xposi(a0),d0
	sub.w	xposi(a1),d0
	bcc.b	?jump3
	neg.w	d0
	moveq	#0,d2
?jump3:
	cmpi.w	#$8,d0
	bcc.b	?jump4
	moveq	#1,d2
?jump4:
	add.w	d2,d1
	cmp.w	#3,d1
	bne.b	?jump44
	addq.w	#1,d1
?jump44:
	lsr.w	#1,d1
	bra.b	?jump7
?noride:
	btst.b	#cd_rideon2,cddat(a0)
	beq.b	?jump6
	moveq	#2,d1
	lea	playerwk2,a1
	move.w	xposi(a0),d0
	sub.w	xposi(a1),d0
	bcc.b	?jump5
	neg.w	d0
	moveq	#0,d1
?jump5:
	cmpi.w	#$8,d0
	bcc.b	?jump7
	moveq	#1,d1
	bra.b	?jump7
?jump6:
	move.w	playerwk+yspeed,d0
	move.w	playerwk2+yspeed,d2
	cmp.w	d0,d2
	blt.b	?jump66
	move.w	d2,d0
?jump66:
	move.w	d0,yspeed_m(a0)
?jump7:
	bsr.w	sisoosub2

	lea	sisootbl,a2
	btst.b	#0,patno(a0)
	beq.b	?jump8
	lea	sisootbl2,a2
?jump8:
	move.w	xposi(a0),-(sp)
	moveq	#0,d1
	move.b	sprhsize(a0),d1			*ride on length
	moveq	#8,d3
	move.w	(sp)+,d4
	bra.w	ridechksub_t
sisooride:			
	rts
;-------------------------------
;
;	シーソー共通部分。①
; sisooride だけからコールされるのでプレイヤーは乗っている。
	ifnz	0
sisoosub:
	moveq	#2,d1		;デフォルトのsisoo_flag(右に傾いている)
	lea	playerwk,a1	;		　　 ・・・・・
	move.w	xposi(a0),d0	;プレイヤーと横位置の差の大きさをとる。
	sub.w	xposi(a1),d0	;
	bcc.b	?jump		;
	neg.w	d0		;
	moveq	#0,d1		;
?jump:				
	cmpi.w	#$8,d0		;シーソーの中心から、プレイヤーまでの距離が
	bcc.b	?jump2		;８を越えなければ、d1=01
	moveq	#1,d1		;
?jump2:				;ここまでに、ソニックが乗っている場合の傾きが
				;決まる。
	endif
;-------------------------------
;
;	シーソー共通部分。②
;	in	d1.w	sisoo_flag
;			sisoo_flag は、鉄球に操作される。・・・①
;			sisoo_flag は、patno と比較され、それより優先される。

sisoosub2:
	move.b	patno(a0),d0	;
	cmp.b	d1,d0		;sisoo_flag と patno を比較する。
	beq.b	?end		;同じならば問題ない。
	bcc.b	?jump3		;
	addq.b	#2,d0		;ここを通ると、0 か 1 になる。
?jump3:
	subq.b	#1,d0			;新しい傾きを計算する。
	move.b	d0,patno(a0)		;
	move.b	d1,sisoo_flag(a0)	;sisoo_flag は 記録しておく。
	bclr.b	#af_lrrev,actflg(a0)	;patno から左右反転を判断する。
	btst.b	#1,patno(a0)		;左に傾いたのか？
	beq.b	?end			
	bset.b	#af_lrrev,actflg(a0)	;左に傾いた場合。
?end:
	rts


;------------------------------------------------------------------------------
;
;	シーソーに付随する鉄球のアクション。
;	イニシャル。

sballinit:
	addq.b	#word,r_no0(a0)		;アクションを進める。
	move.l	#sballpat,patbase(a0)	;マップアドレス。
	move.w	#$03de,sproffset(a0)	;オフセットデータ。
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)	;スクロールに乗る。
	move.b	#4,sprpri(a0)		;内部的なプライオリティ。
	move.b	#$8b,colino(a0)		;コリジョンのデータ。
	move.b	#$18/2,sprhsize(a0)	;横の大きさ。
	move.w	xposi(a0),xposi_m(a0)	;中心ポジションを保持。
	addi.w	#$28,xposi(a0)		;
	addi.w	#$10,yposi(a0)
	move.w	yposi(a0),yposi_m(a0)	;
*	move.b	#1,patno(a0)		;パターンナンバーをセット
	btst.b	#cd_right,cddat(a0)	;左に傾いているのか。
	beq.b	?jump			;
	subi.w	#$28*2,xposi(a0)	;左に傾いている。
	move.b	#2,sisoo_flag(a0)	;フラグも再設定。
?jump:

;-------------------------------
;
;	シーソーに乗っている。
;

sballwait:
	bsr.w	sballsub
	move.l	actwkadr(a0),a1		;本体のワークアドレス。
	moveq	#0,d0			;
	move.b	sisoo_flag(a0),d0	;本体とシーソーフラグを比較して、
	sub.b	sisoo_flag(a1),d0	;①水平→傾き
	beq.b	?jump4			;②傾き→反転
	bcc.b	?jump			;③変化せず	?jump4
	neg.b	d0			;を求める。
?jump:
	move.w	#-$818,d1		;①水平→傾きの場合のＹスピード。
	move.w	#-$114,d2		;　　　　〃　　　　　Ｘ
	cmpi.b	#1,d0			
	beq.b	?jump3			
	move.w	#-$af0,d1		*a10	以下②傾き→反転の場合。
	move.w	#-$0cc,d2		*0de
	cmpi.w	#$a00,yspeed_m(a1)	;本体が持っているソニックのyspeed。
	blt.b	?jump3			;
	move.w	#-$e00,d1		*-$ee0
	move.w	#-$0a0,d2		*-$096
?jump3:
	move.w	d1,yspeed(a0)		;①②の共通部分。
	move.w	d2,xspeed(a0)		
	move.w	xposi(a0),d0		;
	sub.w	xposi_m(a0),d0		;
	bcc.b	?jump2			;横の位置を中心と比べて、必要ならば
	neg.w	xspeed(a0)		;横向きのスピードを符号反転する。
?jump2:					
	addq.b	#word,r_no0(a0)		;アクションを進める。
	bra.b	sballmove		

?jump4:					;本体と sisoo_flag が同じ場合。
*	move.l	actwkadr(a0),a1		
	lea	sballtbl,a2		
	moveq	#0,d0			;　　 傾き： 左　平　右
	move.b	patno(a1),d0		;本体のpatno　0 , 1 & 2
	move.w	#$28,d2			;中心からの距離の大きさ。
	move.w	xposi(a0),d1		;
	sub.w	xposi_m(a0),d1		;中心からみてどちら側にいるのか。
	bcc.b	?jump0			;
	neg.w	d2			;左側の場合。
	addq.w	#2,d0			;d0 == 2 or 3
?jump0:
	add.w	d0,d0			;d0=0/1/2/3
	move.w	yposi_m(a0),d1		;中心位置。
	add.w	(a2,d0.w),d1		;縦位置オフセット。
	move.w	d1,yposi(a0)		;新縦位置。
	add.w	xposi_m(a0),d2		;
	move.w	d2,xposi(a0)		;
	clr.w	yposi+2(a0)		;小数点以下を切り捨てる。
	clr.w	xposi+2(a0)		;ずれるのは困る。
	rts

;-------------------------------
;
;	飛び上がっている。
;

sballmove:
	bsr.w	sballsub
	tst.w	yspeed(a0)	
	bpl.b	?down		
?up:	;上昇
	jsr	speedset	;@@@	bsr.w	speedset	
	move.w	yposi_m(a0),d0	
	subi.w	#$2f,d0		
	cmp.w	yposi(a0),d0	;もとの位置から$30以上あがったか？
	bgt.b	?end		
	jsr	speedset	;@@@	bsr.w	speedset	;まだ上がってないからもう一回移動。
?end:
	rts
?down:	;降下
	jsr	speedset	;@@@	bsr.w	speedset	;移動。
	move.l	actwkadr(a0),a1	;シーソーのアドレス。
	lea	sballtbl,a2	;
	moveq	#0,d0		
	move.b	patno(a1),d0	;0,1,2
	move.w	xposi(a0),d1	;
	sub.w	xposi_m(a0),d1	;
	bcc.b	?jump0		
	addq.w	#2,d0		;d0 == 2 or 3
?jump0:
	add.w	d0,d0		
	move.w	yposi_m(a0),d1	
	add.w	(a2,d0.w),d1	;基本縦位置にオフセットを加える。
	cmp.w	yposi(a0),d1	
	bgt.b	?jump3		;まだシーソーにとどかない。

	move.l	actwkadr(a0),a1		;シーソーについた。
	moveq	#2,d1			;
	tst.w	xspeed(a0)		;どちらを向いているのか。
	bmi.b	?jump			;左
	moveq	#0,d1			;右
?jump:					;
	move.b	d1,sisoo_flag(a1)	;sisoo_fjagを統一する。
	move.b	d1,sisoo_flag(a0)	;
	cmp.b	patno(a1),d1		;パターンナンバーと比較。
	beq.b	?jump2			;同じならば問題はない。

	lea	playerwk,a2		;ソニックを打ち上げる。
	bclr.b	#cd_rideon,cddat(a1)	;ソニックは乗っていたのか？？
	beq.b	?jump1			;いなかった。
	bsr.b	?sub
?jump1:
	lea	playerwk2,a2		;ソニックを打ち上げる。
	bclr.b	#cd_rideon2,cddat(a1)	;ソニックは乗っていたのか？？
	beq.b	?jump2			;いなかった。
	bsr.b	?sub
?jump2:
	clr.w	xspeed(a0)		;スピードを０クリア。
	clr.w	yspeed(a0)		;
	subq.b	#word,r_no0(a0)		;ウエイトに変更。
?jump3:
	rts
?sub:
	move.w	yspeed(a0),yspeed(a2)	;自分のＹスピードを反転して
	neg.w	yspeed(a2)		;ソニックに入れてやる。
	bset.b	#cd_jump,cddat(a2)	;ソニックはジャンプ中だ。
	bclr.b	#cd_rideon,cddat(a2)	;ソニックは何にも乗っていない。
	clr.b	jumpflag(a2)		;jumpflagをクリア。
	move.b	#16,mstno(a2)		;ジャンプ時のmstno
	move.b	#word,r_no0(a2)		;アクションのモードを変更。
	move.w	#$cc,d0			;サウンド。
	jmp	soundset		;

sballtbl:
	dc.w	-$08,-$1c,-$2f,-$1c,-$08
*	dc.l	-$080000,-$1be800,-$2ef000

sballsub:
	move.b	gametimer+1,d0
	andi.b	#3,d0
	bne.b	?jump
	bchg.b	#5,sproffset(a0)
?jump:
	andi.b	#$fe,actflg(a0)
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	bcs.b	?jump2
	ori.b	#$01,actflg(a0)
?jump2:
	rts

;------------------------------------------------------------------------------
sisootbl:
	dc.b	20
	dc.b	20,22,24,26,28,26,24,22
	dc.b	20,19,18,17,16,15,14,13
	dc.b	12,11,10,09,08,07,06,05

	dc.b	04,03,02,01,00,-1,-2,-3
	dc.b	-4,-5,-6,-7,-8,-9,-10,-11
	dc.b	-12,-13,-14,-14,-14,-14,-14,-14
sisootbl2:
	dc.b	05,05,05,05,05,05,05,05
	dc.b	05,05,05,05,05,05,05,05
	dc.b	05,05,05,05,05,05,05,05
	dc.b	05,05,05,05,05,05,05,05
	dc.b	05,05,05,05,05,05,05,05
	dc.b	05,05,05,05,05,05,05,05
;;;	even
;------------------------------------------------------------------------------
sisoopat:
	dc.w	sisoosp0-sisoopat
	dc.w	sisoosp1-sisoopat
	dc.w	sisoosp0-sisoopat
	dc.w	sisoosp1-sisoopat

sisoosp0:
; 2                Hsize 096 Vsize 056
	dc.b	$00,$06+2
; A                Hsize 016 Vsize 016
	spno	$fc,$05,$4014,$f8
; BO               Hsize 008 Vsize 016
	spno	$0c,$01,$2012,$fc

	spno	$e4,$05,$4006,$d0
	spno	$ec,$05,$400a,$e0
	spno	$f4,$05,$400a,$f0
	spno	$fc,$05,$400a,$00
	spno	$04,$05,$400a,$10
	spno	$0c,$05,$400e,$20

sisoosp1:
; 1                Hsize 096 Vsize 056
	dc.b	$00,$06+2
; A                Hsize 016 Vsize 016
	spno	$fc,$05,$4014,$f8
; BO               Hsize 008 Vsize 016
	spno	$0c,$01,$2012,$fc

	spno	$f4,$05,$4000,$d0
	spno	$f4,$05,$4002,$e0
	spno	$f4,$05,$4002,$f0
	spno	$f4,$05,$4002,$00
	spno	$f4,$05,$4002,$10
	spno	$f4,$05,$4800,$20

;------------------------------------------------------------------------------
sballpat:
	dc.w	sballsp0-sballpat
	dc.w	sballsp1-sballpat
sballsp0:
; BALL             Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0000,$f8

sballsp1:
; BALL             Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$2000,$f8

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
