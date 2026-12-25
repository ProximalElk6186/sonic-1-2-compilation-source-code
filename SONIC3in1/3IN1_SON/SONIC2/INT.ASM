;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
	include	spequ.lib
;;;	list

;-------------------------------------------------------
;	int.
;-------------------------------------------------------

	xref	swread,random,scoreset,scrollwrt,action,patset,spbgcnt	*,sound
	xref	efectwrt,scrollwrtadva,bitdevi,bitdevi2,dmactr
*** yama ************************************************************************
	xref	logosonic_int,end_cg,air3_cg,bitdev,boxwrt
*** hama ************************************************************************
	xref	ham_disp_zone
*********************************************************************************
	xdef	v_int,h_int,inte

;-------------------------------------------------------
;	v_int.
;-------------------------------------------------------

v_int:				;v_int.
	movem.l	d0-d7/a0-a6,-(sp)	;reg. push
	tst.b	int_flg			;syncro ok .
	beq.w	no_int

?loop0:
	move.w	vdp_cmd,d0		;vdp status register reflesh
	and.w	#8,d0
	beq.s	?loop0
*	tv_off

	svsram	$0000
	move.l	vscroll,vdp_data

	btst.b	#6,mdstatus		; mega drive status (NTSC or PAL)
	beq.b	?jump
	move.w	#$700,d0
?loop:
	dbra	d0,?loop
?jump:
	move.b	int_flg,d0		;syncro ok .
	move.b	#0,int_flg
	move.w	#1,hintflag
	andi.w	#%0000000000111110,d0
	move.w	inttbl(pc,d0.w),d0
	jsr	inttbl(pc,d0.w)
*	tv_on
inte:
	addq.l	#1,systemtimer
	movem.l	(sp)+,d0-d7/a0-a6	;reg. pop
	rte
inttbl:
	dc.w	no_int-inttbl
	dc.w	logoint-inttbl
	dc.w	advaint-inttbl
	dc.w	demoint-inttbl
	dc.w	gameint1-inttbl
	dc.w	gameint2-inttbl
	dc.w	gameint3-inttbl
	dc.w	gameint4-inttbl
	dc.w	pauseint-inttbl
	dc.w	fadeint-inttbl
	dc.w	stopint-inttbl
	dc.w	contint-inttbl
	dc.w	endingint-inttbl
	dc.w	dmaint-inttbl
;-------------------------------------------------------------------------------------
no_int:
	cmpi.b	#demomd+$80,gmmode
	beq.b	?jump0
	cmpi.b	#gamemd+$80,gmmode
	beq.b	?jump0
	cmpi.b	#demomd,gmmode
	beq.b	?jump0
	cmpi.b	#gamemd,gmmode
	beq.b	?jump0

	move.w	#$100,z80busreq		; z80 bus request set
?loop0:
	btst.b	#0,z80busreq
	bne.b	?loop0
	bsr.w	sound
	move.w	#$000,z80busreq		; z80 bus request reset
	bra.b	inte
?jump0:
	tst.b	watermode
	beq.w	?end2

	move.w	vdp_cmd,d0		;vdp status register reflesh

	btst.b	#6,mdstatus		; mega drive status (NTSC or PAL)
	beq.b	?jump
	move.w	#$700,d0
?loop:
	dbra	d0,?loop
?jump:
	move.w	#1,hintflag

	move.w	#$100,z80busreq		; z80 bus request set
?loop2:
	btst.b	#0,z80busreq
	bne.b	?loop2
	tst.b	waterflag
	bne.b	?jump2
	racdma	colorwk,0,64,2		; color set
	bra.b	?jump3
?jump2:
	racdma	colorwk3,0,64,2		; color set
?jump3:
	move.w	hintposi,(a5)
	move.w	#$82*256+%00110000,vdp_cmd	;scroll_a base address = 0c000h
	bsr.w	sound
	move.w	#$000,z80busreq		; z80 bus request reset
	bra.w	inte
