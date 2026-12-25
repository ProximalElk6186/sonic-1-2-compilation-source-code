;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	bboss5,bboss5move,fixobjects1

	xref	bosspatchg,speedset_m,random
	xref	patchg,actionsub,actwkchk,frameout,speedset

	xref	bossbomb,soundset,scoreup,sinset
	xref	divdevset,bgmrestart,animalcgset

RIGHTLIMITX	equ	$2240
CAGEPAT		equ	64

********************************************************************************
********************************************************************************

   *****    **  **   ****   ******          **  **  ****** ****    ****    
    ** **   **  **  **  **  * ** *          **  **    **    **      **     
    **  **  **  **  ***       **            **  **    **    **      **     
    **  **  **  **   ***      **            ******    **    **      **     
    **  **  **  **     ***    **            **  **    **    **   *  **   * 
    ** **   **  **  **  **    **            **  **    **    **  **  **  ** 
   *****     *****   ****    ****           **  **  ****** ******* ******* 
                                                                        
********************************************************************************
********************************************************************************
boss1_flag	equ	$14		;1
boss_direc	equ	$1a		;1
r_no1_ms	equ	$26		;1
bflag2		equ	$2c		;1
colicnt_ms	equ	$32		;1
variable1	equ	$38		;1
variable2	equ	$3e		;1

yposi1		equ	$3a		;4
yposi2		equ	$34		;4
yspeed1		equ	$2e		;2
yspeed2		equ	$30		;2

bboss5:
	moveq	#0,d0
	move.b	r_no0_ms(a0),d0
	move.w	bboss5_move_tbl(pc,d0.w),d1
	jmp	bboss5_move_tbl(pc,d1.w)

bboss5_move_tbl:	;r_no0
	dc.w	bboss5init-bboss5_move_tbl	;bboss5init	
	dc.w	bboss5move-bboss5_move_tbl	;bboss5move
	dc.w	bboss5rock-bboss5_move_tbl	;the rock
	
bboss5init:
	move.l	#bboss5pat,patbase(a0)		
	move.w	#$03c0,sproffset(a0)	
	or.b	#af_scra,actflg(a0)	
	move.b	#3,sprpri(a0)		
	move.w	#$21a0,xposi(a0)
;;	move.w	#$678,yposi(a0)
	move.w	#ROCKTOPY,yposi(a0)
	move.b	#5,patno_ms(a0)			; afterburner
	addq.b	#word,r_no0_ms(a0)
	move.b	#word*1,r_no1_ms(a0)
	bset	#af_manyspr,actflg(a0)
	move.b	#4,manysprcnt(a0)
	move.b	#$0f,colino(a0)
	move.b	#8,colicnt_ms(a0)
	move.w	xposi(a0),bxposi_m
	move.w	yposi(a0),byposi_m
;;	move.w	#-$c0,byspeed_m			
	move.w	#$c0,byspeed_m			
	move.b	#0,bossstate
	move.b	#1,scrollshake
	move.b	#$40,sprhsize_ms(a0)

	move.w	xposi(a0),sprpositbl(a0)	;xposi	sprite1		drill in front
	move.w	yposi(a0),sprpositbl+2(a0)	;yposi	sprite1
	move.b	#2,sprpositbl+5(a0)		;patno  sprite1

	move.w	xposi(a0),sprpositbl+6(a0)	;xposi	sprite2		ship
	move.w	yposi(a0),sprpositbl+8(a0)	;yposi	sprite2
	move.b	#1,sprpositbl+11(a0)		;patno  sprite2

	move.w	xposi(a0),sprpositbl+12(a0)	;xposi	sprite3		the heads
	move.w	yposi(a0),sprpositbl+14(a0)	;yposi	sprite3
	move.b	#14,sprpositbl+17(a0)		;patno  sprite3
	
	move.w	xposi(a0),sprpositbl+18(a0)	;xposi	sprite3		the back drill
	move.w	yposi(a0),sprpositbl+20(a0)	;yposi	sprite3
	move.b	#2,sprpositbl+23(a0)		;patno  sprite3

	sub.w	#40,sprpositbl+18(a0)		; adjust the back drills posi.

	move.w	#40,btimer_ms
	move.w	#-$380,yspeed1(a0)
	move.w	#-$380,yspeed2(a0)
	bsr	setupanim
	rts

