;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	bboss6

	xref	actionsub,bosspatchg,speedset_m,actwkchk2,patchg
	xref	frameout,actwkchk,random,speedset,frameoutchk
	xref	bossbomb,soundset,sinset,scoreup
	xref	emycol_d,emycol_l
	xref	divdevset,bgmrestart,animalcgset

RIGHTLIMITX	equ	$2b20
CAGEPAT		equ	64

********************************************************************************
********************************************************************************

  ****     **     ****   ****** **   **   ***   
 **  **   ****   **  **    **   ***  **  ** **  
**        ****   ***       **   **** ** **   ** 
**       **  **   ***      **   ** **** **   ** 
**       ******     ***    **   **  *** **   ** 
 **  ** **    ** **  **    **   **   **  ** **  
  ****  **    **  ****   ****** **   **   ***   
                                                
********************************************************************************
********************************************************************************
boss1_flag	equ	$14		;1
boss_direc	equ	$1a		;1
r_no1_ms	equ	$26		;1
bflag2		equ	$2c		;1
colicnt_ms	equ	$32		;1
variable1	equ	$38		;1
variable2	equ	$3e		;1
waitbomb	equ	$3f		;1
bombcnt		equ	$2d		l1
yposi1		equ	$3a		;4
yposi2		equ	$34		;4
yspeed1		equ	$2e		;2
yspeed2		equ	$30		;2

bboss6:
	moveq	#0,d0
	move.b	r_no0_ms(a0),d0
	move.w	bboss6_move_tbl(pc,d0.w),d1
	jmp	bboss6_move_tbl(pc,d1.w)

bboss6_move_tbl:	;r_no0
	dc.w	bboss6init-bboss6_move_tbl	;bboss6init	
	dc.w	bboss6move-bboss6_move_tbl
	dc.w	bboss6ball-bboss6_move_tbl	;hurting ball

bboss6init:
	move.l	#bboss6pat,patbase(a0)		
	move.w	#$03a7,sproffset(a0)	
	or.b	#af_scra,actflg(a0)	
	move.b	#3,sprpri(a0)		
	move.w	#$2a46,xposi(a0)
	move.w	#UPLIMIT,yposi(a0)
	move.b	#0,patno_ms(a0)			; nothing
	move.b	#$40/2,sprhsize_ms(a0)	
	move.b	#$100/2,sprvsize_ms(a0)	
	addq.b	#word,r_no0_ms(a0)
	move.b	#word*0,r_no1_ms(a0)
	bset	#af_manyspr,actflg(a0)
	move.b	#4,manysprcnt(a0)
	move.b	#$0f,colino(a0)
	move.b	#8,colicnt_ms(a0)
	move.w	xposi(a0),bxposi_m
	move.w	yposi(a0),byposi_m
	move.w	xposi(a0),sprpositbl(a0)	;xposi	sprite1		front claw
	move.w	yposi(a0),sprpositbl+2(a0)	;yposi	sprite1
	move.b	#5,sprpositbl+5(a0)		;patno  sprite1

	move.w	xposi(a0),sprpositbl+6(a0)	;xposi	sprite2		ship
	move.w	yposi(a0),sprpositbl+8(a0)	;yposi	sprite2
	move.b	#1,sprpositbl+11(a0)		;patno  sprite2

	move.w	xposi(a0),sprpositbl+12(a0)	;xposi	sprite3		the heads
	move.w	yposi(a0),sprpositbl+14(a0)	;yposi	sprite3
	move.b	#6,sprpositbl+17(a0)		;patno  sprite3

	move.w	xposi(a0),sprpositbl+18(a0)	;xposi	sprite4		back claw
	move.w	yposi(a0),sprpositbl+20(a0)	;yposi	sprite4
	move.b	#2,sprpositbl+23(a0)		;patno  sprite4

	move.b	#0,variable1(a0)		; going left
	move.w	#$0,byspeed_m
	move.w	#-$0180,bxspeed_m
	move.b	#0,bombcnt(a0)
	move.w	#1,btimer_ms
	bsr	setupanim
	rts

