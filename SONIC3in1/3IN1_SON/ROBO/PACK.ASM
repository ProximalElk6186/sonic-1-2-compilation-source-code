
;=========================================================================
;	圧縮データ展開関係のパッケージ
;=========================================================================

	include	macro.inc
	include symbol.asm

;------------[ Global symbols ]--------------------------------------

	global	bitdev	; ビットデーターからバイトテーブルを参照してＶＲＡＭにライトする。(ＸＯＲモード対応版)
	global	bitdevr	; ビットデーターからバイトテーブルを参照してＲＡＭにライトする。(ＸＯＲモード対応版)
	global	mapdevr_box ; 箱型マップデータをＲＡＭへ展開
	global	boxwrt	; ボックスライト（ＶＲＡＭ）
	global	clr_scrA		; スクロールＡ ＶＲＡＭクリア
	global	clr_scrB		; スクロールＢ ＶＲＡＭクリア
	global	clr_window		; ウィンドウＶＲＡＭクリア
	global	clr_ALL			; ＶＲＡＭクリア

;------------[ External symbols ]------------------------------------

;------------[ Macro ]-----------------------------------------------
;
;   データレジスタで示される書き込みＶＲＡＭアドレスをＶＤＰにセットする。
;
;	破壊: パラメータに使用されたデータレジスタ
;
__VRAM_WRITE	equ	040000000h

VRAM_WRX macro	dreg
	and.l	#0ffffh,dreg
	add.l	dreg,dreg
	add.l	dreg,dreg
	lsr.w	#2,dreg
	swap	dreg
	add.l	#__VRAM_WRITE,dreg
	move.l	dreg,vdp_control
	endm

;-------------------------------------------------------------
;	ビットデーターからバイトテーブルを参照して
;	ＶＲＡＭにライトする。	(ＸＯＲモード対応版)
;-------------------------------------------------------------
;	in	a0.l = source data address
;		d0.w = VRAM address
;	out	-
;	break	nothing
;-------------------------------------------------------------
;[memo]
;	あらかじめアドレスをセットアップしておく
;	スクラッチラムとして＄２００必要
;
;	d0 -- temp
;	d1 -- temp
;	d2 -- eor data
;	d3 -- 8 to 1, number of empty nibbles in d4
;	d4 -- accumulate 8 color nibbles
;	d5 -- bit data
;	d6 -- number of good bits of data, 9 to 16
;	d7 -- scratch
;	a0 -- data source, byte access only
;	a1 -- base of interpretation table
;	a3 -- increment, 0 or 4
;	a4 -- ram destination or vdp_data
;	a5 -- number of remaining long words to write
;-------------------------------------------------------------
bitdev:
	movem.l	d0-d7/a0-a5,-(sp)
	VRAM_WRX d0
	lea.l	bitdevvdp,a3
	lea.l	vdp_data,a4		; ＶＤＰアクセスポート
	bra.b	bitboth
;-------------------------------------------------------------
;	ビットデーターからバイトテーブルを参照して
;	ＲＡＭにライトする。	(ＸＯＲモード対応版)
;-------------------------------------------------------------
;	in	a0.l = source data address
;		a4.l = work ram address
;	out	-
;	break	nothing
;-------------------------------------------------------------
bitdevr:
	movem.l	d0-d7/a0-a5,-(sp)
	lea.l	bitdevram,a3
bitboth:
	di
	lea.l	bitdevwk,a1
	move.w	(a0)+,d2
	lsl.w	#1,d2
	bcc.b	?10
	adda.w	#10,a3
?10:
	lsl.w	#2,d2
	move.w	d2,a5
	moveq	#8,d3
	moveq	#0,d2
	moveq	#0,d4

	bsr.w	setupinterptab

;	readinit -- initialize for future reads
readinit:
	bsr	readbitsinit

fetchdata:
	moveq	#8,d0
	bsr	readbits
	cmp.w	#$fc,d1
	bcc.b	specialcode
	add.w	d1,d1
	move.b	0(a1,d1.w),d0
	ext.w	d0
	bsr	advptr
	move.b	1(a1,d1.w),d1

;	write the data, maybe all done
writedata:
	move.w	d1,d0
	and.w	#$000f,d1
	and.w	#$00f0,d0
	lsr.w	#4,d0
