;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	vdpinit,boxwrt,ioinit,swread,scrinit,bitdev,bitdevr,boxwrt2
	xdef	soundinit,bgmset,soundset,soundset2,pause,divdevwkclr,mapdevr
	xdef	divdevset,divdevset2,divdevcnt,bitdevi,bitdevi2,alldevset,unlze
        xdef    dmactr,dmactrset,soundsetf	*,Decompact

*	xdef	voiceinit
	xref	sync,divdevtbl,playpat
	xref	baku,bakuda,coscnt,cosse,cossng
	xref	bakul,bakudal,coscntl,cossel,cossngl
*	xref	pcm_dt,pcm_end,pcm_top

;-------------------------------------------------------
;	io port initial
;-------------------------------------------------------
ioinit:
	move.w	#$100,z80busreq		; z80 bus request set
?loop:
	btst.b	#0,z80busreq
	bne.b	?loop
	moveq	#$40,d0
	move.b	d0,cont_a		; control register a initial
	move.b	d0,cont_b		; control register b initial
	move.b	d0,cont_c		; control register c initial
	move.w	#$000,z80busreq		; z80 bus request reset
	rts

;-------------------------------------------------------
;	switch read
;-------------------------------------------------------
; swdata. bit assign (+1 edge)
;	bit7 = start button
;	bit6 = a button
;	bit5 = c button
;	bit4 = b button
;	bit3 = right lever
;	bit2 = left lever
;	bit1 = down lever
;	bit0 = up lever
swread:
*	move.w	#$100,z80busreq		; z80 bus request set
*?loop:
*	btst.b	#0,z80busreq
*	bne.b	?loop
	lea	swdata1,a0		; joy_stick 1 switch data address
	lea	port_a,a1
	bsr.b	swreadsub
	addq.w	#2,a1
*	bsr.b	swreadsub
*	move.w	#$000,z80busreq		; z80 bus request reset
*	rts
swreadsub:
	move.b	#$00,(a1)		; TH bit low set
	nop
	nop
	move.b	(a1),d0			; port read (extra switch read)
	lsl.b	#2,d0
	andi.b	#$c0,d0
	move.b	#$40,(a1)		; TH bit high set
	nop
	nop
	move.b	(a1),d1			; port read (nomal switch read)
	andi.b	#$3f,d1
	or.b	d1,d0
	not.b	d0
	move.b	(a0),d1			; switch data read (old)
	eor.b	d0,d1
	move.b	d0,(a0)+		; switch data set
	and.b	d0,d1
	move.b	d1,(a0)+		; switch data set (edge)
	rts

;-------------------------------------------------------
;	vdp register initial
;-------------------------------------------------------

l_cnt	set	(regtble-regtbl)/2-1

vdpinit:
	lea	vdp_cmd,a0
	lea	vdp_data,a1

	lea	regtbl,a2		;vdp register clear
	moveq	#l_cnt,d7
?loop0:
	move.w	(a2)+,(a0)
	dbra	d7,?loop0

	move.w	regtbl+2,d0
	move.w	d0,reg1
	move.w	#$8a*256+$e0-1,hintposi	;h_int

	moveq	#0,d0

	svsram	0			;v_scroll ram clear
	move.w	d0,(a1)
	move.w	d0,(a1)

	scram	0			;color ram clear
	move.w	#64-1,d7
?loop1:
	move.w	d0,(a1)
	dbra	d7,?loop1

	clr.l	vscroll
	clr.l	hscroll
	move.l	d1,-(sp)
	filldma	$0000,$10000,$0000,1
	move.l	(sp)+,d1
	rts

regtbl:
	dc.w ($80+00)*256+00000100b ;graphic 5,hv_int?enable,left side mask
	dc.w ($80+01)*256+00110100b ;		
	dc.w ($80+02)*256+00110000b ;scroll_a base address = 0c000h
	dc.w ($80+03)*256+00101000b ;window base address = 0a000h
	dc.w ($80+04)*256+00000111b ;scroll_b base address = 0e000h
	dc.w ($80+05)*256+01111100b ;sprite atri. base address = 0f800h
	dc.w ($80+06)*256+00000000b ;sprite gene. base address = 00000h
	dc.w ($80+07)*256+00000000b ;back drop color = palet 0?0
	dc.w ($80+08)*256+00000000b ;(no use)
	dc.w ($80+09)*256+00000000b ;(no use)
	dc.w ($80+10)*256+00000000b ;h_int. point set
	dc.w ($80+11)*256+00000000b ;h_scroll a laster & v_scroll is all
	dc.w ($80+12)*256+10000001b ;40 cell mode
	dc.w ($80+13)*256+00111111b ;h_scroll data base address = 0fc00h
	dc.w ($80+14)*256+00000000b ;pattern gene. base address = 00000h
	dc.w ($80+15)*256+00000010b ;vram address inc. = 2 (word)
	dc.w ($80+16)*256+00000001b ;a,b_scroll (v_32,h_64)
	dc.w ($80+17)*256+00000000b ;window
	dc.w ($80+18)*256+00000000b ;	
regtble:

;-------------------------------------------------------
;	screen initiarize
;-------------------------------------------------------
scrinit:
	move.w	#$100,z80busreq		; z80 bus request set
?loop:
	btst.b	#0,z80busreq
	bne.b	?loop
	filldma	$0000,$0040,$0000,1
	filldma	$c000,$1000,$0000,1
	filldma	$e000,$1000,$0000,1
	tst.w	dualmode		; dual mode check
	beq.b	?jumpd
	filldma	$a000,$1000,$0000,1
?jumpd:
	clr.l	vscroll
	clr.l	hscroll
	memclr	sprbuf,80*8/4		;sprite data ram clear
	memclr	hscrollbuff,$400/4	;h scroll buffer ram clear
	move.w	#$000,z80busreq		; z80 bus request reset
	rts

;-------------------------------------------------------
;	sound initial
;-------------------------------------------------------
soundinit:
*	rts
	nop
	jmp	$ec000

	move.w	#$100,z80busreq		; z80 bus request set
	move.w	#$100,z80reset		; z80 on

*	lea	pcm_top,a0
*	lea	z80sram+$0000,a1
*	bsr.w	unlze

*	lea	sound_top,a0
*	lea	z80sram+$0000,a1
*	move.w	#sound_end-sound_top-1,d0
*?loop2:
*	move.b	(a0)+,(a1)+
*	dbra	d0,?loop2

*	move.b	#0,z80sram+$1fff

	lea	z80sram,a1
	move.b	#$f3,(a1)+
	move.b	#$f3,(a1)+
	move.b	#$c3,(a1)+
	move.b	#$00,(a1)+
	move.b	#$00,(a1)+

	move.w	#$000,z80reset		; z80 reset
	nop				; z80 reset wait
	nop				; z80 reset wait
	nop				; z80 reset wait
	nop				; z80 reset wait
	move.w	#$100,z80reset		; z80 on
	move.w	#$000,z80busreq		; z80 bus request reset
	rts