********************************************************************************

setupanim:
	lea	bossanimbuffer,a2
	move.b	#$08,(a2)+		; lastmstno = 0, msnto = 8	nothing
	move.b	#$00,(a2)+		; counter = 0, timer = 0
	move.b	#$01,(a2)+		; lastmstno = 1, msnto = 1	front claw
	move.b	#$00,(a2)+		; counter = 0, timer = 0
	move.b	#$10,(a2)+		; lastmstno = 1, msnto = 0	ship
	move.b	#$00,(a2)+		; counter = 0, timer = 0
	move.b	#$03,(a2)+		; lastmstno = 0, msnto = 3	heads
	move.b	#$00,(a2)+		; counter = 0, timer = 0
	move.b	#$02,(a2)+		; lastmstno = 0, msnto = 2	back claw
	move.b	#$00,(a2)+		; counter = 0, timer = 0
	
	rts


********************************************************************************

bboss6move:
	tst.b	bossstate
	beq.s	?skip
	move.b	systemtimer+3,d0
	andi.b	#31,d0
	bne.s	?skip
	move.b	#$d0,d0
	jsr	soundset	;@@@	bsr	soundset
?skip
	moveq	#0,d0
	move.b	r_no1_ms(a0),d0
	move.w	bboss6move_tbl(pc,d0.w),d1
	jmp	bboss6move_tbl(pc,d1.w)

bboss6move_tbl:	;r_no1_ms
	dc.w	bboss6setmove-bboss6move_tbl
	dc.w	bboss6ballatk-bboss6move_tbl
	dc.w	bboss6sparkatk-bboss6move_tbl
	dc.w	bboss6die-bboss6move_tbl
	dc.w	bboss6drop-bboss6move_tbl
	dc.w	bboss6runaway-bboss6move_tbl


********************************************************************************

RIGHTLIMIT	equ	$29c0
UPLIMIT		equ	$654	
LEFTLIMIT	equ	$28c0
DOWNLIMIT	equ	$680

bboss6setmove:
	moveq	#0,d0
	move.b	variable1(a0),d0
	move.w	limitchk(pc,d0.w),d0
	jmp	limitchk(pc,d0.w)
	
limitchk:
	dc.w	leftchk-limitchk
	dc.w	rightchk-limitchk

leftchk:
	cmp.w	#LEFTLIMIT,bxposi_m
	bgt.s	?out
	move.w	#LEFTLIMIT,bxposi_m
	move.w	#0,byspeed_m
	move.w	#$0180,bxspeed_m
	move.b	#word*1,variable1(a0)		; right
	bset	#af_lrrev,actflg(a0)
	move.b	#0,bombcnt(a0)
?out
	bra	bboss6same
rightchk:
	cmp.w	#RIGHTLIMIT,bxposi_m
	blt.s	?out
	move.w	#RIGHTLIMIT,bxposi_m
	move.w	#0,byspeed_m
	move.w	#-$0180,bxspeed_m
	move.b	#word*0,variable1(a0)		; left
	bclr	#af_lrrev,actflg(a0)
	move.b	#0,bombcnt(a0)
?out
bboss6same:
	bsr	speedset_m
	tst.b	waitbomb(a0)
	beq.s	?enter
	subq.b	#1,waitbomb(a0)
	bra	?skip
?enter
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	add.w	#8*2,d0
	cmpi.w	#8*4,d0
	bcc.s	?skip
	cmpi.w	#$6b0,playerwk+yposi
	bcs.s	?sparkdown
	cmpi.b	#3,bombcnt(a0)
	bcc.s	?skip
	addq.b	#1,bombcnt(a0)
	addq.b	#word*1,r_no1_ms(a0)		; ball attack
	move.b	#$08,bossanimbuffer+0		; spark
	move.b	#$00,bossanimbuffer+3		; front claw
	move.b	#$00,bossanimbuffer+9		; back 	claw
	move.b	#0,bossstate
	bsr	makeball
	move.w	#80,btimer_ms			; wait this long to drop ball
	bra	bboss6orbit
