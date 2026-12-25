	list	off
	include	equ.lib
	include	macro.lib
	list	on

	.extern	colorset,sync,bitdev,boxwrt,fadein,fadeout,soundset,fadeout1
	.extern	colorset2,scrinit,bitdevr,pause,random,scorewrt,scdcnv,mapdevr
	.extern	action,patset,pcol,scol,scr_set,scroll,mapinit,mapwrt,patset2
	.extern	photocg,clchgctr
	.extern	photomap,photomap2,photomap3,photomap4,photomap5,photomap6
	.extern	z2tescg,z3tescg,z4tescg,z6tescg
	.extern	z2tes1a,z2tes1b,z2tes2a,z2tes2b,z2tes3a
	.extern	z6tesa,z6tesb,z3tes1a,z3tes1b,z4tes1a,z4tes1b
	.extern	bombcg,watercg
	.public	photo

;-------------------------------------------------------
;	photo
;-------------------------------------------------------

photo:
	bsr.w	fadeout			; fade out
*	di
	tv_off

	bsr.w	scrinit			; screen initiarize

	filldma	$0000,$10000,$0000,1

	; set character
	svram	$480*$20		;$0044
	lea	bombcg,a0		; bomb cg set
	bsr.w	bitdev

	svram	$4e0*$20		;$0010
	lea	watercg,a0		; water cg set
	bsr.w	bitdev

*	svram	$500*$20		;$0030
*	lea	firecg,a0		; fire cg set
*	bsr.w	bitdev

	svram	$000*$20
	lea	phototbl,a2
	moveq	#0,d0
	move.b	stageno,d0
	lsl.w	#2,d0
	adda.w	d0,a2
	move.l	(a2),a0
	bsr.w	bitdev

	memclr	ramc0,$2400/4-1
	memclr	ramf7,$100/4-1

*	moveq	#06,d0			; game color set
	moveq	#0,d0
	move.b	(a2),d0
	bsr.w	colorset

	bsr.w	picset

	lea	kyflagtbl,a2
	moveq	#0,d0
	move.b	stageno,d0
	move.b	(a2,d0.w),d0
	bsr.w	soundset

	move.l	#$00000000,scra_h_posit
	move.l	#$00000000,scra_v_posit
	move.l	#$00000000,scrb_h_posit
	move.l	#$00000000,scrb_v_posit
	move.l	#$00000000,scrc_h_posit
	move.l	#$00000000,scrc_v_posit
	move.l	#$00000000,scrz_h_posit
	move.l	#$00000000,scrz_v_posit

	lea	vdp_cmd,a6
	move.w	#$8b*256+%00000000,(a6)	;h_scroll a laster & v_scroll is all

	move.w	#$82*256+%00110000,(a6)	;scroll_a base address = 0c000h
	move.w	#$84*256+%00000111,(a6)	;scroll_b base address = 0e000h
	move.w	#$85*256+%01111100,(a6)	;sprite atri. base address = 0f800h
	move.w	#0,dualmode		; dual mode clear
	move.w	#$8a*256+$b0-1,hintposi	;h_int
	move.w	#$80*256+%00000100,(a6)	;h_int off
*	move.w	#$80*256+%00010100,(a6)	;h_int on

	move.b	#play02_act,playerwk
	bsr.w	action
	bsr.w	patset

	tv_on
	bsr.w	fadein			; fade in
photoloop:
	bsr.w	pause
	move.b	#gameint1_fl,int_flg
	bsr.w	sync

	move.w	swdata1,swdata
	bsr.w	action
	bsr.w	patset
	bsr.w	clchgctr

	cmpi.b	#3,stageno
	bne.b	?jump0
	subi.w	#1,hscrollbuff+2
	subi.w	#1,vscroll+2
?jump0:

	btst.b	#6,swdata1+1
	move.b	swdata1+1,d0
	andi.b	#$70,d0
	andi.b	#$40,d0
	beq.w	?end
	move.b	stageno+1,d0
	addq.b	#1,d0
	cmpi.b	#3,d0
	bcs.b	?jump
	moveq	#0,d0
?jump:
	move.b	d0,stageno+1
	di
	bsr.w	picset
	ei
?end:
	btst.b	#7,swdata1+0
	bne.b	photoend
	cmpi.b	#photomd,gmmode
	beq.w	photoloop
*	rts
photoend:
	move.b	#advamd,gmmode
	rts
;------------------------------------------------------------------------------
kyflagtbl:
	dc.b	$81,$82,$83,$84,$85,$86,$87