writedata1:
	lsl.l	#4,d4
	or.b	d1,d4
	sub.w	#1,d3
	bne.b	writedata3
	jmp	(a3)
writedata2:
	moveq	#0,d4
	moveq	#8,d3
writedata3:
	dbra	d0,writedata1
	bra.b	fetchdata
specialcode:
	moveq	#6,d0
	bsr	advptr
	moveq	#7,d0
	bsr	readadv
	bra.b	writedata
bitdevvdp:
	move.l	d4,(a4)
	subq.w	#1,a5
	move.w	a5,d4
	bne.b	writedata2
	bra.b	bitdevdone
bitdeveorvdp:
	eor.l	d4,d2
	move.l	d2,(a4)
	subq.w	#1,a5
	move.w	a5,d4
	bne.b	writedata2
	bra.b	bitdevdone
bitdevram:
	move.l	d4,(a4)+
	subq.w	#1,a5
	move.w	a5,d4
	bne.b	writedata2
	bra.b	bitdevdone
bitdeveorram:
	eor.l	d4,d2
	move.l	d2,(a4)+
	subq.w	#1,a5
	move.w	a5,d4
	bne.b	writedata2
;	bra.b	bitdevdone
bitdevdone:
	movem.l	(sp)+,d0-d7/a0-a5
	ei
	rts

;
;	setuptinterptab -- setup the 512 byte interpretation table.
;		The high byte of each word is the code size in bits, the low
;		byte is the meaning, with the color in the low 4 bits and
;		the run length-1 in bits 4 to 6
;
;
;	Changes; d0,d1,d5,d7
setupinterptab:
	move.b	(a0)+,d0
?10:
	cmp.b	#$ff,d0
	bne.b	?20
	rts
?20:
	move.w	d0,d7
?25:
	move.b	(a0)+,d0
	cmp.b	#$80,d0
	bcc.b	?10

	move.b	d0,d1
	and.w	#$000f,d7
	and.w	#$0070,d1
	or.w	d1,d7

	and.w	#$000f,d0
	move.b	d0,d1
	lsl.w	#8,d1
	or.w	d1,d7

	moveq	#8,d1
	sub.w	d0,d1
	bne.b	?30

	move.b	(a0)+,d0
	add.w	d0,d0
	move.w	d7,0(a1,d0.w)
	bra.b	?25
?30:
	move.b	(a0)+,d0
	lsl.w	d1,d0
	add.w	d0,d0

	moveq	#1,d5
	lsl.w	d1,d5
	sub.w	#1,d5
?40:
	move.w	d7,0(a1,d0.w)
	add.w	#2,d0
	dbra	d5,?40
	bra.b	?25

;
;	WRITE BIT UTILITIES
;	used externally to this file
;
;	d5 -- bit data
;	d6 -- number of good bits of data, 0 to 7
;
;	writebitsinit -- prepare for writebits
;writebitsinit:
;	clr.w	d6
;	rts

;	writebits -- write d0 bits of d1 to a0
writebits:
	lsl.w	d0,d5
	add.w	d0,d6
	add.w	d0,d0
	and.w	bitmask-2(pc,d0.w),d1
	add.w	d1,d5

	move.w	d6,d0
	subq.w	#8,d0
	bcs.s	?20
	bne.s	?10
	clr.w	d6
	move.b	d5,(a0)+
	rts
?10:	move.w	d5,d6
	lsr.w	d0,d6
	move.b	d6,(a0)+
	move.w	d0,d6
?20:	rts

;
;	writebitsflush -- pad the remainder with zeroes and send it off
writebitsflush:
	neg.w	d6
	beq.s	?10
	addq.w	#8,d6
	lsl.w	d6,d5
	move.b	d5,(a0)+
?10:	rts

;
;	readbitsinit -- initialize for future reads
readbitsinit:
	move.b	(a0)+,d5
	asl.w	#8,d5
	move.b	(a0)+,d5
	moveq	#16,d6
	rts
