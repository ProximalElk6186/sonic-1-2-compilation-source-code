;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	bboss8

	xref	actionsub,sinset,speedset_m,random,actwkchk
	xref	bosspatchg,frameoutchk,speedset2,patchg
	xref	dualmodesub,actwkchk2,emycol_d3,frameout
	xref	bosschkhit,bossbomb,soundset	;@@@,sinset
	xref	divdevset,bgmrestart,animalcgset

RIGHTLIMITX	equ	$2a20
CAGEPAT		equ	64
	
********************************************************************************
********************************************************************************

  ***    ****** ****              ***     ****  *******    **   **   ** 
 ** **     **    **              ** **   **  **  **  **   ****  ***  ** 
**   **    **    **             **   ** **       **       ****  **** ** 
**   **    **    **             **   ** **       ****    **  ** ** **** 
**   **    **    **   *         **   ** **       **      ****** **  *** 
 ** **     **    **  **          ** **   **  **  **  ** **    ****   ** 
  ***    ****** *******           ***     ****  ******* **    ****   ** 

********************************************************************************
********************************************************************************
boss1_flag	equ	$14		;1
boss_direc	equ	$1a		;1
r_no1_ms	equ	$26		;1
bflag2		equ	$2c		;1
colicnt_ms	equ	$32		;1
variable1	equ	$38		;1
variable2	equ	$3e		;1
actwkadr	equ	$34		;4
tommy_flags	equ	$2a		;1	used by shimada
;const
damege_flag	equ	$80		; when damage 
_damege_flag	equ	7
flip_flag	equ	$40		; when out to ocean
_flip_flag	equ	6

bboss8:
	moveq	#0,d0
	move.b	r_no0_ms(a0),d0
	move.w	bboss8_move_tbl(pc,d0.w),d1
	jmp	bboss8_move_tbl(pc,d1.w)

bboss8_move_tbl:	;r_no0
	dc.w	bboss8init-bboss8_move_tbl	;bboss8init	
	dc.w	bboss8ship-bboss8_move_tbl
	dc.w	bboss8cannon-bboss8_move_tbl
	dc.w	bboss8snake-bboss8_move_tbl
	dc.w	bboss8laser-bboss8_move_tbl

bboss8init:
	move.l	#bboss8pat,patbase(a0)		
	move.w	#$038c,sproffset(a0)	
	or.b	#af_scra,actflg(a0)	
	move.b	#3,sprpri(a0)	
	bset	#af_manyspr,actflg(a0)
	move.b	#0,manysprcnt(a0)		; 
	addq.b	#word,r_no0_ms(a0)		; go to ship
	move.b	#$0f,colino(a0)
	move.b	#8,colicnt_ms(a0)
	move.b	#$40,sprhsize_ms(a0)
	rts

********************************************************************************
********************************************************************************
TOPY		equ	$290
TOPY2		equ	$28c
BOTTOMY		equ	$2d0

bboss8ship:
	moveq	#0,d0
	move.b	r_no1_ms(a0),d0
	move.w	bboss8ship_tbl(pc,d0.w),d1
	jmp	bboss8ship_tbl(pc,d1.w)

bboss8ship_tbl:	;r_no1_ms
	dc.w	bboss8shipinit-bboss8ship_tbl	;bboss8init	
	dc.w	bboss8shiprise-bboss8ship_tbl	;bboss8init	
	dc.w	bboss8shiplook-bboss8ship_tbl
	dc.w	bboss8shipsink-bboss8ship_tbl	;
	dc.w	bboss8shipdie-bboss8ship_tbl

bboss8shipinit:
	move.w	#$2940,bxposi_m
	bclr	#af_lrrev,actflg(a0)
	move.w	playerwk+xposi,d1
	cmp.w	#$293a,d1
	bcc.s	?right
	bchg	#af_lrrev,actflg(a0)
   ?right:
	move.w	#$2d0,yposi(a0)
	move.w	#$2d0,byposi_m
	move.b	#8,patno_ms(a0)			; the ship
	move.b	#1,manysprcnt(a0)		; for the ship
	addq.b	#word,r_no1_ms(a0)
	move.w	#-$80,byspeed_m
	move.b	#$0f,colino(a0)

	move.w	xposi(a0),sprpositbl(a0)
	move.w	yposi(a0),sprpositbl+2(a0)
	clr.b	boss_direc(a0)
	clr.b	tommy_flags(a0)			; using for up and down flag
	move.b	#8,sprpositbl+5(a0)		; the head
	lea	bossanimbuffer,a2
	move.b	#$05,(a2)+		; lastmstno = 0, msnto = 5	head
	move.b	#$00,(a2)+		; counter = 0, timer = 0
	move.b	#$01,(a2)+		; lastmstno = 0, msnto = 1	ship
	move.b	#$00,(a2)		; counter = 0, timer = 0

	move.b	#0,bossstate
	rts
	