?end2:
	move.w	vdp_cmd,d0		;vdp status register reflesh
	svsram	$0000
	move.l	vscroll,vdp_data

	btst.b	#6,mdstatus		; mega drive status (NTSC or PAL)
	beq.b	?jump4
	move.w	#$700,d0
?loop3:
	dbra	d0,?loop3
?jump4:
	move.w	#1,hintflag
	move.w	hintposi,vdp_cmd
	move.w	#$82*256+%00110000,vdp_cmd	;scroll_a base address = 0c000h
*	svram	sprbbase+2
*	move.w	sprbuf+2,vdp_data
	move.l	vscroll3,vscroll3stk
	move.w	#$100,z80busreq		; z80 bus request set
?loop4:
	btst.b	#0,z80busreq
	bne.b	?loop4
	ravdma	sprbuf,sprbbase,80*8/2,2	;sprite data out
	bsr.w	sound
	move.w	#$000,z80busreq		; z80 bus request reset
	bra.w	inte
;-------------------------------------------------------------------------------------
logoint:
	bsr.w	swcolsprset
*** yama ************************************************************************
	ravdma	hscrollbuff,hscrbase,$380/2,2	;hscroll data out
	jsr	logosonic_int	;@@@	bsr	logosonic_int
*********************************************************************************
	tst.w	waittimer
	beq	?jump
	subq.w	#1,waittimer
?jump:
	rts

*** yama ******************************************************************
;-------------------------------------------------------------------------------------
stopint:
	move.b	systemtimer+3,d0
	andi.w	#$0f,d0
	bne.b	?jump2
	move.w	#$100,z80busreq		; z80 bus request set
?loop:
	btst.b	#0,z80busreq
	bne.b	?loop

	bsr.w	swread			; switch read

	move.w	#$000,z80busreq		; z80 bus request reset
?jump2:
	tst.w	waittimer
	beq	?jump
	subq.w	#1,waittimer
?jump:
	rts

*********************************************************************************
;;-------------------------------------------------------------------------------------
;stopint:
;	move.w	#$100,z80busreq		; z80 bus request set
;?loop:
;	btst.b	#0,z80busreq
;	bne.b	?loop
;	bsr.w	swread			; switch read
;	move.w	#$000,z80busreq		; z80 bus request reset
;	tst.w	waittimer
;	beq	?jump
;	subq.w	#1,waittimer
;?jump:
;	rts
;;-------------------------------------------------------------------------------------
advaint:
	bsr.w	swcolsprset
*	bsr.w	scrollwrtadva
	bsr.w	bitdevi2
	tst.w	waittimer
	beq	?jump
	subq.w	#1,waittimer
?jump:
	rts
;-------------------------------------------------------------------------------------
demoint:
	bsr.w	swcolsprset
	rts
;-------------------------------------------------------------------------------------
pauseint:
	cmp.b	#spgamemd,gmmode
	beq.w	gameint2a
;-------------------------------------------------------------------------------------
gameint1:
	move.w	#$100,z80busreq		; z80 bus request set
?loop:
	btst.b	#0,z80busreq
	bne.b	?loop
	bsr.w	swread			; switch read
	tst.b	colorstop
	beq.b	?jump1
	lea	vdp_cmd,a5
	tst.w	pauseflag
	bne.w	?jump2
	subq.b	#1,colorstop
	bne.b	?jump0
	move.b	#0,actionstop
?jump0:
	cmpi.b	#16,colorstop
	bcs.b	?jump1
	lea	vdp_data,a6
	scram	$000*2
	move.w	#$eee,d0
	move.w	#$20-1,d1
?loop2:
	move.w	d0,(a6)
	dbra	d1,?loop2
	scram	$021*2
	move.w	#$20-1,d1
?loop3:
	move.w	d0,(a6)
	dbra	d1,?loop3
	bra.b	?jump2
?jump1:
	tst.b	waterflag
	bne.b	?jump
	racdma	colorwk,0,64,2		; color set
	bra.b	?jump2