?sparkdown
	cmpi.w	#$67c,playerwk+yposi
	bcs.s	?skip
	move.b	#15,patno_ms(a0)
	move.b	#2,bossstate
	move.b	#$20,bossanimbuffer+3		; front claw
	move.b	#$20,bossanimbuffer+9		; back 	claw
	move.b	#$09,bossanimbuffer+0		; spark
	addq.b	#word*2,r_no1_ms(a0)		; ball attack
	move.w	#0,bxspeed_m
	move.w	#$0180,byspeed_m
	move.b	#0,variable2(a0)
	bra	bboss6orbit
?skip
	
	bra	bboss6spark


bboss6spark:
	add.w	#1,btimer_ms
	move.w	btimer_ms,d0
	andi.w	#$3f,d0
	bne	bboss6orbit
	btst.b	#6,btimer_ms+1
	beq.s	?zero
?wide
 *** Change the claws to wide and light to long and laugh
	move.b	#15,patno_ms(a0)
	move.b	#2,bossstate
	move.b	#$20,bossanimbuffer+3		; front claw
	move.b	#$20,bossanimbuffer+9		; back 	claw
	move.b	#$09,bossanimbuffer+0		; spark
	bra	bboss6orbit
?zero	
 *** Change the claws to narrow and light to short
	move.b	#12,patno_ms(a0)
	move.b	#1,bossstate
	move.b	#$00,bossanimbuffer+3		; front claw
	move.b	#$00,bossanimbuffer+9		; back 	claw
	move.b	#$04,bossanimbuffer+0		; spark
	bra	bboss6orbit

bboss6ballatk:
	move.b	#0,bossstate
	sub.w	#1,btimer_ms
	bne.s	?next
	move.b	#$20,bossanimbuffer+3		; front claw
	move.b	#$20,bossanimbuffer+9		; back 	claw
	bra	bboss6orbit
?next
	cmp.w	#-20,btimer_ms
	bgt.w	bboss6orbit
	move.b	#$00,bossanimbuffer+3		; front claw
	move.b	#$00,bossanimbuffer+9		; back 	claw
	move.b	#word*0,r_no1_ms(a0)
	move.w	#-1,btimer_ms
	move.b	#$40,waitbomb(a0)
	bra	bboss6orbit

actwkadr	equ	$34		;4:

makeball:
	jsr	actwkchk	;@@@	bsr	actwkchk
	bne.s	?done
	move.b	#bboss6_act,(a1)
	move.b	#word*2,r_no0_ms(a1)
	move.l	a0,actwkadr(a1)
?done
	rts

bboss6orbit:
	bsr	boss_ysub
	bsr	fixobjects
	bsr	bboss6hitchk
	lea	bboss6chg,a1
	bsr	bosspatchg
actionsub_:	jmp	actionsub	;@@@	bra	actionsub


bboss6sparkatk:
	bsr	speedset_m
	tst.b	variable2(a0)
	bne.s	?skip
	cmpi.w	#DOWNLIMIT,yposi(a0)			
	bcs	bboss6orbit
	move.w	#0,bxspeed_m
	move.w	#-$0180,byspeed_m
	move.b	#-1,variable2(a0)
	move.b	#1,bossstate
	move.b	#$00,bossanimbuffer+3		; front claw
	move.b	#$00,bossanimbuffer+9		; back 	claw
	move.b	#$04,bossanimbuffer+0		; spark
	bra	bboss6orbit