setupanim:
	lea	bossanimbuffer,a2
	move.b	#$02,(a2)+		; lastmstno = 1, msnto = 3	afterburner
	move.b	#$00,(a2)+		; counter = 0, timer = 0
	move.b	#$03,(a2)+		; lastmstno = 0, msnto = 2	drill
	move.b	#$00,(a2)+		; counter = 0, timer = 0
	move.b	#$10,(a2)+		; lastmstno = 0, msnto = 0	ship
	move.b	#$00,(a2)+		; counter = 0, timer = 0
	move.b	#$0d,(a2)+		; lastmstno = 0, msnto = 3	heads
	move.b	#$00,(a2)+		; counter = 0, timer = 0
	move.b	#$03,(a2)+		; lastmstno = 0, msnto = d	drill
	move.b	#$00,(a2)+		; counter = 0, timer = 0
	rts


********************************************************************************
********************************************************************************
ROCKTOPY	equ	$560		;5a0
ROCKBOTTOMY	equ	$620		;660
ROCKLEFTX	equ	$2100		;1d38
ROCKRIGHTX	equ	$2220		;1f00
SEEKY		equ	$660		;690
BOSSLEFTX	equ	$2120
BOSSRIGHTX	equ	$2200


bboss5move:
	moveq	#0,d0
	move.b	r_no1_ms(a0),d0
	move.w	bboss5move_tbl(pc,d0.w),d1
	jmp	bboss5move_tbl(pc,d1.w)

bboss5move_tbl:	;r_no1_ms
	dc.w	bboss5intorock-bboss5move_tbl
	dc.w	bboss5outofrock-bboss5move_tbl
	dc.w	bboss5adjust-bboss5move_tbl
	dc.w	bboss5seeksonic-bboss5move_tbl
	dc.w	bboss5die-bboss5move_tbl
	dc.w	bboss5drop-bboss5move_tbl
	dc.w	bboss5runaway-bboss5move_tbl

********************************************************************************

bboss5intorock:
	sub.w	#1,btimer_ms
	bpl.s	?cnt
	move.b	#$00,bossanimbuffer+5			; chagne the ship to light on
	bsr	speedset_m
	cmp.w	#ROCKTOPY,byposi_m
	bgt.s	?cnt
  ; check how to decend
	move.w	#$100,byspeed_m
	move.w	playerwk+xposi,d3
	cmp.w	#(BOSSLEFTX+BOSSRIGHTX)/2,d3
	bcc.s	?left
	move.w	#BOSSRIGHTX,d3
	bra.s	?cnt0
?left	move.w	#BOSSLEFTX,d3
?cnt0
	move.w	d3,bxposi_m
	addq.b	#word,r_no1_ms(a0)
	bclr	#af_lrrev,actflg(a0)
	move.w	playerwk+xposi,d0
	sub.w	bxposi_m,d0
	bmi.s	?skip
	bset	#af_lrrev,actflg(a0)
?skip
?cnt
	cmp.w	#100-60,btimer_ms
	bne.s	?go
	move.b	#0,bossstate
?go
	; START THE SCREEN SHAKING HERE **********
	cmp.w	#ROCKBOTTOMY,byposi_m
	bge.s	?out
	move.b	#1,scrollshake
	bsr	rockfallchk
?out
	move.w	byposi_m,yposi(a0)
	move.w	bxposi_m,xposi(a0)
	bsr	boss5chkhit
	lea	bboss5chg,a1
	bsr	bosspatchg
	bsr	fixobjects1
	jmp	actionsub	;@@@	bra	actionsub

********************************************************************************