bboss8shiprise:
	bsr	speedset_m
	move.w	bxposi_m,xposi(a0)
	bsr	boblove
	cmp.w	#TOPY,byposi_m
	bcc	shipout
	move.w	#TOPY,byposi_m
	addq.b	#word,r_no1_ms(a0)
	move.w	#168,btimer_ms
	btst.b	#_damege_flag,tommy_flags(a0)		; when get damege
	bne	shipout					; go out
	lea	bossanimbuffer,a2
	move.b	#$10,(a2)+		; lastmstno = 1, msnto = 0	head looking
	move.b	#$00,(a2)		; counter = 0, timer = 0
	bra	shipout

bboss8shiplook:
	btst.b	#_damege_flag,tommy_flags(a0)		; when get damege
	bne.s	?skip					; go out
	bsr	boblove
	sub.w	#1,btimer_ms
	bpl	shipout
	lea	bossanimbuffer,a2
	move.b	#$05,(a2)+		; lastmstno = 0, msnto = 5	head
	move.b	#$00,(a2)		; counter = 0, timer = 0
 ?skip:
	addq.b	#word,r_no1_ms(a0)
	move.w	#-$40,byspeed_m
	bra	shipout

boblove:
	move.b	boss_direc(a0),d0
	jsr	sinset
	asr.w	#7,d1
	add.w	byposi_m,d1
	move.w	d1,yposi(a0)
	addq.b	#4,boss_direc(a0)
	rts

bboss8shipsink:
	bsr	speedset_m
	move.w	byposi_m,yposi(a0)
	move.w	bxposi_m,xposi(a0)
	btst.b	#_flip_flag,tommy_flags(a0)
	bne.s	?skip1
	cmp.w	#TOPY2,byposi_m
	bcc	shipout
	move.w	#TOPY2,byposi_m
	move.w	#$80,byspeed_m
	ori.b	#flip_flag,tommy_flags(a0)
	bra	shipout
?skip1:
	cmp.w	#BOTTOMY,byposi_m
	bcs.s	shipout
	move.w	#BOTTOMY,byposi_m
	clr.b	r_no1_ms(a0)
	addq.b	#word,r_no0_ms(a0)
	btst.b	#_damege_flag,tommy_flags(a0)		; when get damege
	beq.s	?skip					; go out
	addq.b	#word,r_no0_ms(a0)
?skip:
shipout
	bsr	boss8chkhit
	lea	bboss8chg,a1
	bsr	bosspatchg	
	bsr	fixobjects
	jmp	actionsub	;@@@	bra	actionsub

boss8chkhit:
	bsr	bosschkhit
	cmp.b	#31,boss1_flag(a0)
	bne.s	?done
	lea	bossanimbuffer,a1
	and.b	#$f0,(a1)			; change mstno to $04 of heads
	or.b	#$03,(a1)			;            
	ori.b	#damege_flag,tommy_flags(a0)
?done
	rts	

fixobjects:
	move.w	xposi(a0),d0
	move.w	yposi(a0),d1
	move.w	d0,sprpositbl(a0)		; 
	move.w	d1,sprpositbl+2(a0)
	rts

bboss8shipdie:
	clr.w	colorwk+$11*2			;color init
	subq.w	#1,btimer_ms
	bmi.s	?jump
	cmp.w	#30,btimer_ms
	bcc.s	?cnt
	move.b	#11,patno_ms(a0)
	jmp	actionsub	;@@@	bra.w	actionsub
?cnt
	bsr	bossbomb	
	jmp	actionsub	;@@@	bra.w	actionsub
