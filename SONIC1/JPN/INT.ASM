	list off
	include	equ.lib
	include macro.lib
	list on

;-------------------------------------------------------
;	int.
;-------------------------------------------------------

	.extern	swread,random,scoreset,scrollwrt,action,patset,spbgcnt	*,sound
	.extern	efectwrt,scrollwrtadva,bitdevi,bitdevi2
	.public v_int,h_int,inte

;-------------------------------------------------------
;	v_int.
;-------------------------------------------------------

v_int:				;v_int.
	movem.l	d0-d7/a0-a6,-(sp)	;reg. push
	tst.b	int_flg			;syncro ok ?
	beq.b	no_int
	move.w	vdp_cmd,d0		;vdp status register reflesh
*	tv_off

	svsram	$0000
	move.l	vscroll,vdp_data
*	svram	hscrbase
*	move.l	hscroll,d0
*	neg.w	d0
*	swap	d0
*	neg.w	d0
*	swap	d0
*	move.l	d0,vdp_data

	btst.b	#6,mdstatus		; mega drive status (NTSC or PAL)
	beq.b	?jump
	move.w	#$700,d0
?loop:
	dbra	d0,?loop
?jump:
	move.b	int_flg,d0		;syncro ok ?
	move.b	#0,int_flg
	move.w	#1,hintflag
	andi.w	#%0000000000111110,d0
	move.w	inttbl(pc,d0.w),d0
	jsr	inttbl(pc,d0.w)
*	tv_on
?jump2:
inte2:
	jsr	sound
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
no_int:
	cmpi.b	#gamemd+$80,gmmode
	beq.b	?jump0
	cmpi.b	#gamemd,gmmode
	bne.w	inte2
?jump0:
	cmpi.b	#2-1,stageno
	bne.w	inte2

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
	move.w	#$000,z80busreq		; z80 bus request reset
?end:
	bra.w	inte2
*	rts
logoint:
	bsr.w	swcolsprset
*	bsr.w	swread			; switch read
*	racdma	colorwk,0,64,2		; color set
*	ravdma	sprbuf,sprbbase,80*8/2,2	;sprite data out
*	ravdma	hscrollbuff,hscrbase,$380/2,2	;hscroll data out
stopint:
	tst.w	waittimer
	beq	?jump
	subq.w	#1,waittimer
?jump:
	rts
advaint:
	bsr.w	swcolsprset
*	ravdma	hscrollbuff,hscrbase,$380/2,2	;hscroll data out
*	copydma	$200*$20+1,$200*$20,$200*$20,1
	bsr.w	scrollwrtadva
	bsr.w	bitdevi2
	tst.w	waittimer
	beq	?jump
	subq.w	#1,waittimer
?jump:
	rts
demoint:
	bsr.w	swcolsprset
	rts
pauseint:
	cmpi.b	#spgamemd,gmmode
	beq.w	gameint2
gameint1:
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
	tst.b	playwrtflag
	beq.b	?jump3
	ravdma	playcgwk,$780*$20,23*$20/2,2	;player cg data out
	move.b	#0,playwrtflag
?jump3:
	move.w	#$000,z80busreq		; z80 bus request reset

	movem.l	scra_h_posit,d0-d7
	movem.l	d0-d7,scra_h_posiw
	movem.l	scrflaga,d0-d1
	movem.l	d0-d1,scrflagaw

	cmpi.b	#$60,hintposi+1
	bcc.b	gameint1sub
	move.b	#1,waterflag2
	addq.l	#4,sp
	bra.w	inte
gameint1sub:
	bsr.w	scrollwrt
	jsr	efectwrt
	jsr	scoreset
	bsr.w	bitdevi

	tst.w	waittimer
	beq	?wait
	subq.w	#1,waittimer
?wait:
	rts

* spgame only
gameint2:
	move.w	#$100,z80busreq		; z80 bus request set
?loop:
	btst.b	#0,z80busreq
	bne.b	?loop
	bsr.w	swread			; switch read
	racdma	colorwk,0,64,2		; color set
	ravdma	sprbuf,sprbbase,80*8/2,2	;sprite data out
	ravdma	hscrollbuff,hscrbase,$380/2,2	;hscroll data out
	move.w	#$000,z80busreq		; z80 bus request reset
	bsr.w	spbgcnt

	tst.b	playwrtflag
	beq.b	?jump3
	ravdma	playcgwk,$780*$20,23*$20/2,2	;player cg data out
	move.b	#0,playwrtflag
?jump3:
	tst.w	waittimer
	beq	?wait
	subq.w	#1,waittimer
?wait:
	rts

endingint:
gameint3:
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

	tst.b	playwrtflag
	beq.b	?jump3
	ravdma	playcgwk,$780*$20,23*$20/2,2	;player cg data out
	move.b	#0,playwrtflag
?jump3:
	move.w	#$000,z80busreq		; z80 bus request reset

	movem.l	scra_h_posit,d0-d7
	movem.l	d0-d7,scra_h_posiw
	movem.l	scrflaga,d0-d1
	movem.l	d0-d1,scrflagaw
	bsr.w	scrollwrt
	jsr	efectwrt
	jsr	scoreset
	bsr.w	bitdevi2
	rts

gameint4:
	bsr.w	swcolsprset
*	bsr.w	action
*	bsr.w	patset
	addq.b	#1,intcnt
	move.b	#gameint4_fl,int_flg
	rts
fadeint:
	bsr.w	swcolsprset
	move.w	hintposi,(a5)
	bra.w	bitdevi2

contint:
	move.w	#$100,z80busreq		; z80 bus request set