;-------------------------------------------------------
;	sound set
;		d0 = kyflag data (byte)
;-------------------------------------------------------
bgmset:
	tst.b	kyflag+0
	bne.s	?skip
	move.b	d0,kyflag+0
	rts
   ?skip:
	move.b	d0,kyflag+4		; bgm more buffer
	rts
soundset:
	move.b	d0,kyflag+1
	rts
soundset2:
	move.b	d0,kyflag+2
	rts
soundsetf:
	tst.b	actflg(a0)
	bpl.b	?jump
	move.b	d0,kyflag+1
?jump:
	rts
;-------------------------------------------------------
;	pause
;-------------------------------------------------------
*	　pause_flg ($fff003) に１をセットすると、ポーズがかかりま
*	す。８０ｈをセットすると再び曲が鳴り始めます。
pause:
;	rts
	nop
	tst.b	pl_suu
	beq.w	?end3
	tst.w	pauseflag		; master cut
	bne.b	?jump			; master cut
	move.b	swdata1+1,d0
	or.b	swdata2+1,d0
	andi.b	#$80,d0
	beq.b	?end
?jump:
	move.w	#1,pauseflag		; master cut
*	move.b	#1,pause_flg		; sound stop
	move.b	#$fe,kyflag
?loop:
	move.b	#pauseint_fl,int_flg
	bsr	sync
;*************************************************************
;	comment				@
	tst.b	kakureflag+1
	beq.b	?jump3
	btst.b	#6,swdata1+1
	beq.b	?jump2
	;test flag change
	move.b	#advamd,gmmode
	nop
	bra.b	?end2
?jump2:
	btst.b	#4,swdata1+0		; master cut
	bne.b	?endp			; master cut
	btst.b	#5,swdata1+1		; master cut
	bne.b	?endp			; master cut
?jump3:
;					@
	ifnz	0
	di
	lea	$fe0000,a1
	move.l	#$00000000,vdp_cmd
	move.w	#$10000/2-1,d0
?loopt:
	move.w	vdp_data,(a1)+
	dbra	d0,?loopt
	ei
	endif
***************************************************************
	ifnz	0
	comment				@
	btst.b	#0,swdata1+0
	beq.b	?jump4
*	addq.w	#1,scrb_v_posit
	addq.w	#1,scrc_v_posit
	move.w	#$100,scrb_vz
	bra.b	?endp
?jump4:
	btst.b	#1,swdata1+0
	beq.b	?jump5
*	subq.w	#1,scrb_v_posit
	subq.w	#1,scrc_v_posit
	move.w	#-$100,scrb_vz
	bra.b	?endp
?jump5:
					@
	endif
;*************************************************************
	move.b	swdata1+1,d0
	or.b	swdata2+1,d0
	andi.b	#$80,d0
	beq.b	?loop
?end2:
*	move.b	#$80,pause_flg		; sound stop
	move.b	#$ff,kyflag
?end3:
	move.w	#0,pauseflag		; master cut
?end:
	rts
?endp:
	move.w	#1,pauseflag		; master cut
*	move.b	#$80,pause_flg		; sound stop
	move.b	#$ff,kyflag
	rts

;-------------------------------------------------------
;	box write (to vram)
;	  set	a1 = table top address
;		d0 = vram address
;		d1 = hsize (word)
;		d2 = vsize (word)
;-------------------------------------------------------

scroll_hsize	equ	32*2*2*10000h	;b_scroll hsize (32cell*2)

boxwrt:
	lea	vdp_data,a6
	move.l	#scroll_hsize,d4
?loop0:
	move.l	d0,4(a6)		;address set up
	move.w	d1,d3
?loop1:
	move.w	(a1)+,(a6)		;h_write
	dbra	d3,?loop1
	add.l	d4,d0			;next line address set
	dbra	d2,?loop0
	rts

spscroll_hsize	equ	32*2*4*10000h	;b_scroll hsize (32cell*2)

boxwrt2:
	lea	vdp_data,a6
	move.l	#spscroll_hsize,d4
?loop0:
	move.l	d0,4(a6)		;address set up
	move.w	d1,d3
?loop1:
	move.w	(a1)+,(a6)		;h_write
	dbra	d3,?loop1
	add.l	d4,d0			;next line address set
	dbra	d2,?loop0
	rts

	ifnz	0
	comment				\
;-------------------------------------------------------
;	box write (to ram)
;	  set	a1 = sourse address
;		a2 = destination address
;		d1 = hsize (word)
;		d2 = vsize (word)
;-------------------------------------------------------

rboxwrt:
	move.w	#32*2*2,d4
?loop0:
	movea.l	a2,a3			;address set up
	move.w	d1,d3
?loop1:
	move.w	(a1)+,(a3)+		;h_write
	dbra	d3,?loop1
	adda.w	d4,a2			;next line address set
	dbra	d2,?loop0
	rts

;-------------------------------------------------------
;	box fill  (to vram)
;	  set	d4 = fill data
;		d0 = vram address
;		d1 = hsize (word)
;		d2 = vsize (word)
;-------------------------------------------------------

;scroll_hsize	equ	32*2*2*10000h	;b_scroll hsize (32cell*2)

boxfill:
	lea	vdp_data,a6
	move.l	#scroll_hsize,d5
?loop0:
	move.l	d0,4(a6)		;address set up
	move.w	d1,d3
?loop1:
	move.w	d4,(a6)			;h_write
	dbra	d3,?loop1
	add.l	d5,d0			;next line address set
	dbra	d2,?loop0
	rts

;-------------------------------------------------------
;	box read (to vram)
;	  set	a1 = save work top address
;		d0 = vram address
;		d1 = hsize (word)
;		d2 = vsize (word)
;-------------------------------------------------------

;scroll_hsize	equ	32*2*2*10000h	;b_scroll hsize (32cell*2)

boxread:
	lea	vdp_data,a6
	move.l	#scroll_hsize,d4
?loop0:
	move.l	d0,4(a6)		;address set up
	move.w	d1,d3
?loop1:
	move.w	(a6),(a1)+		;h_read
	dbra	d3,?loop1
	add.l	d4,d0			;next line address set
	dbra	d2,?loop0
	rts
					\
	endif

