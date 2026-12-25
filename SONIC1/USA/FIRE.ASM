	list	off
	include	equ.lib
	include macro.lib
	list	on

	.public	mfire,fire,firechg,fire6,fire6pat
	.extern	actionsub,frameout,speedset2,patchg
	.extern	soundset,actwkchk,firepat
	.extern	emycol_d,emycol_r,emycol_l,emycol_u,scronchk

yposi_m		equ	$30
firetimer	equ	$32

*	globals	on
;------------------------------------------------------------------------------
;
;	マスターファイアー
;
mfire:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	mfire_move_tbl(pc,d0.w),d1
	jsr	mfire_move_tbl(pc,d1.w)
	bra.w	firefoutchk
mfire_move_tbl:
	dc.w	mfireinit-mfire_move_tbl
	dc.w	mfiremove-mfire_move_tbl
mfiretbl:	;火の玉が発生する時間。1～6
	dc.b	1*30,2*30,3*30,4*30,5*30,6*30
mfireinit:
	addq.b	#word,r_no0(a0)	;アクションを進める。
	move.b	userflag(a0),d0			;userflagの上位４ビットで
	lsr.w	#4,d0				;発生する間隔を設定する。
	andi.w	#$0f,d0				;
	move.b	mfiretbl(pc,d0.w),pattimm(a0)	;
	move.b	pattimm(a0),pattim(a0)		;
	andi.b	#$0f,userflag(a0)		;高さデータを消去。
mfiremove:	;レギュラーの処理。
	subq.b	#1,pattim(a0)		;発生タイミングをみる。
	bne.b	?end			;
	move.b	pattimm(a0),pattim(a0)	;
	bsr.w	scronchk			;スクロール中に存在するか？
	bne.b	?end			;z=0:ok	z=1:no
	bsr.w	actwkchk	;ワークが空いているか？
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#fire_act,actno(a1)		;実際の火の玉を発生させる。
	move.w	xposi(a0),xposi(a1)		;
	move.w	yposi(a0),yposi(a1)		;
	move.b	userflag(a0),userflag(a1)	;userflagをコピー(下位4ビット)
?worknai:
?end:
	rts
;------------------------------------------------------------------------------
;
;	火の玉のアクション
;

fire:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	fire_move_tbl(pc,d0.w),d1
	jsr	fire_move_tbl(pc,d1.w)
	bra.w	actionsub
fire_move_tbl:
	dc.w	fireinit-fire_move_tbl	;初期設定
	dc.w	firemove-fire_move_tbl	;アクション
	dc.w	firedie-fire_move_tbl	;消滅
firetbl:	;スピードのテーブル。
;		0     1     2     3     4    
	dc.w	-$400,-$500,-$600,-$700,-$200
;		5    6     7    8         9
	dc.w	$200,-$200,$200,$000	;,$000
fireinit:
	addq.b	#word,r_no0(a0)	;アクションを進める。
	move.b	#8,sprvs(a0)			;ステータスセット。
	move.b	#8,sprhs(a0)			;
	move.l	#firepat,patbase(a0)		;パターンベースアドレス。

	move.w	#$0345,sproffset(a0)	;
	cmpi.b	#4-1,stageno		;ＺＯＮＥ４だけ
	bne.b	?jump			;スプライトのオフセットが
	move.w	#$0480,sproffset(a0)	;違っている。

?jump:
	move.b	#af_scra,actflg(a0)	;
	move.b	#3,sprpri(a0)		;
	move.b	#$8b,colino(a0)		;
	move.w	yposi(a0),yposi_m(a0)	;

	tst.b	userflag+1(a0)		;ＺＯＮＥ３のボス用。
	beq.s	?pass0			;プライオリティを下げる。
	addq.b	#(5-3),sprpri(a0)	;userflag+1 が $ff になっている。
?pass0:
	moveq	#0,d0				;スピード
	move.b	userflag(a0),d0			;userflagから
	add.w	d0,d0				;縦方向の速度を
	move.w	firetbl(pc,d0.w),yspeed(a0)	;セットアップ。
	move.b	#$10/2,sprhsize(a0)	;横のサイズ。

	cmpi.b	#6,userflag(a0)		;横に飛ぶ火の玉用。( 6,7 )
	bcs.b	?jump2			;
	move.b	#$20/2,sprhsize(a0)	;
	move.b	#2,mstno(a0)		;
	move.w	yspeed(a0),xspeed(a0)	;
	move.w	#0,yspeed(a0)		;