;
;	readbits -- return d0(1 to 8) bits of data in d1
;	66 clocks, 8 words
readbits:
	move.w	d6,d7
	sub.w	d0,d7
	move.w	d5,d1
	lsr.w	d7,d1
	add.w	d0,d0
	and.w	bitmask-2(pc,d0.w),d1
	rts
;
;	readadv -- read some bits and advance the data pointer, both
;		   by d0(1 to 8) bits
;	154 clocks
readadv:
	bsr.b	readbits
	lsr.w	#1,d0
;
;	advptr -- advance the bit data pointer by d0(1 to 8) bits
;	68 clocks, 8 words
advptr:
	sub.w	d0,d6
	cmp.w	#9,d6
	bcc.b	?10
	add.w	#8,d6
	asl.w	#8,d5
	move.b	(a0)+,d5
?10:
	rts
bitmask:
	dc.w	$0001,$0003,$0007,$000f,$001f,$003f,$007f,$00ff
	dc.w	$01ff,$03ff,$07ff,$0fff,$1fff,$3fff,$7fff,$ffff

;
;	readadv2 -- return d4(1 to 11) bits of data in d1, plus flips+base
;		 -- OK to blitz d0,d3
readadv2:
	move.w	a3,d3		;base

	swap	d4		;plus flips
	bpl.s	?10
	subq.w	#1,d6
	btst	d6,d5
	beq.s	?10
	or.w	#$1000,d3
?10:	swap	d4
	bpl.s	?20
	subq.w	#1,d6
	btst	d6,d5
	beq.s	?20
	or.w	#$800,d3
?20:

;	split three ways
	move.w	d5,d1
	move.w	d6,d7
	sub.w	a5,d7
	bcc.s	?100

;	more bits required than are present
	move.w	d7,d6
	add.w	#16,d6			;eventual number of correct bits
	neg.w	d7
	lsl.w	d7,d1			;first part of the answer
	move.b	(a0),d5
	rol.b	d7,d5
	add.w	d7,d7
	and.w	bitmask-2(pc,d7.w),d5	;second part of the answer
	add.w	d5,d1
?50:	move.w	a5,d0
	add.w	d0,d0
	and.w	bitmask-2(pc,d0.w),d1	;combined answer
	add.w	d3,d1
	move.b	(a0)+,d5
	lsl.w	#8,d5
	move.b	(a0)+,d5
	rts

;	enough bits present, plus some
?100:	beq.s	?200
	lsr.w	d7,d1
	move.w	a5,d0
	add.w	d0,d0
	and.w	bitmask-2(pc,d0.w),d1
	add.w	d3,d1
	move.w	a5,d0
	bra	advptr

;	enough bits exactly
?200:	moveq	#16,d6
	bra.s	?50


;-------------------------------------------------------------------
;	プライオリティービットをセットする
;
;	a0	圧縮データ　アドレス
;	a1	展開アドレス
;	a3	プライオリティーマップ
;	
	.global	mapdevr_box_pri
mapdevr_box_pri:
	jsr	mapdevr_box
	lea	maincg_buf,a1
	lea	box_adr,a2
	move.w	04(a2),d6	; v size
loop0:	set	*
	move.w	02(a2),d7	; h size
loop1:	set	*
	move.w	(a1),d0
	move.b	(a3)+,d1
	ror.w	#1,d1
	andi.w	#$8000,d1
	or.w	d1,d0
	move.w	d0,(a1)+
	dbra	d7,loop1
	dbra	d6,loop0
	rts

;--------------------------------------------------------------------
;	箱型マップデータをＲＡＭへ展開
;--------------------------------------------------------------------
;	in	a0.l = source address
;		a1.l = destination vram address
;		d0.w = base cell, priority, palette
;		d1.w = H size - 1
;		d2.w = V size - 1
;	out	-
;	break	d0-d3/a0-a1/a4
;--------------------------------------------------------------------
mapdevr_box:
		lea	box_adr,a2
		move.w	#1,(a2)+		; set flg
		move.w	d1,(a2)+		; H size -1
		move.w	d2,(a2)+		; V size -1
		move.w	a1,(a2)			; VRAM address
		lea	maincg_buf,a1		;書換用Ｃ／Ｇバッファｒａｍ