;-------------------------------------------------------------
;	dma controle buffer set
;-------------------------------------------------------------
;	in	d1?l = source address
;		d2?w = dest. address (vram)
;		d3?w = length
;	out	-
;	break	a1,d0,d1,d2,d3
;-------------------------------------------------------------
;	move.l	#sprbuf,d1
;	move.w	#sprbbase,d2
;	move.w	#80*8/2,d3
;	bsr.w	dmactrset
dmactrset:
	movea.l	dmactradr,a1
	cmpa.w	#(ramd0+$cfc).and.$ffff,a1	;@@@	cmpa.w	#ramd0+$cfc,a1
	beq.b	?end
	move.w	#($80+19)*$100,d0
	move.b	d3,d0
	move.w	d0,(a1)+
	move.w	#($80+20)*$100,d0
	lsr.w	#8,d3
	move.b	d3,d0
	move.w	d0,(a1)+
	move.w	#($80+21)*$100,d0
	lsr.l	#1,d1
	move.b	d1,d0
	move.w	d0,(a1)+
	move.w	#($80+22)*$100,d0
	lsr.l	#8,d1
	move.b	d1,d0
	move.w	d0,(a1)+
	move.w	#($80+23)*$100,d0
	lsr.l	#8,d1
	move.b	d1,d0
	move.w	d0,(a1)+
	andi.l	#$ffff,d2
	lsl.l	#2,d2
	lsr.w	#2,d2
	swap	d2
	ori.l	#$40000080,d2
	move.l	d2,(a1)+
	move.l	a1,dmactradr
	cmpa.w	#(ramd0+$cfc).and.$ffff,a1	;@@@	cmpa.w	#ramd0+$cfc,a1
	beq.b	?end
	move.w	#0,(a1)
?end:
	rts

;-------------------------------------------------------------
;	dma controle
;-------------------------------------------------------------
dmactr:
	lea	vdp_cmd,a5
	lea	dmactrbuf,a1
?loop:
	move.w	(a1)+,d0
	beq.b	?end
	move.w	d0,(a5)
	move.w	(a1)+,(a5)
	move.w	(a1)+,(a5)
	move.w	(a1)+,(a5)
	move.w	(a1)+,(a5)
	move.w	(a1)+,(a5)
	move.w	(a1)+,(a5)
	cmpa.w	#(ramd0+$cfc).and.$ffff,a1	;@@@	cmpa.w	#ramd0+$cfc,a1
	bne.b	?loop
?end:
	move.w	#0,dmactrbuf
	move.l	#dmactrbuf,dmactradr
	rts


;bitdevwk	equ	ramf4+$00		;$200 scratch RAM
;-------------------------------------------------------------
;	ビットデーターからバイトテーブルを参照して
;	ＶＲＡＭにライトする。	(ＸＯＲモード対応版)
;-------------------------------------------------------------
;	in	a0?l = source data address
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
	movem.l	d0-d7/a0-a1/a3-a5,-(sp)
	lea.l	bitdevvdp,a3
	lea.l	vdp_data,a4
	bra.b	bitboth
;-------------------------------------------------------------
;	ビットデーターからバイトテーブルを参照して
;	ＲＡＭにライトする。	(ＸＯＲモード対応版)
;-------------------------------------------------------------
;	in	a0?l = source data address
;		a4?l = work ram address
;	out	-
;	break	nothing
;-------------------------------------------------------------
bitdevr:
	movem.l	d0-d7/a0-a1/a3-a5,-(sp)
	lea.l	bitdevram,a3
bitboth:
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
	move.b	(a0)+,d5
	asl.w	#8,d5
	move.b	(a0)+,d5
	move.w	#16,d6

	bsr.b	fetchdata

	movem.l	(sp)+,d0-d7/a0-a1/a3-a5
	rts

fetchdata:
	move.w	d6,d7
	subq.w	#8,d7
	move.w	d5,d1
	lsr.w	d7,d1
	cmp.b	#$fc,d1
	bcc.b	specialcode
	and.w	#$ff,d1
	add.w	d1,d1
	move.b	0(a1,d1.w),d0
	ext.w	d0
	sub.w	d0,d6
	cmp.w	#9,d6
	bcc.b	?10
	addq.w	#8,d6
	asl.w	#8,d5
	move.b	(a0)+,d5
?10:	move.b	1(a1,d1.w),d1

;	write the data, maybe all done
writedata:
	move.w	d1,d0
	and.w	#$000f,d1
	and.w	#$00f0,d0
writedatanew:
	lsr.w	#4,d0
writedata1:
	lsl.l	#4,d4
	or.b	d1,d4
	subq.w	#1,d3
	bne.b	writedata3
	jmp	(a3)
writedata2:
	moveq	#0,d4
	moveq	#8,d3
writedata3:
	dbra	d0,writedata1
	bra.b	fetchdata
specialcode:
	subq.w	#6,d6
	cmp.w	#9,d6
	bcc.b	?10
	addq.w	#8,d6
	asl.w	#8,d5
	move.b	(a0)+,d5
?10:
	subq.w	#7,d6
	move.w	d5,d1
	lsr.w	d6,d1
	move.w	d1,d0
	and.w	#$000f,d1
	and.w	#$0070,d0
	cmp.w	#9,d6
	bcc.b	writedatanew
	addq.w	#8,d6
	asl.w	#8,d5
	move.b	(a0)+,d5
	bra.b	writedatanew
bitdevvdp:
	move.l	d4,(a4)
	subq.w	#1,a5
	move.w	a5,d4
	bne.b	writedata2
	rts
bitdeveorvdp:
	eor.l	d4,d2
	move.l	d2,(a4)
	subq.w	#1,a5
	move.w	a5,d4
	bne.b	writedata2
	rts
bitdevram:
	move.l	d4,(a4)+
	subq.w	#1,a5
	move.w	a5,d4
	bne.b	writedata2
	rts
bitdeveorram:
	eor.l	d4,d2
	move.l	d2,(a4)+
	subq.w	#1,a5
	move.w	a5,d4
	bne.b	writedata2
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
	subq.w	#1,d5
?40:
	move.w	d7,0(a1,d0.w)
	addq.w	#2,d0
	dbra	d5,?40
	bra.b	?25

;-------------------------------------------------------------
;	分割してデーターをＶＲＡＭにライトする。
;			セットプログラム
;-------------------------------------------------------------
;division development set
;	in	d0?w = development table no
;	out	-
;	break	d0
;-------------------------------------------------------------
divdevset:
	movem.l	a1-a2,-(sp)
	lea	divdevtbl,a1
	add.w	d0,d0
	move.w	0(a1,d0.w),d0
	lea	0(a1,d0.w),a1
	lea	divdevwk,a2
?loop:
	tst.l	(a2)
	beq.b	?jump
	addq.w	#6,a2
	bra.b	?loop
?jump:
	move.w	(a1)+,d0
	bmi.b	?end
?loop2:
	move.l	(a1)+,(a2)+
	move.w	(a1)+,(a2)+
	dbra	d0,?loop2
?end:
	movem.l	(sp)+,a1-a2
	rts
;-------------------------------------------------------------
;	分割してデーターをＶＲＡＭにライトする。
;			セットプログラム（ワーククリア付き）
;-------------------------------------------------------------
;division development set
;	in	d0?w = development table no
;	out	-
;	break	d0
;-------------------------------------------------------------
divdevset2:
	movem.l	a1-a2,-(sp)
	lea	divdevtbl,a1
	add.w	d0,d0
	move.w	0(a1,d0.w),d0
	lea	0(a1,d0.w),a1
	bsr.b	divdevwkclr
	lea	divdevwk,a2
	move.w	(a1)+,d0
	bmi.b	?end
