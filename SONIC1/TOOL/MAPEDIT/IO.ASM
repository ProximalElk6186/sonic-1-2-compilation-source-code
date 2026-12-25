	list off
	include equ.lib
	include macro.lib
	list on

	public	vdpinit,boxwrt,swread,chrclr,bitdev,bitdevr,saves28,loads28

;-------------------------------------------------------
;	vdp register initial
;-------------------------------------------------------
vdpinit:
	lea	regtbl(pc),a0		;vdp register set
	move.w	#$8000,d0
	moveq	#19-1,d7
?loop0:
	move.b	(a0)+,d0
	move.w	d0,vdp_cmd
	addi.w	#$100,d0
	dbra	d7,?loop0

	filldma	$0000,$10000,$0000,1	;v_ram clear

	moveq	#$40,d0			;io initial
	move.b	d0,cont_a
	move.b	d0,cont_b
	move.b	d0,cont_c
	move.b	#$c0,port_a		;th_bit high set (for power on check)

	move.l	#$40000010,vdp_cmd	;v_scroll ram address set_up
	move.w	#0,vdp_data		;scroll_a v_scroll data set
	move.w	#0,vdp_data		;scroll_b v_scroll data set

	rts

regtbl:
	dc.b	00000100b	;00 graphic 5,hv_int.enable
	dc.b	00010100b	;01 	"	"
	dc.b	00110000b	;02 scroll_a base address = 0c000h
	dc.b	00110100b	;03 window base address = 0d000h
	dc.b	00000111b	;04 scroll_b base address = 0e000h
	dc.b	01111100b	;05 sprite atri. base address = 0f800h
	dc.b	00000000b	;06 sprite gene. base address = 00000h
	dc.b	00100000b	;07 back drop color = palet 2,0
	dc.b	00000000b	;08 (no use)
	dc.b	00000000b	;09 (no use)
	dc.b	00000000b	;10 h_int. point set
	dc.b	00000000b	;11 h_scroll a laster & v_scroll is all
	dc.b	10000001b	;12 external clock & 40cell & shadow enable
	dc.b	00111111b	;13 h_scroll data base address = 0fc00h
	dc.b	00000000b	;14 pattern gene. base address = 00000h
	dc.b	00000010b	;15 vram address inc. = 2 (word)
	dc.b	00000001b	;16 a,b_scroll (v_32,h_64)
	dc.b	00000000b	;17 window
	dc.b	00000000b	;18 	"

;-------------------------------------------------------
;	character clear (for shadow use)
;-------------------------------------------------------
chrclr:
	svram	$c000			;scroll_a clear
	lea	vdp_data,a1
	moveq	#0,d1
	move.w	#$4000/4-1,d7
?loop0:
	move.l	d1,(a1)
	dbra	d7,?loop0
sprclr:				;sprite clear
	svram	$f800
	move.l	#0,vdp_data		;end code set to sptite vram
	move.l	#0,sprbuf		;end code set to sprite ram
	rts

;-------------------------------------------------------
;	box write (to vram)
;	  situation scroll_a = $c000 scroll_b = $e000
;	  set	a1.l = table top address
;		d0.l = vram address
;		d1.w = hsize
;		d2.w = vsize
;	  destroy a1,a2,a3,d0,d2,d3,d4
;-------------------------------------------------------
hsize		defl	32*2*2		;scroll vram hsize (32cell*2)

boxwrt:
	lea	vdp_cmd,a2
	lea	vdp_data,a3
	move.l	#hsize*$10000,d4
?loop0:
	move.l	d0,(a2)
	move.w	d1,d3
?loop1:
	move.w	(a1)+,(a3)		;h_write
	dbra	d3,?loop1
	add.l	d4,d0			;next line address set
	dbra	d2,?loop0
	rts