?jump:
	racdma	colorwk3,0,64,2		; color set
?jump2:
	move.w	hintposi,(a5)
	move.w	#$82*256+%00110000,vdp_cmd	;scroll_a base address = 0c000h

	ravdma	hscrollbuff,hscrbase,$380/2,2	;hscroll data out
	ravdma	sprbuf,sprbbase,80*8/2,2	;sprite data out
	bsr.w	dmactr
	bsr.w	sound
	move.w	#$000,z80busreq		; z80 bus request reset

	movem.l	scra_h_posit,d0-d7
	movem.l	d0-d7,scra_h_posiw
	movem.l	sc2a_h_posit,d0-d7
	movem.l	d0-d7,sc2a_h_posiw
	movem.l	scrflaga,d0-d3
	movem.l	d0-d3,scrflagaw
	move.l	vscroll3,vscroll3stk

	cmpi.b	#$5c,hintposi+1
	bcc.b	gameint1sub
	move.b	#1,waterflag2
*	addq.l	#4,sp
*	bra.w	inte
	rts
gameint1sub:
	jsr	scrollwrt	;@@@	bsr.w	scrollwrt
	jsr	scoreset
	bsr.w	bitdevi

	tst.w	waittimer
	beq	?wait
	subq.w	#1,waittimer
?wait:
	rts
;-------------------------------------------------------------------------------------
* spgame only
gameint2a:
	move.w	#$100,z80busreq		; z80 bus request set
?loop:
	btst.b	#0,z80busreq
	bne.b	?loop
	bsr	swread
	jsr	sound
	tst.b	switchlatch
	beq.s	?c0
	ravdma	hscrollbuff2,hscrbase,$380/2,2	;hscroll data out
	bra.s	?c1	
?c0
	ravdma	hscrollbuff,hscrbase,$380/2,2	;hscroll data out
?c1
;	lea	vdp_cmd,a6
;	tst.b	bdbuffer
;	bne.s	?c2
;	move.w	#$82*256+%00110000,(a6)	;scroll_a base address = 0c000h
;	bra.s	?c3
;?c2
;	move.w	#$82*256+%00100000,(a6)	;scroll_a base address = 08000h
?c3
	move.w	#$000,z80busreq		; z80 bus request reset
	rts

gameint2:
	move.w	#$100,z80busreq		; z80 bus request set
?loop:
	btst.b	#0,z80busreq
	bne.b	?loop
	bsr.w	swread			; switch read
	bsr	scrbvertcnt
	racdma	colorwk,0,64,2		; color set
	ravdma	sprbuf,sprbbase,80*8/2,2	;sprite data out
	tst.b	bgswitch
	beq.s	?c0
	ravdma	hscrollbuff2,hscrbase,$380/2,2	;hscroll data out
	bra.s	?c1	
?c0	ravdma	hscrollbuff,hscrbase,$380/2,2	;hscroll data out
?c1
	tst.b	bgflipped
	beq.s	?c3
	moveq	#0,d0
	move.b	btimer,d0			; 4
	cmpi.b	#4,d0
	bge.s	?c3
	add.b	d0,d0
	tst.b	bdbuffer
	beq.s	?c2
	add.w	#8,d0				; 8
?c2	move.w	?int2tbl(pc,d0.w),d0
	jsr	?int2tbl(pc,d0.w)

?c3	bsr	FindRate
	add.b	#1,btimer
	move.b	btimer,d0
	cmp.b	d1,d0
	blt.s	?c4
	move.b	#0,btimer	

	lea	vdp_cmd,a6
	tst.b	bdbuffer
	beq.s	?c5
	move.w	#$82*256+%00110000,(a6)	;scroll_a base address = 0c000h
	bra.s	?c6

?int2tbl:
	dc.w	dma4-?int2tbl,dma5-?int2tbl,dma6-?int2tbl,dma7-?int2tbl
	dc.w	dma0-?int2tbl,dma1-?int2tbl,dma2-?int2tbl,dma3-?int2tbl