?loop2:
	move.l	(a1)+,(a2)+
	move.w	(a1)+,(a2)+
	dbra	d0,?loop2
?end:
	movem.l	(sp)+,a1-a2
	rts
divdevwkclr:
	lea	divdevwk,a2
	moveq	#128/4-1,d0
?loop:
	clr.l	(a2)+
	dbra	d0,?loop
	rts
;-------------------------------------------------------------
;	分割してデーターをＶＲＡＭにライトする。
;			コントロールプログラム
;-------------------------------------------------------------
;division development controle
;	in	-
;	out	-
;	break	a0 a1 a3  d0 d1 d2 d5 d6 d7
;-------------------------------------------------------------
divdevcnt:
	tst.l	divdevwk+0
	beq.b	?end
	tst.w	bitdevcnt		;bit development counter
	bne.b	?end
	move.l	bitdev_a0,a0
	lea.l	bitdevvdp,a3
	nop
	lea.l	bitdevwk,a1
	move.w	(a0)+,d2
	bpl.b	?10
	adda.w	#10,a3
?10:
	andi.w	#$7fff,d2
	move.w	d2,bitdevcnt
	bsr.w	setupinterptab
	move.b	(a0)+,d5
	asl.w	#8,d5
	move.b	(a0)+,d5
	moveq	#16,d6
	moveq	#0,d0
	move.l	a0,bitdev_a0
	move.l	a3,bitdev_a3
	move.l	d0,bitdev_d0
	move.l	d0,bitdev_d1
	move.l	d0,bitdev_d2
	move.l	d5,bitdev_d5
	move.l	d6,bitdev_d6
?end:
	rts

;-------------------------------------------------------------
;	分割してデーターをＶＲＡＭにライトする。
;			ライトプログラム（インターラプト用）
;-------------------------------------------------------------
;	in	-
;	out	-
;	break	a0~a6 d0~d7
;-------------------------------------------------------------
bitdevsuu	equ	3	;１回のコールでライトする、セル数
bitdevsuu2	equ	06	;１回のコールでライトする、セル数
bitdevi2:
	tst.w	bitdevcnt
	beq.w	bitdevie
	move.w	#bitdevsuu2,bitdevcnt2
	moveq	#0,d0
	move.w	bitdevadr,d0
	addi.w	#$20*bitdevsuu2,bitdevadr
	bra.b	bitdevi1
bitdevi:
	tst.w	bitdevcnt
	beq.b	bitdevie
	move.w	#bitdevsuu,bitdevcnt2
	moveq	#0,d0
	move.w	bitdevadr,d0
	addi.w	#$20*bitdevsuu,bitdevadr
bitdevi1:
	lea.l	vdp_cmd,a4
	lsl.l	#2,d0
	lsr.w	#2,d0
	ori.w	#$4000,d0
	swap	d0
	move.l	d0,(a4)
	subq.w	#4,a4
	move.l	bitdev_a0,a0

	move.l	bitdev_a3,a3
	move.l	bitdev_d0,d0
	move.l	bitdev_d1,d1
	move.l	bitdev_d2,d2
	move.l	bitdev_d5,d5
	move.l	bitdev_d6,d6
	lea.l	bitdevwk,a1
?loop:
	movea.w	#8,a5
	bsr.w	writedata2
	subq.w	#1,bitdevcnt
	beq.b	bitdevie2
	subq.w	#1,bitdevcnt2
	bne.b	?loop
	move.l	a0,bitdev_a0
	move.l	a3,bitdev_a3
	move.l	d0,bitdev_d0
	move.l	d1,bitdev_d1
	move.l	d2,bitdev_d2
	move.l	d5,bitdev_d5
	move.l	d6,bitdev_d6
bitdevie:
	rts
bitdevie2:
	lea	divdevwk+0,a0
	moveq	#15*6/4-1,d0
?loop:
	move.l	6(a0),(a0)+
	dbra	d0,?loop
	rts

;-------------------------------------------------------------
;	一気にデーターをＶＲＡＭにライトする。
;			ライトプログラム
;-------------------------------------------------------------
;all development set
;	in	d0?w = development table no
;	out	-
;	break	a1 d0 d1
;-------------------------------------------------------------
alldevset:
	lea	divdevtbl,a1
	add.w	d0,d0
	move.w	0(a1,d0.w),d0
	lea	0(a1,d0.w),a1
	move.w	(a1)+,d1
?loop:
	move.l	(a1)+,a0		; cg address set
	moveq	#0,d0
	move.w	(a1)+,d0		; vram address
	lsl.l	#2,d0
	lsr.w	#2,d0
	ori.w	#$4000,d0
	swap	d0
	move.l	d0,vdp_cmd
	bsr.w	bitdev
	dbra	d1,?loop
	rts

;-------------------------------------------------------------
;	マップのビットデーターをＲＡＭに展開（全ビット対応版）
;-------------------------------------------------------------
;	in	d0?w = base cell, priority, base palette
;		a0?l = data address
;		a1?l = target RAM
;	out	a0?l = updated data address
;	break	nothing
;-------------------------------------------------------------
;	d0 -- # of bits
;	d1 -- output from readbits, count up/count down/repeated item
;	d2 -- number of times this item is used
;	d3 -- the flips, etc to add to an item
;	d4 -- priority & palette & flip flag
;	d5 -- bits not used yet
;	d6 -- # of bits unused, 9 to 16
;	d7 -- scratch used by readbits, etc.
;	a0 -- source data
;	a1 -- destination
;	a2 -- next
;	a3 -- word to add before outputting
;	a4 -- most popular
;	a5 -- # of bits to specify cell, 1 to 11
;
mapdevr:
	movem.l	d0-d7/a1-a5,-(sp)
	move.w	d0,a3

	move.b	(a0)+,d0
	ext.w	d0
	move.w	d0,a5

	move.b	(a0)+,d4
	lsl.b	#3,d4

	move.w	(a0)+,a2	;first next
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
?10:	bsr.w	advptr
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
	bra.s	murnext			;%00
	bra.s	murnext			;%00
	bra.s	repeatmp		;%01
	bra.s	repeatmp		;%01
	bra.s	repeatother		;%100
	bra.s	countup			;%101
	bra.s	countdn			;%110
	bra.s	murrandom		;%111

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
readadv2:
	move.w	a3,d3			;base

	move.b	d4,d1			;plus flips & priority & palette
	add.b	d1,d1
	bcc.b	?00
	subq.w	#1,d6
	btst.l	d6,d5
	beq.s	?00
	ori.w	#$8000,d3		;priority bit on
?00:	add.b	d1,d1
	bcc.b	?10
	subq.w	#1,d6
	btst.l	d6,d5
	beq.s	?10
	addi.w	#$4000,d3		;color palette add