?skip
	cmpi.w	#UPLIMIT,yposi(a0)			
	bcc	bboss6orbit
	move.b	#word*0,r_no1_ms(a0)
	move.w	#0,byspeed_m
	move.w	#-$0180,bxspeed_m
	btst.b	#af_lrrev,actflg(a0)
	beq.s	?skip2
	move.w	#$0180,bxspeed_m
	move.b	#12,patno_ms(a0)
?skip2
	bra	bboss6orbit

bboss6hitchk:
	cmp.b	#47,boss1_flag(a0)
	bne.s	?done
	lea	bossanimbuffer,a1
	and.b	#$f0,6(a1)			; change mstno to $06 of heads
	or.b	#$06,6(a1)			;            
	rts
?done	
	cmpi.b	#word*2,playerwk+r_no0	; sonic damage ?
	beq.s	?yesdamage
	cmpi.b	#word*2,playerwk2+r_no0	; fox damage ?
	bne.s	?skip
?yesdamage
	lea	bossanimbuffer,a1
	move.b	6(a1),d0
	andi.b	#$0f,d0
	cmpi.b	#6,d0
	beq.s	?skip
	and.b	#$f0,6(a1)			; change mstno to $05 of heads
	or.b	#$05,6(a1)			;            
?skip
	rts

	

********************************************************************************

boss_ysub:	;
	move.b	boss_direc(a0),d0	
	jsr	sinset			
	asr.w	#6,d0			
	add.w	byposi_m,d0		
	move.w	d0,yposi(a0)		
	move.w	bxposi_m,xposi(a0)	
	addq.b	#2,boss_direc(a0)	
bosschkhit:	;
	cmpi.b	#word*3,r_no1_ms(a0)	
	bcc.b	?jump2
	tst.b	colicnt_ms(a0)
	beq.s	?die
	tst.b	colino(a0)		
	bne.b	?jump2
	tst.b	boss1_flag(a0)		
	bne.b	?jump

	move.b	#48,boss1_flag(a0)	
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
	move.b	#$0f,colino(a0)		
?jump2:
	rts
?die:		
	moveq	#1000/10,d0
	jsr	scoreup	;@@@	bsr.w	scoreup
	move.w	#60*3-1,btimer_ms	
	move.b	#word*3,r_no1_ms(a0)	
	moveq	#CAGEPAT,d0		; cage pattern
	jsr	divdevset	;@@@	bsr	divdevset		; unpack cage charactor
	rts
********************************************************************************

********************************************************************************

bboss6die:
	st	bflag2(a0)
	subq.w	#1,btimer_ms
	bmi.s	?jump
	move.b	#0,bossstate
	move.b	#0,patno_ms(a0)			; nothing
	move.b	#11,sprpositbl+17(a0)		;patno of dead head
	bsr	bossbomb	
	bra.s	?done
?jump
	bset.b	#af_lrrev,actflg(a0)	
	clr.w	bxspeed_m		
	clr.w	byspeed_m		
	addq.b	#word,r_no1_ms(a0)		
	lea	bossanimbuffer,a1
	and.b	#$f0,6(a1)			; change mstno to $03 of heads
	or.b	#$03,6(a1)			;            
	move.b	#$08,0(a1)			; spark
	move.b	#$dd,mapwka+$54+$c*256
	move.b	#1,efectmoveflag
	move.w	#-18,btimer_ms			; 38
?done
	move.w	byposi_m,yposi(a0)
	move.w	bxposi_m,xposi(a0)
	bsr	fixobjects
	jmp	actionsub	;@@@	bra	actionsub

bboss6drop:
		addq.w	#01,btimer_ms
		beq.s	?turn		
		bpl.s	?rise_up	
?falling:
		addi.w	#$18,byspeed_m	
		bra.s	?exit
?turn:
		clr.w	byspeed_m
		bra.s	?exit
?rise_up:
		cmpi.w	#24,btimer_ms	
		bcs.s	?go_up	
		beq.s	?fire	
		cmpi.w	#32,btimer_ms
		bcs.s	?exit
		addq.b	#word,r_no1_ms(a0)		
		bra.s	?exit