?loop:
	btst.b	#0,z80busreq
	bne.b	?loop
	bsr.w	swread			; switch read
	racdma	colorwk,0,64,2		; color set
	ravdma	sprbuf,sprbbase,80*8/2,2	;sprite data out
	ravdma	hscrollbuff,hscrbase,$380/2,2	;hscroll data out
	move.w	#$000,z80busreq		; z80 bus request reset
	tst.b	playwrtflag
	beq.b	?jump3
	ravdma	playcgwk,$780*$20,23*$20/2,2	;player cg data out
	move.b	#0,playwrtflag
?jump3:
*	lea	vdp_data,a6
*	jsr	scoreset
	tst.w	waittimer
	beq	?wait
	subq.w	#1,waittimer
?wait:
	rts

swcolsprset:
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
	ravdma	sprbuf,sprbbase,80*8/2,2	;sprite data out
	ravdma	hscrollbuff,hscrbase,$380/2,2	;hscroll data out
	move.w	#$000,z80busreq		; z80 bus request reset
	rts
;------------------------------------------------------------------------------
;-------------------------------------------------------
;	h_int.
;-------------------------------------------------------

h_int:
	di
	tst.w	hintflag
	beq.b	?end
	move.w	#0,hintflag
*	move.l	d0,-(sp)
*	move.w	#$25,d0
*?loop:
*	dbra	d0,?loop
*	move.l	(sp)+,d0
	movem.l	a0-a1,-(sp)
	lea	vdp_data,a1
	lea	colorwk3,a0
*	tst.b	waterflag
*	beq.b	?jump
*	lea	colorwk,a0
*?jump:
*	scram	$0000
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
	jsr	sound
	movem.l	(sp)+,d0-d7/a0-a6	;reg. pop
	rte

;------------------------------------------------------------------------------
	end

	comment				@
	movem.l	a0-a1,-(sp)
	lea	vdp_data,a1
	lea	colorwk3,a0
	scram	$0000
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
	movem.l	(sp)+,a0-a1
					@
*	svsram	$0002
*	move.w	vscroll3stk,vdp_data
*	move.w	d0,-(sp)
*	move.w	#28-1,d0
*?loop:
*	dbra	d0,?loop
*	move.w	(sp)+,d0
	move.w	#0,hintflag
*	move.w	#$84*256+%00000101,vdp_cmd	;scroll_b address = $a000
*?end:
*	rte
*vscroll3	equ	ramf6+$20	;2: vscroll data 3
*hscroll3	equ	ramf6+$22	;2: hscroll data 3
*hintposi	equ	ramf6+$24	;2: h-int position

h_int2:
	tst.w	hintflag
	beq.b	?end
	movem.l	d0/a5/a0,-(sp)		;reg. push
	move.w	#0,hintflag
	move.w	#$84*256+%00000101,vdp_cmd	;scroll_b address = $a000
	move.w	#$85*256+%01111100,vdp_cmd	;sprite atri. address = $f800
*	ravdma	sprbuf,sprbbase,80*8/2,2	;sprite data out

	svram	sprbbase
	lea	sprbuf,a0
	lea	vdp_data,a5
	move.w	#80*8/4-1,d0
?loop:
	move.l	(a0)+,(a5)
	dbra	d0,?loop

	movem.l	(sp)+,d0/a5/a0		;reg. pop
*	move.w	#($80+01)*256+01110100b,vdp_cmd
*	move.w	#$8a*256+$ff,vdp_cmd	;h_int on line
?end:
	rte				;20

	end

	move.w	#windowwk.and.$ffff,windowad

	move.l	a0,-(sp)
	move.w	windowad,a0
	move.w	(a0),vdp_cmd	;window set
	addq.w	#2,windowad
	move.l	(sp)+,a0
	rte


gameint1:
	move.w	#$100,z80busreq		; z80 bus request set
?loop:
	btst.b	#0,z80busreq
	bne.b	?loop
	bsr.w	swread			; switch read
	racdma	colorwk,0,64,2		; color set
	ravdma	hscrollbuff,hscrbase,$380/2,2	;hscroll data out
	move.w	#$84*256+%00000111,(a5)	;scroll_b base address = 0e000h
	move.w	hintposi,(a5)
	move.w	vscroll3,vscroll3stk

*	tst.w	dualmode		; dual mode ?
*	beq.b	?jump0
*	lea	vdp_cmd,a6
*	move.w	#$84*256+%00000111,(a6)	;scroll_b base address = 0e000h
*	move.w	#$85*256+%01111000,(a6)	;sprite atri. base address = 0f000h
*	ravdma	sprbuf2,$f000,80*8/2,2		;sprite data out
*	bra.b	?jump2
*?jump0:
	ravdma	sprbuf,sprbbase,80*8/2,2	;sprite data out
*?jump2:
	tst.b	playwrtflag
	beq.b	?jump3
	ravdma	playcgwk,$780*$20,23*$20/2,2	;player cg data out
	move.b	#0,playwrtflag
?jump3:
	move.w	#$000,z80busreq		; z80 bus request reset

	bsr.w	scrollwrt
	jsr	efectwrt
	jsr	scoreset
	bsr.w	bitdevi

	moveq	#0,d0
	move.b	intcnt,d0
	move.b	intcnt+1,d1
	cmp.b	d0,d1
	bcc.b	?intcjump
	move.b	d0,intcnt+1
?intcjump:
	move.b	#0,intcnt

*	tst.w	debugflag
*	beq.b	?intcjump2
*	svram	scrabase+02*64*2+02*2
*	addi.w	#$8564,d0
*	move.w	d0,vdp_data
*?intcjump2:
	tst.w	waittimer
	beq	?wait
	subq.w	#1,waittimer
?wait:
	rts