?jump2:
	move.w	#$ae,d0		;シュボッ。
	jsr	soundset	;
firemove:
	moveq	#0,d0
	move.b	userflag(a0),d0
	add.w	d0,d0
	move.w	firekindtbl(pc,d0.w),d1
	jsr	firekindtbl(pc,d1.w)
	bsr.w	speedset2
	lea	firechg,a1
	bsr.w	patchg
firefoutchk:			;フレームアウトのチェック。
	move.w	xposi(a0),d0	;
	andi.w	#$ff80,d0	;
	move.w	scra_h_posit,d1	;
	subi.w	#$0080,d1	;
	andi.w	#$ff80,d1	;
	sub.w	d1,d0		;
	cmpi.w	#$280,d0	;
	bhi.w	frameout	;
	rts
firekindtbl:
	dc.w	fire_ud-firekindtbl		;0 0～3は、基本的に同じ。
	dc.w	fire_ud-firekindtbl		;1 初期のスピードが違うだけ。
	dc.w	fire_ud-firekindtbl		;2 
	dc.w	fire_ud-firekindtbl		;3 
	dc.w	fire_up-firekindtbl		;4
	dc.w	fire_down-firekindtbl		;5
	dc.w	fire_left-firekindtbl		;6
	dc.w	fire_right-firekindtbl		;7
	dc.w	fire_die-firekindtbl		;8


fire_ud:	;下向きの加速度を食らって落ちてくる。
	addi.w	#$0018,yspeed(a0)
	move.w	yposi_m(a0),d0
	cmp.w	yposi(a0),d0
	bcc.b	?jump2
	addq.b	#word,r_no0(a0)		;消滅に変更。
?jump2:
	bclr.b	#cd_down,cddat(a0)
	tst.w	yspeed(a0)
	bpl.b	?jump3
	bset.b	#cd_up,cddat(a0)
?jump3:
	rts

fire_up:	;一定の速度で上がっていく。
	bset.b	#cd_up,cddat(a0)
	bsr.w	emycol_u
	tst.w	d1
	bpl.b	?jump
	move.b	#8,userflag(a0)
	move.b	#1,mstno(a0)
	move.w	#0,yspeed(a0)
?jump:
	rts
fire_down:	;一定の速度で落ちていく。
	bclr.b	#cd_down,cddat(a0)
	bsr.w	emycol_d
	tst.w	d1
	bpl.b	?jump
	move.b	#8,userflag(a0)
	move.b	#1,mstno(a0)
	move.w	#0,yspeed(a0)
?jump:
	rts
fire_left:	;一定の速度で左に進む。
	bset.b	#cd_left,cddat(a0)
	moveq	#-8,d3
	bsr.w	emycol_l
	tst.w	d1
	bpl.b	?jump
	move.b	#8,userflag(a0)
	move.b	#3,mstno(a0)
	move.w	#0,xspeed(a0)
?jump:
	rts
fire_right:	;一定の速度で右に進む。
	bclr.b	#cd_right,cddat(a0)
	moveq	#8,d3
	bsr.w	emycol_r
	tst.w	d1
	bpl.b	?jump
	move.b	#8,userflag(a0)	;
	move.b	#3,mstno(a0)	;
	move.w	#0,xspeed(a0)	;
?jump:
	rts
fire_die:
	rts
firedie:	;消滅。
	bra.w	frameout

;------------------------------------------------------------------------------
;
;	火の玉のパターンチェンジテーブル。マップはyuka.asm。
;

firechg:
	dc.w	firechg0-firechg	;縦用
	dc.w	firechg1-firechg	;
	dc.w	firechg2-firechg	;横用
	dc.w	firechg3-firechg	;
firechg0:
	dc.b	06-1	;timer
	dc.b	00,00+pc_lrrev,01,01+pc_lrrev,-1
firechg1:
	dc.b	06-1	;timer
	dc.b	02,-4	;patchgでr_no0を進めている。
firechg2:
	dc.b	06-1	;timer
	dc.b	03,03+pc_udrev,04,04+pc_udrev,-1
firechg3:
	dc.b	06-1	;timer
	dc.b	05,-4	;patchgでr_no0を進めている。