?10:	add.b	d1,d1
	bcc.b	?20
	subq.w	#1,d6
	btst.l	d6,d5
	beq.s	?20
	addi.w	#$2000,d3		;color palette add
?20:	add.b	d1,d1
	bcc.s	?30
	subq.w	#1,d6
	btst	d6,d5
	beq.s	?30
	ori.w	#$1000,d3		;v flip bit on
?30:	add.b	d1,d1
	bcc.s	?40
	subq.w	#1,d6
	btst	d6,d5
	beq.s	?40
	ori.w	#$0800,d3		;h flip bit on
?40:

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
	bra.b	advptr

;	enough bits exactly
?200:	moveq	#16,d6
	bra.s	?50

bitmask:
	dc.w	$0001,$0003,$0007,$000f,$001f,$003f,$007f,$00ff
	dc.w	$01ff,$03ff,$07ff,$0fff,$1fff,$3fff,$7fff,$ffff

;
;	advptr -- advance the bit data pointer by d0(1 to 8) bits
;	68 clocks, 8 words
advptr:
	sub.w	d0,d6
	cmp.w	#9,d6
	bcc.b	?10
	addq.w	#8,d6
	asl.w	#8,d5
	move.b	(a0)+,d5
?10:
	rts


*************************
*	unlze		*
*************************

*	XDEF	unlze

*	LZEXE で圧縮したデータから dellze でヘッダと展開部を取り除いた
*	データを展開するプログラム

*	call	a0 : packed data read pointer
*		a1 : unpacked data store pointer
unlze
	subq.l	#2,sp
	move.b	(a0)+,1(sp)
	move.b	(a0)+,(sp)
	move.w	(sp),d5
	moveq	#$10-1,d4
unlze1
	lsr.w	#1,d5
	move	sr,d6
	dbra	d4,unlze2
	move.b	(a0)+,1(sp)
	move.b	(a0)+,(sp)
	move.w	(sp),d5
	moveq	#$10-1,d4
unlze2
	move	d6,ccr
	bcc.s	unlze3
	move.b	(a0)+,(a1)+
	bra.s	unlze1
unlze3
	moveq	#0,d3
	lsr.w	#1,d5
	move	sr,d6
	dbra	d4,unlze4
	move.b	(a0)+,1(sp)
	move.b	(a0)+,(sp)
	move.w	(sp),d5
	moveq	#$10-1,d4
unlze4
	move	d6,ccr
	bcs.s	unlze7
	lsr.w	#1,d5
	dbra	d4,unlze5
	move.b	(a0)+,1(sp)
	move.b	(a0)+,(sp)
	move.w	(sp),d5
	moveq	#$10-1,d4
unlze5
	roxl.w	#1,d3
	lsr.w	#1,d5
	dbra	d4,unlze6
	move.b	(a0)+,1(sp)
	move.b	(a0)+,(sp)
	move.w	(sp),d5
	moveq	#$10-1,d4
unlze6
	roxl.w	#1,d3
	addq.w	#1,d3
	moveq	#-1,d2
	move.b	(a0)+,d2
	bra.s	unlze8
unlze7
	move.b	(a0)+,d0
	move.b	(a0)+,d1
	moveq	#-1,d2
	move.b	d1,d2
	lsl.w	#5,d2
	move.b	d0,d2
	and.w	#7,d1
	beq.s	unlze9
	move.b	d1,d3
	addq.w	#1,d3
unlze8
	move.b	(a1,d2.w),d0
	move.b	d0,(a1)+
	dbra	d3,unlze8
	bra	unlze1
unlze9
	move.b	(a0)+,d1
	beq.s	unlzeA
	cmp.b	#1,d1
	beq	unlze1
	move.b	d1,d3
	bra.s	unlze8
*
unlzeA
	addq.l	#2,sp
	rts


	ifnz	0
;-----------------------------------------------------------------------
;	Decompact
;	Parameters:	D1 - current bits (0 initially)
;			D2 - bit count (0 initially)
;			A0 - bit stream source
;			A1 - byte stream source
;			A2 - destination
;			A3 - destination boundary
;
;	Returns:	D0 - quit code (-1 = 2K/4K bndry,
;					 0 = no more data
;					 1 = dest. bndry reached/exceeded)
;			D1 - current bits				*** MUST BE SAVED ***
;			D2 - bit count					*** MUST BE SAVED ***
;			A0 - current position in bit stream (+1)	*** MUST BE SAVED ***
;			A1 - current position in byte stream  		*** MUST BE SAVED ***
;	Synopsis:
;			First time Decompact is called with new data:
;				Step 1.	Set A0 to beginning of compressed data
;				Step 2.	Set A1 to beginning of byte stream. ie:
;					move.w	(a0)+,d0
;					lea	0(a0,d0.w),a1
;				Step 3.	If you want to set an artificial limit on
;					how much is decompacted (ie limited buffer
;					size) set A3 to the value of A2 plus
;					the limit. ie:
;						movea.l	a2,a3
;						adda.l	#limit,a3
;					otherwise set A3 to value of A2 + $4100 or more.
;				Step 4.	Load D1 & D2 with 0
;				Step 5.	Call Decompact
;
;			All subsequent Decompact calls same data:
;				Step 1.	Restore A0 to its last position
;				Step 2.	Restore A1 to its last position
;				Step 3.	Set A2 as in Step 3 above
;				Step 4.	Set A3 as in Step 3 above
;				Step 5.	Restore D1 to previously returned value
;				Step 6.	Restore D2 to previously returned value
;				Step 7.	Call Decompact
;			NOTE:	I do not save or restore any registers.  That is left
;				to you.  It will save me about 200 cycles to not do it.
;
;	by Scott Chandler
;

DONE	equ	0
SHUFFLE	equ	-1
BARRIER	equ	1


Decompact:
	moveq	#0,d0			;clear general counter
	move.w	#$7ff,d4		;mask
	moveq	#0,d5			;clear near offset
	moveq	#0,d6			;clear far/long offset
	move.w	a3,d7			;transfer boundry value to d7

	subq	#1,d2
	beq	?m1
	subq	#1,d2
	beq	?m2
	subq	#1,d2
	beq	?m3
	subq	#1,d2
	beq	?m4
	subq	#1,d2
	beq	?m5
	subq	#1,d2
	beq	?m6
	subq	#1,d2
	beq	?m7

;============================ M O D U L E   8 =================================

?m8					;8 bits left
	move.b	(a0)+,d1		;load first 8 bits
	add.b	d1,d1			;check bit		*** 7
	bcs.s	?dolone_m8		;'1' do lone byte
	
?chknear_m8
	move.l	a2,a6			;load address
	add.b	d1,d1			;check bit		*** 6
	bcs.s	?offset11_m8		;'01' get 11 bit offset
	move.b	(a1)+,d5
	suba.l	d5,a6			;offset pointer
	add.b	d1,d1			;check count bit	*** 5
	bcc.s	?do2near_m8		;'0'

	move.b	(a6)+,(a2)+