;-------------------------------------------------------------
;	マップのビットデーターをＲＡＭに展開
;-------------------------------------------------------------
;-------------------------------------------------------------
;	d0 -- # of bits
;	d1 -- output from readbits, count up/count down/repeated item
;	d2 -- number of times this item is used
;	d3 -- the flips, etc to add to an item
;	d4 -- $80000000 for v flip, plus $8000 for h flip
;	d5 -- bits not used yet
;	d6 -- # of bits unused, 9 to 16
;	d7 -- scratch used by readbits, etc.
;	a0 -- source data
;	a1 -- destination
;	a2 -- "next"
;	a3 -- word to add before outputting
;	a4 -- most popular
;	a5 -- # of bits to specify cell, 1 to 11
;
mapdevr:
mapuncomp:
	movem.l	d0-d7/a1-a5,-(sp)
	move.w	d0,a3

	move.b	(a0)+,d0
	ext.w	d0
	move.w	d0,a5

	move.b	(a0)+,d0
	ext.w	d0
	ext.l	d0
	ror.l	#1,d0
	ror.w	#1,d0
	move.l	d0,d4

	move.w	(a0)+,a2	;first "next"
	add.w	a3,a2

	move.w	(a0)+,a4	;most used cell
	add.w	a3,a4

;	readbitsinit -- initialize for future reads
	move.b	(a0)+,d5
	asl.w	#8,d5
	move.b	(a0)+,d5
	moveq	#16,d6

murread:
	moveq	#7,d0
	move.w	d6,d7
	sub.w	d0,d7
	move.w	d5,d1
	lsr.w	d7,d1
	and.w	#$7f,d1
	move.w	d1,d2
	cmp.w	#$40,d1
	bcc.s	?10
	moveq	#6,d0
	lsr.w	#1,d2
?10:
;	bsr.w	madvptr
	bsr.w	advptr
	and.w	#$f,d2
	lsr.w	#4,d1
	add.w	d1,d1
	jmp	murtypes(pc,d1.w)

murnext:move.w	a2,(a1)+
	addq.w	#1,a2
	dbra	d2,murnext
	bra.s	murread

repeatmp:
	move.w	a4,(a1)+
	dbra	d2,repeatmp
	bra.s	murread

repeatother:
	bsr.w	readadv2
?10:	move.w	d1,(a1)+
	dbra	d2,?10
	bra.s	murread

countup:
	bsr.w	readadv2
?10:	move.w	d1,(a1)+
	addq.w	#1,d1
	dbra	d2,?10
	bra.s	murread

countdn:
	bsr.w	readadv2
?10:	move.w	d1,(a1)+
	subq.w	#1,d1
	dbra	d2,?10
	bra.s	murread

murrandom:
	cmp.w	#$f,d2
	beq.s	murend
?10:	bsr.w	readadv2
	move.w	d1,(a1)+
	dbra	d2,?10
	bra.s	murread

murtypes:
	bra.s	murnext
	bra.s	murnext
	bra.s	repeatmp
	bra.s	repeatmp
	bra.s	repeatother
	bra.s	countup
	bra.s	countdn
	bra.s	murrandom

murend:	subq.w	#1,a0
	cmp.w	#16,d6
	bne.s	?10
	subq.w	#1,a0
;	if the address is odd, kill a byte
?10:	move.w	a0,d0
	lsr.w	#1,d0
	bcc.s	?20
	addq.w	#1,a0
?20:	movem.l	(sp)+,d0-d7/a1-a5
	rts

;
;	readadv2 -- return d4(1 to 11) bits of data in d1, plus flips+base
;		 -- OK to blitz d0,d3
;readadv2:
;	move.w	a3,d3		;base
;
;	swap	d4		;plus flips
;	bpl.s	?10
;	subq.w	#1,d6
;	btst	d6,d5
;	beq.s	?10
;	or.w	#$1000,d3
;?10:	swap	d4
;	bpl.s	?20
;	subq.w	#1,d6
;	btst	d6,d5
;	beq.s	?20
;	or.w	#$800,d3
;?20:
;
;;	split three ways
;	move.w	d5,d1
;	move.w	d6,d7
;	sub.w	a5,d7
;	bcc.s	?100