bboss5outofrock:
	bsr	speedset_m
	bsr	rockfallchk
	cmp.w	#ROCKBOTTOMY,byposi_m
	blt.s	?cnt
	addq.b	#word,r_no1_ms(a0)		; move on to next routine
	move.b	#0,scrollshake
	; STOP THE SCREEN SHAKING HERE ************
?cnt
	move.w	byposi_m,yposi(a0)
	move.w	bxposi_m,xposi(a0)
	bsr	boss5chkhit
	lea	bboss5chg,a1
	bsr	bosspatchg
	bsr	fixobjects1
	jmp	actionsub	;@@@	bra	actionsub

********************************************************************************

VALUE	equ	$1e00

bboss5adjust:
	bsr	speedset_m
	cmp.w	#SEEKY,byposi_m
	blt.s	?cnt
	move.w	#SEEKY,byposi_m
	addq.b	#word,r_no1_ms(a0)

	lea	bossanimbuffer,a1
	and.b	#$f0,2(a1)			; change mstno to $06 of drill
	or.b	#$06,2(a1)			;            
	and.b	#$f0,8(a1)			; change mstno to $06 of drill
	or.b	#$06,8(a1)			;            
	and.b	#$f0,6(a1)			; change mstno to $0d of heads
	or.b	#$0d,6(a1)			;            
	move.b	#$20,5(a1)			; chagne the ship to light on
**	move.w	#200,btimer_ms
	move.w	#100,btimer_ms
	move.b	#$30,1(a1)			; change the counter to next afterburner
	
	bclr	#af_lrrev,actflg(a0)
	move.w	playerwk+xposi,d0
	sub.w	bxposi_m,d0
	bmi.s	?skip
	bset	#af_lrrev,actflg(a0)
?skip
	move.w	#-$200,bxspeed_m
	move.w	#0,byspeed_m
	btst	#af_lrrev,actflg(a0)
	beq.s	?cnt
	neg.w	bxspeed_m
?cnt
	move.w	byposi_m,yposi(a0)
	move.w	bxposi_m,xposi(a0)
	bsr	boss5chkhit
	lea	bboss5chg,a1
	bsr	bosspatchg
	bsr	fixobjects1
	jmp	actionsub	;@@@	bra	actionsub


********************************************************************************

bboss5seeksonic:
	sub.w	#1,btimer_ms
**	cmp.w	#200-60,btimer_ms
	cmp.w	#100-60,btimer_ms
	bgt.w	?cnt
	move.b	#1,bossstate	
	tst.w	btimer_ms
	bpl	?cnt

	tst.b	variable1(a0)
	beq.s	?here
	sf	variable1(a0)
	bra.s	?skip1
?here
	bsr	speedset_m
	cmp.w	#BOSSLEFTX,bxposi_m
	bgt.s	?next
	move.w	#BOSSLEFTX,bxposi_m
	bra.s	?join
?next	cmp.w	#BOSSRIGHTX,bxposi_m
	blt.s	?cnt
	move.w	#BOSSRIGHTX,bxposi_m
	bra.s	?join
?skip1:
	lea	bossanimbuffer,a1
	move.b	#$30,7(a1)			; change patno to 7 for heads to laugh
?join
	move.w	#0,bxspeed_m
	move.b	#0,r_no1_ms(a0)

	lea	bossanimbuffer,a1
	and.b	#$f0,2(a1)			; change mstno to $06 of drill
	or.b	#$0b,2(a1)			;            
	and.b	#$f0,8(a1)			; change mstno to $06 of drill
	or.b	#$0b,8(a1)			;            
	move.b	#$00,1(a1)			; set the counter to 0 for afterburner
	and.b	#$f0,6(a1)			; change mstno to $0d of heads
	or.b	#$0d,6(a1)			;            
**	move.w	#200,btimer_ms
	move.w	#100,btimer_ms
	move.w	#-$c0,byspeed_m			