?go_up:
		subi.w	#$08,byspeed_m		
		bra.s	?exit
?fire:
		clr.w	byspeed_m		
		jsr	bgmrestart	;@@@		bsr	bgmrestart
		jsr	animalcgset	;@@@		bsr	animalcgset
?exit:
		bsr.w	speedset_m		
		bsr	boss_ysub

	move.w	byposi_m,yposi(a0)
	move.w	bxposi_m,xposi(a0)
	bsr	fixobjects
	jmp	actionsub	;@@@	bra	actionsub


bboss6runaway:	
	move.w	#$400,bxspeed_m	
	move.w	#-$040,byspeed_m	
	cmpi.w	#RIGHTLIMITX,scralim_right	**
	beq.b	?jump
	addq.w	#2,scralim_right	
	bra.b	?jump2
?jump:
	tst.b	actflg(a0)		
	bpl.b	?frameout
?jump2:
	bsr.w	speedset_m		
	bsr	boss_ysub
	move.w	byposi_m,yposi(a0)
	move.w	bxposi_m,xposi(a0)
	bsr	fixobjects
	lea	bboss6chg,a1
	bsr	bosspatchg
	jmp	actionsub	;@@@	bra	actionsub
?frameout:
frameout_:	jmp	frameout	;@@@





********************************************************************************
fixobjects:
	move.w	xposi(a0),d0
	move.w	yposi(a0),d1
	move.w	d0,sprpositbl+6(a0)		; 
	move.w	d1,sprpositbl+8(a0)
	move.w	d0,sprpositbl+12(a0)		; 
	move.w	d1,sprpositbl+14(a0)

	tst.b	bflag2(a0)
	bne.s	?flyaway
	move.w	d0,sprpositbl+18(a0)		; back drill
	move.w	d1,sprpositbl+20(a0)
	move.w	d0,sprpositbl(a0)		; front drill
	move.w	d1,sprpositbl+2(a0)

	move.w	d1,yposi1(a0)
	move.w	d1,yposi2(a0)
	rts
?flyaway
	cmp.w	#60*2,btimer_ms
	bgt.s	?done
	sub.w	#1,sprpositbl+18(a0)		; the back drills x
	move.l	yposi1(a0),d0
	move.w	yspeed1(a0),d1
	addi.w	#$0038,yspeed1(a0)
	ext.l	d1
	asl.l	#8,d1
	add.l	d1,d0
	move.l	d0,yposi1(a0)
	move.w	yposi1(a0),sprpositbl+20(a0)	; the back drills y
	cmp.w	#$6f0,sprpositbl+20(a0)
	blt.s	?next
	move.w	#0,yspeed1(a0)
?next
	cmp.w	#60,btimer_ms
	bgt.s	?done		
	add.w	#1,sprpositbl(a0)		; the front drills x
	move.l	yposi2(a0),d0
	move.w	yspeed2(a0),d1
	addi.w	#$0038,yspeed2(a0)
	ext.l	d1
	asl.l	#8,d1
	add.l	d1,d0
	move.l	d0,yposi2(a0)
	move.w	yposi2(a0),sprpositbl+2(a0)	; the front drills y
	cmp.w	#$6f0,sprpositbl+2(a0)
	blt.s	?done
	move.w	#0,yspeed2(a0)
?done	
	rts

********************************************************************************
********************************************************************************
var1	equ	$28	;2
bboss6ball:
	move.l	actwkadr(a0),a1
	cmpi.b	#word*3,r_no1_ms(a1)
	bcc	frameout_	;@@@	bcc	frameout
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	bboss6ball_tbl(pc,d0.w),d1
	jmp	bboss6ball_tbl(pc,d1.w)

bboss6ball_tbl:	;r_no1
	dc.w	bboss6ballinit-bboss6ball_tbl
	dc.w	bboss6ballfall-bboss6ball_tbl
	dc.w	bboss6ballland-bboss6ball_tbl
	dc.w	bboss6ballexplode-bboss6ball_tbl

