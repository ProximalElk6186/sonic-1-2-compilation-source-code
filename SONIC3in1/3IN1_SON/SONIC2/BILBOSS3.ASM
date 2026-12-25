;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	bboss3

	xref	speedset_m,bosspatchg,frameoutchk,patchg
	xref	actionsub,random,actwkchk,frameout,emycol_d,bossbomb
	xref	ytama,dualmodesub,soundset,sinset,scoreup
	xref	divdevset,bgmrestart,animalcgset

RIGHTLIMITX	equ	$3160
CAGEPAT		equ	64


*****************************************************************************************
*****************************************************************************************

 **  **  ******   ***   ******          ******    ***     ****    ****
 **  **  * ** *  ** **   **  **          **  **  ** **   **  **  **  **
 **  **    **   **   **  **  **          **  ** **   **  ***     ***
 ******    **   **   **  *****           *****  **   **   ***     ***
 **  **    **   **   **  **              **  ** **   **     ***     ***
 **  **    **    ** **   **              **  **  ** **   **  **  **  **
 **  **   ****    ***   ****            ******    ***     ****    ****

*****************************************************************************************
*****************************************************************************************
boss1_flag	equ	$14		;1
boss_direc	equ	$1a		;1
r_no1_ms	equ	$26		;1
bflag2		equ	$2c		;1
colicnt_ms	equ	$32		;1
variable1	equ	$38		;1
variable2	equ	$3e		;1

bboss3:
	moveq	#0,d0
	move.b	r_no0_ms(a0),d0
	move.w	bboss3_move_tbl(pc,d0.w),d1
	jmp	bboss3_move_tbl(pc,d1.w)

bboss3_move_tbl:	;r_no0
	dc.w	bboss3init-bboss3_move_tbl	;bboss3init
	dc.w	bboss3move-bboss3_move_tbl
	dc.w	bboss3shot-bboss3_move_tbl	; the fire ball
	dc.w	bboss3splash-bboss3_move_tbl	; the splash balls
	dc.w	bboss3smoke-bboss3_move_tbl	; the smoke
bboss3init:
	move.l	#bboss3pat,patbase(a0)
	move.w	#$03c1,sproffset(a0)
	or.b	#af_scra,actflg(a0)
	move.b	#$120/2,sprhsize_ms(a0)
	move.b	#$120/2,sprvsize_ms(a0)
	move.b	#4,sprpri(a0)
	move.w	#RISERIGHTX,xposi(a0)           ; shimada
	move.w	#RIGHTBOTTOMY,yposi(a0)
	move.b	#1,bflag2(a0)			; right side
	move.b	#1,patno_ms(a0)			; the ship
	addq.b	#word,r_no0_ms(a0)
	bset	#af_manyspr,actflg(a0)
	move.b	#50,colino(a0)
	move.b	#8,colicnt_ms(a0)
	move.w	#-$e0,byspeed_m
	move.w	xposi(a0),bxposi_m
	move.w	yposi(a0),byposi_m
	clr.b	boss1_flag(a0)	

	move.w	xposi(a0),sprpositbl(a0)	;xposi	sprite1		flame
	move.w	yposi(a0),sprpositbl+2(a0)	;yposi	sprite1
	move.b	#2,sprpositbl+5(a0)		;patno  sprite1

	bsr	setupanim
	rts

setupanim:
	lea	bossanimbuffer,a2
	move.b	#$06,(a2)+		; lastmstno = 0, mstno = 6
	move.b	#$00,(a2)+		; counter = 0, timer = 0
	move.b	#$10,(a2)+		; lastmstno = 1, msnto = 0
	move.b	#$00,(a2)+		; counter = 0, timer = 0
	rts

*****************************************************************************************

LEFTTOPY	equ	$518
RIGHTTOPY	equ	$4fc
LEFTBOTTOMY	equ	$5a0
RIGHTBOTTOMY	equ	$580
LEFTLAVAY	equ	$538
RIGHTLAVAY	equ	$548


bboss3move:
	moveq	#0,d0
	move.b	r_no1_ms(a0),d0
	move.w	bboss3move_tbl(pc,d0.w),d1
	jmp	bboss3move_tbl(pc,d1.w)