;------------------------------------------------------------------------------
fire6timer	equ	$30
fire6timer_m	equ	$32
fire6timer_m2	equ	$34
fire6patno	equ	$36
fire6:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	fire6_move_tbl(pc,d0.w),d1
	jmp	fire6_move_tbl(pc,d1.w)
fire6_move_tbl:
	dc.w	fire6init-fire6_move_tbl
	dc.w	fire6move-fire6_move_tbl
fire6init:
	addq.b	#word,r_no0(a0)
	move.l	#fire6pat,patbase(a0)
	move.w	#$83d9,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#1,sprpri(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.b	#$18/2,sprhsize(a0)
	move.b	userflag(a0),d0
	andi.w	#$f0,d0
	add.w	d0,d0
	move.w	d0,fire6timer(a0)
	move.w	d0,fire6timer_m(a0)
	move.b	userflag(a0),d0
	andi.w	#$0f,d0
	lsl.w	#5,d0
	move.w	d0,fire6timer_m2(a0)

	move.b	#10,fire6patno(a0)
	btst.b	#cd_up,cddat(a0)
	beq.b	?end
	move.b	#2,mstno(a0)
	move.b	#21,fire6patno(a0)
?end:
fire6move:
	subq.w	#1,fire6timer(a0)
	bpl.b	?jump2
	move.w	fire6timer_m2(a0),fire6timer(a0)
	bchg.b	#0,mstno(a0)
	beq.b	?jump2
	move.w	fire6timer_m(a0),fire6timer(a0)
	move.w	#$b3,d0
	jsr	soundset
?jump2:
	lea	fire6chg,a1
	bsr.w	patchg
	move.b	#$00,colino(a0)
	move.b	fire6patno(a0),d0
	cmp.b	patno(a0),d0
	bne.b	?jump3
	move.b	#$80+35,colino(a0)
?jump3:
fire6foutchk:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.w	frameout
	bra.w	actionsub

;------------------------------------------------------------------------------
fire6chg:
	dc.w	fire6chg0-fire6chg
	dc.w	fire6chg1-fire6chg
	dc.w	fire6chg2-fire6chg
	dc.w	fire6chg3-fire6chg
fire6chg0:
	dc.b	04-1	;timer
	dc.b	00,01,02,03,04,05,06,07,08,09,10,-2,02
fire6chg1:
	dc.b	01-1	;timer
	dc.b	09,07,05,03,01,00,-2,01
fire6chg2:
	dc.b	04-1	;timer
	dc.b	11,12,13,14,15,16,17,18,19,20,21,-2,02
fire6chg3:
	dc.b	01-1	;timer
	dc.b	20,18,17,15,13,11,-2,01
;------------------------------------------------------------------------------
fire6pat:
	dc.w	fire6sp0-fire6pat
	dc.w	fire6sp1-fire6pat
	dc.w	fire6sp2-fire6pat
	dc.w	fire6sp3-fire6pat
	dc.w	fire6sp4-fire6pat
	dc.w	fire6sp5-fire6pat
	dc.w	fire6sp6-fire6pat
	dc.w	fire6sp7-fire6pat
	dc.w	fire6sp8-fire6pat
	dc.w	fire6sp9-fire6pat
	dc.w	fire6sp10-fire6pat
	dc.w	fire6sp11-fire6pat
	dc.w	fire6sp12-fire6pat
	dc.w	fire6sp13-fire6pat
	dc.w	fire6sp14-fire6pat
	dc.w	fire6sp15-fire6pat
	dc.w	fire6sp16-fire6pat
	dc.w	fire6sp17-fire6pat
	dc.w	fire6sp18-fire6pat
	dc.w	fire6sp19-fire6pat
	dc.w	fire6sp20-fire6pat
	dc.w	fire6sp21-fire6pat
fire6sp0	equ	$
	dc.b	$01
; NOZURU_A         Ｈサイズ 016 Ｖサイズ 016
	dc.b	$28,$05,$40,$14,$fb

fire6sp1	equ	$
	dc.b	$02
; F1               Ｈサイズ 008 Ｖサイズ 016
	dc.b	$20,$01,$00,$00,$fd
; NOZURU_A         Ｈサイズ 016 Ｖサイズ 016
	dc.b	$28,$05,$40,$14,$fb

fire6sp2	equ	$
	dc.b	$02
; F1               Ｈサイズ 008 Ｖサイズ 016
	dc.b	$20,$01,$08,$00,$fc