bboss6ballinit:
	move.l	#bboss6pat,patbase(a0)		
	move.w	#$03a7,sproffset(a0)	
	or.b	#af_scra,actflg(a0)	
	move.b	#7,sprpri(a0)		
	addq.b	#word,r_no1(a0)
	move.l	actwkadr(a0),a1
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	add.w	#$30,yposi(a0)
	move.b	#08,sprvs(a0)
	move.b	#08,sprhs(a0)
	move.b	#18,patno(a0)
	move.b	#$80+24,colino(a0)
	rts

bboss6ballfall:
	move.l	actwkadr(a0),a1
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	move.w	var1(a0),d0
	add.w	d0,yposi(a0)
	add.w	#1,d0
	cmp.w	#$2e,d0
	blt.s	?cnt
	move.w	#$2e,d0
?cnt	
	move.w	d0,var1(a0)
	tst.w	btimer_ms
	bne	actionsub_	;@@@	bne	actionsub
	addq.b	#word,r_no1(a0)
	move.w	#0,xspeed(a0)
	move.w	#0,yspeed(a0)
	jmp	actionsub	;@@@	bra	actionsub

bboss6ballland:
	bsr.w	speedset_ball
	jsr	emycol_d
	tst.w	d1
	bpl	actionsub_	;@@@	bpl	actionsub
	add.w	d1,yposi(a0)
	bsr	makeexplosion
	jmp	actionsub	;@@@	bra	actionsub


speedset_ball:
	moveq	#0,d2
	move.w	xposi(a0),d2
	swap	d2
	moveq	#0,d3
	move.w	yposi(a0),d3
	swap	d3
	move.w	xspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d2
	move.w	yspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d3
	addi.w	#$0038,yspeed(a0)
	swap	d2
	move.w	d2,xposi(a0)
	swap	d3
	move.w	d3,yposi(a0)
	rts


makeexplosion:
	move.b	#$c4,d0
	jsr	soundset	;@@@	bsr	soundset
	move.w	#$03a7,sproffset(a0)	
	move.b	#7,mstno(a0)
	move.w	#-$300,yspeed(a0)
	move.w	#-$100,xspeed(a0)
	move.b	#word*2,r_no0_ms(a0)
	move.b	#word*3,r_no1(a0)
	move.b	#$80+24,colino(a0)
	
	jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.s	?out
	moveq	#0,d0
	move.w	#$40/4-1,d1
?loop:
	move.l	(a0,d0.w),(a1,d0.w)
	addq.w	#4,d0
	dbra	d1,?loop
	neg.w	xspeed(a1)
?out
	rts

bboss6ballexplode:
	bsr	speedset_ball
	lea	bboss6chg,a1
	jsr	patchg	;@@@	bsr	patchg
	cmp.w	#$705,yposi(a0)
	bcs.w	actionsub_	;@@@	bcs.w	actionsub
	jmp	frameout_	;@@@	bra.w	frameout


********************************************************************************
********************************************************************************

bboss6chg:
	dc.w	bboss6chg00-bboss6chg	; ship
	dc.w	bboss6chg01-bboss6chg	; right claw
	dc.w	bboss6chg02-bboss6chg	; left claw
	dc.w	bboss6chg03-bboss6chg	; head in the wind
	dc.w	bboss6chg04-bboss6chg	; lightining
	dc.w	bboss6chg05-bboss6chg	; laugh
	dc.w	bboss6chg06-bboss6chg	; hurt
	dc.w	bboss6chg07-bboss6chg	; explosn
	dc.w	bboss6chg08-bboss6chg	; nothing
	dc.w	bboss6chg09-bboss6chg	; wide

 ; ship
bboss6chg00:			
	dc.b	16-1
	dc.b	1,-1	
 ; right claw
