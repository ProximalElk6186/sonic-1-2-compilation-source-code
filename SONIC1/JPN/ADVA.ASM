	list	off
	include	equ.lib
	include	macro.lib
	list	on

	.extern	colorset,sync,bitdev,boxwrt,fadein,fadeout,soundset,soundinit
	.extern	colorset2,endasccg2,ascii,bitdevr,scr_set,scroll
	.extern	scrinit,aclchg,shtod,sqr,mapdevr,action,patset,clchgctr,unlze
	.extern	mapset,mapwrt2,divdevwkclr,divdevcnt,divdevset2,clchgadva
	.extern	titlemap,titlemap2,titlecg,titlesp,tmcg
	.extern	enkeicg,zone1blk,zone1map,staffcg
	.extern	tonderucg,tonderumap
	.public	adva

;-------------------------------------------------------
;	adva
;-------------------------------------------------------

adva:
	move.b	#$e4,d0			; sound clr set
	bsr.w	soundset		; sound set
	bsr.w	divdevwkclr
	bsr.w	fadeout			; fade out
	di
	bsr.w	soundinit
	lea	vdp_cmd,a6
	move.w	#$80*256+%00000100,(a6)	;h_int off
	move.w	#$82*256+%00110000,(a6)	;scroll_a base address = 0c000h
	move.w	#$84*256+%00000111,(a6)	;scroll_b base address = 0e000h
	move.w	#$90*256+%00000001,(a6)	;a,b_scroll (v_32,h_64)
	move.w	#$92*256+%00000000,(a6)	;window clear
	move.w	#$8b*256+%00000011,(a6)	;h_scroll a laster & v_scroll is all
	move.w	#$87*256+$20,(a6)	;back drop color = palet 2,0
	clr.b	waterflag

*	tv_off
	bsr.w	scrinit			; screen initiarize
	memclr	actwk00,$2000/4-1

	svram	$000*$20		; $a6
	lea	tonderucg,a0
	bsr.w	bitdev
	svram	$0a6*$20		; $60
	lea	staffcg,a0		; staff cg set
	bsr.w	bitdev
	lea	workram,a1
	lea	tonderumap,a0
	move.w	#$0000,d0
	bsr.w	mapdevr
	boxset	workram,scrabase+00*64*2+00*2,40,28

*	move.w	#1*60,waittimer		; 1.00 sec
*	ei
	memclr	colorwk2,$80/4-1
	moveq	#03,d0			; game color set
	bsr.w	colorset
	move.b	#staff_act,actwk02
	jsr	action
	jsr	patset
	bsr.w	fadein			; fade in
*	move.b	#logoint_fl,int_flg
*	bsr.w	sync
	di
	; set character
	svram	$200*$20		; $00fe
	lea	titlecg,a0		; title cg set
	bsr.w	bitdev
	svram	$300*$20		; $020d
	lea	titlesp,a0		; title sprite cg set
	bsr.w	bitdev
	svram	$510*$20		; $0002
	lea	tmcg,a0			; tm cg set
	bsr.w	bitdev

	ldirvm	ascii,$680*$20,$29*$20/2

	move.b	#0,plflag
	move.w	#0,editmode
	move.w	#0,demoflag
	move.w	#0,yu2
*	move.w	#1,demoflag
	move.w	#0,stageno
	move.w	#0,clchgtim
	bsr.w	scr_set
	bsr.w	scroll
	lea	blockwk,a1
	lea	zone1blk,a0
	move.w	#$0000,d0
	bsr.w	mapdevr

*	lea	zone1blk,a0
*	lea	blockwk,a4
*	move.w	#$300*8/4-1,d0
*?loop0:
*	move.l	(a0)+,(a4)+
*	dbra	d0,?loop0
	lea	zone1map,a0
	lea	mapwk,a1
