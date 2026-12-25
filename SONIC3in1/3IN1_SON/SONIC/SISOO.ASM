	list off
	include	equ.lib
	include macro.lib
	list on

	.public	sisoo,sisoopat,sballpat
	.extern	frameout,actionsub,rideonchk_t,ridechk,rideplayset_t
	.extern	speedset,actwkchk2,soundset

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
	move.w	xposi_m(a0),d0	;
	andi.w	#$ff80,d0	;横位置からフレームアウトを判断。
	move.w	scra_h_posit,d1	;
	subi.w	#$0080,d1	;
	andi.w	#$ff80,d1	;
	sub.w	d1,d0		;
	bmi.w	frameout	;
	cmpi.w	#$280,d0	;
	bhi.w	frameout	;
	bra.w	actionsub	;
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
	move.w	#$0374,sproffset(a0)	;スプライトオフセット。
	ori.b	#af_scra,actflg(a0)	;スクロールに乗る。
	move.b	#4,sprpri(a0)		;プライオリティをセット。
	move.b	#$60/2,sprhsize(a0)	;横サイズ。
	move.w	xposi(a0),xposi_m(a0)	;基本位置。

		tst.b	userflag(a0)	;ボス４用の物か？
		bne.s	?worknai	;そうだ。

	bsr.w	actwkchk2		;鉄球を産む。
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
	move.b	sisoo_flag(a0),d1	;傾いている方向を取り出す。
	bsr.w	sisoosub2		;
	lea	sisootbl,a2		;コリジョンテーブルのアドレス。
	btst.b	#0,patno(a0)		;　但し、横２ドットおき。
	beq.b	?jump			;
	lea	sisootbl2,a2		;水平の場合のコリジョンテーブル。
?jump:					
	lea	playerwk,a1		
	move.w	yspeed(a1),yspeed_m(a0)	;プレイヤーのスピードをコピー。
	move.w	#$60/2,d1		;コリジョンをとる横幅の大きさ。
	jsr	rideonchk_t		
	rts

;-------------------------------
;
;	シーソーにプレイヤーが乗った。
;

sisooride:			
	bsr.w	sisoosub	
	lea	sisootbl,a2	;コリジョンテーブル。
	btst.b	#0,patno(a0)	;傾いているのか？
	beq.b	?jump		
	lea	sisootbl2,a2	;水平の場合のコリジョン。
?jump:
	move.w	#$60/2,d1	;
	jsr	ridechk		;のってるか～い。
	move.w	#$60/2,d1	;
	move.w	xposi(a0),d2	;
	jsr	rideplayset_t	;
	rts			

;-------------------------------
;
;	シーソー共通部分。①
; sisooride だけからコールされるのでプレイヤーは乗っている。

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
	move.w	#$04f0,sproffset(a0)	;オフセットデータ。
	ori.b	#af_scra,actflg(a0)	;スクロールに乗る。
	move.b	#4,sprpri(a0)		;内部的なプライオリティ。
	move.b	#$8b,colino(a0)		;コリジョンのデータ。
	move.b	#$18/2,sprhsize(a0)	;横の大きさ。
	move.w	xposi(a0),xposi_m(a0)	;中心ポジションを保持。
	addi.w	#$28,xposi(a0)		;
	move.w	yposi(a0),yposi_m(a0)	;
*	subi.w	#$08,yposi(a0)		;
	move.b	#1,patno(a0)		;パターンナンバーをセット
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
	tst.w	yspeed(a0)	
	bpl.b	?down		
?up:	;上昇
	bsr.w	speedset	
	move.w	yposi_m(a0),d0	
	subi.w	#$2f,d0		
	cmp.w	yposi(a0),d0	;もとの位置から$30以上あがったか？
	bgt.b	?end		
	bsr.w	speedset	;まだ上がってないからもう一回移動。
?end:
	rts
?down:	;降下
	bsr.w	speedset	;移動。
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
	bgt.b	?jump2		;まだシーソーにとどかない。
*	move.w	yposi_m(a0),d0
*	subi.w	#$2f,d0
*	cmp.w	yposi(a0),d0
*	bhi.b	?jump2
*	move.w	yposi_m(a0),yposi(a0)
	move.l	actwkadr(a0),a1		;シーソーについた。
	moveq	#2,d1			;
	tst.w	xspeed(a0)		;どちらを向いているのか。
	bmi.b	?jump			;左
	moveq	#0,d1			;右
?jump:					;
	move.b	d1,sisoo_flag(a1)	;sisoo_fjagを統一する。
	move.b	d1,sisoo_flag(a0)	;
	cmp.b	patno(a1),d1		;パターンナンバーと比較。
	beq.b	?jump1			;同じならば問題はない。

	bclr.b	#cd_rideon,cddat(a1)	;ソニックは乗っていたのか？？
	beq.b	?jump1			;いなかった。
	clr.b	r_no1(a1)		;本体のアクションを操作。①
	move.b	#word,r_no0(a1)		;			 ②

	lea	playerwk,a2		;ソニックを打ち上げる。
	move.w	yspeed(a0),yspeed(a2)	;自分のＹスピードを反転して
	neg.w	yspeed(a2)		;ソニックに入れてやる。
	bset.b	#cd_jump,cddat(a2)	;ソニックはジャンプ中だ。
	bclr.b	#cd_rideon,cddat(a2)	;ソニックは何にも乗っていない。
	clr.b	jumpflag(a2)		;jumpflagをクリア。
	move.b	#16,mstno(a2)		;ジャンプ時のmstno
	move.b	#word,r_no0(a2)		;アクションのモードを変更。
	move.w	#$cc,d0			;サウンド。
	jsr	soundset		;