bboss3move_tbl:	;r_no1_ms
	dc.w	bboss3rise-bboss3move_tbl
	dc.w	bboss3shoot-bboss3move_tbl
	dc.w	bboss3wait-bboss3move_tbl
	dc.w	bboss3sink-bboss3move_tbl
	dc.w	bboss3die-bboss3move_tbl

bboss3rise:
	move.b	#0,bossstate
	bsr	speedset_m
	tst.b	bflag2(a0)
	bne.s	?right
	cmp.w	#LEFTTOPY,byposi_m
	bgt.s	?out
***	move.w	#LEFTTOPY,byposi_m
	bra.s	?join
?right
	cmp.w	#RIGHTTOPY,byposi_m
	bgt.s	?out
***	move.w	#RIGHTTOPY,byposi_m
?join
	move.w	#0,byspeed_m
	move.b	#4,boss_direc(a0)
	addq.b	#word,r_no1_ms(a0)
	move.b	#60,variable2(a0)
?out
	move.w	byposi_m,yposi(a0)
	bsr	bosschkhit
actionsub_:	jmp	actionsub	;@@@	bra	actionsub

bboss3shoot:
	sub.b	#1,variable2(a0)
	bpl.s	boblove
	move.b	#1,bossstate
	move.b	#1,manysprcnt(a0)
	cmp.b	#-24,variable2(a0)
	bne.s	boblove
	jsr	actwkchk	;@@@	bsr	actwkchk
	bne.s	cnt
	move.b	#bboss3_act,actno(a1)
	move.b	#word*2,r_no0_ms(a1)		; the shot routine
	move.b	actflg(a0),actflg(a1)
	and.b	#1,actflg(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	#47,variable2(a0)
cnt
;;;;	move.w	byposi_m,yposi(a0)
	bsr	bosschkhit
	bsr	fixobjects
	lea	bboss3patchg,a1
	bsr	bosspatchg
	jmp	actionsub	;@@@	bra	actionsub

boblove
	move.b	boss_direc(a0),d0
	jsr	sinset
	asr.w	#7,d1
	add.w	byposi_m,d1
	move.w	d1,yposi(a0)
	addq.b	#4,boss_direc(a0)
	bra.s	cnt


bboss3wait:
	move.b	#0,bossstate
	move.b	#0,manysprcnt(a0)		; don't display the flame
	move.b	#$10,bossanimbuffer+2		; mstno = 0
	move.b	#$00,bossanimbuffer+3		; zero counter/timer

	sub.b	#1,variable2(a0)
	bne.w	boblove
	move.w	#$e0,byspeed_m
	addq.b	#word,r_no1_ms(a0)
?out
	bsr	fixobjects
	jmp	actionsub	;@@@	bra	actionsub

RISELEFTX	equ	$2f40			;shimada
RISERIGHTX	equ	$3040                   ;shimada
RISEMIDX	equ	RISELEFTX+(RISERIGHTX-RISELEFTX)/2
bboss3sink:
	bsr	speedset_m

	tst.b	bflag2(a0)
	bne.s	?right

	cmp.w	#LEFTLAVAY,byposi_m
	blt.s	?cnt
	bra.s	?splash
?right	cmp.w	#RIGHTLAVAY,byposi_m
	blt.s	?cnt
?splash
	tst.b	variable1(a0)
	bne.s	?cnt
	st	variable1(a0)
	jsr	actwkchk	;@@@	bsr	actwkchk
	bne.s	?cnt
	move.b	#bboss3_act,(a1)
	move.b	#word*3,r_no0_ms(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	#$ae,d0
	jsr	soundset			;fire ball sound	;@@@	bsr	soundset			;fire ball sound
?cnt
	tst.b	bflag2(a0)
	bne.s	?right2

	cmp.w	#LEFTBOTTOMY,byposi_m
	blt.s	?out
	move.w	#LEFTBOTTOMY,byposi_m
	bra.s	?join