*	lea	mapwk,a4
*	bsr.w	bitdevr
	bsr.w	unlze
	bsr.w	mapset

	bsr.w	fadeout			; fade out
	di
	bsr.w	scrinit			; screen initiarize
	lea	vdp_cmd,a5
	lea	vdp_data,a6
	lea	scrb_h_posit,a3
	lea	mapwkb,a4
	move.w	#$6000,d2		; scroll b vram address set
	bsr.w	mapwrt2
	lea	workram,a1
	lea	titlemap,a0
	move.w	#$0000,d0
	bsr.w	mapdevr
	boxset	workram,scrabase+04*64*2+03*2,34,22

	svram	$000*$20
	lea	enkeicg,a0
	bsr.w	bitdev

	moveq	#01,d0			; adva color set
	bsr.w	colorset

	move.b	#$8a,d0			; title BGM set
	bsr.w	soundset		; sound set

	move.b	#0,debugflag

	move.w	#$178,waittimer		; 6.26 sec

	memclr	actwk02,$20/4-1
	move.b	#advasp0_act,actwk01
	move.b	#advasp1_act,actwk02
	tst.b	mdstatus		; mega drive status (Japan or Us)
	bpl.b	?jumpjp
	move.b	#advasp1_act,actwk03
	move.b	#3,actwk03+patno
?jumpjp:
	move.b	#advasp1_act,actwk04
	move.b	#2,actwk04+patno
	jsr	action
	bsr.w	scroll
	jsr	patset

	moveq	#0,d0
	bsr.w	divdevset2

	move.w	#0,kakurecnt
	move.w	#0,kakurecnt2

	tv_on
	bsr.w	fadein			; fade in
advaloop:
	move.b	#advaint_fl,int_flg
	bsr.w	sync

	jsr	action
	bsr.w	scroll
	jsr	patset
*	bsr.w	clchgctr
	bsr.w	clchgadva
	bsr.w	divdevcnt

	move.w	playerwk+xposi,d0
	addq.w	#2,d0
	move.w	d0,playerwk+xposi
	cmpi.w	#$1c00,d0
	bcs.b	?jump
	move.b	#logomd,gmmode
	rts
?jump:
	tst.b	mdstatus		; mega drive status (Japan or Us)
	bpl.b	?jumpjp
	lea	kakuretable2,a0
	bra.b	?jumpus
?jumpjp:
	lea	kakuretable,a0
?jumpus:
	move.w	kakurecnt,d0		; kakure counter
	adda.w	d0,a0
	move.b	swdata1+1,d0
	andi.b	#$0f,d0
	cmp.b	(a0),d0
	bne.b	?jump0
	addq.w	#1,kakurecnt		; kakure counter
	tst.b	d0
	bne.b	?jump1
	lea	kakureflag,a0
	move.w	kakurecnt2,d1
	lsr.w	#1,d1
	andi.w	#3,d1
	beq.b	?jumpus2
	tst.b	mdstatus		; mega drive status (Japan or Us)
	bpl.b	?jumpus2
	moveq	#1,d1
	move.b	d1,1(a0,d1.w)
?jumpus2:
	move.b	#1,(a0,d1.w)
	move.b	#$b5,d0			; ring se set
	bsr.w	soundset		; sound set
	bra.b	?jump1
?jump0:
	tst.b	d0
	beq.b	?jump1
	cmpi.w	#9,kakurecnt
	beq.b	?jump1
	move.w	#0,kakurecnt
?jump1:
	move.b	swdata1+1,d0
	andi.b	#$20,d0
	beq.b	?jump2
	addq.w	#1,kakurecnt2		; kakure counter
?jump2:

	tst.w	waittimer
	beq.w	advaend2		; demo jump
	andi.b	#%10000000,swdata1+1	; player1 switch data
	beq.w	advaloop
advaend:
	tst.b	kakureflag
	beq.w	advaend1
	btst.b	#6,swdata1+0		; player1 switch data
	beq.w	advaend1
	moveq	#02,d0			; adva color set
	bsr.w	colorset2
	lea	hscrollbuff,a1
	moveq	#0,d0
	move.w	#$380/4-1,d1
?loop:
	move.l	d0,(a1)+
	dbra	d1,?loop
	move.l	d0,vscroll
	di
	lea	vdp_data,a6
	svram	scrbbase+00*64*2+00*2
	move.w	#64*32*2/4-1,d1