phototbl:
	dc.l	06*$1000000+photocg
	dc.l	09*$1000000+z2tescg
	dc.l	10*$1000000+z3tescg
	dc.l	11*$1000000+z4tescg
	dc.l	06*$1000000+photocg
	dc.l	08*$1000000+z6tescg
	dc.l	06*$1000000+photocg
;------------------------------------------------------------------------------
picset:
	lea	playerwk,a0
	cmpi.b	#2,stageno
	beq.w	picset3
	cmpi.b	#3,stageno
	beq.w	picset4
	cmpi.b	#4,stageno
	beq.w	picset5
	cmpi.b	#5,stageno
	beq.w	picset6
picset2:
	move.b	stageno+1,d0
	bne.b	?jump
	move.b	#af_scra,actflg(a0)
	move.w	#$00e5,xposi(a0)
	move.w	#$00ab,yposi(a0)
	move.b	#$02,mstno(a0)

	boxset	z2tes2a,scrabase+00*64*2+00*2,40,28
	boxset	z2tes2b,scrbbase+00*64*2+00*2,40,28

	lea	actwk40,a0
	move.b	#0,(a0)
	move.b	#0,actwide(a0)
	rts
?jump:
	subq.b	#1,d0
	bne.b	?jump2
	move.b	#af_scra+3,actflg(a0)
	move.w	#$0031,xposi(a0)
	move.w	#$0080,yposi(a0)
	move.b	#$08,mstno(a0)

	boxset	z2tes3a,scrabase+00*64*2+00*2,40,28
	boxset	z2tes1b,scrbbase+00*64*2+00*2,40,28
	rts
?jump2:
	move.b	#af_scra+3,actflg(a0)
	move.w	#$0031,xposi(a0)
	move.w	#$0080,yposi(a0)
	move.b	#$08,mstno(a0)

	boxset	z2tes1a,scrabase+00*64*2+00*2,40,28
	boxset	z2tes1b,scrbbase+00*64*2+00*2,40,28

	lea	actwk40,a0
	move.b	#water_act,actno(a0)
	move.w	#$0050,xposi(a0)
	move.w	#$00a8,yposi(a0)
	lea	actwide(a0),a0
	move.b	#water_act,actno(a0)
	move.w	#$00f0,xposi(a0)
	move.w	#$00a8,yposi(a0)
	rts
picset3:
	move.b	#af_scra,actflg(a0)
	move.w	#$0021,xposi(a0)
	move.w	#$0032,yposi(a0)
	move.b	#$02,mstno(a0)

	boxset	z3tes1a,scrabase+00*64*2+00*2,40,28
	boxset	z3tes1b,scrbbase+00*64*2+00*2,40,28

	lea	actwk40,a0
*	move.b	#fire_act,actno(a0)
	move.w	#$00f0,xposi(a0)
	move.w	#$00a0,yposi(a0)
	rts
picset4:
	move.b	#af_scra,actflg(a0)
	move.w	#$0022,xposi(a0)
	move.w	#$00cc,yposi(a0)
	move.b	#$02,mstno(a0)

	boxset	z4tes1a,scrabase+00*64*2+00*2,40,28
	boxset	z4tes1b,scrbbase+00*64*2+00*2,32,32
	boxset	z4tes1b,scrbbase+00*64*2+32*2,32,32
	rts
picset5:
	move.b	stageno+1,d0
	bne.b	?jump
	move.b	#af_scra,actflg(a0)
	move.w	#$005a,xposi(a0)
	move.w	#$008d,yposi(a0)
	move.b	#$02,mstno(a0)
	move.w	#$0a00,colorwk+00*2

	boxset	photomap,scrabase+00*64*2+00*2,40,28
	boxset	photomap2,scrbbase+00*64*2+00*2,40,28
	rts
?jump:
	subq.b	#1,d0
	bne.b	?jump2
	move.b	#af_scra,actflg(a0)
	move.w	#$0063,xposi(a0)
	move.w	#$008d,yposi(a0)
	move.b	#$03,mstno(a0)
	move.w	#$0a00,colorwk+00*2

	boxset	photomap3,scrabase+00*64*2+00*2,40,28
	boxset	photomap4,scrbbase+00*64*2+00*2,40,28
	rts