?right2	cmp.w	#RIGHTBOTTOMY,byposi_m
	blt.s	?out
	move.w	#RIGHTBOTTOMY,byposi_m
?join
	move.w	#-$e0,byspeed_m
	move.b	#0,r_no1_ms(a0)
	sf	variable1(a0)

	move.w	playerwk+xposi,d0
	sub.w	#RISEMIDX,d0
	bmi.s	?left
	move.w	#RIGHTBOTTOMY,byposi_m
	move.w	#RISERIGHTX,xposi(a0)
	st	bflag2(a0)
	bra.s	?join2
?left	move.w	#RISELEFTX,xposi(a0)
	move.w	#LEFTBOTTOMY,byposi_m
	sf	bflag2(a0)
?join2
	move.w	xposi(a0),d0
	cmp.w	playerwk+xposi,d0
	bgt.s	?fl
	bset	#af_lrrev,actflg(a0)
	bra.s	?out
?fl	bclr	#af_lrrev,actflg(a0)

?out
	move.w	byposi_m,yposi(a0)
	bsr	bosschkhit
	jmp	actionsub	;@@@	bra	actionsub

fixobjects:
	move.w	xposi(a0),d0
	move.w	yposi(a0),d1
	move.w	d0,sprpositbl(a0)		; flames
	move.w	d1,sprpositbl+2(a0)
	rts
*****************************************************************************************
*****************************************************************************************
bboss3shot:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	bboss3shot_tbl(pc,d0.w),d1
	jmp	bboss3shot_tbl(pc,d1.w)

bboss3shot_tbl:	;r_no1_ms
	dc.w	shotinit-bboss3shot_tbl
	dc.w	shotmove-bboss3shot_tbl

shotinit:
	move.l	#bboss3pat,patbase(a0)		
	move.w	#$421,sproffset(a0)
	or.b	#af_scra,actflg(a0)	
	move.b	#4,sprpri(a0)		
	addq.b	#word,r_no1(a0)
	move.b	#5,mstno(a0)
	move.b	#$80+24,colino(a0)

	sub.w	#28,yposi(a0)
	move.w	#-112,d0
	move.w	#-4,d1
	btst	#af_lrrev,actflg(a0)
	beq.s	?left
	neg.w	d0
	neg.w	d1
?left	add.w	d0,xposi(a0)
	move.w	d1,xspeed(a0)
	rts

shotmove:	
	move.w	xspeed(a0),d1
	add.w	d1,xposi(a0)
	lea	bboss3patchg,a1
	jsr	patchg	;@@@	bsr	patchg
	jmp	frameoutchk	;@@@	bra	frameoutchk

*****************************************************************************************
*****************************************************************************************

xpositemp	equ	$2a
dirflag		equ	$2e

bboss3splash:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	bboss3splash_tbl(pc,d0.w),d1
	jmp	bboss3splash_tbl(pc,d1.w)

bboss3splash_tbl:	;r_no1_ms
	dc.w	splashinit-bboss3splash_tbl
	dc.w	splashmove-bboss3splash_tbl
splashinit:
	move.l	a0,a1
	moveq	#0,d2
	moveq	#2-1,d1
	bra.s	?join
?loop
	jsr	actwkchk	;@@@	bsr	actwkchk
	bne	?done
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
?join
	move.b	#bboss3_act,(a1)
	move.b	#word*3,r_no0_ms(a1)
	move.l	#bboss3pat,patbase(a1)		
	move.w	#$421,sproffset(a1)
	or.b	#af_scra,actflg(a1)	
	move.b	#3,sprpri(a1)		
	addq.b	#word,r_no1(a1)
	move.b	#7,mstno(a1)

	move.b	#$80+11,colino(a1)
	
	move.b	d2,dirflag(a1)
	move.b	#08,sprvs(a1)
	move.b	#08,sprhs(a1)
	move.w	xposi(a1),xpositemp(a1)
	move.w	#$1c00,d0
	tst.w	d2
	bne.s	?norm
	neg.w	d0
?norm	move.w	d0,xspeed(a1)
	move.w	#-$5400,yspeed(a1)
	cmp.w	#RISELEFTX,xposi(a1)
	beq.s	?cnt
	move.w	#-$6400,yspeed(a1)