?jump
	tst.b	bossflag
	bne.s	?skip
	jsr	bgmrestart	;@@@	bsr	bgmrestart
	jsr	animalcgset	;@@@	bsr	animalcgset
	move.b	#1,bossflag
?skip
     ; limit set for boss end
	cmpi.w	#RIGHTLIMITX,scralim_right
	bcc.s	?skip3
	addq.w	#2,scralim_right
	bra.s	?skip2
?skip3:
	move.w	#RIGHTLIMITX,scralim_right
 	cmp.w	#BOTTOMY,yposi(a0)
	bcc.s	?frameout
?skip2:
	add.w	#1,yposi(a0)
	bsr	fixobjects
	jmp	actionsub	;@@@	bra	actionsub
?frameout:
frameout_:	jmp	frameout	;@@@	bra.w	frameout
	

********************************************************************************
********************************************************************************
FINALRISE	equ	$240
FINALSINK	equ	$2b0

bboss8cannon:
	moveq	#0,d0
	move.b	r_no1_ms(a0),d0
	move.w	bboss8cannon_tbl(pc,d0.w),d1
	jmp	bboss8cannon_tbl(pc,d1.w)

bboss8cannon_tbl:	;r_no1_ms
	dc.w	bboss8cannoninit-bboss8cannon_tbl	;bboss8init	
	dc.w	bboss8cannonrise-bboss8cannon_tbl
	dc.w	bboss8cannonwait1-bboss8cannon_tbl
	dc.w	bboss8cannonshoot-bboss8cannon_tbl
	dc.w	bboss8cannonsink-bboss8cannon_tbl

bboss8cannoninit:
	clr.w	colorwk+$11*2			;color init
	move.w	#$2940,bxposi_m
	bclr	#af_lrrev,actflg(a0)
	move.w	playerwk+xposi,d1
	cmp.w	#$293a,d1
	bcs.s	?right
	bchg	#af_lrrev,actflg(a0)
   ?right:
	move.w	#$2b0,byposi_m
	move.w	#$2b0,yposi(a0)
	move.b	#word*1,r_no1_ms(a0)
	move.b	#$80+10,colino(a0)
	move.b	#5,patno_ms(a0)
	moveq	#7,d0
	moveq	#8-1,d2
	moveq	#0,d4
	move.w	byposi_m,d5
?loop
	add.w	#15,d5
	move.b	d0,sprpositbl+5(a0,d4.w)
	move.w	d5,sprpositbl+2(a0,d4.w)
	addq	#6,d4
	dbra	d2,?loop
	move.b	#8,manysprcnt(a0)
	move.w	#-$80,byspeed_m
	move.b	#0,variable2(a0)
	move.b	#1,bossstate
	rts


********************************************************************************

bboss8cannonrise:
	bsr	speedset_m
	cmp.w	#FINALRISE,byposi_m
	bcc	end
	move.w	#FINALRISE,byposi_m
	move.w	#0,byspeed_m
	add.b	#word,r_no1_ms(a0)
	move.w	#$80,btimer_ms
	move.b	#3,variable1(a0)
	bra	end

********************************************************************************
bboss8cannonwait1:
	subq.b	#1,bflag2(a0)
	bne.s	?skip
	move.b	#5,patno_ms(a0)			; restore cannon normal pattern ( for cannonshoot routine)
?skip:
	sub.w	#1,btimer_ms
	bne	end
	sub.b	#1,variable1(a0)
	bmi.s	?done
	jsr	random	;@@@	bsr	random
?again
	addq.b	#1,d0
	and.w	#3,d0
	btst.b	d0,variable2(a0)	
	bne.s	?again		
	bset.b	d0,variable2(a0)
	add.w	d0,d0
	move.w	table(pc,d0.w),btimer_ms	; used as the bottom y here
	addq.b	#word,r_no1_ms(a0)
	bsr	findspeed
	bra	end
?done
	move.w	#$80,byspeed_m
	move.b	#word*4,r_no1_ms(a0)
	bra	end

table:
	dc.w	$238,$230,$240,$25f