?cnt
	move.w	byposi_m,yposi(a0)
	move.w	bxposi_m,xposi(a0)
	bsr	boss5chkhit
	lea	bboss5chg,a1
	bsr	bosspatchg
	bsr	fixobjects1
	jmp	actionsub	;@@@	bra	actionsub


********************************************************************************

fixobjects1:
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

	btst	#af_lrrev,actflg(a0)
	beq.s	?cnt
	add.w	#40,sprpositbl+18(a0)		; adjust the back drills posi.
	rts
?cnt
	sub.w	#40,sprpositbl+18(a0)		; adjust the back drills posi.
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
rockfallchk:
	move.b	systemtimer+3,d1
	sf	d2		; coli stone
	andi.b	#$1f,d1
	beq.s	?loop
	andi.b	#7,d1
	bne.s	?jump
	st	d2		; non coli stone
?loop
	jsr	random	;@@@	bsr	random
	swap	d1
	and.w	#$1ff,d1
	add.w	#ROCKLEFTX-16,d1
	cmp.w	#ROCKRIGHTX+16,d1
	bgt.s	?loop
	jsr	actwkchk	;@@@	bsr	actwkchk
	bne.s	?jump
	move.b	#bboss5_act,(a1)
	move.b	#word*2,r_no0_ms(a1)
	move.w	d1,xposi(a1)
	move.w	#$5f0,yposi(a1)
	move.l	#bboss5pat,patbase(a1)		
	move.w	#$0560,sproffset(a1)	
	or.b	#af_scra,actflg(a1)	
	move.b	#3,sprpri(a1)		
	move.b	#13,patno(a1)
	tst.b	d2
	bne.s	?jump
	move.b	#20,patno(a1)
	move.b	#$80+49,colino(a1)
?jump
	rts
********************************************************************************
boss5chkhit:
	bsr	bosschkhit
	cmp.b	#31,boss1_flag(a0)
	bne.s	?done
	lea	bossanimbuffer,a1
	move.b	#$c0,7(a1)			; change mstno to $0e of heads
?done	

	rts
********************************************************************************

boss_ysub:
	move.b	boss_direc(a0),d0	
	jsr	sinset			
	asr.w	#6,d0			
	add.w	byposi_m,d0		
	move.w	d0,yposi(a0)		
	move.w	bxposi_m,xposi(a0)	
	addq.b	#2,boss_direc(a0)	
bosschkhit:
?norm
	cmpi.b	#word*4,r_no1_ms(a0)
	bcc.b	?jump2
?join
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
	move.b	#$0f,colino(a0)		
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


********************************************************************************

bboss5die:
	st	bflag2(a0)
	move.b	#0,scrollshake
	subq.w	#1,btimer_ms
	bmi.s	?jump
	move.b	#19,sprpositbl+17(a0)		;patno  sprite3
	move.b	#7,patno_ms(a0)			;patno set for afterburner
	bsr	bossbomb	
	bra.s	?done
?jump

	bset.b	#af_lrrev,actflg(a0)	
	clr.w	bxspeed_m		
	clr.w	byspeed_m		
	addq.b	#word,r_no1_ms(a0)		
	move.b	#18,sprpositbl+17(a0)		;patno  sprite3 damage pattern
	move.w	#-18,btimer_ms			; 38
?done
	move.w	byposi_m,yposi(a0)
	move.w	bxposi_m,xposi(a0)
	bsr	fixobjects1
	jmp	actionsub	;@@@	bra	actionsub

bboss5drop:
		addq.w	#01,btimer_ms
		beq.s	?turn		
		bpl.s	?rise_up	
?falling:
		cmpi.w	#$620,byposi_m
		bcc.s	?skip
		subq.w	#01,btimer_ms
	?skip:
		addi.w	#$10,byspeed_m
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
		lea	bossanimbuffer,a1
		move.b	#$0d,7(a1)			; change patno to 7 for heads to wind
		move.b	#$02,0(a2)			; lastmstno = 1, msnto = 3	afterburner
		move.b	#$00,1(a1)			; set the counter to 0 for afterburner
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
	bsr	fixobjects1
	jmp	actionsub	;@@@	bra	actionsub