; NOZURU_A         Ｈサイズ 016 Ｖサイズ 016
	dc.b	$28,$05,$40,$14,$fb

fire6sp3	equ	$
	dc.b	$03
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$10,$06,$00,$02,$f8
; F1               Ｈサイズ 008 Ｖサイズ 016
	dc.b	$20,$01,$00,$00,$fd
; NOZURU_A         Ｈサイズ 016 Ｖサイズ 016
	dc.b	$28,$05,$40,$14,$fb

fire6sp4	equ	$
	dc.b	$03
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$10,$06,$08,$02,$f8
; F1               Ｈサイズ 008 Ｖサイズ 016
	dc.b	$20,$01,$08,$00,$fc
; NOZURU_A         Ｈサイズ 016 Ｖサイズ 016
	dc.b	$28,$05,$40,$14,$fb

fire6sp5	equ	$
	dc.b	$04
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$08,$06,$00,$02,$f8
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$10,$06,$00,$02,$f8
; F1               Ｈサイズ 008 Ｖサイズ 016
	dc.b	$20,$01,$00,$00,$fd
; NOZURU_A         Ｈサイズ 016 Ｖサイズ 016
	dc.b	$28,$05,$40,$14,$fb

fire6sp6	equ	$
	dc.b	$04
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$08,$06,$08,$02,$f8
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$10,$06,$08,$02,$f8
; F1               Ｈサイズ 008 Ｖサイズ 016
	dc.b	$20,$01,$08,$00,$fc
; NOZURU_A         Ｈサイズ 016 Ｖサイズ 016
	dc.b	$28,$05,$40,$14,$fb

fire6sp7	equ	$
	dc.b	$05
; F3               Ｈサイズ 024 Ｖサイズ 032
	dc.b	$f8,$0b,$00,$08,$f4
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$08,$06,$00,$02,$f8
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$10,$06,$00,$02,$f8
; F1               Ｈサイズ 008 Ｖサイズ 016
	dc.b	$20,$01,$00,$00,$fd
; NOZURU_A         Ｈサイズ 016 Ｖサイズ 016
	dc.b	$28,$05,$40,$14,$fb

fire6sp8	equ	$
	dc.b	$05
; F3               Ｈサイズ 024 Ｖサイズ 032
	dc.b	$f8,$0b,$08,$08,$f4
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$08,$06,$08,$02,$f8
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$10,$06,$08,$02,$f8
; F1               Ｈサイズ 008 Ｖサイズ 016
	dc.b	$20,$01,$08,$00,$fc
; NOZURU_A         Ｈサイズ 016 Ｖサイズ 016
	dc.b	$28,$05,$40,$14,$fb

fire6sp9	equ	$
	dc.b	$06
; F3               Ｈサイズ 024 Ｖサイズ 032
	dc.b	$e8,$0b,$00,$08,$f4
; F3               Ｈサイズ 024 Ｖサイズ 032
	dc.b	$f7,$0b,$00,$08,$f4
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$08,$06,$00,$02,$f8
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$0f,$06,$00,$02,$f8
; F1               Ｈサイズ 008 Ｖサイズ 016
	dc.b	$20,$01,$00,$00,$fd
; NOZURU_A         Ｈサイズ 016 Ｖサイズ 016
	dc.b	$28,$05,$40,$14,$fb

fire6sp10	equ	$
	dc.b	$06
; F3               Ｈサイズ 024 Ｖサイズ 032
	dc.b	$e7,$0b,$08,$08,$f4
; F3               Ｈサイズ 024 Ｖサイズ 032
	dc.b	$f8,$0b,$08,$08,$f4
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$07,$06,$08,$02,$f8
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$10,$06,$08,$02,$f8
; F1               Ｈサイズ 008 Ｖサイズ 016
	dc.b	$20,$01,$08,$00,$fc
; NOZURU_A         Ｈサイズ 016 Ｖサイズ 016
	dc.b	$28,$05,$40,$14,$fb

fire6sp11	equ	$
	dc.b	$01
; NOZURU_B         Ｈサイズ 016 Ｖサイズ 016
	dc.b	$28,$05,$40,$18,$f9

fire6sp12	equ	$
	dc.b	$02
; NOZURU_B         Ｈサイズ 016 Ｖサイズ 016
	dc.b	$28,$05,$40,$18,$f9