?cnt
	addq	#1,d2
	dbra	d1,?loop
?done
	rts

ytamatimer	equ	$32
ytamacounter	equ	$36

	xref	firepat
splashmove:
	bsr	splashspeed
	jsr	emycol_d	;@@@	bsr	emycol_d
	tst.w	d1
	bpl.b	?end
	add.w	d1,yposi(a0)
	move.b	#ytama_act,(a0)
	move.b	#word*5,r_no0(a0)

	move.b	#2,mstno(a0)
	move.b	#4,patno(a0)
	move.w	#0,yspeed(a0)
	move.l	#firepat,patbase(a0)
	move.w	#$839e,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#0,patno(a0)
	move.w	#10-1,ytamatimer(a0)
	move.b	#4-1,ytamacounter(a0)
		move.b	#$b3,d0
		jsr	soundset		; fire sound	;@@@		bsr	soundset		; fire sound
	jmp	ytama	;@@@	bra	ytama
?end
	lea	bboss3patchg,a1
	jsr	patchg	;@@@	bsr	patchg
	jmp	frameoutchk	;@@@	bra	frameoutchk

splashspeed:
	move.l	xpositemp(a0),d2
	move.l	yposi(a0),d3
	move.w	xspeed(a0),d0
	ext.l	d0
	asl.l	#4,d0
	add.l	d0,d2
	move.w	yspeed(a0),d0
	addi.w	#$0380,yspeed(a0)
	ext.l	d0
	asl.l	#4,d0
	add.l	d0,d3
	move.l	d2,xpositemp(a0)
	move.l	d3,yposi(a0)
	move.w	xpositemp(a0),xposi(a0)
	rts

*****************************************************************************************
bosschkhit:	;
	cmpi.b	#word*4,r_no1_ms(a0)	
	bcc.b	?jump2
	tst.b	colicnt_ms(a0)
	beq.s	?die
	tst.b	colino(a0)		
	bne.b	?jump2
	tst.b	boss1_flag(a0)		
	bne.b	?jump

	move.b	#32,boss1_flag(a0)	
	move.w	#$ac,d0			
	jsr	soundset
?jump:					
	lea	colorwk+$11*2,a1	
	moveq	#0,d0			
	tst.w	(a1)
	bne.b	?jump1
	move.w	#$eee,d0		
?jump1:
	move.w	d0,(a1)			
	subq.b	#1,boss1_flag(a0)
	bne.b	?jump2
	move.b	#50,colino(a0)		
?jump2:
	rts
?die:		
	moveq	#1000/10,d0
	jsr	scoreup	;@@@	bsr.w	scoreup
	move.w	#60*3-1,btimer_ms	
	move.b	#word*4,r_no1_ms(a0)	
	moveq	#CAGEPAT,d0		; cage pattern
	jsr	divdevset	;@@@	bsr	divdevset		; unpack cage charactor
	rts
*****************************************************************************************

bboss3die:
	move.b	#0,manysprcnt(a0)		; don't display the flame
	sub.w	#1,btimer_ms
	bmi.s	?jump
	cmp.w	#30,btimer_ms
	bgt.s	?cnt
	move.b	#16,patno_ms(a0)
	bsr	bossbomb
	move.b	systemtimer+3,d0
	and.b	#$1f,d0
	bne.w	actionsub_	;@@@	bne.w	actionsub
	bsr	makesmoke
	jmp	actionsub	;@@@	bra	actionsub
?cnt
	bsr	bossbomb
	jmp	actionsub	;@@@	bra.w	actionsub

?jump
	move.b	systemtimer+3,d0
	and.b	#$1f,d0
	bne.w	?here
	bsr	makesmoke
?here
	cmp.w	#-60,btimer_ms
	bgt.w	actionsub_	;@@@	bgt.w	actionsub
	tst.b	bossflag
	bne.b	?out
		jsr	bgmrestart	;@@@		bsr	bgmrestart
		jsr	animalcgset	;@@@		bsr	animalcgset
	move.b	#1,bossflag