?do2near_m8
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	?bnd5_m8
	
	bra	?m5

?offset11_m8
	lsl.w	#3,d1			;			*** 3
	move.w	d1,d6
	and.w	d4,d6			;mask upper 5 bits
	move.b	(a1)+,d6		;get ls 8 bits
	suba.l	d6,a6			;offset pointer
	add.b	d1,d1			;check bit		*** 2
	bcs.s	?chklong_m8		;'1x'
	add.b	d1,d1			;check bit		*** 1
	bcs.s	?do4far_m8		;'01'
	bra.s	?do3far_m8		;'00'
?chklong_m8
	add.b	d1,d1			;check bit		*** 1
	bcc.s	?do5far_m8		;'10'
	moveq	#0,d0			;clear counter
	move.b	(a1)+,d0		;get count
	beq.s	?quit_m8
	subq	#6,d0			;will do 5 hard-coded
; For a long, there is a minimum of 6 possible bytes to move
; any number less than 6 is assumed to be a 1 since we already
; check for the zero case.  This will save 4 cycles.
	bmi.s	?shuffle_m8		;the mimimum is 6
?loop_m8
	move.b	(a6)+,(a2)+
	dbra	d0,?loop_m8
?do5far_m8
	move.b	(a6)+,(a2)+
?do4far_m8
	move.b	(a6)+,(a2)+
?do3far_m8
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	?bnd1_m8

	bra	?m1

?quit_m8
	move.w	#DONE,d0		;set exit code
	rts
?shuffle_m8
	move.w	#SHUFFLE,d0		;set exit code
	moveq	#1,d2			;set bits left
	rts
?bnd5_m8
	move.w	#BARRIER,d0		;set exit code
	moveq	#5,d2			;set bits left
	rts
?bnd1_m8
	move.w	#BARRIER,d0		;set exit code
	moveq	#1,d2			;set bits left
	rts

?dolone_m8
	move.b	(a1)+,(a2)+		;move a single byte

;============================ M O D U L E   7 =================================

?m7					;7 bits left
	add.b	d1,d1			;check bit		*** 6
	bcs.s	?dolone_m7		;'1' do lone byte
	
?chknear_m7
	move.l	a2,a6			;load address
	add.b	d1,d1			;check bit		*** 5
	bcs.s	?offset11_m7		;'01' get 11 bit offset
	move.b	(a1)+,d5
	suba.l	d5,a6			;offset pointer
	add.b	d1,d1			;check count bit	*** 4
	bcc.s	?do2near_m7		;'0'

	move.b	(a6)+,(a2)+
?do2near_m7
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	?bnd4_m7
	
	bra	?m4

?offset11_m7
	lsl.w	#3,d1			;			*** 2
	move.w	d1,d6
	and.w	d4,d6			;mask upper 5 bits
	move.b	(a1)+,d6		;get ls 8 bits
	suba.l	d6,a6			;offset pointer
	add.b	d1,d1			;check bit		*** 1
	bcs.s	?chklong_m7		;'1x'
	add.b	d1,d1			;check bit		*** 0
	bcs.s	?do4far_m7		;'01'
	bra.s	?do3far_m7		;'00'
?chklong_m7
	add.b	d1,d1			;check bit		*** 0
	bcc.s	?do5far_m7		;'10'
	moveq	#0,d0			;clear counter
	move.b	(a1)+,d0		;get count
	beq.s	?quit_m7
	subq	#6,d0			;will do 5 hard-coded
; For a long, there is a minimum of 6 possible bytes to move
; any number less than 6 is assumed to be a 1 since we already
; check for the zero case.  This will save 4 cycles.
	bmi.s	?shuffle_m7		;the mimimum is 6
?loop_m7
	move.b	(a6)+,(a2)+
	dbra	d0,?loop_m7
?do5far_m7
	move.b	(a6)+,(a2)+
?do4far_m7
	move.b	(a6)+,(a2)+
?do3far_m7
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	?bnd0_m7

	bra	?m8

?quit_m7
	move.w	#DONE,d0		;set exit code
	rts
?shuffle_m7
	move.w	#SHUFFLE,d0		;set exit code
	moveq	#0,d2			;set bits left
	rts
?bnd4_m7
	move.w	#BARRIER,d0		;set exit code
	moveq	#4,d2			;set bits left
	rts
?bnd0_m7
	move.w	#BARRIER,d0		;set exit code
	moveq	#0,d2			;set bits left
	rts

?dolone_m7
	move.b	(a1)+,(a2)+		;move a single byte

;============================ M O D U L E   6 =================================

?m6					;6 bits left
	add.b	d1,d1			;check bit		*** 5
	bcs.s	?dolone_m6		;'1' do lone byte
	
?chknear_m6
	move.l	a2,a6			;load address
	add.b	d1,d1			;check bit		*** 4
	bcs.s	?offset11_m6		;'01' get 11 bit offset
	move.b	(a1)+,d5
	suba.l	d5,a6			;offset pointer
	add.b	d1,d1			;check count bit	*** 3
	bcc.s	?do2near_m6		;'0'

	move.b	(a6)+,(a2)+
?do2near_m6
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	?bnd3_m6
	
	bra	?m3

?offset11_m6
	lsl.w	#3,d1			;			*** 1
	move.w	d1,d6
	and.w	d4,d6			;mask upper 5 bits
	move.b	(a1)+,d6		;get ls 8 bits
	suba.l	d6,a6			;offset pointer
	add.b	d1,d1			;check bit		*** 0
	bcs.s	?chklong_m6		;'1x'
	move.b	(a0)+,d1		;get 8 more bits	*** 8
	add.b	d1,d1			;check bit		*** 7
	bcs.s	?do4far_m6		;'01'
	bra.s	?do3far_m6		;'00'
?chklong_m6
	move.b	(a0)+,d1		;get 8 more bits	*** 8
	add.b	d1,d1			;check bit		*** 7
	bcc.s	?do5far_m6		;'10'
	moveq	#0,d0			;clear counter
	move.b	(a1)+,d0		;get count
	beq.s	?quit_m6
	subq	#6,d0			;will do 5 hard-coded
; For a long, there is a minimum of 6 possible bytes to move
; any number less than 6 is assumed to be a 1 since we already
; check for the zero case.  This will save 4 cycles.
	bmi.s	?shuffle_m6		;the mimimum is 6
?loop_m6
	move.b	(a6)+,(a2)+
	dbra	d0,?loop_m6
?do5far_m6
	move.b	(a6)+,(a2)+
?do4far_m6
	move.b	(a6)+,(a2)+
?do3far_m6
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	?bnd7_m6

	bra	?m7

?quit_m6
	move.w	#DONE,d0		;set exit code
	rts