?jump1:
	clr.w	xspeed(a0)		;スピードを０クリア。
	clr.w	yspeed(a0)		;
	subq.b	#word,r_no0(a0)		;ウエイトに変更。
?jump2:
	rts
sballtbl:
	dc.w	-$08,-$1c,-$2f,-$1c,-$08
*	dc.l	-$080000,-$1be800,-$2ef000

;------------------------------------------------------------------------------
sisootbl:
	dc.b	20+16
	dc.b	20+16,22+16,24+16,26+16,28+16,26+16,24+16,22+16
	dc.b	20+16,19+16,18+16,17+16,16+16,15+16,14+16,13+16
	dc.b	12+16,11+16,10+16,09+16,08+16,07+16,06+16,05+16

	dc.b	04+16,03+16,02+16,01+16,00+16,15,14,13
	dc.b	12,11,10,09,08,07,06,05
	dc.b	04,03,02,02,02,02,02	*,02
sisootbl2:
	dc.b	21,21,21,21,21,21,21,21
	dc.b	21,21,21,21,21,21,21,21
	dc.b	21,21,21,21,21,21,21,21
	dc.b	21,21,21,21,21,21,21,21
	dc.b	21,21,21,21,21,21,21,21
	dc.b	21,21,21,21,21,21,21,21
;------------------------------------------------------------------------------
sisoopat:
	dc.w	sisoosp0-sisoopat
	dc.w	sisoosp1-sisoopat
	dc.w	sisoosp0-sisoopat
	dc.w	sisoosp1-sisoopat

sisoosp0	equ	$
; SISO01           Ｈサイズ 096 Ｖサイズ 056
	dc.b	$07

	dc.b	$d4,$06,$00,$00,$d0+3
	dc.b	$dc,$06,$00,$06,$e0+3
	dc.b	$e4,$04,$00,$0c,$f0+3
	dc.b	$ec,$0d,$00,$0e,$f0+3
	dc.b	$fc,$08,$00,$16,$f8+3
	dc.b	$f4,$06,$00,$06,$10+3
	dc.b	$fc,$05,$00,$19,$20+3

sisoosp1	equ	$
; SISO02           Ｈサイズ 096 Ｖサイズ 024
	dc.b	$04

	dc.b	$e4+$2,$0a,$00,$1d,$d0
	dc.b	$e4+$2,$0a,$00,$23,$e8	*	dc.b	$e4,$06,$00,$26,$f0
	dc.b	$e4+$2,$0a,$08,$23,$00
	dc.b	$e4+$2,$0a,$08,$1d,$18

	comment				@
sisoosp2	equ	$
; SISO01           Ｈサイズ 096 Ｖサイズ 056
	dc.b	$07

	dc.b	$d4,$06,$08,$00,$20	*d0
	dc.b	$dc,$06,$08,$06,$10	*e0
	dc.b	$e4,$04,$08,$0c,$00	*f0
	dc.b	$ec,$0d,$08,$0e,$f0	*f0
	dc.b	$fc,$08,$08,$16,$f0	*f8
	dc.b	$f4,$06,$08,$06,$e0	*10
	dc.b	$fc,$05,$08,$19,$d0	*20

*0110	01000	010000	10
*0110	01000	010000	10
*0100	01000	010000	10
*1101	11000	100000	20
*1000	10000	011000	18
*0110	01000	010000	10
*0101	01000	010000	10
					@
sballpat:
	dc.w	sballsp0-sballpat
	dc.w	sballsp1-sballpat
sballsp0	equ	$
; B01              Ｈサイズ 024 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$0a,$00,$00,$f4

sballsp1	equ	$
; B02              Ｈサイズ 024 Ｖサイズ 024
	dc.b	$01

	dc.b	$f4,$0a,$00,$09,$f4

;------------------------------------------------------------------------------
	end

	comment				@
	lea	sballtbl,a2
	moveq	#0,d0
	move.b	patno(a1),d0
	move.w	xposi(a0),d1
	sub.w	xposi_m(a0),d1
	bcc.b	?jump0
	subq.w	#2,d0
	neg.w	d0
?jump0:
	lsl.w	#2,d0
	moveq	#0,d1
	move.w	yposi_m(a0),d1
	swap	d1
	add.l	(a2,d0.w),d1
	move.l	d1,yposi(a0)
					@

	move.l	actwkadr(a0),a1
	lea	sballtbl,a2
	moveq	#0,d0
	move.b	patno(a1),d0
	move.w	xposi(a0),d1
	sub.w	xposi_m(a0),d1
	bcc.b	?jump0
	addq.w	#2,d0
?jump0:
	add.w	d0,d0
	move.w	yposi_m(a0),d1
	add.w	(a2,d0.w),d1
	cmp.w	yposi(a0),d1
	bcc.b	?end