?loop2:
	move.l	d0,(a6)
	dbra	d1,?loop2
	bsr.w	optmsgset
advaloop2:
	move.b	#advaint_fl,int_flg
	bsr.w	sync
	bsr.w	optselect
	bsr.w	divdevcnt
	tst.l	divdevwk+0
	bne.b	advaloop2
	andi.b	#%11110000,swdata1+1	; player1 switch data
	beq.b	advaloop2

	move.w	advacnt,d0
	cmpi.w	#21-1,d0
	bne.b	?jump
	move.w	soundcnt,d0
	addi.w	#$80,d0
	tst.b	kakureflag+3
	beq.b	?jump000
	cmpi.w	#$9f,d0
	beq.b	?jump00
	cmpi.w	#$9e,d0
	beq.b	?jump01
?jump000:
	cmpi.w	#$93+1,d0
	bcs.b	?jump0
	cmpi.w	#$a0,d0
	bcs.b	advaloop2
?jump0:
	bsr.w	soundset
	bra.b	advaloop2
?jump00:
	move.b	#endingmd,gmmode
	move.w	#$600,stageno
	rts
?jump01:
	move.b	#enddemomd,gmmode
	move.b	#$91,d0			; staff BGM set
	bsr.w	soundset		; sound set
	move.w	#00,enddemono
	rts
?jump:
	add.w	d0,d0
	move.w	opselecttbl(pc,d0.w),d0
	bmi.w	advaloop2
	cmpi.w	#$700,d0
	bne.b	?jump2
	move.b	#spgamemd,gmmode
	clr.w	stageno
	move.b	#3,pl_suu
	moveq	#0,d0
	move.w	d0,plring
	move.l	d0,pltime
	move.l	d0,plscore
	move.l	#5000,extrascore
	rts
?jump2:
	andi.w	#$3fff,d0
	move.w	d0,stageno
advaend1:
	move.b	#gamemd,gmmode
	move.b	#3,pl_suu
	moveq	#0,d0
	move.w	d0,plring
	move.l	d0,pltime
	move.l	d0,plscore
	move.b	d0,spstageno
	move.b	d0,chaoscnt
	move.l	d0,chaosflag+0
	move.l	d0,chaosflag+4
	move.b	d0,continue_suu
	move.l	#5000,extrascore

	move.b	#$e0,d0			; fade out set
	bsr.w	soundset		; sound set
*	lea	$80000,a1
*	move.w	#$1000/2-1,d0
*?loop5:
*	clr.w	(a1)+
*	dbra	d0,?loop5

	rts
opselecttbl:
	dc.w	$0000,$0001,$0002
	dc.w	$0200,$0201,$0202
	dc.w	$0400,$0401,$0402
	dc.w	$0100,$0101,$0102
	dc.w	$0300,$0301,$0302
	dc.w	$0500,$0501,$0103
	dc.w	$0502,$0700,$8000
kakuretable:
	dc.b	$01,$02,$02,$02,$04,$08,$00,$ff
*	dc.b	$01,$01,$02,$02,$04,$08,$04,$08,$00,$ff
kakuretable2:
	dc.b	$01,$02,$04,$08,$00,$ff

advaend2:
	move.w	#30,waittimer		; 0.5 sec
advaloop3:
	move.b	#advaint_fl,int_flg
	bsr.w	sync

*	bsr.w	action
	bsr.w	scroll
*	bsr.w	patset
	bsr.w	clchgctr
	bsr.w	divdevcnt

	move.w	playerwk+xposi,d0
	addq.w	#2,d0
	move.w	d0,playerwk+xposi
	cmpi.w	#$1c00,d0
	bcs.b	?jump0
	move.b	#logomd,gmmode
	rts