;;	dc.w	dma5-?int2tbl,dma6-?int2tbl,dma7-?int2tbl,dma8-?int2tbl,dma9-?int2tbl
;;	dc.w	dma0-?int2tbl,dma1-?int2tbl,dma2-?int2tbl,dma3-?int2tbl,dma4-?int2tbl

?c5	move.w	#$82*256+%00100000,(a6)	;scroll_a base address = 08000h
?c6	eor.b	#1,bdbuffer
?c4	bsr.w	dmactr
	jsr	sound
	move.w	#$000,z80busreq		; z80 bus request reset
	bsr.w	bitdevi
	tst.w	waittimer
	beq	?wait
	subq.w	#1,waittimer
?wait:
	rts
	

dma0:
	ravdma	flipbuffer,$c000,$700/2,2	;flipped h-scroll out
	rts
dma1:
	ravdma	flipbuffer,$c700,$700/2,2	;flipped h-scroll out
	rts
dma2:
	ravdma	flipbuffer,$ce00,$700/2,2	;flipped h-scroll out
	rts
dma3:
	ravdma	flipbuffer,$d500,$700/2,2	;flipped h-scroll out
	rts

dma4:
	ravdma	flipbuffer,$8000,$700/2,2	;flipped h-scroll out
	rts
dma5:
	ravdma	flipbuffer,$8700,$700/2,2	;flipped h-scroll out
	rts
dma6:
	ravdma	flipbuffer,$8e00,$700/2,2	;flipped h-scroll out
	rts
dma7:
	ravdma	flipbuffer,$9500,$700/2,2	;flipped h-scroll out
	rts

scrbvertcnt:
	move.w	vdp_cmd,d0		;vdp status register reflesh
	svsram	$0000
	move.l	vscroll,vdp_data
;	moveq	#0,d0
;	move.w	worldYY,d0
;	move.l	#$40000010,vdp_cmd
;	move.l	d0,vdp_data
	rts


FindRate:
	move.w	thisFrameRate,d0
	cmp.w	frameRate,d0
	beq.s	?t0
	move.l	frameRate,thisFrameRate
	move.b	#0,numOfWaitCount
?t0
	sub.b	#1,numOfWaitCount
	bgt.s	?out
	lea	rateTable,a0
	move.w	thisFrameRate,d0
	lsr.w	#1,d0
	move.b	0(a0,d0.w),d1
	move.b	d1,numOfWaits
	move.b	d1,numOfWaitCount
	subq.b	#1,numOfWaits
	rts
?out	move.b	numOfWaits,d1
	addq.b	#1,d1
	rts

rateTable:
	dc.b	60,30,15,10,8,6,5
;;;	even
 IFNZ 0
	move.w	thisFrameRate,d0
	cmp.w	frameRate,d0
	beq.s	?t0
	move.l	frameRate,thisFrameRate
	move.b	#0,numOfWaitCount
	move.b	#0,rateIndex
?t0
	sub.b	#1,numOfWaitCount
	bgt.s	?out
?join	lea	rateTable,a0
	move.w	thisFrameRate,d1
	sub.w	#8,d1
	cmp.w	#4,d1
	bgt.s	?fast
	move.w	thisFrameRate+2,d2
	add.w	d1,d1
	rol.w	#1,d2
	and.w	#1,d2
	add.w	d2,d1
?join2	moveq	#0,d7
	move.b	rateIndex,d7
	add.b	#1,rateIndex

	move.l	thisFrameRate,d4
	add.l	d4,d4
	swap	d4
	cmp.b	rateIndex,d4
	bne.s	?cnt
	move.b	#0,rateIndex
?cnt
	add.w	d1,d1
	add.w	0(a0,d1.w),a0
	move.b	0(a0,d7.w),d1
	move.b	d1,numOfWaits
	move.b	d1,numOfWaitCount
	subq.b	#1,numOfWaits
	rts
?out	move.b	numOfWaits,d1
	addq.b	#1,d1
	rts
?fast
	add.w	#4,d1
	bra.s	?join2