bboss5runaway:	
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
	lea	bboss5chg,a1
	bsr	bosspatchg
	bsr	fixobjects1
	jmp	actionsub	;@@@	bra	actionsub
?frameout:
frameout_:	jmp	frameout	;@@@


********************************************************************************
********************************************************************************

bboss5rock:
	jsr	speedset	;@@@	bsr	speedset
;;	subi.w	#$0024,yspeed(a0)
	subi.w	#$0028,yspeed(a0)
	cmp.w	#$6f0,yposi(a0)
	bgt	frameout_	;@@@	bgt	frameout
	jmp	actionsub	;@@@	bra	actionsub
********************************************************************************
********************************************************************************


bboss5chg:
	dc.w	bboss5chg00-bboss5chg		; ship
	dc.w	bboss5chg01-bboss5chg		; drill	45°
	dc.w	bboss5chg02-bboss5chg		; afterburner

	dc.w	bboss5chg03-bboss5chg		; startup-drill 0°
	dc.w	bboss5chg04-bboss5chg
	dc.w	bboss5chg05-bboss5chg

	dc.w	bboss5chg06-bboss5chg		; stop-drill	0°
	dc.w	bboss5chg07-bboss5chg

	dc.w	bboss5chg08-bboss5chg		; startup-drill 90°
	dc.w	bboss5chg09-bboss5chg
	dc.w	bboss5chg10-bboss5chg

	dc.w	bboss5chg11-bboss5chg		; stop-drill	90°
	dc.w	bboss5chg12-bboss5chg

	dc.w	bboss5chg13-bboss5chg		; the head
	dc.w	bboss5chg14-bboss5chg		; 

bboss5chg00:				; ship
	dc.b	16-1
	dc.b	1,-1,0,-4,2		
bboss5chg01:				; drill 45°
	dc.b	6-1
	dc.b	8,-1
bboss5chg02:				; afterburner
	dc.b	2-1
	dc.b	5,6,-1,7,-4,3
 ; Drill startup and run 0°
bboss5chg03:
	dc.b	2-1
	dc.b	2,2,2,2,2,3,3,3,3,3,4,4,4,4,-3,4
bboss5chg04:
	dc.b	2-1
	dc.b	2,2,2,2,3,3,3,4,4,4,2,2,3,3,-3,5
bboss5chg05:
	dc.b	2-1
	dc.b	4,2,3,4,-4,1

 ; Drill Stop	0°
bboss5chg06:
	dc.b	2-1
	dc.b	2,3,4,4,2,2,3,3,3,4,4,4,2,2,2,-3,7
bboss5chg07:
	dc.b	2-1
	dc.b	2,3,3,3,3,4,4,4,4,4,2,8,8,8,-3,8
 ; Drill startup and run 90°
bboss5chg08:
	dc.b	2-1
	dc.b	9,9,9,9,9,10,10,10,10,10,11,11,11,11,-3,9
bboss5chg09:
	dc.b	2-1
	dc.b	9,9,9,9,10,10,10,11,11,11,9,9,10,10,-3,10
bboss5chg10:
	dc.b	2-1
	dc.b	11,9,10,11,-4,1	
 ; Drill Stop	0°
bboss5chg11:
	dc.b	2-1
	dc.b	9,10,11,11,9,9,10,10,10,11,11,11,9,9,9,-3,12
bboss5chg12:
	dc.b	2-1
	dc.b	9,10,10,10,10,11,11,11,11,11,9,8,8,8,8,-3,3
 ; The heads
bboss5chg13:
	dc.b	8-1
	dc.b	14,15,-1,16,17,16,17,16,17,16,17,-1,18,18,18,18,18,18,18,18,18,-1	; norm/laugh/damege
bboss5chg14:
	dc.b	8-1
	dc.b	18,-1					;hurt
;;;	even

********************************************************************************