;-------------------------------------------------------
;	switch read
;	  ret	swdata1   = switch_1 condition
;	  	swdata1+1 = switch_1 edge condition
;-------------------------------------------------------
swread:
	move.w	#$100,z80busreq		; z80 bus request set
	move.b	#$00,port_a		; TH bit low set
	nop
	nop
	move.b	port_a,d0		; port a read (extra switch read)
	lsl.b	#2,d0
	andi.b	#$c0,d0
	move.b	#$40,port_a		; TH bit high set
	nop
	nop
	move.b	port_a,d1		; port a read (nomal switch read)
	andi.b	#$3f,d1
	or.b	d1,d0
	not.b	d0
	lea	swdata1,a0		; joy_stick 1 switch data address
	move.b	d0,d1
	move.b	(a0),d2			; switch data 1 read (old)
	eor.b	d2,d0
	move.b	d1,(a0)+		; switch data 1 set
	and.b	d1,d0
	move.b	d0,(a0)+		; switch data 1 set (edge)
	move.w	#$000,z80busreq		; z80 bus request set
	rts

;------------------------------------------------------------------------------
;-------------------------------------------------------------
;	ÉrÉbÉgÉfÅ[É^Å[Ç©ÇÁÉoÉCÉgÉeÅ[ÉuÉãÇéQè∆ÇµÇƒ
;	ÇuÇqÇ`ÇlÇ…ÉâÉCÉgÇ∑ÇÈÅB	(ÇwÇnÇqÉÇÅ[ÉhëŒâûî≈)
;-------------------------------------------------------------
;	in	a0.l = source data address
;	out	-
;	break	nothing
;-------------------------------------------------------------
;[memo]
;	Ç†ÇÁÇ©Ç∂ÇﬂÉAÉhÉåÉXÇÉZÉbÉgÉAÉbÉvÇµÇƒÇ®Ç≠
;	ÉXÉNÉâÉbÉ`ÉâÉÄÇ∆ÇµÇƒÅêÇQÇOÇOïKóv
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
;	ÉrÉbÉgÉfÅ[É^Å[Ç©ÇÁÉoÉCÉgÉeÅ[ÉuÉãÇéQè∆ÇµÇƒ
;	ÇqÇ`ÇlÇ…ÉâÉCÉgÇ∑ÇÈÅB	(ÇwÇnÇqÉÇÅ[ÉhëŒâûî≈)
;-------------------------------------------------------------
;	in	a0.l = source data address
;		a4.l = work ram address
;	out	-
;	break	nothing
;-------------------------------------------------------------
bitdevr:
	movem.l	d0-d7/a0-a1/a3-a5,-(sp)
	lea.l	bitdevram,a3
bitboth:
	lea.l	bitdevwk,a1
	move.w	(a0)+,d2
	add.w	d2,d2
	bcc.b	?10
	adda.w	#10,a3
?10:
	add.w	d2,d2
	add.w	d2,d2
	move.w	d2,a5
	moveq	#8,d3
	moveq	#0,d2
	moveq	#0,d4

	bsr.w	setupinterptab

;	readinit -- initialize for future reads
readinit:
	move.b	(a0)+,d5
	asl.w	#8,d5
	move.b	(a0)+,d5
	moveq	#16,d6
fetchdata:
	moveq	#8,d0
	bsr.w	readbits
	cmp.w	#$fc,d1
	bcc.b	specialcode
	add.w	d1,d1
	move.b	0(a1,d1.w),d0
	ext.w	d0
	bsr.w	advptr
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
	bsr.w	advptr
	moveq	#7,d0
	bsr.w	readadv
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
bitdevdone:
	movem.l	(sp)+,d0-d7/a0-a1/a3-a5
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

bitmask:
	dc.w	$01,$03,$07,$0f,$1f,$3f,$7f,$ff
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

;=======================================================================
;	saver.asm --
;	Copyright(c) 1989 SEGA  produced by R&D Dept. #6
;	Written by Masaki Kawahori	in Jul. 13, 1989
;	Last Updated			in Jul. 14, 1989
;-----------------------------------------------------------------------
;note:	Link 'CODE' section free address.
;	'DATA','HIGH32K' section is not use.
;=======================================================================
	.symbols			;for ZAX ICE symbol file
	.linklist			;for absolute link list
;assemble switch
SWDATA		equ	0
SWBSS		equ	0
SWMODINF	equ	0
SWDEBUG		equ	0

	.HIGH32K
__LHIGH32K	equ	0
	.ends

;---------------------------------------
;	port define
;---------------------------------------
pz80busrq	equ	00a11100h	;z80 bus request address
pdataa		equ	00a10003h	;port data A
pdatab		equ	00a10005h	;port data B
pdatac		equ	00a10007h	;port data C

;---------------------------------------
;	macro define
;---------------------------------------
z80_disable	.macro
	move.w	sr,-(sp)		;push status register
	move.w	#$2700,sr		;all interrupt disable
	move.w	#$0100,pz80busrq	;z80 BUSRQ active
	.endm

z80_enable	.macro
	move.w	#0,pz80busrq		;z80 BUSRQ inactive
	move.w	(sp)+,sr		;pop status register
	.endm

;-----------------------------------------------------------------------
;	PROGRAM
;-----------------------------------------------------------------------
	.CODE
__L_TEXT	equ	$		;must be code area start
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<
;	module information
;>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
	.if SWMODINF
	db	'SAVER______',0		;module name
	dw	0,0			;vertion,type
	.long	0			;ptr. next module
	.long	__S_TEXT+__Sdata	;module size
	.long	start-__L_TEXT		;start address
	.long	__Sdata+__Sbss		;work RAM size
	.endif

;=======================================
;	start
;=======================================
	.if SWDEBUG
	bsr.w	start
ice_break:
	nop
	nop
	bra.s	$
start:
	move.l	#$100,d0
	lea.l	$ff0000,a0
	lea.l	$0ff1000,a1
	lea.l	$0ff2000,a2
	bsr	saves28
	rts
	.endif

;=======================================
;	saves28 -- save s28 file
;IN	d0.l	data size
;	a0	ptr. data
;=======================================
ARGSIZ		set	-14
ARG0		set	-1		;XON/XOFF
ARG1		set	-2		;Tx flag
ARG2		set	-4		;Tx data
ARG3		set	-8		;data size counter
ARG4		set	-9		;1 line counter(byte count)
ARG5		set	-10		;check sum
ARG6		set	-14		;ptr. data top
saves28:
	lea.l	pdatab,a3
	link	a6,#ARGSIZ
	z80_disable
	move.l	d0,ARG3(A6)
	movea.l	a0,ARG6(A6)
	movea.l	a0,a5
	bsr	initall
	bra	?l1
?l2:
	move.b	#$14,ARG4(a6)
	cmp.l	#$10,ARG3(a6)
	bcc.s	?l3
	move.l	ARG3(a6),d0
	move.b	d0,ARG4(a6)
	addq.b	#4,ARG4(a6)
?l3:
	clr.b	ARG5(a6)
	move.w	#'S2',d0
	bsr	trndat
;
	move.b	ARG4(a6),d0
	add.b	d0,ARG5(a6)		;sum
	bsr	trndatn
;
	move.l	a5,d0
	bsr	trnadr
;
	subq.b	#4,ARG4(a6)
	moveq.l	#0,d0
	move.b	ARG4(A6),d0
	sub.l	d0,ARG3(a6)
	subq.b	#1,ARG4(a6)
?l4:
	move.b	(a5)+,d0
	add.b	d0,ARG5(a6)		;sum
	bsr	trndatn
	subq.b	#1,ARG4(a6)
	bcc.s	?l4
;
	move.b	ARG5(a6),d0
	not	d0
	bsr	trndatn
;
	bsr	trncrlf
?l1:
	tst.l	ARG3(a6)
	bne	?l2
	bsr	trnendrec
	bsr	trneof
	bsr	termall
	z80_enable
	unlk	a6
	rts

;=======================================
;	trnendrec
;=======================================
trnendrec:
	clr.b	ARG5(a6)
	move.w	#'S8',d0
	bsr	trndat
	move.b	#4,d0
	add.b	d0,ARG5(a6)		;sum
	bsr	trndatn
	move.l	ARG6(A6),d0
	bsr	trnadr
	move.b	ARG5(a6),d0
	not	d0
	bsr	trndatn
	bsr	trncrlf
	rts

;=======================================
;	trnadr
;IN	a3	data port
;OUT	a4	tx data port
;=======================================
trnadr:
	move.w	d0,-(sp)
	lsr.l	#8,d0
	move.w	d0,-(sp)
	lsr.l	#8,d0
	add.b	d0,ARG5(a6)		;sum
	bsr	trndatn
	move.w	(sp)+,d0
	add.b	d0,ARG5(a6)		;sum
	bsr	trndatn
	move.w	(sp)+,d0
	add.b	d0,ARG5(a6)		;sum
	bsr	trndatn
	rts

;=======================================
;	initall
;IN	a3	data port
;OUT	a4	tx data port
;=======================================
initall:
	move.w	a3,d0
	asl.w	#1,d0
	addq.w	#6,d0
	lea.l	0(a3,d0.w),a4
	bsr	rsinit
	bclr.b	#3,(a3)			;rts on
	rts

;=======================================
;	termall
;IN	a3	data port
;=======================================
termall:
	bset.b	#3,(a3)			;rts off
	rts

;=======================================
;	trndatn
;IN	d0.b	data
;	a3	data port
;	a4	tx data port
;	ARG0(a6) XON/XOFF
;=======================================
trndatn:
	bsr	ntoa
	bsr	trndat
	rts

;=======================================
;	trndat
;IN	d0.w	data
;	a3	data port
;	a4	tx data port
;	ARG0(a6) XON/XOFF
;=======================================
trndat:
	move.w	d0,ARG2(a6)
	bsr	outdat
	move.b	ARG2+1(a6),ARG2(a6)
	bsr	outdat
	rts

;=======================================
;	trneof
;	trncrlf
;IN	a4	tx data port
;=======================================
trneof:
	move.b	#'Z'-$40,ARG2(a6)
	bra	outdat
	bsr	outdat
	rts

trncrlf:
	move.b	#'M'-$40,ARG2(a6)
	bsr	outdat
	move.b	#'J'-$40,ARG2(a6)
	bsr	outdat
	rts

;=======================================
;	ntoa
;IN	d0.b	data
;OUT	d0.w
;break:	d0,d1,a0
;=======================================
ntoatbl:
	db	'0123456789ABCDEF',0

ntoa:
	move.b	d0,d1
	lsr.b	#4,d0
	and.w	#$000f,d0
	move.b	ntoatbl(pc,d0.w),d0
	lsl.w	#8,d0
	and.w	#$000f,d1
	move.b	ntoatbl(pc,d1.w),d0
	rts

;=======================================
;	rsinit -- RS232C port init
;IN	a3	data port
;	a4	tx data port
;=======================================
rsinit:
	move.b	#01001000b,6(a3)		;pctrl
	move.b	#00110000b,4(a4)		;psctl
	move.b	#00000000b,(a3)			;pdata
	rts

;=======================================
;	outdat
;IN	a3	data port
;	a4	tx data port
;	ARG0(a6) XON/XOFF
;	ARG2(a6) Tx data
;OUT	cc/cs	OK/BUSY
;=======================================
outdat:
?l2:
	bsr	chkrx
	bcc.s	?l1
	move.b	d0,ARG0(a6)		;XON/XOFF
?l1:
	btst.b	#2,(a3)			;cheak cts
	bne.s	?l2
	btst.b	#0,4(a4)		;Tx ready
	bne.s	?l2
	move.b	ARG2(a6),(a4)
	.if SWDEBUG
	move.b	ARG2(a6),(a2)+
	.endif
	rts

;=======================================
;	chkrx -- check flow control
;IN	a3	data port
;	a4	tx data port
;OUT	cc
;	cs/d0.b	0:cont  1:stop
;=======================================
chkrx:
	move.b	4(a4),d1
	btst.l	#1,d1			;Rx ready
	beq.s	?l1
	move.b	2(a4),d0		;read Rx data
	btst.l	#2,d1			;flamming err
	bne.s	?l1
;
	.if SWDEBUG
	move.b	d0,(a1)+
	.endif
	cmp.b	#'S'-$40,d0
	beq.s	?stop
	cmp.b	#'Q'-$40,d0
	beq.s	?continue
?l1:
	or.w	d1,d1
	bra.s	?exit
?stop:
	moveq.l	#1,d0
	bra.s	?exit0
?continue:
	moveq.l	#0,d0
?exit0:
	move.w	#1,ccr
?exit:
	rts

;---------------------------------------
__H_TEXT	equ	$
__S_TEXT	equ	(__H_TEXT-__L_TEXT)

;-----------------------------------------------------------------------
;	DATA
;-----------------------------------------------------------------------
__Bdata		equ	$
__Sdata		equ	($-__Bdata)

;-----------------------------------------------------------------------
;	WORK
;-----------------------------------------------------------------------
	.DATA
__Ldata		equ	$		;must be work RAM area start
		ds	__Sdata
__Hdata		equ	$
__Lbss		equ	$

;---------------------------------------
__Hbss		equ	$
__Sbss		equ	__Hbss-__Lbss

;=======================================================================
;	loader.asm --
;	Copyright(c) 1989 SEGA  produced by R&D Dept. #6
;	Written by Masaki Kawahori	in Apr. 21, 1989
;	Last Updated			in Apr. 21, 1989
;-----------------------------------------------------------------------
;.CODEÇÕÇOÇeÇeÇOÇOÇOÇOÇàÇ…ÅA.DATA.HIGH32KÇÕÇ«Ç±Ç≈Ç‡ÇÊÇ¢ÅB
;=======================================================================
	.symbols
	.linklist
;assemble switch
SWPRN		equ	0
SWPORTB		equ	0

;---------------------------------------
;	port define
;---------------------------------------
pctrlc		equ	00a1000dh	;port control C
ptxdtc		equ	00a1001bh	;port Tx data C
prxdtc		equ	00a1001dh	;port Rx data C
psctlc		equ	00a1001fh	;port S-control C

readdata	.macro
	bsr	_ldrread
;;;;	cmp.b	#1ah,d0
;;;;	beq	?endoffile
	.endm

;-----------------------------------------------------------------------
;	ÇoÇqÇnÇfÇqÇ`Çl
;-----------------------------------------------------------------------
	.CODE
;<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<
;	module information
;>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
ARGSIZ		set	-8
ARG0		set	-1		;numbercounter
ARG1		set	-2		;for get data
ARG2		set	-6		;address
ARG3		set	-8		;error flag
loads28:
	link	a6,#ARGSIZ
	z80_disable
	clr.w	ARG3(a6)
	bsr	_ldrinit
	bra.s	?l1
?err:
	addq.w	#1,ARG3(a6)
?l1:					;wait 'S'
	readdata
	cmp.b	#'S',d0
	bne.s	?l1
;					;check type
	readdata
	cmp.b	#'8',d0
	beq	?endoffile			;if type 8 then throw data
	cmp.b	#'0',d0
	beq.s	?l1				;if type 0 then throw data
	cmp.b	#'2',d0
	bne.s	?err				;if not type 2 then throw data
;					;get number of data(without check sum)
	readdata
	bsr	aton
	lsl.b	#4,d0
	move.b	d0,ARG0(a6)
	readdata
	bsr	aton
	add.b	ARG0(a6),d0
	subq.b	#4,d0			;without address & check sum
	move.b	d0,ARG0(a6)
;					;get load address
	clr.l	ARG2(a6)
	readdata
	bsr	aton
	lsl.b	#4,d0
	move.b	d0,ARG2+1(a6)
	readdata
	bsr	aton
	add.b	d0,ARG2+1(a6)
	readdata
	bsr	aton
	lsl.b	#4,d0
	move.b	d0,ARG2+2(a6)
	readdata
	bsr	aton
	add.b	d0,ARG2+2(a6)
	readdata
	bsr	aton
	lsl.b	#4,d0
	move.b	d0,ARG2+3(a6)
	readdata
	bsr	aton
	add.b	d0,ARG2+3(a6)
;					;load 1 line data
	bra.s	?l2
?l3:
	readdata
	bsr	aton
	lsl.b	#4,d0
	move.b	d0,ARG1(a6)
	readdata
	bsr	aton
	add.b	d0,ARG1(a6)
	movea.l	ARG2(a6),a0
	move.b	ARG1(a6),(a0)+
	move.l	a0,ARG2(a6)
	subq.b	#1,ARG0(a6)
?l2:
	tst.b	ARG0(a6)
	bne.s	?l3
;					;trash(check sum)
	readdata
	readdata
;
	bra	?l1
?endoffile:
	moveq.l	#12-1,d7
?endoffile1:
	readdata
	bcs.s	?endoffile2
	dbra.w	d7,?endoffile1
?endoffile2:
	z80_enable
	move.w	ARG3(a6),d1
	beq.s	?exit
	move.w	#1,ccr
?exit:
	unlk	a6
	rts

;---------------------------------------
;	aton
;IN	d0.b	data
;OUT	d0.b
;break:	d0,d1,a0
;---------------------------------------
;;;;atontbl:
;;;;	db	'0123456789ABCDEF',0
;;;;
;;;;aton:
;;;;	move.b	d0,d1
;;;;	moveq.l	#0,d0
;;;;	lea.l	atontbl(pc),a0
;;;;	bra.s	?l1	
;;;;?l2:
;;;;	tst.b	(a0)
;;;;	beq.s	?err
;;;;	addq.b	#1,d0
;;;;?l1:
;;;;	cmp.b	(a0)+,d1
;;;;	bne.s	?l2
;;;;?exit:
;;;;	rts
;;;;
;;;;?err:
;;;;	move.w	#1,ccr
;;;;	bra.s	?exit
aton:
	move.b	#30h,d1
	cmp.b	#'A',d0
	bcs.s	?num
	addq.b	#7,d1
?num:
	sub.b	d1,d0
	rts

;=======================================
;	_ldrinit -- port init
;=======================================
_ldrinit:
	move.b	#60h,pctrlc
	move.b	#0,psctlc
	move.b	#0fh,pdatac
	move.b	#4fh,pdatac
	rts

;=======================================
;	_ldrread -- read data
;OUT	cc/d0.b	data
;	cs	ERR(time out)
;=======================================
SWTIMEOUT	equ	1
_ldrread:
	.if SWTIMEOUT
	move.l	d7,-(sp)
	move.l	#$00100000,d7
	.endif
?l1:
	.if SWTIMEOUT
	subq.l	#1,d7
	bcs.s	?err
	.endif
	move.b	pdatac,d0		;rdy check
	btst.l	#4,d0
	bne.s	?l1
	move.b	pdatac,d0		;low nibble
	move.b	#0fh,pdatac		;ack = 0
	ror.w	#4,d0
	move.b	pdatac,d0		;hi nibble
	move.b	#4fh,pdatac		;ack = 1
	rol.w	#4,d0
	or.w	d1,d1
	.if SWTIMEOUT
?exit:
	move.l	(sp)+,d7
	.endif
	rts

	.if SWTIMEOUT
?err:
	move.w	#1,ccr
	bra.s	?exit
	.endif

	.if SWPRN
;=======================================
;	_prninit -- port init
;=======================================
_prninit:
	move.b	#23h,pctrlc
	move.b	#0,psctlc
	move.b	#3,pdatac
	rts

;=======================================
;	_prnwrite -- write to printer
;IN	d0.b	data
;=======================================
_prnwrite:
?l1:	move.b	pdatac,d1		;busy check
	btst.l	#4,d1
	bne.s	?l1
	move.l	#00df00ffh/2,d3
	move.b	d0,d2
	swap	d2
	move.b	d0,d2
	lsl.l	#8,d2
	moveq	#(8-1),d7		;data set
?l2:
	move.b	d3,d2
	swap	d2
	swap	d3
	move.b	d3,d2
	rol.l	#1,d2
	move.b	d2,pdatac		;clk = 0
	swap	d2
	swap	d3
	move.b	d2,pdatac		;clk = 1
	dbra.w	d7,?l2
	move.b	#0fdh,pdatac		;stb = 0
	move.b	#0ffh,pdatac		;stb = h
	rts
	.endif

	end