?jump0:
	andi.b	#%10000000,swdata1+1	; player1 switch data
	bne.w	advaend
	tst.w	waittimer
	bne.w	advaloop3

	move.b	#$e0,d0			; fade out set
	bsr.w	soundset		; sound set

	move.w	demono,d0
	andi.w	#7,d0
	add.w	d0,d0
	move.w	advdemotbl(pc,d0.w),d0
	move.w	d0,stageno
	addq.w	#1,demono
	cmpi.w	#4,demono
	bcs.b	?jump
	move.w	#0,demono
?jump:
	move.w	#1,demoflag
	move.b	#demomd,gmmode
	cmpi.w	#$600,d0
	bne.b	?jump2
	move.b	#spgamemd,gmmode
	clr.w	stageno
	clr.b	spstageno
?jump2:
	move.b	#3,pl_suu
	moveq	#0,d0
	move.w	d0,plring
	move.l	d0,pltime
	move.l	d0,plscore
	move.l	#5000,extrascore
	rts
advdemotbl:
	dc.w	$0000,$0200,$0400,$0600

optselect:
	move.b	swdata1+1,d1
	andi.b	#%00000011,d1
	bne.b	?jump
	subq.w	#1,advatimer
	bpl.b	?end
?jump:
	move.w	#11,advatimer
	move.b	swdata1+0,d1
	andi.b	#%00000011,d1
	beq.b	?end
	move.w	advacnt,d0
	btst.l	#0,d1			*up lever check
	beq.b	?jump2
	subq.w	#1,d0
	bcc.b	?jump2
	moveq	#21-1,d0
?jump2:
	btst.l	#1,d1			*down lever check
	beq.b	?jump3
	addq.w	#1,d0
	cmpi.w	#21,d0
	bcs.b	?jump3
	moveq	#0,d0
?jump3:
	move.w	d0,advacnt
	bsr.w	optmsgset
	rts
?end:
	cmpi.w	#21-1,advacnt
	bne.b	?end2
	move.b	swdata1+1,d1
	andi.b	#%00001100,d1
	beq.b	?end2
	move.w	soundcnt,d0
	btst.l	#2,d1			*left lever check
	beq.b	?jump4
	subq.w	#1,d0
	bcc.b	?jump4
	moveq	#80-1,d0
?jump4:
	btst.l	#3,d1			*right lever check
	beq.b	?jump5
	addq.w	#1,d0
	cmpi.w	#80,d0
	bcs.b	?jump5
	moveq	#0,d0
?jump5:
	move.w	d0,soundcnt
	bsr.w	optmsgset
?end2:
	rts

optmsgset:
	lea	optionmsg,a1
	lea	vdp_data,a6
	svreg	scrbbase+04*64*2+08*2,d4
	move.w	#$e680,d3
	moveq	#21-1,d1
?loop:
	move.l	d4,4(a6)
	bsr.w	optmsgsub
	addi.l	#$00800000,d4
	dbra	d1,?loop

	moveq	#0,d0
	move.w	advacnt,d0
	move.w	d0,d1
	svreg	scrbbase+04*64*2+08*2,d4
	lsl.w	#7,d0
	swap	d0
	add.l	d0,d4
	lea	optionmsg,a1
	lsl.w	#3,d1
	move.w	d1,d0
	add.w	d1,d1
	add.w	d0,d1
	adda.w	d1,a1
	move.w	#$c680,d3
	move.l	d4,4(a6)
	bsr.w	optmsgsub

	move.w	#$e680,d3
	cmpi.w	#21-1,advacnt
	bne.b	?jump
	move.w	#$c680,d3
?jump:
	svram	scrbbase+24*64*2+24*2
	move.w	soundcnt,d0
	addi.w	#$80,d0
	move.b	d0,d2
	lsr.b	#4,d0
	bsr.w	hexwrt
	move.b	d2,d0
	bsr.w	hexwrt
	rts
hexwrt:
	andi.w	#$000f,d0
	cmpi.b	#$0a,d0
	bcs.b	?jump
	addi.b	#aa-s9-1,d0
?jump:
	add.w	d3,d0
	move.w	d0,(a6)
	rts

optmsgsub:
	moveq	#24-1,d2