bboss6chg01:			
	dc.b	16-1
	dc.b	4,-1,5,-4,2
 ; left claw
bboss6chg02:			
	dc.b	16-1
	dc.b	2,-1,3,-4,2
 ; head in the wind
bboss6chg03:
	dc.b	8-1
	dc.b	6,7,-1
 ;small lightining
bboss6chg04:
	dc.b	2-1
	dc.b	12,13,14,-1
 ; Head laughing
bboss6chg05:
	dc.b	8-1
	dc.b	8,9,8,9,8,9,8,9,-3,3
bboss6chg06:
	dc.b	8-1
	dc.b	10,10,10,10,10,10,10,-3,3
; explosn
bboss6chg07:
	dc.b	4-1
	dc.b	19,20,-1
; nothing
bboss6chg08:
	dc.b	2-1
	dc.b	0,-1
 ;wide lightining
bboss6chg09:
	dc.b	2-1
	dc.b	15,16,17,-1
;;;	even



********************************************************************************

bboss6pat:
	dc.w	0
	dc.w	bboss6pat01-bboss6pat		; ship
	dc.w	bboss6pat02-bboss6pat		; left claw 1
	dc.w	bboss6pat03-bboss6pat		; left claw 2
	dc.w	bboss6pat04-bboss6pat		; right claw 1
	dc.w	bboss6pat05-bboss6pat		; right claw 2
	dc.w	bboss6pat06-bboss6pat		; the heads	
	dc.w	bboss6pat07-bboss6pat		; the heads	
	dc.w	bboss6pat08-bboss6pat		; the heads	
	dc.w	bboss6pat09-bboss6pat		; the heads	
	dc.w	bboss6pat10-bboss6pat		; the heads	
	dc.w	bboss6pat11-bboss6pat		; the heads	
	dc.w	bboss6pat12-bboss6pat		; lightining
	dc.w	bboss6pat13-bboss6pat		; lightining
	dc.w	bboss6pat14-bboss6pat		; lightining
	dc.w	bboss6pat15-bboss6pat		; lightining
	dc.w	bboss6pat16-bboss6pat		; lightining
	dc.w	bboss6pat17-bboss6pat		; lightining
	dc.w	bboss6pat18-bboss6pat		; ball
	dc.w	bboss6pat19-bboss6pat		; explosion 1
	dc.w	bboss6pat20-bboss6pat		; explosion 2

bboss6pat01:
	dc.b	$00,$05
	spno	$f0,$05,$0024+$159,$10		; b_bm6
	spno	$d8,$0e,$2060,$f9		; h1	add $60
	spno	$00,$0f,$206c,$d8		; b1	add $60
	spno	$00,$0f,$207c,$f8		; b2	add $60
	spno	$00,$06,$208c,$18		; b3	add $60

 ; left claws
bboss6pat02:
	dc.b	$00,$01
	spno	$18,$06,$20aa,$e4		; add $60
bboss6pat03:
	dc.b	$00,$01
	spno	$10,$06,$20b0,$db
 ; right claws
bboss6pat04:
	dc.b	$00,$01
	spno	$10,$0b,$2092,$08
bboss6pat05:
	dc.b	$00,$02
	spno	$10,$09,$209e,$08
	spno	$10,$06,$20a4,$20
 ; The heads
bboss6pat06:
	dc.b	$00,$02
	spno	$f0,$0d,$0030+$159,$f0	;top mid	b_bhb1 $16d
	spno	$f0,$05,$0028+$159,$e0	;top front	b_bha1
bboss6pat07:
	dc.b	$00,$02
	spno	$f0,$0d,$0038+$159,$f0	;top mid	b_bhb2
	spno	$f0,$05,$0028+$159,$e0	;top front	b_bha1
bboss6pat08:
	dc.b	$00,$02
	spno	$f0,$0d,$0040+$159,$f0	;top mid	b_bhb3
	spno	$f0,$05,$002c+$159,$e0	;top front	b_bha2