?shuffle_m6
	move.w	#SHUFFLE,d0		;set exit code
	moveq	#7,d2			;set bits left
	rts
?bnd3_m6
	move.w	#BARRIER,d0		;set exit code
	moveq	#3,d2			;set bits left
	rts
?bnd7_m6
	move.w	#BARRIER,d0		;set exit code
	moveq	#7,d2			;set bits left
	rts

?dolone_m6
	move.b	(a1)+,(a2)+		;move a single byte

;============================ M O D U L E   5 =================================

?m5					;5 bits left
	add.b	d1,d1			;check bit		*** 4
	bcs.s	?dolone_m5		;'1' do lone byte
	
?chknear_m5
	move.l	a2,a6			;load address
	add.b	d1,d1			;check bit		*** 3
	bcs.s	?offset11_m5		;'01' get 11 bit offset
	move.b	(a1)+,d5
	suba.l	d5,a6			;offset pointer
	add.b	d1,d1			;check count bit	*** 2
	bcc.s	?do2near_m5		;'0'

	move.b	(a6)+,(a2)+
?do2near_m5
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	?bnd2_m5
	
	bra	?m2

?offset11_m5
	lsl.w	#3,d1			;			*** 0
	move.b	(a0)+,d1		;get 8 more bits	*** 8
	move.w	d1,d6
	and.w	d4,d6			;mask upper 5 bits
	move.b	(a1)+,d6		;get ls 8 bits
	suba.l	d6,a6			;offset pointer
	add.b	d1,d1			;check bit		*** 7
	bcs.s	?chklong_m5		;'1x'
	add.b	d1,d1			;check bit		*** 6
	bcs.s	?do4far_m5		;'01'
	bra.s	?do3far_m5		;'00'
?chklong_m5
	add.b	d1,d1			;check bit		*** 6
	bcc.s	?do5far_m5		;'10'
	moveq	#0,d0			;clear counter
	move.b	(a1)+,d0		;get count
	beq.s	?quit_m5
	subq	#6,d0			;will do 5 hard-coded
; For a long, there is a minimum of 6 possible bytes to move
; any number less than 6 is assumed to be a 1 since we already
; check for the zero case.  This will save 4 cycles.
	bmi.s	?shuffle_m5		;the mimimum is 6
?loop_m5
	move.b	(a6)+,(a2)+
	dbra	d0,?loop_m5
?do5far_m5
	move.b	(a6)+,(a2)+
?do4far_m5
	move.b	(a6)+,(a2)+
?do3far_m5
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	?bnd6_m5

	bra	?m6

?quit_m5
	move.w	#DONE,d0		;set exit code
	rts
?shuffle_m5
	move.w	#SHUFFLE,d0		;set exit code
	moveq	#6,d2			;set bits left
	rts
?bnd2_m5
	move.w	#BARRIER,d0		;set exit code
	moveq	#2,d2			;set bits left
	rts
?bnd6_m5
	move.w	#BARRIER,d0		;set exit code
	moveq	#6,d2			;set bits left
	rts

?dolone_m5
	move.b	(a1)+,(a2)+		;move a single byte

;============================ M O D U L E   4 =================================

?m4					;4 bits left
	add.b	d1,d1			;check bit		*** 3
	bcs.s	?dolone_m4		;'1' do lone byte
	
?chknear_m4
	move.l	a2,a6			;load address
	add.b	d1,d1			;check bit		*** 2
	bcs.s	?offset11_m4		;'01' get 11 bit offset
	move.b	(a1)+,d5
	suba.l	d5,a6			;offset pointer
	add.b	d1,d1			;check count bit	*** 1
	bcc.s	?do2near_m4		;'0'

	move.b	(a6)+,(a2)+
?do2near_m4
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	?bnd1_m4
	
	bra	?m1

?offset11_m4
	lsl.w	#2,d1			;			*** 0
	move.b	(a0)+,d1		;get 8 more bits	*** 8
	add.w	d1,d1			;shift 1		*** 7
	move.w	d1,d6
	and.w	d4,d6			;mask upper 5 bits
	move.b	(a1)+,d6		;get ls 8 bits
	suba.l	d6,a6			;offset pointer
	add.b	d1,d1			;check bit		*** 6
	bcs.s	?chklong_m4		;'1x'
	add.b	d1,d1			;check bit		*** 5
	bcs.s	?do4far_m4		;'01'
	bra.s	?do3far_m4		;'00'
?chklong_m4
	add.b	d1,d1			;check bit		*** 5
	bcc.s	?do5far_m4		;'10'
	moveq	#0,d0			;clear counter
	move.b	(a1)+,d0		;get count
	beq.s	?quit_m4
	subq	#6,d0			;will do 5 hard-coded
; For a long, there is a minimum of 6 possible bytes to move
; any number less than 6 is assumed to be a 1 since we already
; check for the zero case.  This will save 4 cycles.
	bmi.s	?shuffle_m4		;the mimimum is 6
?loop_m4
	move.b	(a6)+,(a2)+
	dbra	d0,?loop_m4
?do5far_m4
	move.b	(a6)+,(a2)+
?do4far_m4
	move.b	(a6)+,(a2)+
?do3far_m4
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	?bnd5_m4

	bra	?m5

?quit_m4
	move.w	#DONE,d0		;set exit code
	rts
?shuffle_m4
	move.w	#SHUFFLE,d0		;set exit code
	moveq	#5,d2			;set bits left
	rts
?bnd1_m4
	move.w	#BARRIER,d0		;set exit code
	moveq	#1,d2			;set bits left
	rts
?bnd5_m4
	move.w	#BARRIER,d0		;set exit code
	moveq	#5,d2			;set bits left
	rts

?dolone_m4
	move.b	(a1)+,(a2)+		;move a single byte

;============================ M O D U L E   3 =================================

?m3					;3 bits left
	add.b	d1,d1			;check bit		*** 2
	bcs.s	?dolone_m3		;'1' do lone byte
	
?chknear_m3
	move.l	a2,a6			;load address
	add.b	d1,d1			;check bit		*** 1
	bcs.s	?offset11_m3		;'01' get 11 bit offset
	move.b	(a1)+,d5
	suba.l	d5,a6			;offset pointer
	add.b	d1,d1			;check count bit	*** 0
	bcc.s	?do2near_m3		;'0'

	move.b	(a6)+,(a2)+
?do2near_m3
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	?bnd0_m3
	
	bra	?m8

?offset11_m3
	add.w	d1,d1			;shift once		*** 0
	move.b	(a0)+,d1		;get 8 more bits	*** 8
	lsl.w	#2,d1			;			*** 6
	move.w	d1,d6
	and.w	d4,d6			;mask upper 5 bits
	move.b	(a1)+,d6		;get ls 8 bits
	suba.l	d6,a6			;offset pointer
	add.b	d1,d1			;check bit		*** 5
	bcs.s	?chklong_m3		;'1x'
	add.b	d1,d1			;check bit		*** 4
	bcs.s	?do4far_m3		;'01'
	bra.s	?do3far_m3		;'00'