bboss5pat:
	dc.w	bboss5pat00-bboss5pat		; ship w/light				
	dc.w	bboss5pat01-bboss5pat		; ship w/out light
	dc.w	bboss5pat02-bboss5pat		; drill 1b
	dc.w	bboss5pat03-bboss5pat		; drill 2b
	dc.w	bboss5pat04-bboss5pat		; drill 3b	
	dc.w	bboss5pat05-bboss5pat		; afterburner 1
	dc.w	bboss5pat06-bboss5pat		; afterburner 2

	dc.w	bboss5pat07-bboss5pat		; afterburner 0
	dc.w	bboss5pat08-bboss5pat		; 45° drill
	dc.w	bboss5pat09-bboss5pat		; 90° drill 1
	dc.w	bboss5pat10-bboss5pat		; 90° drill 2
	dc.w	bboss5pat11-bboss5pat		; 90° drill 3
	dc.w	bboss5pat12-bboss5pat		; light
	dc.w	bboss5pat13-bboss5pat		; the rock

	dc.w	bboss5sp14-bboss5pat		; the heads defined in bboss4
	dc.w	bboss5sp15-bboss5pat		; wind
	dc.w	bboss5sp16-bboss5pat		; laugh
	dc.w	bboss5sp17-bboss5pat		; laugh
	dc.w	bboss5sp18-bboss5pat		; damage
	dc.w	bboss5sp19-bboss5pat		; die
	dc.w	bboss5sp20-bboss5pat		; deadly rock

  ; The Ship	
bboss5pat00:
	dc.b	$00,$05
	spno	$f8,$0f,$2148,$f0		; b_bm3	add $190
	spno	$f8,$07,$2158,$10		; b_bm4    
	spno	$e8,$05,$0164,$10		; b_bm6    
	spno	$f8,$0a,$2009,$d8		; b2
	spno	$d8,$09,$0021,$f8		; h1	
bboss5pat01:
	dc.b	$00,$05
	spno	$f8,$0f,$2148,$f0		; b_bm3	add $190
	spno	$f8,$07,$2158,$10		; b_bm4    
	spno	$e8,$05,$0164,$10		; b_bm6    
	spno	$f8,$0a,$2000,$d8		; b1	
	spno	$d8,$09,$0021,$f8		; h1	
 
  ; Drill 
bboss5pat02:
	dc.b	$00,$02
	spno	$d0,$07,$2027,$0c		; drill 1
	spno	$f0,$0b,$203f,$08
bboss5pat03:
	dc.b	$00,$02
	spno	$d0,$07,$202f,$0c		; drill 2
	spno	$f0,$0b,$204b,$08
bboss5pat04:
	dc.b	$00,$02
	spno	$d0,$07,$2037,$0c		; drill 3
	spno	$f0,$0b,$2057,$08
  ; AfterBurners
bboss5pat05:
	dc.b	$00,$02
	spno	$12,$08,$0012,$f8
	spno	$1a,$08,$0015,$f8
bboss5pat06:
	dc.b	$00,$02
	spno	$12,$08,$0012,$f8
	spno	$1a,$0a,$0018,$f8
bboss5pat07:
	dc.b	$00,$01
	spno	$12,$08,$0012,$f8

  ; 45° Drill
bboss5pat08:	
	dc.b	$00,$05				; offsets for right drill
	spno	$e0,$09,$2063,$f8
	spno	$f0,$01,$2069,$00
	spno	$f0,$0f,$206b,$08
	spno	$f8,$02,$207b,$28
	spno	$10,$04,$207e,$18
  ; 90° Drill					; offsets for right drill
bboss5pat09:
	dc.b	$00,$02
	spno	$fc,$0d,$2080,$f0
	spno	$f8,$0e,$2098,$10
bboss5pat10:
	dc.b	$00,$02
	spno	$fc,$0d,$2088,$f0
	spno	$f8,$0e,$20a4,$10
bboss5pat11:
	dc.b	$00,$02
	spno	$fc,$0d,$2090,$f0
	spno	$f8,$0e,$20b0,$10
  ; The Light
