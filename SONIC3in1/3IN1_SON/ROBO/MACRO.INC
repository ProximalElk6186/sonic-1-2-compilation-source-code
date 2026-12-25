;==========================
;	マクロ定義
;==========================
	
;--------------------------
;	８０系互換
;--------------------------
push	macro	_reg
	movem.l	_reg,-(sp)
	endm
	
pop	macro	_reg
	movem.l	(sp)+,_reg
	endm
	
;-------------------------------------
;	グラフィックデータ設定
;-------------------------------------
load	macro	_0,_1
	dc.l	_0		; data address
	dc.w	_1		; v-ram address
	endm
	
;---------------------------------
;	パレットデータ設定
;---------------------------------
pal	macro	_0,_1,_2,_3,_4,_5,_6,_7
	db	(_0*2).mod.16
	db	((_0/8)+(_1*32)).and.11101110b
	db	(_2*2).mod.16
	db	((_2/8)+(_3*32)).and.11101110b
	db	(_4*2).mod.16
	db	((_4/8)+(_5*32)).and.11101110b
	db	(_6*2).mod.16
	db	((_6/8)+(_7*32)).and.11101110b
	endm
	
;--------------------------------------
;           メモリ割り当て
;--------------------------------------
ws	macro	_size,_label
_label	equ	_adr
_adr	defl	_adr+_size
	endm
	
;--------------------------------------------------
;	シーケンシャル制御コマンドコード設定
;--------------------------------------------------
cmd	macro	_label
	public	cmd_|_label
	dc.l	_label
cmd_|_label	defl	_cmdnum
_cmdnum		defl	_cmdnum+1
	endm
	
;----------------------------
;	Ｚ８０の制御
;----------------------------
z80start	macro
;	nop

	move.w	#$000,z80req
?lp#
	nop
	nop
	nop
	nop
	btst.b	#$0,z80req
	beq.b	?lp#
	endm
	
z80stop		macro
;	nop

	move.w	#$100,z80req
?lp#:
	nop
	nop
	nop
	nop
	btst.b	#$0,z80req
	bne	?lp#
	endm

z80reset	macro
	move.w	#0,z80rst
	endm

z80reset_off	macro
	move.w	#$100,z80rst
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	nop
	endm
	
	
;---------------------------------
;	割り込み禁止／許可
;---------------------------------
phsr	macro			; SR push
	move.w	sr,-(sp)
	endm
	
plsr	macro			; SR pop
	move.w	(sp)+,sr
	endm
	
di	macro
	ori	#0000011100000000b,sr
	endm
	
ei	macro
	andi	#1111100011111111b,sr
	endm
	
;--------------------------------
;	画面表示 ON / OFF
;--------------------------------
tvon	macro
	lea	regsv+1,a0
	ori.b	#01000000b,(a0)
	move.w	#($80+1)*256,d0
	move.b	(a0),d0
	move.w	d0,vdp_control
	endm
	
tvoff	macro
	lea	regsv+1,a0
	andi.b	#10111111b,(a0)
	move.w	#($80+1)*256,d0
	move.b	(a0),d0
	move.w	d0,vdp_control
	endm
	
;---------------------------------------
;	ＶＤＰレジスタへの書き込み
;---------------------------------------
wrtvdp	macro	_reg,	_dat
	move.w	#($80+_reg)*$100+_dat,vdp_control
	move.b	#_dat,regsv+_reg
	endm
	
;--------------------------------------------
;	アドレスインクリメント値の設定
;--------------------------------------------
setstep	macro	_dat
	move.w	#($80+15)*$100+_dat,vdp_control
	move.b	#_dat,regsv+15
	endm
	
;------------------------------------
;	ＶＲＡＭ書き込み設定
;------------------------------------
wrtvram	macro	_a
	move.w	#(((_a).and.$3fff)+$4000),vdp_control
	move.w	#((_a)/$4000).and.$0003,vdp_control
	endm
	
wrtcram	macro	_a
	move.l	#(((_a).and.$7f)+$c000)*$10000,vdp_control
	endm
	
wrtsram	macro	_a
	move.l	#(((_a).and.$7f)+$4000)*$10000+$10,vdp_control
	endm
	
;------------------------------------
;       ＶＲＡＭ読み込み設定
;------------------------------------
rdvram	macro	_a
	move.w	#((_a).and.$3fff),vdp_control
	move.w	#((_a)/$4000).and.$0003,vdp_control
	endm
	