; F1               Ｈサイズ 008 Ｖサイズ 016
	dc.b	$20,$01,$00,$00,$fd

fire6sp13	equ	$
	dc.b	$02
; NOZURU_B         Ｈサイズ 016 Ｖサイズ 016
	dc.b	$28,$05,$40,$18,$f9
; F1               Ｈサイズ 008 Ｖサイズ 016
	dc.b	$20,$01,$08,$00,$fc

fire6sp14	equ	$
	dc.b	$03
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$10,$06,$00,$02,$f8
; NOZURU_B         Ｈサイズ 016 Ｖサイズ 016
	dc.b	$28,$05,$40,$18,$f9
; F1               Ｈサイズ 008 Ｖサイズ 016
	dc.b	$20,$01,$00,$00,$fd

fire6sp15	equ	$
	dc.b	$03
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$10,$06,$08,$02,$f8
; NOZURU_B         Ｈサイズ 016 Ｖサイズ 016
	dc.b	$28,$05,$40,$18,$f9
; F1               Ｈサイズ 008 Ｖサイズ 016
	dc.b	$20,$01,$08,$00,$fc

fire6sp16	equ	$
	dc.b	$04
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$08,$06,$00,$02,$f8
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$10,$06,$00,$02,$f8
; NOZURU_B         Ｈサイズ 016 Ｖサイズ 016
	dc.b	$28,$05,$40,$18,$f9
; F1               Ｈサイズ 008 Ｖサイズ 016
	dc.b	$20,$01,$00,$00,$fd

fire6sp17	equ	$
	dc.b	$04
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$08,$06,$08,$02,$f8
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$10,$06,$08,$02,$f8
; NOZURU_B         Ｈサイズ 016 Ｖサイズ 016
	dc.b	$28,$05,$40,$18,$f9
; F1               Ｈサイズ 008 Ｖサイズ 016
	dc.b	$20,$01,$08,$00,$fc

fire6sp18	equ	$
	dc.b	$05
; F3               Ｈサイズ 024 Ｖサイズ 032
	dc.b	$f8,$0b,$00,$08,$f4
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$08,$06,$00,$02,$f8
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$10,$06,$00,$02,$f8
; NOZURU_B         Ｈサイズ 016 Ｖサイズ 016
	dc.b	$28,$05,$40,$18,$f9
; F1               Ｈサイズ 008 Ｖサイズ 016
	dc.b	$20,$01,$00,$00,$fd

fire6sp19	equ	$
	dc.b	$05
; F3               Ｈサイズ 024 Ｖサイズ 032
	dc.b	$f8,$0b,$08,$08,$f4
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$08,$06,$08,$02,$f8
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$10,$06,$08,$02,$f8
; NOZURU_B         Ｈサイズ 016 Ｖサイズ 016
	dc.b	$28,$05,$40,$18,$f9
; F1               Ｈサイズ 008 Ｖサイズ 016
	dc.b	$20,$01,$08,$00,$fc

fire6sp20	equ	$
	dc.b	$06
; F3               Ｈサイズ 024 Ｖサイズ 032
	dc.b	$e8,$0b,$00,$08,$f4
; F3               Ｈサイズ 024 Ｖサイズ 032
	dc.b	$f7,$0b,$00,$08,$f4
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$08,$06,$00,$02,$f8
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$0f,$06,$00,$02,$f8
; NOZURU_B         Ｈサイズ 016 Ｖサイズ 016
	dc.b	$28,$05,$40,$18,$f9
; F1               Ｈサイズ 008 Ｖサイズ 016
	dc.b	$20,$01,$00,$00,$fd

fire6sp21	equ	$
	dc.b	$06
; F3               Ｈサイズ 024 Ｖサイズ 032
	dc.b	$e7,$0b,$08,$08,$f4
; F3               Ｈサイズ 024 Ｖサイズ 032
	dc.b	$f8,$0b,$08,$08,$f4
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$07,$06,$08,$02,$f8
; F2               Ｈサイズ 016 Ｖサイズ 024
	dc.b	$10,$06,$08,$02,$f8
; NOZURU_B         Ｈサイズ 016 Ｖサイズ 016
	dc.b	$28,$05,$40,$18,$f9
; F1               Ｈサイズ 008 Ｖサイズ 016
	dc.b	$20,$01,$08,$00,$fc

;------------------------------------------------------------------------------
	end