?loop2:
	moveq	#0,d0
	move.b	(a1)+,d0
	bpl.b	?jump
	move.w	#0,(a6)
	dbra	d2,?loop2
	rts
?jump:
	add.w	d3,d0
	move.w	d0,(a6)
	dbra	d2,?loop2
	rts

sc		equ	$ff
s0		equ	$00
s1		equ	$01
s2		equ	$02
s3		equ	$03
s4		equ	$04
s5		equ	$05
s6		equ	$06
s7		equ	$07
s8		equ	$08
s9		equ	$09

aa		equ	$11
bb		equ	$12
cc		equ	$13
dd		equ	$14
ee		equ	$15
ff		equ	$16
gg		equ	$17
hh		equ	$18
ii		equ	$19
jj		equ	$1a
kk		equ	$1b
ll		equ	$1c
mm		equ	$1d
nn		equ	$1e
oo		equ	$1f
pp		equ	$20
qq		equ	$21
rr		equ	$22
ss		equ	$23
tt		equ	$24
uu		equ	$25
vv		equ	$26
ww		equ	$27
xx		equ	$28
yy		equ	$0f
zz		equ	$10

optionmsg:
 dc.b	gg,rr,ee,ee,nn,sc,hh,ii,ll,ll,sc,zz,oo,nn,ee,sc,sc,ss,tt,aa,gg,ee,sc,s1
 dc.b	sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s2
 dc.b	sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s3
 dc.b	mm,aa,rr,bb,ll,ee,sc,zz,oo,nn,ee,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
 dc.b	sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s2
 dc.b	sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s3
* dc.b	ss,pp,aa,rr,kk,ll,ii,nn,gg,sc,zz,oo,nn,ee,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
 dc.b	ss,pp,rr,ii,nn,gg,sc,yy,aa,rr,dd,sc,zz,oo,nn,ee,sc,ss,tt,aa,gg,ee,sc,s1
 dc.b	sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s2
 dc.b	sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s3
 dc.b	ll,aa,bb,yy,rr,ii,nn,tt,hh,sc,zz,oo,nn,ee,sc,sc,sc,ss,tt,aa,gg,ee,sc,s1
 dc.b	sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s2
 dc.b	sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s3
 dc.b	ss,tt,aa,rr,sc,ll,ii,gg,hh,tt,sc,zz,oo,nn,ee,sc,sc,ss,tt,aa,gg,ee,sc,s1
 dc.b	sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s2
 dc.b	sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s3
* dc.b	cc,ll,oo,cc,kk,sc,ww,oo,rr,kk,sc,zz,oo,nn,ee,sc,sc,ss,tt,aa,gg,ee,sc,s1
 dc.b	ss,cc,rr,aa,pp,sc,bb,rr,aa,ii,nn,sc,zz,oo,nn,ee,sc,ss,tt,aa,gg,ee,sc,s1
 dc.b	sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s2
 dc.b	sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,ss,tt,aa,gg,ee,sc,s3
 dc.b	ff,ii,nn,aa,ll,sc,zz,oo,nn,ee,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc
* dc.b	tt,ee,ss,tt,sc,ss,tt,aa,gg,ee,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc
 dc.b	ss,pp,ee,cc,ii,aa,ll,sc,ss,tt,aa,gg,ee,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc
 dc.b	ss,oo,uu,nn,dd,sc,ss,ee,ll,ee,cc,tt,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc,sc

	end

dc.b	green hill zone   area 1
dc.b	                  area 2
dc.b	                  area 3
dc.b	labyrinth zone    area 1
dc.b	                  area 2
dc.b	                  area 3
dc.b	marble zone       area 1
dc.b	                  area 2
dc.b	                  area 3
dc.b	star light zone   area 1
dc.b	                  area 2
dc.b	                  area 3
*dc.b	sparkling zone    area 1
dc.b	spring yard zone  area 1
dc.b	                  area 2
dc.b	                  area 3
*dc.b	clock work zone   area 1
dc.b	scrap brain zone  area 1
dc.b	                  area 2
dc.b	                  area 3
dc.b	final zone
dc.b	special stage           
dc.b	sound select            