rdcram	macro	_a
	move.l	#((_a).and.$7f)*$10000+$20,vdp_control
	endm
	
rdvsram	macro	_a
	move.l	#((_a).and.$7f)*$10000+$10,vdp_control
	endm
	
;--------------------------------
;	キャリフラグの操作
;--------------------------------
stc	macro
	ori	#$0001,sr
	endm
	
clc	macro
	andi	#$fffe,sr
	endm
	
;------------------------------
;	ＤＭＡ転送(vram)
;------------------------------
dmavram	macro	_sadr,_dadr,_length			; VRAMへの転送
	
	;setstep	2
	lea	vdp_control,a0
	
	move.w	#$8100,d0
	move.b	regsv+1,d0
	ori.b	#00010000b,d0
	move.w	d0,(a0)					;dma on
	
	move.w	#(($80+20)*$100+(.high.(_length))),(a0)
	move.w	#($80+19)*$100+((_length).and.$ff),(a0)
	
_dat	set	((_sadr).shr.1).and.$ffff
	move.w	#(($80+22)*$100+.high._dat),(a0)
	move.w	#(80h+21)*100h+(_dat.and.$ff),(a0)
	move.w	#($80+23)*$100+(((_sadr).shr.17).and.$7f),(a0)
	
	move.w	#$4000.or.($3fff.and.(_dadr)),(a0)
	move.w	#$80.or.((_dadr).shr.14),dmabuf
	
	z80stop
	move.w	dmabuf,(a0)
	
	move.w	#$8100,d0
	move.b	regsv+1,d0
	move.w	d0,(a0)					;dma off
	z80start
	endm
	
;------------------------------
;	ＤＭＡ転送(cram)
;------------------------------
dmacram	macro	_sadr,_dadr,_length			; CRAMへの転送
	
	;setstep	2
	lea	vdp_control,a0
	
	move.w	#$8100,d0
	move.b	regsv+1,d0
	ori.b	#00010000b,d0
	move.w	d0,(a0)					;dma on
	
	move.w	#(($80+20)*$100+(.high.(_length))),(a0)
	move.w	#($80+19)*$100+((_length).and.$ff),(a0)
	
_dat	set	((_sadr).shr.1).and.$ffff
	move.w	#(($80+22)*$100+.high._dat),(a0)
	move.w	#(80h+21)*100h+(_dat.and.$ff),(a0)
	move.w	#($80+23)*$100+(((_sadr).shr.17).and.$7f),(a0)
	
	move.w	#$c000.or.($3fff.and.(_dadr)),(a0)
	move.w	#$80.or.((_dadr).shr.14),dmabuf
	
	z80stop
	move.w	dmabuf,(a0)
	
	move.w	#$8100,d0
	move.b	regsv+1,d0
	move.w	d0,(a0)					;dma off
	z80start
	endm
	
;------------------------------
;	ＤＭＡ転送(sram)
;------------------------------
dmasram	macro	_sadr,_dadr,_length			; SRAMへの転送
	
	;setstep	2
	lea	vdp_control,a0
	
	move.w	#$8100,d0
	move.b	regsv+1,d0
	ori.b	#00010000b,d0
	move.w	d0,(a0)					;dma on
	
	move.w	#(($80+20)*$100+(.high.(_length))),(a0)
	move.w	#($80+19)*$100+((_length).and.$ff),(a0)
	
_dat	set	((_sadr).shr.1).and.$ffff
	move.w	#(($80+22)*$100+.high._dat),(a0)
	move.w	#(80h+21)*100h+(_dat.and.$ff),(a0)
	move.w	#($80+23)*$100+(((_sadr).shr.17).and.$7f),(a0)
	
	move.w	#$4000.or.($3fff.and.(_dadr)),(a0)
	move.w	#$90.or.((_dadr).shr.14),dmabuf
	
	z80stop
	move.w	dmabuf,(a0)
	
	move.w	#$8100,d0
	move.b	regsv+1,d0
	move.w	d0,(a0)					;dma off
	z80start
	endm
	
;
;  ＤＭＡ　ｅｎａｂｌｅ
;
;	破壊レジスタ: d0.w
;
DMA_EN	macro
dmawait0#
;	move.w	vdp_control,d0
;	btst	#1,d0		; dma ok ?
;	bne.s	dmawait0#
	move.w	#($80+1)*$100,d0
	move.b	regsv+1,d0
	ori.b	#00010000b,d0			; set M1 bit
	move.b	d0,regsv+1
	move.w	d0,vdp_control
	endm