?out
	addq.w	#2,yposi(a0)
	cmpi.w	#RIGHTLIMITX,scralim_right
	bcc.b	?jump2
	addq.w	#2,scralim_right
	bra.s	?action
?jump2:
	tst.b	actflg(a0)
	bpl.s	?frameout
	tst.b	bflag2(a0)
	bne.s	?right

	cmp.w	#LEFTLAVAY+64,yposi(a0)
	bgt.w	?frameout
	jmp	actionsub	;@@@	bra.w	actionsub
?right	cmp.w	#RIGHTLAVAY+64,yposi(a0)
	bgt.w	?frameout
?action
	jmp	actionsub	;@@@	bra	actionsub
?frameout
	move.w	#RIGHTLIMITX,scralim_right
frameout_:	jmp	frameout	;@@@	bra	frameout

tempx	equ	$2a

makesmoke:
	jsr	actwkchk	;@@@	bsr	actwkchk
	bne.s	?done
	move.b	#bboss3_act,(a1)
	move.b	#word*4,r_no0_ms(a1)
	move.l	#smokepat,patbase(a1)
	move.w	#$05e4,sproffset(a1)
	or.b	#af_scra,actflg(a1)	
	move.b	#1,sprpri(a1)	
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.w	xposi(a0),tempx(a1)
	sub.w	#40,yposi(a1)
	move.w	#-$60,xspeed(a1)
	move.w	#-$c0,yspeed(a1)
	move.b	#0,patno(a1)
	move.b	#18-1,pattim(a1)
?done
	rts
*****************************************************************************************
*****************************************************************************************

bboss3smoke:
	subq.b	#1,pattim(a0)
	bpl.b	?jump
	move.b	#18-1,pattim(a0)
	addq.b	#1,patno(a0)
	cmpi.b	#4,patno(a0)
	beq.w	frameout_	;@@@	beq.w	frameout
?jump
	move.l	tempx(a0),d2
	move.l	yposi(a0),d3
	move.w	xspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d2
	move.w	yspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d3
	move.l	d2,tempx(a0)
	move.w	tempx(a0),xposi(a0)
	move.l	d3,yposi(a0)

	jmp	actionsub	;@@@	bra	actionsub

smokepat:
	dc.w	smbsp00-smokepat
	dc.w	smbsp01-smokepat
	dc.w	smbsp02-smokepat
	dc.w	smbsp03-smokepat
smbsp00:
; S_1              Hsize 016 Vsize 016
	dc.b	$00,$01
	spno	$f8,$05,$2000,$f8
smbsp01:
; S_2              Hsize 016 Vsize 016
	dc.b	$00,$01
	spno	$f8,$05,$2004,$f8
smbsp02:
; S_3              Hsize 016 Vsize 016
	dc.b	$00,$01
	spno	$f8,$05,$2008,$f8
smbsp03:
; S_4              Hsize 016 Vsize 016
	dc.b	$00,$01
	spno	$f8,$05,$200c,$f8
	
*****************************************************************************************
*****************************************************************************************
bboss3patchg:	
	dc.w	bboss3patchg00-bboss3patchg
	dc.w	bboss3patchg01-bboss3patchg
	dc.w	bboss3patchg02-bboss3patchg
	dc.w	bboss3patchg03-bboss3patchg
	dc.w	bboss3patchg04-bboss3patchg
	dc.w	bboss3patchg05-bboss3patchg
	dc.w	bboss3patchg06-bboss3patchg		; ship
	dc.w	bboss3patchg07-bboss3patchg		; splash

 ;flames
bboss3patchg00:
	dc.b	2-1
	dc.b	2,3,-3,1
bboss3patchg01:
	dc.b	3-1
	dc.b	4,5,-3,2
bboss3patchg02:
	dc.b	4-1
	dc.b	6,7,-3,3
bboss3patchg03:
	dc.b	5-1
	dc.b	8,9,-3,4
bboss3patchg04:
	dc.b	6-1
	dc.b	10,11,-2
bboss3patchg05:	
	dc.b	4-1
	dc.b	12,13,-1
 ;ship