bboss8cannonshoot:
	bsr	speedset_m
	move.w	btimer_ms,d0
	tst.w	byspeed_m
	bmi.s	?skip
	cmp.w	byposi_m,d0
	bcs.s	?fire
	bra	end
 ?skip:
	cmp.w	byposi_m,d0
	bcs.s	end
 ?fire:
	move.w	#0,byspeed_m
	move.b	#8,bflag2(a0)			; cannon laser out patern fixed ( 8 times )
	move.b	#6,patno_ms(a0)
	jsr	actwkchk	;@@@	bsr	actwkchk
	bne	end
	move.b	#bboss8_act,(a1)
	move.b	#word*4,r_no0_ms(a1)
	move.l	a0,actwkadr(a1)
	move.b	#$ea,d0
	jsr	soundset	;@@@	bsr	soundset
	move.b	#word*2,r_no1_ms(a0)
	move.w	#40,btimer_ms
	move.w	#-$80,byspeed_m
	bra	end

bboss8cannonsink:
	subq.b	#1,bflag2(a0)
	bne.s	?skip
	move.b	#5,patno_ms(a0)			; restore cannon normal pattern ( for cannonshoot routine)
?skip:
	bsr	speedset_m
	cmp.w	#FINALSINK,byposi_m
	bcs.s	end
	move.w	#FINALSINK,byposi_m
	move.w	#0,byspeed_m			
	move.b	#word*0,r_no1_ms(a0)		
	move.b	#word*1,r_no0_ms(a0)		
	rts
end	
	bsr	chkflip
	bsr	cannonmove
	jmp	actionsub	;@@@	bra	actionsub


findspeed:
	move.w	btimer_ms,d0
	sub.w	byposi_m,d0
	bpl.s	?down
	move.w	#-$80,byspeed_m
	rts
?down
	move.w	#$80,byspeed_m
	rts
chkflip:
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	blt.s	?left
	sub.w	#8,d0
	blt.s	?out
	bset	#af_lrrev,actflg(a0)
?out:
	rts
?left:
	add.w	#8,d0
	bgt.s	?out
	bclr	#af_lrrev,actflg(a0)
	rts

********************************************************************************

cannonmove:
	move.w	bxposi_m,d5
	move.w	byposi_m,d6
	move.b	boss_direc(a0),d3
	move.b	d3,d0
	bsr	?sub
	move.w	d1,xposi(a0)
	move.w	d0,yposi(a0)
	add.b	#2,boss_direc(a0)

	moveq	#8-1,d2
	moveq	#0,d4
?loop
	add.w	#15,d6			; next ball y point offset
	sub.b	#16,d3
	bsr	?sub
	move.w	d1,sprpositbl(a0,d4)
	move.w	d0,sprpositbl+2(a0,d4)
	addq	#6,d4
	dbra	d2,?loop
	rts
?sub	
	move.b	d3,d0
	jsr	sinset	;@@@	bsr	sinset
	asr.w	#4,d1
	add.w	d5,d1
	asr.w	#6,d0
	add.w	d6,d0
	rts


********************************************************************************
********************************************************************************

bboss8snake:
	moveq	#0,d0
	move.b	r_no1_ms(a0),d0
	move.w	bboss8snake_tbl(pc,d0.w),d1
	jmp	bboss8snake_tbl(pc,d1.w)

bboss8snake_tbl:	;r_no1_ms
	dc.w	bboss8snakeinit-bboss8snake_tbl		;bboss8init	
	dc.w	bboss8snakemove1-bboss8snake_tbl	;bboss8init	

bboss8snakeinit:
	clr.w	colorwk+$11*2			;color init
	move.w	#$28c0,bxposi_m
	bclr	#af_lrrev,actflg(a0)
	move.w	playerwk+xposi,d1
	cmp.w	#$293a,d1
	bcs.s	?right
	move.w	#$29c0,bxposi_m
	bset	#af_lrrev,actflg(a0)
   ?right:
	move.w	#$2a0,byposi_m
	move.b	#2,patno_ms(a0)
	move.b	#$80+10,colino(a0)
	addq.b	#word,r_no1_ms(a0)
	move.b	#$100/2,sprhsize_ms(a0)		; size set
	clr.b	boss_direc(a0)
	moveq	#8-1,d0
	moveq	#7,d1
	moveq	#0,d2
?loop:
	move.b	d1,sprpositbl+5(a0,d2.w)
	addq	#6,d2
	dbra	d0,?loop
	move.b	#8,manysprcnt(a0)
	move.b	#2,bossstate
	rts