;  ＤＭＡ　ｄｉｓａｂｌｅ
;
;	破壊レジスタ: d0.w
;
DMA_DI	macro
dmawait#
	move.w	vdp_control,d0
	btst	#1,d0		; dma ok ?
	bne.s	dmawait#

	move.w	#($80+1)*$100,d0
	move.b	regsv+1,d0
	and.b	#11101111b,d0
	move.b	d0,regsv+1
	move.w	d0,vdp_control
	z80start
	endm

;
; インクリメントデータを変更する
;
INCREMENT macro	incdata
	move.w	#$8f00+incdata,vdp_control
	move.b	#incdata,regsv+15
	endm

;-------------------------------------------------------------------- ;
;
;	ＤＭＡバッファの転送データに従ってＤＭＡ転送を行う
;
;	破壊: d0.w/d1.w/d2.w/a0.l/a1.l
;
;	DMA_EN
;	move.w	(a0)+,(a1)	; オートインクリメント量。
;	move.l	(a0)+,(a1)	; 転送ワード数
;	move.l	(a0)+,(a1)	; ソースアドレス
;	move.l	(a0)+,(a1)	; ディストネーションアドレス
;	z80stop
;	move.w	(a0)+,(a1)	; (ハードのバグにより、最後の設定はワードアクセスでなければならない。)
;	DMA_DI
;	dbra	d2,dmatrn_lp
;	clr.w	dma_entry
;	INCREMENT 2		; オートインクリメント量を２に戻す。
;
DMA_MEM	macro
dmawait#
	move.w	vdp_control,d0
	btst	#1,d0		; dma ok ?
	bne.s	dmawait#

	move.w	dma_entry,d2
	beq.w	dmamem_exit
	lsr.w	#4,d2
	subq.w	#1,d2		; for dbra
	lea	dma_buf,a0
	lea	vdp_control,a1
dmatrn_lp
	DMA_EN
	move.w	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	z80stop
	move.w	(a0)+,(a1)
	DMA_DI
	dbra	d2,dmatrn_lp
	clr.w	dma_entry
	INCREMENT 2
dmamem_exit
	endm


Scratch		equ	$ff0000
__REG15	equ	8f00h		-- インクリメントデータ（８ビットでポストインクリメント量を指定）
__REG19	equ	9300h		-- ＤＭＡレングスカウンタ下位
__REG20	equ	9400h		-- ＤＭＡレングスカウンタ上位
__REG21	equ	9500h		-- ＤＭＡソースアドレス下位 (SA8~SA1)
__REG22	equ	9600h		-- ＤＭＡソースアドレス中位 (SA16~SA9)
__REG23	equ	9700h		-- ＤＭＡソースアドレス上位 (SA22~SA17) ＆ ＤＭＡモード
DMA_DST_VRAM	equ	$40000080	;	FEDCBA9876543210FEDCBA9876543210
DMA_DST_CRAM	equ	$c0000080	;	|||            ||      || ||||||_____ DA15,DA14         
DMA_DST_VSRM	equ	$40000090	;	|||            ||      || ||||_______ 0 0
;						|||            ||      || ||_________ CD2
;						|||            ||      ||_|__________ 1 0 0
;						|||            ||______|_____________ 0 0 0 0 0 0 0 0
;						|||____________|_____________________ DA13 ~ DA0
;						||___________________________________ CD1,CD0
;	CD2,CD1,CD0
;	 0   0   1  =  VRAM
;	 0   1   1  =  CRAM
;	 1   0   1  =  VSRAM
DMA_MODE_FILL	equ	$80