bboss3patchg06:
	dc.b	16-1
	dc.b	1,-1				
 ;splash
bboss3patchg07:
	dc.b	4-1
	dc.b	14,15,-1
;;;	even

bboss3pat:
	dc.w	0
	dc.w	bboss3pat01-bboss3pat		; ship
	dc.w	bboss3pat02-bboss3pat		; flame
	dc.w	bboss3pat03-bboss3pat
	dc.w	bboss3pat04-bboss3pat
	dc.w	bboss3pat05-bboss3pat
	dc.w	bboss3pat06-bboss3pat
	dc.w	bboss3pat07-bboss3pat
	dc.w	bboss3pat08-bboss3pat
	dc.w	bboss3pat09-bboss3pat
	dc.w	bboss3pat10-bboss3pat
	dc.w	bboss3pat11-bboss3pat
	dc.w	bboss3pat12-bboss3pat		; fire balls
	dc.w	bboss3pat13-bboss3pat
	dc.w	bboss3pat14-bboss3pat		; splash balls
	dc.w	bboss3pat15-bboss3pat
	dc.w	bboss3pat16-bboss3pat		; dead ship	

bboss3pat01:
	dc.b	$00,$08
	spno	$04,$05,$2000,$e0		; bossba stuff
	spno	$14,$05,$2004,$e0		; bossba stuff
	spno	$04,$0f,$2008,$f0		; bossba stuff
	spno	$04,$07,$2018,$10		; bossba stuff
	spno	$f4,$0d,$0060,$e0		; tank head	add $60
	spno	$f4,$0d,$0068,$00		; tank head	add $60
	spno	$dc,$0a,$2070,$e8		; turret	add $60
	spno	$dc,$06,$2079,$00		; turret	add $60

 ;Flames
bboss3pat02:
	dc.b	$00,$01
	spno	$df,$04,$0083,$d8		; flame 1 add $60
bboss3pat03:
	dc.b	$00,$01
	spno	$df,$04,$0085,$d8		; flame 2
bboss3pat04:
	dc.b	$00,$01
	spno	$df,$08,$0087,$d0		; flame 3
bboss3pat05:
	dc.b	$00,$02
	spno	$df,$0c,$008a,$c0		; flame 4
	spno	$df,$00,$008e,$e0
bboss3pat06:
	dc.b	$00,$02
	spno	$df,$0c,$008f,$b0		; flame 5
	spno	$df,$08,$0093,$d0
bboss3pat07:
	dc.b	$00,$03
	spno	$df,$0c,$0096,$a0		; flame 6
	spno	$df,$0c,$009a,$c0
	spno	$df,$00,$009e,$e0
bboss3pat08:
	dc.b	$00,$03
	spno	$df,$0c,$009f,$90		; flame 7
	spno	$df,$0c,$00a3,$b0
	spno	$df,$08,$00a7,$d0
bboss3pat09:
	dc.b	$00,$03
	spno	$df,$0c,$00aa,$88		; flame 8
	spno	$df,$0c,$00ae,$a8
	spno	$df,$08,$00b2,$c8
bboss3pat10:
	dc.b	$00,$02
	spno	$df,$0c,$00b5,$88		; flame 9
	spno	$df,$0c,$00b9,$a8
bboss3pat11:
	dc.b	$00,$01
	spno	$df,$0c,$00bd,$88
 ; Fire Balls
bboss3pat12:
	dc.b	$00,$01
	spno	$fc,$00,$0061,$fc

bboss3pat13:
	dc.b	$00,$01
	spno	$fc,$00,$0062,$fc
 ; Splash Balls
bboss3pat14:
	dc.b	$00,$01
	spno	$f8,$05,$0063,$f8
bboss3pat15:
	dc.b	$00,$01
	spno	$f8,$05,$0067,$f8
bboss3pat16:
	dc.b	$00,$07
	spno	$04,$05,$2000,$e0		; bossba stuff
	spno	$14,$05,$2004,$e0		; bossba stuff
	spno	$04,$0f,$2008,$f0		; bossba stuff
	spno	$04,$07,$2018,$10		; bossba stuff
	spno	$f4,$0d,$0060,$e0		; tank head	add $60
	spno	$f4,$0d,$0068,$00		; tank head	add $60
	spno	$ec,$0c,$207f,$f0		; dead turret

 IFNZ 0