rateTable:
	dc.w	PerSec8-rateTable
	dc.w	PerSec8?5-rateTable
	dc.w	PerSec9-rateTable
	dc.w	PerSec9?5-rateTable
	dc.w	PerSec10-rateTable
	dc.w	PerSec10?5-rateTable
	dc.w	PerSec11-rateTable
	dc.w	PerSec11?5-rateTable
	dc.w	PerSec12-rateTable
	dc.w	PerSec13-rateTable
	dc.w	PerSec14-rateTable
	dc.w	PerSec15-rateTable

PerSec8:
	dc.b	8,7,8,7,8,7,8,7,8,7,8,7,8,7,8,7
PerSec8?5:
	dc.b	7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,7,8
PerSec9:
	dc.b	6,7,7,6,7,7,6,7,7,6,7,7,6,7,7,6,7,7
PerSec9?5:
	dc.b	6,6,7,6,6,7,6,6,7,6,6,7,6,6,7,6,6,7,6
PerSec10:
	dc.b	6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6,6
PerSec10?5:
	dc.b	6,6,6,5,6,6,6,5,6,6,6,5,6,6,6,5,6,6,6,5,5
PerSec11:
	dc.b	5,6,5,6,5,6,5,6,5,6,5,6,5,6,5,6,5,6,5,6,5,6
PerSec11?5:
	dc.b	5,5,5,5,6,5,5,5,5,6,5,5,5,5,6,5,5,5,5,6,5,5,6
PerSec12:
	dc.b	5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5
PerSec13:
	dc.b	4,5,5,4,5,5,4,5,5,4,5,5,4,4,5,5,4,5,5,4,5,5,4,5,5,4
PerSec14:
	dc.b	4,4,5,4,4,4,5,4,4,4,5,4,4,5,4,4,5,4,4,4,5,4,4,4,5,4,4,5
PerSec15:
	dc.b	4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4
;;;	even
 ENDIF


dmaint:
	move.w	#$100,z80busreq		; z80 bus request set
?i1:
	btst.b	#0,z80busreq
	bne.b	?i1
	jsr	dmactr
	move.w	#$000,z80busreq		; z80 bus request reset
	rts

;-------------------------------------------------------------------------------------
gameint3:		; WARNING! This INT is use only HAMANO.
	move.w	#$100,z80busreq		; z80 bus request set
?loop:
	btst.b	#0,z80busreq
	bne.b	?loop
	bsr.w	swread			; switch read
	tst.b	waterflag
	bne.b	?jump
	racdma	colorwk,0,64,2		; color set
	bra.b	?jump2
?jump:
	racdma	colorwk3,0,64,2		; color set
?jump2:
	move.w	hintposi,(a5)
	ravdma	hscrollbuff,hscrbase,$380/2,2	;hscroll data out
	ravdma	sprbuf,sprbbase,80*8/2,2	;sprite data out
	bsr.w	dmactr
	jsr	ham_disp_zone
	jsr	sound
	move.w	#$000,z80busreq		; z80 bus request reset

	movem.l	scra_h_posit,d0-d7
	movem.l	d0-d7,scra_h_posiw
	movem.l	scrflaga,d0-d1
	movem.l	d0-d1,scrflagaw
	move.l	vscroll3,vscroll3stk

*	bsr.w	scrollwrt
*	jsr	scoreset
	bsr.w	bitdevi2
	rts
;-------------------------------------------------------------------------------------
gameint4:
	bsr.w	swcolsprset
	addq.b	#1,intcnt
	move.b	#gameint4_fl,int_flg
	rts
;-------------------------------------------------------------------------------------
fadeint:
	bsr.w	swcolsprset
	move.w	hintposi,(a5)
	bra.w	bitdevi2
;-------------------------------------------------------------------------------------
*** yama ************************************************************************
endingint:
	move.w	#$100,z80busreq		; z80 bus request set