;
; メモリ～ＶＲＡＭ　ＤＭＡ転送のパラメータをＤＭＡバッファにセットする
;
;	src_adr は直値又はｄ０レジスタで与える。
;
;	破壊レジスタ: src_adr が直値の場合......a0.l
;			        ｄ０ の場合.....d0.l/d1.l/a0.l
;
DMA_SET_V macro src_adr,dst_adr,size,inc
	lea	dma_buf,a0
	add.w	dma_entry,a0
	move.w	#__REG15+inc,(a0)+
	move.l	#((__REG20+size.shr.9).shl.16)+(__REG19+($ff&size/2)),(a0)+	; length set
  ifsame  src_adr,d0
	lsr.l	#1,d0
	move.l	d0,d1
	lsr.w	#8,d0
	swap	d0
	move.w	d1,d0
	and.w	#$ff,d0
	add.l	#__REG22.shl.16+__REG21,d0
	swap	d1
	and.w	#$7f,d1
	add.w	#__REG23,d1
	move.l	d0,(a0)+							; src_adrs
	move.w	d1,(a0)+							; dir
  else
	move.l	#((__REG22+($ffff&(Scratch.or.src_adr)/2).shr.8).shl.16)+(__REG21+($ff&src_adr/2)),(a0)+	; src_adr
	move.w	#__REG23+($7f&(Scratch.or.src_adr)/2.shr.16),(a0)+				; dir
  endif
	move.l	#DMA_DST_VRAM+(($3fff&dst_adr).shl.16)+(dst_adr.shr.14),(a0)	; dist.adr DA15,DA14
	add.w	#16,dma_entry
	endm

;
; メモリ～ＣＲＡＭ　ＤＭＡ転送のパラメータをＤＭＡバッファにセットする
;
DMA_SET_C macro src_adr,dst_adr,size
	lea	dma_buf,a0
	add.w	dma_entry,a0
	move.w	#__REG15+2,(a0)+						; increment
	move.l	#((__REG20+size.shr.9).shl.16)+(__REG19+($ff&size/2)),(a0)+
	move.l	#((__REG22+($ffff&(Scratch.or.src_adr)/2).shr.8).shl.16)+(__REG21+($ff&src_adr/2)),(a0)+	; src_adr
	move.w	#__REG23+($7f&(Scratch.or.src_adr)/2.shr.16),(a0)+				; dir
	move.l	#DMA_DST_CRAM+(($3fff&dst_adr).shl.16)+(dst_adr.shr.14),(a0)
	add.w	#16,dma_entry
	endm

;
; メモリ～ＶＳＲＡＭ　ＤＭＡ転送のパラメータをＤＭＡバッファにセットする
;
;	src_adr は直値又はｄ０レジスタで与える。
;
;	破壊レジスタ: src_adr が直値の場合......a0.l
;			        ｄ０ の場合.....d0.l/d1.l/a0.l
;
DMA_SET_S macro src_adr,dst_adr,size,inc
	lea	dma_buf,a0
	add.w	dma_entry,a0
	move.w	#__REG15+inc,(a0)+
	move.l	#((__REG20+size.shr.9).shl.16)+(__REG19+($ff&size/2)),(a0)+
  ifsame  src_adr,d0
	lsr.l	#1,d0
	move.l	d0,d1
	lsr.w	#8,d0
	swap	d0
	move.w	d1,d0
	and.w	#$ff,d0
	add.l	#__REG22.shl.16+__REG21,d0
	swap	d1
	and.w	#$7f,d1
	add.w	#__REG23,d1
	move.l	d0,(a0)+							; src_adrs
	move.w	d1,(a0)+							; dir
  else
	move.l	#((__REG22+($ffff&(Scratch.or.src_adr)/2).shr.8).shl.16)+(__REG21+($ff&src_adr/2)),(a0)+	; src_adr
	move.w	#__REG23+($7f&(Scratch.or.src_adr)/2.shr.16),(a0)+				; dir
  endif
	move.l	#DMA_DST_VSRM+(($3fff&dst_adr).shl.16)+(dst_adr.shr.14),(a0)
	add.w	#16,dma_entry
	endm


DMA_FILL macro	stadr,size,fildat
	lea	vdp_control,a0
	INCREMENT 1
	move.l	#(__REG20+(size.shr.8)).shl.16+(__REG19+($ff&size)),(a0)
	move.w	#__REG23+DMA_MODE_FILL,(a0)
;lp#
;	btst.b	#1,1(a0)
;	bne.s	lp#
	move.w	#($4000+($3fff&stadr)),(a0)
	move.w	#($80+(stadr.shr.14)),(a0)
;	move.w	#fildat,-(sp)
;	move.w	(sp)+,-4(a0)
	move.w	#fildat,-4(a0)
lp1#
	move.w	(a0),d7
	andi.w	#2,d7
;	btst.b	#1,1(a0)
	bne.s	lp1#

	INCREMENT 2
	endm