;
;	Map table
;
bossbasp00:
; B_BM1            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0000,$f8

bossbasp01:
; B_BM2            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0004,$f8

bossbasp02:
; B_BM3            Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0008,$f0

bossbasp03:
; B_BM4            Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$f0,$07,$0018,$f8

bossbasp04:
; B_BM5            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0020,$f8

bossbasp05:
; B_BM6            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0024,$f8

bossbasp06:
; B_BHA1           Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0028,$f8

bossbasp07:
; B_BHA2           Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$002c,$f8

bossbasp08:
; B_BHB1           Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0030,$f0

bossbasp09:
; B_BHB2           Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0038,$f0

bossbasp10:
; B_BHB3           Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0040,$f0

bossbasp11:
; B_BHB4           Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0048,$f0

bossbasp12:
; B_BHB5           Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0050,$f0

bossbasp13:
; B_BHB6           Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0058,$f0


;
;	Map table
;
boss_f?map:
; B_H              Hsize 064 Vsize 016
	dc.b	$00,$02

	spno	$f8,$0d,$0000,$e0
	spno	$f8,$0d,$0008,$00

boss_f?map:
; B_B1             Hsize 040 Vsize 024
	dc.b	$00,$02

	spno	$f4,$0a,$0010,$ec
	spno	$f4,$06,$0019,$04

boss_f?map:
; B_B2             Hsize 032 Vsize 008
	dc.b	$00,$01

	spno	$fc,$0c,$001f,$f0

boss_f?map:
; F1               Hsize 096 Vsize 008
	dc.b	$00,$01

	spno	$fc,$04,$0023,$20

boss_f?map:
; F2               Hsize 096 Vsize 008
	dc.b	$00,$01

	spno	$fc,$04,$0025,$20

boss_f?map:
; F3               Hsize 096 Vsize 008
	dc.b	$00,$01

	spno	$fc,$08,$0027,$18

boss_f?map:
; F4               Hsize 096 Vsize 008
	dc.b	$00,$02

	spno	$fc,$0c,$002a,$08
	spno	$fc,$00,$002e,$28

boss_f?map:
; F5               Hsize 096 Vsize 008
	dc.b	$00,$02

	spno	$fc,$0c,$002f,$f8
	spno	$fc,$08,$0033,$18

boss_f?map:
; F6               Hsize 096 Vsize 008
	dc.b	$00,$03

	spno	$fc,$0c,$0036,$e8
	spno	$fc,$0c,$003a,$08
	spno	$fc,$00,$003e,$28

boss_f?map:
; F7               Hsize 096 Vsize 008
	dc.b	$00,$03

	spno	$fc,$0c,$003f,$d8
	spno	$fc,$0c,$0043,$f8
	spno	$fc,$08,$0047,$18

boss_f?map:
; F8               Hsize 096 Vsize 008
	dc.b	$00,$03

	spno	$fc,$0c,$004a,$d0
	spno	$fc,$0c,$004e,$f0
	spno	$fc,$08,$0052,$10

boss_f?map:
; F9               Hsize 096 Vsize 008
	dc.b	$00,$02

	spno	$fc,$0c,$0055,$d0
	spno	$fc,$0c,$0059,$f0

boss_f?map:
; F10              Hsize 096 Vsize 008
	dc.b	$00,$01

	spno	$fc,$0c,$005d,$d0

boss_f?map:
; FB1              Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$0061,$fc

boss_f?map:
; FB2              Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$0062,$fc

boss_f?map:
; FC1              Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0063,$f8

boss_f?map:
; FC2              Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0067,$f8


boss0asp11:
; F1               Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$08,$04,$0095,$f8

boss0asp12:
; F2               Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$00,$05,$0097,$f8

boss0asp13:
; F3               Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$f8,$06,$009b,$f8

boss0asp14:
; F4               Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$f0,$07,$00a1,$f8


 ENDIF                                                                        