bboss5pat12:
	dc.b	$00,$01
	spno	$f0,$0f,$40bc,$f0
  ; The Rock
bboss5pat13:
	dc.b	$00,$01
	spno	$f8,$05,$4000,$f8

  ; The Heads
bboss5sp14:
	dc.b	$00,$02
	spno	$e8,$0d,$0170,$f0	;top mid	b_bhb1
	spno	$e8,$05,$0168,$e0	;top front	b_bha1
bboss5sp15:
	dc.b	$00,$02
	spno	$e8,$0d,$0178,$f0	;top mid	b_bhb2
	spno	$e8,$05,$0168,$e0	;top front	b_bha1
bboss5sp16:
	dc.b	$00,$02
	spno	$e8,$0d,$0180,$f0	;top mid	b_bhb3
	spno	$e8,$05,$016c,$e0	;top front	b_bha2
bboss5sp17:
	dc.b	$00,$02
	spno	$e8,$0d,$0188,$f0	;top mid	b_bhb4
	spno	$e8,$05,$016c,$e0	;top front	b_bha2
bboss5sp18:
	dc.b	$00,$02
	spno	$e8,$0d,$0190,$f0	;top mid	b_bhb5
	spno	$e8,$05,$016c,$e0	;top front	b_bha2
bboss5sp19:
	dc.b	$00,$02
	spno	$e8,$0d,$0198,$f0	;top mid	b_bhb6
	spno	$e8,$05,$016c,$e0	;top front	b_bha2
bboss5sp20:
	dc.b	$00,$01
	spno	$f0,$03,$4004,$fc


 IFNZ 0
;
;	Map table
;
boss0bsp00:
; B_1              Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$0000,$f4

boss0bsp01:
; B_2              Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$0009,$f4

boss0bsp02:
; F_0              Hsize 024 Vsize 008
	dc.b	$00,$01

	spno	$fc,$08,$0012,$f4

boss0bsp03:
; F_1              Hsize 024 Vsize 016
	dc.b	$00,$02

	spno	$f8,$08,$0012,$f4
	spno	$00,$08,$0015,$f4

boss0bsp04:
; F_2              Hsize 024 Vsize 032
	dc.b	$00,$02

	spno	$f0,$08,$0012,$f4
	spno	$f8,$0a,$0018,$f4

boss0bsp05:
; H_1              Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8,$09,$0021,$f4

boss0bsp06:
; D1               Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$f0,$07,$0027,$f8

boss0bsp07:
; D2               Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$f0,$07,$002f,$f8

boss0bsp08:
; D3               Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$f0,$07,$0037,$f8

boss0bsp09:
; D_B1             Hsize 024 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0b,$003f,$f4

boss0bsp10:
; D_B2             Hsize 024 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0b,$004b,$f4

boss0bsp11:
; D_B3             Hsize 024 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0b,$0057,$f4

boss0bsp12:
; D45R             Hsize 056 Vsize 056
	dc.b	$00,$05

	spno	$e4,$09,$0063,$e4
	spno	$f4,$01,$0069,$ec
	spno	$f4,$0f,$006b,$f4
	spno	$fc,$02,$007b,$14
	spno	$14,$04,$007e,$04

boss0bsp13:
; D90R1            Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0080,$f0

boss0bsp14:
; D90R2            Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0088,$f0

boss0bsp15:
; D90R3            Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0090,$f0

boss0bsp16:
; D90R_B1          Hsize 032 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0e,$0098,$f0

boss0bsp17:
; D90R_B2          Hsize 032 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0e,$00a4,$f0

boss0bsp18:
; D90R_B3          Hsize 032 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0e,$00b0,$f0

boss0bsp19:
; LIGHT            Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$00bc,$f0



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
rocksp:
; ROCK             Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0000,$f8

;
;	Map table
;
crocksp00:
; C_ROCK           Hsize 008 Vsize 032
	dc.b	$00,$01

	spno	$f0,$03,$0000,$fc



 ENDIF