;	more bits required than are present
;	move.w	d7,d6
;	add.w	#16,d6			;eventual number of correct bits
;	neg.w	d7
;	lsl.w	d7,d1			;first part of the answer
;	move.b	(a0),d5
;	rol.b	d7,d5
;	add.w	d7,d7
;	and.w	bit_mask-2(pc,d7.w),d5	;second part of the answer
;	add.w	d5,d1
;?50:	move.w	a5,d0
;	add.w	d0,d0
;	and.w	bit_mask-2(pc,d0.w),d1	;combined answer
;	add.w	d3,d1
;	move.b	(a0)+,d5
;	lsl.w	#8,d5
;	move.b	(a0)+,d5
;	rts

;	enough bits present, plus some
;?100:	beq.s	?200
;	lsr.w	d7,d1
;	move.w	a5,d0
;	add.w	d0,d0
;	and.w	bit_mask-2(pc,d0.w),d1
;	add.w	d3,d1
;	move.w	a5,d0
;	bra.b	madvptr

;	enough bits exactly
;?200:	moveq	#16,d6
;	bra.s	?50
;
;bit_mask:
;	dc.w	$0001,$0003,$0007,$000f,$001f,$003f,$007f,$00ff
;	dc.w	$01ff,$03ff,$07ff,$0fff,$1fff,$3fff,$7fff,$ffff

;
;	advptr -- advance the bit data pointer by d0(1 to 8) bits
;	68 clocks, 8 words
;madvptr:
;	sub.w	d0,d6
;	cmp.w	#9,d6
;	bcc.b	?10
;	add.w	#8,d6
;	asl.w	#8,d5
;	move.b	(a0)+,d5
;?10:
;	rts

;----------------------------------------------------------------------
;	ボックスライト（ＶＲＡＭ）
;----------------------------------------------------------------------
;	in	-
;	out	-
;	break	d0-d4/a0-a2
;----------------------------------------------------------------------
boxwrt:
		move.l	#$0080*$10000,d4
		move.b	regsv+16,d0
		andi.b	#00000010b,d0
		beq.s	?nt
		move.l	#$0100*$10000,d4
	?nt:
		lea	box_adr,a1
		lea	vdp_control,a2
		lea	vdp_data,a3
	?lp:
		tst.w	(a1)
		beq.w	?end
		lea	maincg_buf,a0		; source address
		move.w	#0,(a1)+		; clr flg
		move.w	(a1)+,d1		; H size -1
		move.w	(a1)+,d2		; V size -1
		move.w	(a1)+,d0		; VRAM address
		swap	d0
		andi.l	#$3fff0000,d0
		ori.l	#$40000003,d0
	?100:
		move.l	d0,(a2)
		move.w	d1,d3
	?200:
		move.w	(a0)+,(a3)
		dbra	d3,?200
;		addi.l	#$0100*$10000,d0	;set next line (+$0100)
		add.l	d4,d0			;set next line (+$0100 or 80)
		dbra	d2,?100
		bra	?lp
	?end:
		rts

;
; スクロールＡ ＶＲＡＭクリア
;
clr_ALL:
	DMA_FILL ptn_a,$4000,$0
	rts

clr_scrA:
	di
	wrtvram	ptn_a
	lea	vdp_data,a1
	move.w	#128*32*2/16-1,d1
	moveq	#0,d0
	bsr	fill4l_loop
	ei
	rts
;
; スクロールＢ ＶＲＡＭクリア
;
clr_scrB:
	di
	wrtvram	ptn_b
	lea	vdp_data,a1
	move.w	#128*32*2/16-1,d1
	moveq	#0,d0
	bsr	fill4l_loop
	ei
	rts

;
; ウィンドウＶＲＡＭクリア
;
clr_window:
	DMA_FILL ptn_w,$1000,0
;	di
;	wrtvram	ptn_w
;	lea	vdp_data,a1
;	move.w	#64*32*2/16-1,d1
;	moveq	#0,d0
;	bsr	fill4l_loop
;	ei
	rts
;
; ＶＤＰ内のメモリをフィルする
;
fill4l_loop:
	move.l	d0,(a1)
	move.l	d0,(a1)
	move.l	d0,(a1)
	move.l	d0,(a1)
	dbf	d1,fill4l_loop
	rts
	