?jump2:
	move.b	#af_scra,actflg(a0)
	move.w	#$006c,xposi(a0)
	move.w	#$0097,yposi(a0)
	move.b	#$02,mstno(a0)
	move.w	#$0000,colorwk+00*2

	boxset	photomap5,scrabase+00*64*2+00*2,40,28
	boxset	photomap6,scrbbase+00*64*2+00*2,40,28
	rts
picset6:
	move.b	#af_scra,actflg(a0)
	move.w	#$0044,xposi(a0)
	move.w	#$006e,yposi(a0)
	move.b	#$02,mstno(a0)

	boxset	z6tesa,scrabase+00*64*2+00*2,40,28
	boxset	z6tesb,scrbbase+00*64*2+00*2,40,28

	lea	actwk40,a0
	move.b	#bomb_act,actno(a0)
	move.w	#$0022,xposi(a0)
	move.w	#$0029,yposi(a0)
	move.b	#60,pattim(a0)
	lea	actwide(a0),a0
	move.b	#bomb_act,actno(a0)
	move.w	#$0112,xposi(a0)
	move.w	#$0029,yposi(a0)
	move.b	#00,pattim(a0)
	rts

	lea	$ff9000,a4
	lea	z6tescg,a0
	bsr.w	bitdevr
*$0000~$8fff
*$9000~$bfff
	lea	z6tesb,a0
	lea	z6tesa,a0
	lea	$ff9000,a1
	lea	$ff0000,a3
	move.w	#40*28-1,d1
?loop:
	moveq	#0,d0
	move.w	(a0)+,d0
	andi.w	#$07ff,d0
	lsl.w	#5,d0
	lea	(a1,d0.l),a2
	move.l	(a2)+,(a3)+
	move.l	(a2)+,(a3)+
	move.l	(a2)+,(a3)+
	move.l	(a2)+,(a3)+
	move.l	(a2)+,(a3)+
	move.l	(a2)+,(a3)+
	move.l	(a2)+,(a3)+
	move.l	(a2)+,(a3)+
	dbra	d1,?loop
	rts

;------------------------------------------------------------------------------
	end

ERX68K>d 0ffd000,-2
           0     2     4     6      8     A     C     E         ASCII CODE   
SD:FFD000  1083  0780  0001  4086   00DA  00C1  005A  0000   ......@..Z.A.Z..
SD:FFD010  0041  0000  0000  0000   0000  0000  0000  1209   .A..............
SD:FFD020  2602  0707  0800  0000   0000  0000  0200  0000   &...............
SD:FFD030  0000  0000  0000  0000   0000  0000  0000  0000   ................

ERX68K>d 0ffd000,-2
           0     2     4     6      8     A     C     E         ASCII CODE   
SD:FFD000  1080  0780  0001  4086   014A  00DB  00CA  0000   ......@..J.[.J..
SD:FFD010  005B  0000  0000  0000   0000  0000  0000  1209   .[..............
SD:FFD020  0E02  0404  0400  0000   0000  0000  0200  0000   ................
SD:FFD030  0000  0000  0000  0000   0000  0000  0000  0000   ................

;------------------------------------------------------------------------------

ERX68K>d 0ffd000,-2
           0     2     4     6      8     A     C     E         ASCII CODE   
SD:FFD000  1080  0780  0001  3A4E   00DA  010D  005A  0000   ......:N.Z...Z..
SD:FFD010  008D  0000  0000  0000   0000  0000  0000  1209   ................
SD:FFD020  0A04  0202  0300  0000   0000  0000  0200  0000   ................
SD:FFD030  0000  0000  0000  0000   0000  0000  0000  0000   ................

ERX68K>d 0ffd000,-2
           0     2     4     6      8     A     C     E         ASCII CODE   
SD:FFD000  1080  0780  0001  3A4E   00E3  010D  0063  0000   ......:N.c...c..
SD:FFD010  008D  0000  0000  0000   0000  0000  0000  1209   ................
SD:FFD020  1F03  0303  0700  0000   0000  0000  0200  0000   ................
SD:FFD030  0000  0000  0000  0000   0000  0000  0000  0000   ................

ERX68K>d 0ffd000,-2
           0     2     4     6      8     A     C     E         ASCII CODE   
SD:FFD000  1080  0780  0001  3A4E   00EC  0117  006C  0000   ......:N.l...l..
SD:FFD010  0097  0000  0000  0000   0000  0000  0000  1209   ................
SD:FFD020  0701  0202  0100  0000   0000  0000  0200  0000   ................
SD:FFD030  0000  0000  0000  0000   0000  0000  0000  0000   ................