?chklong_m3
	add.b	d1,d1			;check bit		*** 4
	bcc.s	?do5far_m3		;'10'
	moveq	#0,d0			;clear counter
	move.b	(a1)+,d0		;get count
	beq.s	?quit_m3
	subq	#6,d0			;will do 5 hard-coded
; For a long, there is a minimum of 6 possible bytes to move
; any number less than 6 is assumed to be a 1 since we already
; check for the zero case.  This will save 4 cycles.
	bmi.s	?shuffle_m3		;the mimimum is 6
?loop_m3
	move.b	(a6)+,(a2)+
	dbra	d0,?loop_m3
?do5far_m3
	move.b	(a6)+,(a2)+
?do4far_m3
	move.b	(a6)+,(a2)+
?do3far_m3
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	?bnd4_m3

	bra	?m4

?quit_m3
	move.w	#DONE,d0		;set exit code
	rts
?shuffle_m3
	move.w	#SHUFFLE,d0		;set exit code
	moveq	#4,d2			;set bits left
	rts
?bnd0_m3
	move.w	#BARRIER,d0		;set exit code
	moveq	#8,d2			;set bits left
	rts
?bnd4_m3
	move.w	#BARRIER,d0		;set exit code
	moveq	#4,d2			;set bits left
	rts

?dolone_m3
	move.b	(a1)+,(a2)+		;move a single byte

;============================ M O D U L E   2 =================================

?m2					;2 bits left
	add.b	d1,d1			;check bit		*** 1
	bcs.s	?dolone_m2		;'1' do lone byte
	
?chknear_m2
	move.l	a2,a6			;load address
	add.b	d1,d1			;check bit		*** 0
	bcs.s	?offset11_m2		;'01' get 11 bit offset
	move.b	(a0)+,d1		;get 8 more bits	*** 8
	move.b	(a1)+,d5
	suba.l	d5,a6			;offset pointer
	add.b	d1,d1			;check count bit	*** 7
	bcc.s	?do2near_m2		;'0'

	move.b	(a6)+,(a2)+
?do2near_m2
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	?bnd7_m2
	
	bra	?m7

?offset11_m2
	move.b	(a0)+,d1		;get 8 more bits	*** 8
	lsl.w	#3,d1			;			*** 5
	move.w	d1,d6
	and.w	d4,d6			;mask upper 5 bits
	move.b	(a1)+,d6		;get ls 8 bits
	suba.l	d6,a6			;offset pointer
	add.b	d1,d1			;check bit		*** 4
	bcs.s	?chklong_m2		;'1x'
	add.b	d1,d1			;check bit		*** 3
	bcs.s	?do4far_m2		;'01'
	bra.s	?do3far_m2		;'00'
?chklong_m2
	add.b	d1,d1			;check bit		*** 3
	bcc.s	?do5far_m2		;'10'
	moveq	#0,d0			;clear counter
	move.b	(a1)+,d0		;get count
	beq.s	?quit_m2
	subq	#6,d0			;will do 5 hard-coded
; For a long, there is a minimum of 6 possible bytes to move
; any number less than 6 is assumed to be a 1 since we already
; check for the zero case.  This will save 4 cycles.
	bmi.s	?shuffle_m2		;the mimimum is 6
?loop_m2
	move.b	(a6)+,(a2)+
	dbra	d0,?loop_m2
?do5far_m2
	move.b	(a6)+,(a2)+
?do4far_m2
	move.b	(a6)+,(a2)+
?do3far_m2
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	?bnd3_m2

	bra	?m3

?quit_m2
	move.w	#DONE,d0		;set exit code
	rts
?shuffle_m2
	move.w	#SHUFFLE,d0		;set exit code
	moveq	#3,d2			;set bits left
	rts
?bnd7_m2
	move.w	#BARRIER,d0		;set exit code
	moveq	#7,d2			;set bits left
	rts
?bnd3_m2
	move.w	#BARRIER,d0		;set exit code
	moveq	#3,d2			;set bits left
	rts

?dolone_m2
	move.b	(a1)+,(a2)+		;move a single byte

;============================ M O D U L E   1 =================================

?m1					;1 bits left
	add.b	d1,d1			;check bit 		*** 0
	bcs.s	?dolone_m1		;'1' do lone byte
	
?chknear_m1
	move.b	(a0)+,d1		;get 8 more bits	*** 8
	move.l	a2,a6			;load address
	add.b	d1,d1			;check bit		*** 7
	bcs.s	?offset11_m1		;'01' get 11 bit offset
	move.b	(a1)+,d5
	suba.l	d5,a6			;offset pointer
	add.b	d1,d1			;check count bit	*** 6
	bcc.s	?do2near_m1		;'0'

	move.b	(a6)+,(a2)+
?do2near_m1
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	?bnd6_m1
	
	bra	?m6

?offset11_m1
	lsl.w	#3,d1			;			*** 4
	move.w	d1,d6
	and.w	d4,d6			;mask upper 5 bits
	move.b	(a1)+,d6		;get ls 8 bits
	suba.l	d6,a6			;offset pointer
	add.b	d1,d1			;check bit		*** 3
	bcs.s	?chklong_m1		;'1x'
	add.b	d1,d1			;check bit		*** 2
	bcs.s	?do4far_m1		;'01'
	bra.s	?do3far_m1		;'00'
?chklong_m1
	add.b	d1,d1			;check bit		*** 2
	bcc.s	?do5far_m1		;'10'
	moveq	#0,d0			;clear counter
	move.b	(a1)+,d0		;get count
	beq.s	?quit_m1
	subq	#6,d0			;will do 5 hard-coded
; For a long, there is a minimum of 6 possible bytes to move
; any number less than 6 is assumed to be a 1 since we already
; check for the zero case.  This will save 4 cycles.
	bmi.s	?shuffle_m1		;the mimimum is 6
?loop_m1
	move.b	(a6)+,(a2)+
	dbra	d0,?loop_m1
?do5far_m1
	move.b	(a6)+,(a2)+
?do4far_m1
	move.b	(a6)+,(a2)+
?do3far_m1
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+
	move.b	(a6)+,(a2)+

	cmp.w	a2,d7
	bls.s	?bnd2_m1

	bra	?m2

?quit_m1
	move.w	#DONE,d0		;set exit code
	rts
?shuffle_m1
	move.w	#SHUFFLE,d0		;set exit code
	moveq	#2,d2			;set bits left
	rts
?bnd6_m1
	move.w	#BARRIER,d0		;set exit code
	moveq	#6,d2			;set bits left
	rts
?bnd2_m1
	move.w	#BARRIER,d0		;set exit code
	moveq	#2,d2			;set bits left
	rts

?dolone_m1
	move.b	(a1)+,(a2)+		;move a single byte
	bra	?m8

	endif

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