bboss8snakemove1:
	bsr	getnewposi
	cmp.b	#$fe,boss_direc(a0)
	bcs.s	?cnt
	move.b	#word*0,r_no1_ms(a0)
	move.b	#word*2,r_no0_ms(a0)
	rts
?cnt
	bsr	changeangle
	jmp	actionsub	;@@@	bra	actionsub

getnewposi:
	move.b	boss_direc(a0),d0
	add.b	#$40,d0
	move.b	d0,d3
	bsr	?sub
	move.w	d1,xposi(a0)
	move.w	d0,yposi(a0)
	add.b	#1,boss_direc(a0)
	moveq	#8-1,d2
	moveq	#0,d4
?loop
	sub.b	#6,d3
	bsr	?sub
	move.w	d1,sprpositbl(a0,d4)		
	move.w	d0,sprpositbl+2(a0,d4)
	addq	#6,d4
	dbra	d2,?loop
	rts
?sub
	move.b	d3,d0
	jsr	sinset	;@@@	bsr	sinset
	muls	#$68,d1
	asr.l	#8,d1
	btst	#af_lrrev,actflg(a0)
	bne.s	?skip1
	neg.w	d1
?skip1
	add.w	bxposi_m,d1
	muls	#$68,d0
	asr.l	#8,d0
	add.w	byposi_m,d0
	rts

changeangle:
	move.b	boss_direc(a0),d0
	moveq	#21,d1
	cmpi.b	#82,d0
	bcs.s	?ret
	moveq	#3,d1
	cmp.b	#107,d0
	bcs.s	?ret
	moveq	#2,d1
	cmp.b	#146,d0
	bcs.s	?ret
	moveq	#4,d1
 ?ret:
	move.b	d1,patno_ms(a0)
	rts
********************************************************************************
********************************************************************************
firetimer	equ	$32
firecounter	equ	$36

bboss8laser:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	lasertable(pc,d0.w),d0
	jmp	lasertable(pc,d0.w)

lasertable:
	dc.w	laserinit-lasertable
	dc.w	lasermove-lasertable
	dc.w	laserfire1-lasertable
	dc.w	laserfire2-lasertable

laserinit:
	addq.b	#word,r_no1(a0)
	move.l	#bboss8pat,patbase(a0)		
	move.w	#$038c,sproffset(a0)	
	or.b	#af_scra,actflg(a0)	
	move.b	#4,sprpri(a0)
	move.l	actwkadr(a0),a1
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	move.b	#12,patno(a0)
	move.w	#-32,d0
	move.w	#-$400,xspeed(a0)
	btst	#af_lrrev,actflg(a1)
	beq.s	?add
	neg.w	d0
	neg.w	xspeed(a0)
?add	add.w	d0,xposi(a0)
	move.b	#$80+47,colino(a0)
	rts
lasermove:
	bsr	flamecheck
	jsr	speedset2	;@@@	bsr	speedset2
	cmp.w	#$2870,xposi(a0)
	bcs.w	frameout_	;@@@	bcs.w	frameout
	cmp.w	#$2a10,xposi(a0)
	bcc.w	frameout_	;@@@	bcc.w	frameout
	jmp	actionsub	;@@@	bra	actionsub

flamecheck:
	cmp.w	#$250,yposi(a0)
	bcs.s	?out
	tst.w	xspeed(a0)
	bmi	flipflamecheck	
	move.w	xposi(a0),d0
	cmp.w	#$2980,d0
	bcc.s	?out
	cmp.w	#$297c,d0	
	bcs	?out
	move.w	#$2988,d1
	bra.s	makeflame
?out
	rts
flipflamecheck:
	move.w	xposi(a0),d0
	cmp.w	#$2900,d0
	bcs.s	?out
	cmp.w	#$2904,d0
	bcc.s	?out
	move.w	#$28f8,d1
	bra.s	makeflame
?out
	rts