?loop:
	btst.b	#0,z80busreq
	bne.b	?loop
	bsr.w	swread			; switch read
	racdma	colorwk,0,64,2		; color set
	ravdma	sprbuf,sprbbase,80*8/2,2	;sprite data out
	ravdma	hscrollbuff,hscrbase,$380/2,2	;hscroll data out
	bsr.w	dmactr
	bsr.w	sound

	movem.l	scra_h_posit,d0-d7
	movem.l	d0-d7,scra_h_posiw
	movem.l	scrflaga,d0-d3
	movem.l	d0-d3,scrflagaw

	jsr	scrollwrt	;@@@	bsr.w	scrollwrt
	move.w	#$000,z80busreq		; z80 bus request reset

	move.w	logocnt,d0
	beq.b	?ret
	clr.w	logocnt
	move.w	?jmp_tbl-2(pc,d0.w),d0
	jsr	?jmp_tbl(pc,d0.w)
?ret:
	rts

?jmp_tbl:
	dc.w	?jmp_00-?jmp_tbl
	dc.w	?jmp_01-?jmp_tbl

?jmp_00:
	filldma	$c000,$2000,$0000,1
	rts


?jmp_01:
	filldma	$4000,$2000,$0000,1
	filldma	$c000,$2000,$0000,1
	lea	vdp_cmd,a6
	move.w	#$8b*256+%00000000,(a6)	;h_scroll a laster & v_scroll is all
*	move.w	#$82*256+%00010000,(a6)	;scroll_a base address = 04000h
	move.w	#$84*256+%00000010,(a6)	;scroll_b base address = 04000h
	move.w	#$90*256+%00010001,(a6)	;a,b_scroll (v_32,h_64)

	boxset	workram,scrabase+33*64*2+22*2,23,15

	rts

*********************************************************************************

;-------------------------------------------------------------------------------------
contint:
	move.w	#$100,z80busreq		; z80 bus request set
?loop:
	btst.b	#0,z80busreq
	bne.b	?loop
	bsr.w	swread			; switch read
	racdma	colorwk,0,64,2		; color set
	ravdma	sprbuf,sprbbase,80*8/2,2	;sprite data out
	ravdma	hscrollbuff,hscrbase,$380/2,2	;hscroll data out
	bsr.w	dmactr
	bsr.w	sound
	move.w	#$000,z80busreq		; z80 bus request reset
	bsr.w	bitdevi2
	tst.w	waittimer
	beq	?wait
	subq.w	#1,waittimer
?wait:
	rts
;-------------------------------------------------------------------------------------
swcolsprset:
	move.w	#$100,z80busreq		; z80 bus request set
?loop:
	btst.b	#0,z80busreq
	bne.b	?loop
	bsr.w	swread			; switch read
	tst.b	waterflag
	bne.b ?jump
	racdma	colorwk,0,64,2		; color set
	bra.b	?jump2
?jump:
	racdma	colorwk3,0,64,2		; color set
?jump2:
	ravdma	sprbuf,sprbbase,80*8/2,2	;sprite data out
	ravdma	hscrollbuff,hscrbase,$380/2,2	;hscroll data out
	bsr.w	sound
	move.w	#$000,z80busreq		; z80 bus request reset
	rts
;-------------------------------------------------------------------------------------

;-------------------------------------------------------
;	h_int.
;-------------------------------------------------------
h_int:
	tst.w	hintflag
	beq.w	?end
	tst.w	dualmode		; dual mode check
	beq.w	h_int2

	move.w	#0,hintflag
	move.l	a5,-(sp)
	move.l	d0,-(sp)
?loop:
	move.w	vdp_cmd,d0
	and.w	#4,d0
	beq.s	?loop
	tv_off
	move.w	#$82*256+%00101000,vdp_cmd	;scroll_a base address = 0a000h
	svsram	$0000
	move.l	vscroll3stk,vdp_data

	move.w	#$100,z80busreq		; z80 bus request set
?loop1:
	btst.b	#0,z80busreq
	bne.b	?loop1
	ravdma	sprbuf2,sprbbase,80*8/2,2	;sprite data out
	move.w	#$000,z80busreq		; z80 bus request reset