bboss6pat09:
	dc.b	$00,$02
	spno	$f0,$0d,$0048+$159,$f0	;top mid	b_bhb4
	spno	$f0,$05,$002c+$159,$e0	;top front	b_bha2
bboss6pat10:
	dc.b	$00,$02
	spno	$f0,$0d,$0050+$159,$f0	;top mid	b_bhb5
	spno	$f0,$05,$002c+$159,$e0	;top front	b_bha2
bboss6pat11:
	dc.b	$00,$02
	spno	$f0,$0d,$0058+$159,$f0	;top mid	b_bhb6
	spno	$f0,$05,$002c+$159,$e0	;top front	b_bha2
 ; The lightining
bboss6pat12:
	dc.b	$00,$01
	spno	$28,$0c,$20b6,$f0
bboss6pat13:
	dc.b	$00,$01
	spno	$28,$0c,$20ba,$f0
bboss6pat14:
	dc.b	$00,$01
	spno	$28,$0c,$20be,$f0
bboss6pat15:
	dc.b	$00,$02
	spno	$20,$0c,$20c2,$e4
	spno	$20,$0c,$20c6,$04
bboss6pat16:
	dc.b	$00,$02
	spno	$20,$0c,$20ca,$e4
	spno	$20,$0c,$20ce,$04
bboss6pat17:
	dc.b	$00,$02
	spno	$20,$0c,$20d2,$e4
	spno	$20,$0c,$20d6,$04
 ; Ball and explosiion
bboss6pat18:
	dc.b	$00,$01
	spno	$f4,$0a,$00da,$f4
bboss6pat19:
	dc.b	$00,$01
	spno	$fc,$00,$00e3,$fc
bboss6pat20:
	dc.b	$00,$01
	spno	$fc,$00,$00e4,$fc


 IFNZ 0
;
;	Map table
;
boss0csp00:
; H_1              Hsize 032 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0e,$0000,$f0

boss0csp01:
; H_1              Hsize 032 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0e,$0000,$f0

boss0csp02:
; B1               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$000c,$f0

boss0csp03:
; B2               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$001c,$f0

boss0csp04:
; B3               Hsize 016 Vsize 024
	dc.b	$00,$01

	spno	$f4,$06,$002c,$f8

boss0csp05:
; R_ARM1           Hsize 040 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0b,$0032,$ec

boss0csp06:
; R_ARM2           Hsize 040 Vsize 032
	dc.b	$00,$02

	spno	$f0,$09,$003e,$ec
	spno	$f0,$06,$0044,$04

boss0csp07:
; L_ARM1           Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f8,$06,$004a,$f8

boss0csp08:
; L_ARM2           Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$06,$0050,$f0

boss0csp09:
; EN1              Hsize 032 Vsize 008
	dc.b	$00,$01

	spno	$fc,$0c,$0056,$f0

boss0csp10:
; EN2              Hsize 032 Vsize 008
	dc.b	$00,$01

	spno	$fc,$0c,$005a,$f0

boss0csp11:
; EN3              Hsize 032 Vsize 008
	dc.b	$00,$01

	spno	$fc,$0c,$005e,$f0

boss0csp12:
; EN4              Hsize 064 Vsize 008
	dc.b	$00,$02

	spno	$fc,$0c,$0062,$e0
	spno	$fc,$0c,$0066,$00

boss0csp13:
; EN5              Hsize 064 Vsize 008
	dc.b	$00,$02

	spno	$fc,$0c,$006a,$e0
	spno	$fc,$0c,$006e,$00

boss0csp14:
; EN6              Hsize 064 Vsize 008
	dc.b	$00,$02

	spno	$fc,$0c,$0072,$e0
	spno	$fc,$0c,$0076,$00

boss0csp15:
; BOM1             Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$007a,$f4

boss0csp16:
; BOM2             Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$0083,$fc

boss0csp17:
; BOM3             Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$0084,$fc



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



 ENDIF