makeflame
	jsr	actwkchk	;@@@	bsr	actwkchk
	bne.s	?out

	move.b	#bboss8_act,(a1)
	move.b	#word*4,r_no0_ms(a1)
	move.b	#word*2,r_no1(a1)

	move.b	#$80+11,colino(a1)
	move.b	#2,mstno(a1)
	move.b	#13,patno(a1)
	move.w	#0,yspeed(a1)
	move.l	#bboss8pat,patbase(a1)		
	move.w	#$038c,sproffset(a1)	
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	or.b	#af_scra,actflg(a1)	
	move.b	#2,sprpri(a1)
	move.w	#6-1,firetimer(a1)
	move.b	#8-1,firecounter(a1)
	move.w	xspeed(a0),xspeed(a1)
	move.w	d1,xposi(a1)
	move.w	#$250,yposi(a1)
	move.b	#$eb,d0
	jsr	soundset	;@@@	bsr	soundset
?out
	rts	



laserfire1:
	subq.w	#1,firetimer(a0)
	bpl.b	?jump2
	move.w	#200-1,firetimer(a0)
	subq.b	#1,firecounter(a0)
	bmi.b	?jump2
	jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.b	?worknai		;z=0:ok	z=1:no
	moveq	#0,d0
	move.w	#$40/4-1,d1
?loop:
	move.l	(a0,d0.w),(a1,d0.w)
	addq.w	#4,d0
	dbra	d1,?loop
	move.w	#6-1,firetimer(a1)
	move.w	#$0200,mstno(a1)
	move.w	#$10,d0
	tst.w	xspeed(a1)
	bpl.b	?jump
	neg.w	d0
?jump:
	add.w	d0,xposi(a1)
	move.b	#$eb,d0
	jsr	soundset	;@@@	bsr	soundset
?worknai:
?jump2:
	lea	bboss8chg,a1
	jsr	patchg	;@@@	bsr.w	patchg
	jmp	frameoutchk	;@@@	bra.w	frameoutchk


laserfire2:
	bra	frameout_	;@@@	bra	frameout

********************************************************************************
********************************************************************************
bboss8chg:
	dc.w	bboss8chg1-bboss8chg		; head looking
	dc.w	bboss8chg2-bboss8chg		; ship
	dc.w	bboss8chg3-bboss8chg		; fire
	dc.w	bboss8chg4-bboss8chg		; head hurt
	dc.w	bboss8chg5-bboss8chg		; head die
	dc.w	bboss8chg6-bboss8chg		; head fixd
 ; head looking
bboss8chg1:
	dc.b	10-1
	dc.b	8,8,8,8,9,9,9,9
	dc.b	8,8,8,8,9,9,9,9
	dc.b	8,8,8,8,9,9,9,9,-1
 ; ship
bboss8chg2:
	dc.b	16-1
	dc.b	1,-1
 ; laser fire
bboss8chg3:
	dc.b	2-1
	dc.b	13,17,14,18,15,19,16,20
	dc.b	20,16,19,15,18,14,17,13,-6
 ; head hurt
bboss8chg4:
	dc.b	16-1
	dc.b	10,-1
 ; head die
bboss8chg5:
	dc.b	16-1
	dc.b	11,-1
 ; head fixd
bboss8chg6:
	dc.b	16-1
	dc.b	8,-1
;;;	even


********************************************************************************
bboss8pat:
	dc.w	0
	dc.w	bboss8pat1-bboss8pat		; ship
	dc.w	bboss8pat2-bboss8pat		; blade 1
	dc.w	bboss8pat3-bboss8pat		; blade 2
	dc.w	bboss8pat4-bboss8pat		; blade 3
	dc.w	bboss8pat5-bboss8pat		; cannon 1
	dc.w	bboss8pat6-bboss8pat		; cannon 2
	dc.w	bboss8pat7-bboss8pat		; ball arm
	dc.w	bboss8pat8-bboss8pat		; Heads
	dc.w	bboss8pat9-bboss8pat		; Heads
	dc.w	bboss8pat10-bboss8pat		; Heads
	dc.w	bboss8pat11-bboss8pat		; Heads
	dc.w	bboss8pat12-bboss8pat		; Laser
	dc.w	bboss8pat13-bboss8pat		; Fire
	dc.w	bboss8pat14-bboss8pat		; Fire
	dc.w	bboss8pat15-bboss8pat		; Fire
	dc.w	bboss8pat16-bboss8pat		; Fire
	dc.w	bboss8pat13-bboss8pat		; Fire
	dc.w	bboss8pat14-bboss8pat		; Fire
	dc.w	bboss8pat15-bboss8pat		; Fire
	dc.w	bboss8pat16-bboss8pat		; Fire
	dc.w	bboss8pat21-bboss8pat		; blade 4
 ; Ship