?loop2:
	move.w	vdp_cmd,d0
	and.w	#4,d0
	beq.s	?loop2

*	move.w	#$28,d0
*?loop3:
*	dbra	d0,?loop3

	tv_on
	move.l	(sp)+,d0
	movea.l	(sp)+,a5
?end:
	rte


h_int2:
	di
*	tst.w	hintflag
*	beq.b	?end
	move.w	#0,hintflag
	movem.l	a0-a1,-(sp)
	lea	vdp_data,a1
	lea	colorwk3,a0
	move.l	#$c0000000,4(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)

	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)

	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)

	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.l	(a0)+,(a1)
	move.w	#$8a*256+$e0-1,4(a1)
	movem.l	(sp)+,a0-a1
	tst.b	waterflag2
	bne.b	?jump2
?end:
	rte
?jump2:
	clr.b	waterflag2
	movem.l	d0-d7/a0-a6,-(sp)	;reg. push
	bsr.w	gameint1sub
	movem.l	(sp)+,d0-d7/a0-a6	;reg. pop
	rte

;------------------------------------------------------------------------------
;------------------- sound and song control
soundctrl	equ	$ffffc0 ;@@@$ffffe0
buff0		equ	0			; using for music open etc...
buff1		equ	1			; using for sonic sound etc...
buff2		equ	2			; using for enemy sound etc...
buff3		equ	3			; more one.
buff4		equ	4			; bgm buffer
;------------------  z80 control
z80ctrl		equ	$a01b80
z80pauseflg	equ	3
z80songctrl	equ	8
z80sectrl0	equ	9
z80sectrl1	equ	10
z80sectrl2	equ	11
;------------------  fanction
pauseoncode	equ	$fe
pauseoffcode	equ	$ff
;------------------  data
empty		equ	$80

sound:
	;	必ずz80を止めてから実行　（終った後はz80を動かそう）
		lea	soundctrl,a0
		lea	z80ctrl,a1
	;--------- read from song control buffer
		cmpi.b	#empty,z80songctrl(a1)
		bne.s	?skipctrl
		move.b	buff0(a0),d0
		beq.s	?morebuff
		clr.b	buff0(a0)
		bra.s	?bgmwrite
	?morebuff:
		move.b	buff4(a0),d0
		beq.s	?skipctrl
		clr.b	buff4(a0)
	?bgmwrite:
		move.b	d0,d1
		subi.b	#pauseoncode,d1
		bcs.s	?nextctrl
		addi.b	#$7f,d1
		move.b	d1,z80pauseflg(a1)
		bra.s	?skipctrl
	?nextctrl:
		move.b	d0,z80songctrl(a1)
	?skipctrl:
	;--------- read from s?e. control buffer
		moveq	#3,d1
	?seloop:
		move.b	buff1(a0,d1.w),d0
		beq.s	?seskip
		tst.b	z80sectrl0(a1,d1.w)
		bne.s	?seskip
		clr.b	buff1(a0,d1.w)
		move.b	d0,z80sectrl0(a1,d1.w)
	?seskip:
		dbra	d1,?seloop
		rts

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end

*	svram	sprbbase+2
*	move.w	#$0028,vdp_data

	copydma	$d400,sprbbase,80*8,1

	move.l	#$d400,d0
	move.l	#sprbbase,d0
	lsl.l	#2,d0
	lsr.w	#2,d0
	lsl.l	#2,d1
	lsr.w	#2,d1
	ori.w	#$4000,d1
	swap	d0
	swap	d1

	lea	$ffd000,a5
	move.w	#80*8/2-1,d3
?loop:
	move.l	d0,vdp_cmd
	move.w	vdp_data,d2
	move.w	d2,(a5)+
*	move.l	d1,vdp_cmd
*	move.w	d2,vdp_data
	addi.l	#$20000,d0
	addi.l	#$20000,d1
	dbra	d3,?loop