bboss8pat1:
	dc.b	$00,$07
	spno	$e0,$0d,$2001,$00
	spno	$e8,$00,$2000,$f8
	spno	$f0,$0d,$2009,$e8
	spno	$f0,$0d,$2011,$08
	spno	$00,$0f,$2019,$d0
	spno	$00,$0f,$2029,$f0
	spno	$00,$0f,$2039,$10

 ; Blades
bboss8pat2:
	dc.b	$00,$02
	spno	$f8,$0d,$2049,-34		; blade1
	spno	$f8,$05,$2079,$f8		; arm
bboss8pat3:
	dc.b	$00,$03
	spno	-30,$09,$2051,-30		; blade 2
	spno	-14,$09,$2057,-22
	spno	$f8,$05,$2079,$f8		; arm
bboss8pat4:
	dc.b	$00,$03
	spno	6,$06,$2063,-30			; blade 3
	spno	-2,$06,$205d,-14
	spno	$f8,$05,$2079,$f8		; arm
bboss8pat21:
	dc.b	$00,$02
	spno	-34,$07,$20ad,-8		; blade 4
	spno	-8,$05,$2079,$f8		; arm
 ; Cannons
bboss8pat5:
	dc.b	$00,$02
	spno	$f8,$0d,$2069,$e0		; cannon 1
	spno	$f8,$05,$2079,$f8		; arm
bboss8pat6:	
	dc.b	$00,$02
	spno	$f8,$0d,$2071,$e0		; cannon 2
	spno	$f8,$05,$2079,$f8		; arm
 ; Ball Arm
bboss8pat7:
	dc.b	$00,$01
	spno	$f8,$05,$2079,$f8
 ; Heads
bboss8pat8:
	dc.b	$00,$01
	spno	$f0,$09,$007d,$f4
bboss8pat9:
	dc.b	$00,$01
	spno	$f0,$09,$0083,$f4
bboss8pat10:
	dc.b	$00,$01
	spno	$f0,$09,$0089,$f4
bboss8pat11:
	dc.b	$00,$01
	spno	$f0,$09,$008f,$f4
 ; Laser
bboss8pat12:
	dc.b	$00,$01
	spno	$fc,$0c,$20a9,$f0
 ; Fire
bboss8pat13:
	dc.b	$00,$01
	spno	$08,$04,$2095,$f8
bboss8pat14:
	dc.b	$00,$01
	spno	$00,$05,$2097,$f8
bboss8pat15:
	dc.b	$00,$01
	spno	$f8,$06,$209b,$f8
bboss8pat16:
	dc.b	$00,$01
	spno	$f0,$07,$20a1,$f8

 IFNZ 0

;
;	Map table
;
boss0asp00:
; BODY             Hsize 096 Vsize 064
	dc.b	$00,$07

	spno	$e0,$0d,$0000,$00
	spno	$e8,$00,$0008,$f8
	spno	$f0,$0d,$0009,$e8
	spno	$f0,$0d,$0011,$08
	spno	$00,$0f,$0019,$d0
	spno	$00,$0f,$0029,$f0
	spno	$00,$0f,$0039,$10

boss0asp01:
; BLADE1           Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0049,$f0

boss0asp02:
; BLADE2           Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f0,$09,$0051,$f0
	spno	$00,$09,$0057,$f8

boss0asp03:
; BLADE3           Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$f8,$06,$005d,$f0
	spno	$f0,$06,$0063,$00

boss0asp04:
; CANON1           Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0069,$f0

boss0asp05:
; CANON2           Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0071,$f0

boss0asp06:
; ARM              Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0079,$f8

boss0asp07:
; H1               Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8,$09,$007d,$f4

boss0asp08:
; H2               Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8,$09,$0083,$f4

boss0asp09:
; H3               Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8,$09,$0089,$f4

boss0asp10:
; H4               Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8,$09,$008f,$f4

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

boss0asp15:
; LAZER            Hsize 032 Vsize 008
	dc.b	$00,$01

	spno	$fc,$0c,$00a9,$f0



 ENDIF
