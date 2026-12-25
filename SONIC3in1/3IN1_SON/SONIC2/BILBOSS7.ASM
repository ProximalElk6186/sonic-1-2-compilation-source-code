;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	bboss7,bb7buddy

	xref	bosspatchg,speedset_m,soundset,scoreup
	xref	actionsub,actwkchk,sinset
	xref	speedset,patchg,speedset2,frameout,bossbomb

	xref	divdevset,bgmrestart,animalcgset

RIGHTLIMITX	equ	$2bf0
CAGEPAT		equ	64
********************************************************************************
********************************************************************************

*     * *******  ****** ******    ***   ******    ***   ****     ******   ****  
**   **  **  **  * ** *  **  **  ** **   **  **  ** **   **        **    **  ** 
*** ***  **        **    **  ** **   **  **  ** **   **  **        **    ***    
*******  ****      **    *****  **   **  *****  **   **  **        **     ***   
** * **  **        **    ** **  **   **  **     **   **  **   *    **       *** 
**   **  **  **    **    **  **  ** **   **      ** **   **  **    **    **  ** 
**   ** *******   ****  ***   **  ***   ****      ***   *******  ******   ****  

********************************************************************************
********************************************************************************
actwkadr	equ	$34		;4:

boss1_flag	equ	$14		;1
boss_direc	equ	$1a		;1
r_no1_ms	equ	$26		;1
bflag1		equ	$2b		;1
;;	const of bflag1
DIRECT		equ	7 	; direcion
FLIPFLG		equ	6	; action count
;;BALLOONHIT	equ	5	; Hit from sonic when balloon avalable

bflag2		equ	$2c		;1
laser_cnt	equ	$2d		;1	laser start
r_no2_ms	equ	$2e		;1
wait_time	equ	$2f		;1	laser wait
colicnt_ms	equ	$32		;1
around_cnt	equ	$33		;1	set for balloon R.
hover_cnt	equ	$39		;1      set for balloon stay.
hover_flag	equ	$3a		;1      set for balloon stile
variable1	equ	$38		;1
variable2	equ	$3e		;1



RIGHTPOSI	equ	$2bd0
RIGHTPE		equ	RIGHTPOSI-$20

LEFTPOSI	equ	$2ad0
LEFTPE		equ	LEFTPOSI+$20

CENTERXPOSI	equ	$2b50
CENTERYPOSI	equ	$470

TOPPOSI		equ	$420
BOTTOMPOSI	equ	$4a0

INITR		equ	$27
MAXR		equ	$68
MINR		equ	$0
bboss7:
	moveq	#0,d0
	move.b	r_no0_ms(a0),d0
	move.w	bboss7_move_tbl(pc,d0.w),d1
	jmp	bboss7_move_tbl(pc,d1.w)

bboss7_move_tbl:	;r_no0
	dc.w	bboss7init-bboss7_move_tbl	;bboss7init	
	dc.w	bboss7move-bboss7_move_tbl
	dc.w	bboss7laser-bboss7_move_tbl
	dc.w	bboss7pieceofshit-bboss7_move_tbl

********************************************************************************
********************************************************************************

bboss7init:
	move.l	#bboss7pat,patbase(a0)		
	move.w	#$037c,sproffset(a0)	
	or.b	#af_scra,actflg(a0)	
	move.b	#3,sprpri(a0)		
	move.w	#CENTERXPOSI,xposi(a0)	;right position.
	move.w	#$380,yposi(a0)		; not avalable on screen
	move.b	#2,patno_ms(a0)			; the ship
	addq.b	#word,r_no0_ms(a0)
	bset.b	#af_manyspr,actflg(a0)
	move.b	#2,manysprcnt(a0)
	move.b	#$0f,colino(a0)
	move.b	#8,colicnt_ms(a0)
	move.b	#7,variable2(a0)
	move.w	xposi(a0),bxposi_m
	move.w	yposi(a0),byposi_m
	move.w	#0,bxspeed_m
	move.w	#$100,byspeed_m
	move.b	#$40/2,sprhsize_ms(a0)		; size
	clr.b	bflag1(a0)
	clr.b	bflag2(a0)
	move.b	#$40,boss_direc(a0)
	move.b	#INITR,around_cnt(a0)
	move.b	#INITR,hover_cnt(a0)
	move.w	xposi(a0),sprpositbl(a0)	;xposi	sprite1		the head
	move.w	yposi(a0),sprpositbl+2(a0)	;yposi	sprite1
	move.b	#12,sprpositbl+5(a0)		;patno  sprite1

	move.w	xposi(a0),sprpositbl+6(a0)	;xposi	sprite1		the afterburner
	move.w	yposi(a0),sprpositbl+8(a0)	;yposi	sprite1
	move.b	#0,sprpositbl+11(a0)		;patno  sprite1

   ; The Piece o'shit
	jsr	actwkchk	;@@@	bsr	actwkchk
	bne.s	?out
	move.b	#bboss7_act,(a1)
	move.b	#word*3,r_no0_ms(a1)
	move.b	#19,patno(a1)
	move.l	#bboss7pat,patbase(a1)
	move.w	#$037c,sproffset(a1)
	or.b	#af_scra,actflg(a1)	
	move.b	#6,sprpri(a1)		
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.l	a0,actwkadr(a1)
	move.b	#$40/2,sprhsize(a1)		; size

   ; The spinning Bud's!
	jsr	actwkchk	;@@@	bsr	actwkchk
	bne.s	?out
	move.b	#bb7buddy_act,(a1)
	move.l	a0,actwkadr(a1)
?out
	lea	bossanimbuffer,a2
	move.b	#$10,(a2)+		; lastmstno = 1, msnto = 0	ship
	move.b	#$00,(a2)+		; counter = 0, timer = 0
	move.b	#$03,(a2)+		; lastmstno = 1, msnto = 3	head
	move.b	#$00,(a2)+		; counter = 0, timer = 0
	move.b	#$01,(a2)+		; lastmstno = 0, msnto = 1	afterburner
	move.b	#$00,(a2)+		; counter = 0, timer = 0
	rts

********************************************************************************
********************************************************************************

bboss7move:
	moveq	#0,d0
	move.b	r_no1_ms(a0),d0
	move.w	bboss7move_tbl(pc,d0.w),d1
	jmp	bboss7move_tbl(pc,d1.w)

bboss7move_tbl:	;r_no1_ms
	dc.w	bboss7onscreen-bboss7move_tbl
	dc.w	bboss7attack-bboss7move_tbl
	dc.w	bboss7hover1-bboss7move_tbl
	dc.w	bboss7hover2-bboss7move_tbl
	dc.w	bboss7hover3-bboss7move_tbl
	dc.w	bboss7attop-bboss7move_tbl
	dc.w	bboss7rtat-bboss7move_tbl
	dc.w	bboss7lasermove-bboss7move_tbl
	dc.w	bboss7die1-bboss7move_tbl
	dc.w	bboss7die2-bboss7move_tbl

********************************************************************************

bboss7onscreen:
	bsr	speedset_m
	move.w	byposi_m,yposi(a0)

	cmp.w	#BOTTOMPOSI,byposi_m
	bcs.s	?here
	addq.b	#word,r_no1_ms(a0)
	move.w	#0,byspeed_m
	move.w	#-$100,bxspeed_m
	bclr.b	#DIRECT,bflag1(a0)
	bclr.b	#af_lrrev,actflg(a0)
	move.w	playerwk+xposi,d0
	cmp.w	bxposi_m,d0
	bcs.s	?here
	move.w	#$100,bxspeed_m
	bset.b	#DIRECT,bflag1(a0)
	bset.b	#af_lrrev,actflg(a0)
?here	
	bsr	boss7chkhit
	lea	bboss7chg,a1
	bsr	bosspatchg
	bsr	fixobjects
	jmp	actionsub	;@@@	bra	actionsub

;
boss7move1:
	move.b	boss_direc(a0),d0
	jsr	sinset
	asr.w	#6,d0
	add.w	byposi_m,d0
	move.w	d0,yposi(a0)		
	addq.b	#4,boss_direc(a0)	
	rts
********************************************************************************

bboss7attack:
	bsr	speedset_m
	btst.b	#DIRECT,bflag1(a0)
	bne.s	?skip
	cmp.w	#LEFTPOSI,bxposi_m
	bcc.s	?go
	bchg.b	#DIRECT,bflag1(a0)
	move.w	#$100,bxspeed_m
	bset.b	#af_lrrev,actflg(a0)
	bset.b	#FLIPFLG,bflag1(a0)		; set flip
	beq.s	?go
	addq.b	#word,r_no1_ms(a0)
	move.w	#-$100,byspeed_m
	bra.s	?go
?skip
	cmp.w	#RIGHTPOSI,bxposi_m
	bcs.s	?go
	bchg.b	#DIRECT,bflag1(a0)
	move.w	#-$100,bxspeed_m
	bclr.b	#af_lrrev,actflg(a0)
	bset.b	#FLIPFLG,bflag1(a0)		; set flip
	beq.s	?go
	addq.b	#word,r_no1_ms(a0)
	move.w	#-$100,byspeed_m
?go
bboss7fix:
	move.w	bxposi_m,xposi(a0)
	bsr	boss7move1
bboss7fix2:
	bsr	boss7chkhit
	lea	bboss7chg,a1
	bsr	bosspatchg
	bsr	fixobjects
	jmp	actionsub	;@@@	bra	actionsub

********************************************************************************

bboss7hover1:
	bsr	speedset_m
	cmp.w	#CENTERYPOSI,byposi_m
	bcc.s	?skip1
	move.w	#0,byspeed_m
?skip1:	
	btst.b	#DIRECT,bflag1(a0)
	bne.s	?skip
	cmp.w	#CENTERXPOSI,bxposi_m
	bcc.s	?go
	move.w	#0,bxspeed_m
	bra.s	?go
?skip
	cmp.w	#CENTERXPOSI,bxposi_m
	bcs.s	?go
	move.w	#0,bxspeed_m
?go
	move.w	bxspeed_m,d0
	or.w	byspeed_m,d0
	bne.s	?skip2
	addq.b	#word,r_no1_ms(a0)
?skip2:
	bra	bboss7fix
		
********************************************************************************

bboss7hover2:
	cmpi.b	#MAXR,around_cnt(a0)
	bcc.s	?skip
	addq.b	#1,around_cnt(a0)
	addq.b	#1,hover_cnt(a0)
	bra.s	?skip2
?skip:
	subq.b	#1,hover_cnt(a0)
	bne.s	?skip2
	addq.b	#word,r_no1_ms(a0)
?skip2:
	bra	bboss7fix

********************************************************************************

bboss7hover3:
	cmpi.b	#INITR,around_cnt(a0)
	bcs.s	?skip
	subq.b	#1,around_cnt(a0)
	bra.s	?skip2
?skip:
	addq.b	#1,hover_cnt(a0)
	cmpi.b	#INITR,hover_cnt(a0)
	bcs.s	?skip2
	move.w	#$100,byspeed_m
	move.b	#word*0,r_no1_ms(a0)
	
	bclr.b	#FLIPFLG,bflag1(a0)		; set flip
?skip2:
	bra	bboss7fix

********************************************************************************

bboss7attop:					; how will i programming when have not balloon ??
	tst.b	hover_cnt(a0)
	beq.s	?skip
	subq.b	#1,hover_cnt(a0)
	bra.s	?skip1
?skip
	move.b	#-1,hover_flag(a0)
?skip1:
	cmpi.b	#INITR,around_cnt(a0)
	bcs.s	?skip2
	subq.b	#1,around_cnt(a0)
?skip2
	bsr	speedset_m
	cmp.w	#TOPPOSI,byposi_m
	bcc.s	?skip3
	move.w	#0,byspeed_m
?skip3:	
	tst.b	bflag2(a0)
	bne.s	?stayballoon
	tst.b	hover_flag(a0)
	beq.s	?skip4
	move.b	#$80,hover_flag(a0)		;bug is here when have not balloon!
?skip4
	addq.b	#word,r_no1_ms(a0)
?stayballoon
	bra	bboss7fix

********************************************************************************

bboss7rtat:
	tst.b	variable2(a0)
	beq.s	?nonballoon
	tst.b	hover_flag(a0)
	bne.s	?skip
	cmpi.b	#INITR,hover_cnt(a0)
	bcc.s	?skip2
	addq.b	#1,hover_cnt(a0)
	bra.s	?skip
?skip2
	move.w	#$100,byspeed_m
	move.b	#word*0,r_no1_ms(a0)
	bclr.b	#FLIPFLG,bflag1(a0)		; set flip
	bra.s	?skip
?nonballoon
	move.w	#-$180,byspeed_m
	move.w	#-$100,bxspeed_m
	bclr.b	#af_lrrev,actflg(a0)
	btst.b	#DIRECT,bflag1(a0)
	beq.s	?cont
	move.w	#$100,bxspeed_m
	bset.b	#af_lrrev,actflg(a0)
?cont
	move.b	#word*7,r_no1_ms(a0)		; laser routine
	move.b	#0,r_no2_ms(a0)
	bclr.b	#FLIPFLG,bflag1(a0)		; set flip
	move.b	#0,wait_time(a0)
?skip	
	bra	bboss7fix

********************************************************************************
bboss7lasermove:
	tst.b	wait_time(a0)
	beq.s	?skip
	subq.b	#1,wait_time(a0)
	bra	bboss7fix2
?skip:
	moveq	#0,d0
	move.b	r_no2_ms(a0),d0
	move.w	bboss7lasermove_tbl(pc,d0.w),d1
	jmp	bboss7lasermove_tbl(pc,d1.w)

bboss7lasermove_tbl:	;r_no2_ms
	dc.w	bboss7laser1move-bboss7lasermove_tbl
	dc.w	bboss7laser2move-bboss7lasermove_tbl
	dc.w	bboss7laser3move-bboss7lasermove_tbl
********************************************************************************
bboss7laser1move:
	bsr	speedset_m
	cmpi.w	#TOPPOSI,byposi_m
	bcc.s	?skip
	move.w	#0,byspeed_m
?skip
	btst.b	#DIRECT,bflag1(a0)
	bne.s	?skip2
	cmp.w	#LEFTPE,bxposi_m
	bcc.s	?go
	addq.b	#word,r_no2_ms(a0)
	move.w	#$180,byspeed_m
	move.b	#3,laser_cnt(a0)		; laser shot limit 3 times
	move.w	#30,btimer_ms
	bset.b	#af_lrrev,actflg(a0)
	bra.s	?go
?skip2
	cmp.w	#RIGHTPE,bxposi_m
	bcs.s	?go
	addq.b	#word,r_no2_ms(a0)
	move.w	#$180,byspeed_m
	move.b	#3,laser_cnt(a0)		; laser shot limit 3 times
	move.w	#30,btimer_ms
	bclr.b	#af_lrrev,actflg(a0)
?go
	bra	bboss7fix

********************************************************************************
bboss7laser2move:
	bsr	speedset_m
	cmpi.w	#BOTTOMPOSI,byposi_m
	bcs.s	?skip
	move.w	#-$180,byspeed_m
	addq.b	#word,r_no2_ms(a0)
	bchg.b	#DIRECT,bflag1(a0)
	bra.s	?go
?skip:
	btst.b	#DIRECT,bflag1(a0)
	bne.s	?skip2
	cmp.w	#LEFTPOSI,bxposi_m
	bcc.s	?go
	move.w	#0,bxspeed_m
	bra.s	?go
?skip2
	cmp.w	#RIGHTPOSI,bxposi_m
	bcs.s	?go
	move.w	#0,bxspeed_m
?go
	bsr	lasershotchk	
	bra	bboss7fix

********************************************************************************
bboss7laser3move:
	bsr	speedset_m
	cmpi.w	#CENTERYPOSI,byposi_m
	bcc.s	?cont
	move.w	#$100,bxspeed_m
	btst.b	#DIRECT,bflag1(a0)
	bne.s	?cont
	move.w	#-$100,bxspeed_m
?cont
	cmpi.w	#TOPPOSI,byposi_m
	bcc.s	?skip
	move.w	#0,byspeed_m
	move.b	#0,r_no2_ms(a0)
?skip
	bsr	lasershotchk	
	bra	bboss7fix


********************************************************************************
lasershotchk:
	sub.w	#1,btimer_ms
	bne.s	?end
; MAKE LASER
	tst.b	laser_cnt(a0)
	beq.s	?end
	subq.b	#1,laser_cnt(a0)
	jsr	actwkchk	;@@@	bsr	actwkchk
	bne.s	?end
	move.b	#bboss7_act,(a1)
	move.b	#word*2,r_no0_ms(a1)
	move.l	a0,actwkadr(a1)
	move.w	#30,btimer_ms
	move.b	#16,wait_time(a0)
?end
	rts
	
********************************************************************************
fixobjects:
	move.w	xposi(a0),d0
	move.w	yposi(a0),d1
	move.w	d0,sprpositbl(a0)		; 
	move.w	d1,sprpositbl+2(a0)
	move.w	d0,sprpositbl+6(a0)		; 
	move.w	d1,sprpositbl+8(a0)
	rts



********************************************************************************

boss7chkhit:
	bsr	bosschkhit
	cmp.b	#63,boss1_flag(a0)
	bne.s	?done
	st	variable1(a0)			; means i've been hit
	lea	bossanimbuffer,a1
	and.b	#$f0,2(a1)			; change mstno to $05 of heads
	or.b	#$05,2(a1)			;            
	tst.b	variable2(a0)
	beq.s	?cnt
	move.b	#word*5,r_no1_ms(a0)
	move.w	#-$180,byspeed_m
	subq.b	#1,variable2(a0)
	move.w	#0,bxspeed_m
;;	bra.s	?join
?cnt
;;	move.b	#word*8,r_no1_ms(a0)
;;?join
	move.w	#0,bxspeed_m
	rts
?done	
	cmpi.b	#word*2,playerwk+r_no0	; sonic damage ?
	beq.s	?yesdamage
	cmpi.b	#word*2,playerwk2+r_no0	; fox damage ?
	bne.s	?skip
?yesdamage
	lea	bossanimbuffer,a1
	move.b	2(a1),d0
	andi.b	#$0f,d0
	cmpi.b	#4,d0
	beq.s	?skip
	and.b	#$f0,2(a1)			; change mstno to $04 of heads
	or.b	#$04,2(a1)			;            
?skip
	rts

********************************************************************************

bboss7die1:
	subq.w	#1,btimer_ms
	cmpi.w	#60,btimer_ms
	bcs.s	?done
	bmi.s	?jump
	bsr	bossbomb
	lea	bossanimbuffer,a1
	move.b	#7,2(a1)			; change mstno to $07 of heads
	bra.s	?done
?jump
	bset.b	#af_lrrev,actflg(a0)
	clr.w	bxspeed_m
	clr.w	byspeed_m
	addq.b	#word,r_no1_ms(a0)
	move.w	#-18,btimer_ms			; 38
	lea	bossanimbuffer,a1
	move.b	#$03,2(a1)			; change mstno to $03 of heads
	jsr	bgmrestart	;@@@	bsr	bgmrestart
?done
	move.w	byposi_m,yposi(a0)
	move.w	bxposi_m,xposi(a0)
	lea	bboss7chg,a1
	bsr	bosspatchg
	bsr	fixobjects
	jmp	actionsub	;@@@	bra	actionsub

********************************************************************************

bboss7die2:
	move.w	#$400,bxspeed_m	
	move.w	#-$040,byspeed_m	
	cmpi.w	#RIGHTLIMITX,scralim_right	*** limit shimada
	bcc.b	?jump
	addq.w	#2,scralim_right	
	bra.b	?jump2
?jump:
	tst.b	actflg(a0)		
	bpl.b	?frameout
?jump2:
	tst.b	bossflag
	bne.s	?skip
	move.b	#1,bossflag
	jsr	animalcgset	;@@@	bsr	animalcgset
?skip
	bsr.w	speedset_m
	bsr	boss_ysub
	move.w	byposi_m,yposi(a0)
	move.w	bxposi_m,xposi(a0)
	lea	bboss7chg,a1
	bsr	bosspatchg
	bsr	fixobjects
	jmp	actionsub	;@@@	bra	actionsub
?frameout:
	jmp	frameout

********************************************************************************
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
	cmpi.b	#word*8,r_no1_ms(a0)	
	bcc.b	?jump2
	tst.b	colicnt_ms(a0)
	beq.s	?die
	tst.b	colino(a0)		
	bne.b	?jump2
	tst.b	boss1_flag(a0)		
	bne.b	?jump

	move.b	#64,boss1_flag(a0)	
	move.w	#$ac,d0			
	jsr	soundset
?jump:					
	lea	colorwk+$11*2,a1	
	moveq	#0,d0			
	tst.w	(a1)
	bne.b	?jump1
	move.w	#$eee,d0		; white flug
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
	move.w	#60*4-1,btimer_ms
	move.b	#word*8,r_no1_ms(a0)	
	moveq	#CAGEPAT,d0		; cage pattern
	jsr	divdevset	;@@@	bsr	divdevset		; unpack cage charactor
	rts


********************************************************************************
********************************************************************************


********************************************************************************
********************************************************************************
********************************************************************************
********************************************************************************
directheta	equ	$28		;1
direcrho	equ	$29		;1
yposi_m		equ	$2a		;2
boundcnt	equ	$2c		;1
ajustytemp	equ	$2e		;2 bound use
zposi		equ	$30		;2
balltime	equ	$32		;1
					;1 $33
;;actwkadr	equ	$34		;4:
xposi_m		equ	$38		;2
polarity	equ	$3a		;1
direcphi	equ	$3b		;1
cntset		equ	$3c		;1

bb7buddy:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bb7buddy_tbl(pc,d0.w),d1
	jmp	bb7buddy_tbl(pc,d1.w)

bb7buddy_tbl:	;r_no0
	dc.w	bb7init-bb7buddy_tbl
	dc.w	bb7move-bb7buddy_tbl
	dc.w	bb7balloongrow-bb7buddy_tbl
	dc.w	bb7balloonseek-bb7buddy_tbl
	dc.w	bb7balloondie-bb7buddy_tbl

********************************************************************************
bb7init:
	move.l	a0,a1
	moveq	#7-1,d3
	moveq	#0,d2
	bra.s	?join
?loop
	jsr	actwkchk	;@@@	bsr	actwkchk
	bne.s	?done
?join
	move.b	#$40/2,sprhsize(a1)		; size
	move.l	actwkadr(a0),actwkadr(a1)
	move.b	#bb7buddy_act,(a1)
	move.l	#bboss7pat,patbase(a1)		
	move.w	#$037c,sproffset(a1)	
	or.b	#af_scra,actflg(a1)	
	move.b	#3,sprpri(a1)		
	addq.b	#word,r_no0(a1)
	move.b	#5,patno(a1)
	move.b	rhopoltable(pc,d2.w),directheta(a1)
	move.b	rhopoltable(pc,d2.w),direcphi(a1)
	move.b	poltable(pc,d2.w),polarity(a1)
	move.b	#$40,direcrho(a1)
	move.b	#$80+7,colino(a1)
	move.b	#2,colicnt(a1)
	move.b	#0,cntset(a1)
?here
	addq	#1,d2
	dbra	d3,?loop
?done
	rts

rhopoltable:
;;	dc.b	$24,$48,$6c,$90,$b4,$d8,$fc
	dc.b	$24,$6c,$b4,$fc,$48,$90,$d8
poltable:
;;	dc.b	$00,$01,$01,$01,$01,$00,$00
	dc.b	$00,$01,$01,$00,$01,$01,$00
;;;	even
********************************************************************************
bb7move:
	move.l	actwkadr(a0),a1
	move.w	yposi(a1),yposi_m(a0)
	sub.w	#4,yposi_m(a0)
	move.w	xposi(a1),xposi_m(a0)
	
	tst.b	variable1(a1)
	beq.s	?cnt
	move.b	#0,variable1(a1)
;;;	add.b	#1,colicnt(a0)

	add.b	#1,bflag2(a1)
	addq.b	#word,r_no0(a0)
	move.b	#60,balltime(a0)
	move.b	#2,mstno(a0)
	move.w	#-$400,yspeed(a0)
	move.w	#-$80,d1
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	bpl.s	?j
	neg.w	d1
?j
	cmpi.w	#LEFTPOSI+$20,xposi(a0)
	bcc.s	?j2
	move.w	#$80,d1
?j2
	cmpi.w	#RIGHTPOSI-$20,xposi(a0)
	bcs.s	?j3
	move.w	#-$80,d1
?j3:
	bclr.b	#af_lrrev,actflg(a0)
	tst.w	d1
	bmi.s	?j4
	bset.b	#af_lrrev,actflg(a0)
?j4:
	move.w	d1,xspeed(a0)
	bra.s	?cnt2
?cnt
	cmp.b	#2,colicnt(a0)
	beq.s	?cnt2
	move.b	#0,colino(a1)
?cnt2
	bsr	calcnewposi
	bsr	sizeswitch
	jmp	actionsub	;@@@	bra	actionsub
;d0=sin
;d1=cos

calcnewposi:
	move.b	direcrho(a0),d0
	jsr	sinset
	move.w	d0,d3
	moveq	#0,d1
	move.b	around_cnt(a1),d1
	muls	d1,d0			;sinrho*p
	move.w	d0,d5
	move.w	d0,d4
	move.b	hover_cnt(a1),d2
	tst.b	hover_flag(a1)
	beq.s	?skip0
	move.w	#$10,d2
?skip0
	muls	d3,d2			; y

	move.w	xposi_m(a0),d6
	move.b	directheta(a0),d0
	jsr	sinset
	muls	d0,d5			;sintheta*sinrho*p
	swap	d5
	add.w	d6,d5
	move.w	d5,xposi(a0)

	muls	d1,d4			;costheta*sinrho*p
	swap	d4
	move.w	d4,zposi(a0)

	move.w	yposi_m(a0),d6
	move.b	direcphi(a0),d0
	tst.b	hover_flag(a1)
	beq.s	?skip
	move.b	cntset(a0),d0
?skip
	jsr	sinset
	muls	d0,d2
	swap	d2
	add.w	d6,d2
	move.w	d2,yposi(a0)

	addq.b	#4,directheta(a0)
	tst.b	hover_flag(a1)
	bne.s	?skip2
	addq.b	#8,direcphi(a0)
	rts
;
?skip2:
	cmpi.b	#-1,hover_flag(a1)
	beq.s	?skip3
	cmpi.b	#$80,hover_flag(a1)
	bne.s	?skip4
	subq.b	#2,cntset(a0)
	bpl.s	?exit
	clr.b	cntset(a0)
?skip4:
	move.b	#0,hover_flag(a1)
	rts
?skip3
	cmpi.b	#$40,cntset(a0)
	bcc.s	?exit
	addq.b	#2,cntset(a0)
?exit
	rts



;;	move.b	direcrho(a0),d0
;;	jsr	sinset
;;
;;	muls	#$24,d0			;sinrho*p
;;	move.l	d0,d5
;;	move.l	d0,d4
;;	move.l	d0,d2
;;
;;	move.w	xposi_m(a0),d6
;;	move.b	directheta(a0),d0
;;	jsr	sinset
;;	muls	d0,d5			;sintheta*sinrho*p
;;	move.l	d5,xtemp(a0)
;;	add.w	d6,xtemp(a0)
;;	muls	d1,d4			;costheta*sinrho*p
;;	move.l	d4,zposi(a0)
;;	move.w	xtemp(a0),xposi(a0)
;;
;;	move.w	yposi_m(a0),d6
;;	move.b	direcphi(a0),d0
;;	jsr	sinset
;;	muls	d0,d2
;;	move.l	d2,yposi(a0)
;;	add.w	d6,yposi(a0)
;;
;;	move.w	yposi_m(a0),d3
;;;	cmp.b	#word*2,r_no1(a1)
;;;	beq.s	?special
;;	addq.b	#2,directheta(a0)
;;	addq.b	#4,direcphi(a0)
;;	rts
;;?special
;;;	addq.b	#2,directheta(a0)
;;;	cmp.b	#$40,direcphi(a0)
;;;	beq.s	?out
;;;	add.b	#$2,direcphi(a0)
;;;?out
;;;	rts


;	move.w	yposi_m(a0),d3
;	cmp.b	#word*2,r_no1(a1)
;	beq.s	?special
;	addq.b	#2,directheta(a0)
;	addq.b	#4,direcphi(a0)
;	rts
;?special
;	addq.b	#2,directheta(a0)
;	cmp.b	#$40,direcphi(a0)
;	beq.s	?out
;	add.b	#$2,direcphi(a0)
;?out
;	rts


sizeswitch:
	move.w	zposi(a0),d0
	bmi.s	?large
	cmp.w	#12,d0
	blt.s	?next1
	move.b	#3,patno(a0)
	move.b	#1,sprpri(a0)
	rts
?next1	move.b	#4,patno(a0)
	move.b	#2,sprpri(a0)
	rts
?large
	cmpi.w	#-12,d0
	blt.s	?next2
	move.b	#4,patno(a0)
	move.b	#6,sprpri(a0)
	rts
?next2
	move.b	#5,patno(a0)
	move.b	#7,sprpri(a0)
	rts

********************************************************************************
bb7balloongrow:
	tst.b	balltime(a0)
	bmi.s	?skip2
	subq.b	#1,balltime(a0)
	bpl.s	?skip2
	move.b	#$c0+26,colino(a0)
?skip2:
	jsr	speedset	;@@@	bsr	speedset
	sub.w	#$20,yspeed(a0)		; adjust for gravity
	cmp.w	#$180,yspeed(a0)
	blt.s	?cnt
	move.w	#$180,yspeed(a0)
?cnt
	cmp.w	#$4ac,yposi(a0)
	bcs.s	cnt2
	move.w	#$4ac,yposi(a0)
	move.w	#$4ac,ajustytemp(a0)	;bound
	move.b	#1,boundcnt(a0)		;bound
	addq.b	#word,r_no0(a0)
	bsr	chkflip
cnt2
	bsr	exeptchdamege
	lea	bboss7chg,a1
	jsr	patchg	;@@@	bsr	patchg
	jmp	actionsub	;@@@	bra	actionsub

exeptchdamege:
	cmp.b	#-2,colicnt(a0)
	bgt.s	?cnt
	move.b	#20,patno(a0)
	move.b	#6,mstno(a0)
	addq.b	#word,r_no0(a0)		; for another routine (go to death routine)
?cnt
	rts

bb7balloonseek:
	tst.b	balltime(a0)
	bmi.s	?skip2
	subq.b	#1,balltime(a0)
	bpl.s	?skip2
	move.b	#$c0+26,colino(a0)
?skip2:
	bsr	deathchk
	cmp.b	#11,patno(a0)
	bne.s	cnt2
	move.b	boundcnt(a0),d0
	jsr	sinset
	neg.w	d0
	asr.w	#2,d0
	add.w	ajustytemp(a0),d0
	cmp.w	#$4ac,d0
	bcc.s	?exit
	move.w	d0,yposi(a0)
	addq.b	#1,boundcnt(a0)	
	btst.b	#0,boundcnt(a0)
	beq	actionsub_	;@@@	beq	actionsub
	moveq	#-1,d0
	btst	#af_lrrev,actflg(a0)
	beq.s	?skip
	neg.w	d0
?skip
	add.w	d0,xposi(a0)
	jmp	actionsub	;@@@	bra	actionsub
?exit:
	move.w	#$4ac,yposi(a0)
	bsr	chkflip
	move.b	#1,boundcnt(a0)
	jmp	actionsub	;@@@	bra	actionsub

chkflip:
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	bpl.s	?toright
	bclr	#af_lrrev,actflg(a0)
	rts
?toright
	bset	#af_lrrev,actflg(a0)
	rts

deathchk:
	cmpi.b	#word*2,playerwk+r_no0	; sonic damage ?
	beq.s	?yesdamage
	cmpi.b	#word*2,playerwk2+r_no0	; fox damage ?
	bne.s	?skip
?yesdamage
	move.b	#20,patno(a0)
	move.b	#6,mstno(a0)
?skip:
	cmp.b	#-2,colicnt(a0)
	bgt.s	?cnt
	move.b	#20,patno(a0)
	move.b	#6,mstno(a0)
?cnt
	rts

bb7balloondie:
	move.b	#$c4,d0
	jsr	soundset	;@@@	bsr	soundset
	move.l	actwkadr(a0),a1
	sub.b	#1,bflag2(a1)
frameout_:	jmp	frameout	;@@@	bra	frameout


********************************************************************************
********************************************************************************
bboss7laser:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	lasertable(pc,d0.w),d0
	jmp	lasertable(pc,d0.w)

lasertable:
	dc.w	laserinit-lasertable
	dc.w	lasermove-lasertable

laserinit:
	move.l	#bboss7pat,patbase(a0)		
	move.w	#$037c,sproffset(a0)	
	or.b	#af_scra,actflg(a0)	
	move.b	#5,sprpri(a0)		
	move.b	#18,patno(a0)
	addq.b	#word,r_no1(a0)	
	move.l	actwkadr(a0),a1
	move.b	#$a0/2,sprhsize(a0)		; size		????
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	add.w	#7,yposi(a0)
	sub.w	#4,xposi(a0)
	move.w	#-$400,d0
	btst	#af_lrrev,actflg(a1)
	beq.s	?left
	neg.w	d0
	add.w	#8,xposi(a0)
?left	move.w	d0,xspeed(a0)
	move.b	#$80+25,colino(a0)
	move.b	#$ea,d0
	jsr	soundset	;@@@	bsr	soundset
lasermove:
	jsr	speedset2	;@@@	bsr	speedset2
	cmp.w	#LEFTPOSI-32,xposi(a0)
	bcs.w	frameout_	;@@@	bcs.w	frameout
	cmp.w	#RIGHTPOSI+32,xposi(a0)
	bcc.w	frameout_	;@@@	bcc.w	frameout
	jmp	actionsub	;@@@	bra	actionsub
	
********************************************************************************
********************************************************************************

bboss7pieceofshit:
	move.l	actwkadr(a0),a1
	cmp.b	#bboss7_act,(a1)
	bne	frameout_	;@@@	bne	frameout
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	bclr	#af_lrrev,actflg(a0)
	btst	#af_lrrev,actflg(a1)
	beq.w	actionsub_	;@@@	beq.w	actionsub
	bset	#af_lrrev,actflg(a0)
actionsub_:	jmp	actionsub	;@@@	bra	actionsub

********************************************************************************
********************************************************************************

bboss7chg:
	dc.w	bboss7chg00-bboss7chg
	dc.w	bboss7chg01-bboss7chg
	dc.w	bboss7chg02-bboss7chg		; egg growing
	dc.w	bboss7chg03-bboss7chg		; head inwind
	dc.w	bboss7chg04-bboss7chg		; head laughing
	dc.w	bboss7chg05-bboss7chg		; head hurt
	dc.w	bboss7chg06-bboss7chg		; bomb
	dc.w	bboss7chg07-bboss7chg		; death head

bboss7chg00:
	dc.b	16-1
	dc.b	2,-1	
bboss7chg01:	
	dc.b	2-1
	dc.b	0,1,-1

bboss7chg02:
	dc.b	4-1
	dc.b	5,5,5,5,5,5,5,5
	dc.b	6,7,6,7,6,7,8,9,10,11,-2,1
 ; head in wind
bboss7chg03:
	dc.b	8-1
	dc.b	12,13,-1
bboss7chg04:
	dc.b	8-1
	dc.b	14,15,14,15,14,15,14,15,-3,3
bboss7chg05:
	dc.b	8-1
	dc.b	16,16,16,16,16,16,16,16,-3,3
 ; Bomb
bboss7chg06:
	dc.b	2-1
	dc.b	20,-4
;
bboss7chg07:
	dc.b	8-1
	dc.b	17,-1
;;;	even

********************************************************************************

bboss7pat:
	dc.w	bboss7sp00-bboss7pat		; afterburner 1
	dc.w	bboss7sp01-bboss7pat		; afterburner 2
	dc.w	bboss7sp02-bboss7pat		; ship
	dc.w	bboss7sp03-bboss7pat		; egg 00
	dc.w	bboss7sp04-bboss7pat		; egg 0
	dc.w	bboss7sp05-bboss7pat		; egg 1
	dc.w	bboss7sp06-bboss7pat		; egg 2
	dc.w	bboss7sp07-bboss7pat		; egg 3
	dc.w	bboss7sp08-bboss7pat		; egg 4
	dc.w	bboss7sp09-bboss7pat		; egg 5
	dc.w	bboss7sp10-bboss7pat		; egg 6
	dc.w	bboss7sp11-bboss7pat		; egg 7
	dc.w	bboss7sp12-bboss7pat		; head 1
	dc.w	bboss7sp13-bboss7pat		; head 2
	dc.w	bboss7sp14-bboss7pat		; head 3
	dc.w	bboss7sp15-bboss7pat		; head 4
	dc.w	bboss7sp16-bboss7pat		; head 5
	dc.w	bboss7sp17-bboss7pat		; head 6
	dc.w	bboss7sp18-bboss7pat		; laser
	dc.w	bboss7sp19-bboss7pat		; piece o'shit
	dc.w	bboss7sp20-bboss7pat		; bomb

bboss7sp00:
	dc.b	$00,$01
	spno	$00,$05,$01e4,$1c		; add $1e4
bboss7sp01:			
	dc.b	$00,$01
	spno	$00,$05,$01e8,$1c		; add $1e4
bboss7sp02:
	dc.b	$00,$05
	spno	$d8,$05,$01a4,$02		; b_bm5		184
	spno	$e8,$05,$01a8,$10		; b_bm6
	spno	$f8,$0f,$218c,$f0		; b_bm3
	spno	$f8,$07,$219c,$10		; b_bm4
	spno	$f8,$02,$2003,$e8		; b2		add $60
 ; Eggs spinning
bboss7sp03:
	dc.b	$00,$01
	spno	$f4,$0a,$200e,$f4
bboss7sp04:
	dc.b	$00,$01
	spno	$f4,$0a,$206f,$f4
bboss7sp05:
	dc.b	$00,$01
	spno	$f8,$05,$2078,$f8
 ; Eggs growing
bboss7sp06:
	dc.b	$00,$01
	spno	$f4,$06,$2017,$f8
bboss7sp07:
	dc.b	$00,$01
	spno	$f8,$09,$201d,$f4
bboss7sp08:
	dc.b	$00,$01
	spno	$f4,$06,$2023,$f8
bboss7sp09:
	dc.b	$00,$01
	spno	$f4,$0a,$0029,$f4
bboss7sp10:
	dc.b	$00,$01
	spno	$f0,$0f,$0032,$f0
bboss7sp11:
	dc.b	$00,$04
	spno	$e8,$0a,$0042,$e8
	spno	$e8,$0a,$004b,$00
	spno	$00,$0a,$0054,$e8
	spno	$00,$0a,$005d,$00
 ; Heads
bboss7sp12:
	dc.b	$00,$02
	spno	$e8,$0d,$01b4,$f0	;top front	 b_bhb1
	spno	$e8,$05,$01ac,$e0	;top mid	 b_bha1	$184
bboss7sp13:
	dc.b	$00,$02
	spno	$e8,$0d,$01bc,$f0	;top mid	b_bhb2
	spno	$e8,$05,$01ac,$e0	;top front	b_bha1
bboss7sp14:
	dc.b	$00,$02
	spno	$e8,$0d,$01c4,$f0	;top mid	b_bhb3
	spno	$e8,$05,$01b0,$e0	;top front	b_bha2
bboss7sp15:
	dc.b	$00,$02
	spno	$e8,$0d,$01cc,$f0	;top mid	b_bhb4
	spno	$e8,$05,$01b0,$e0	;top front	b_bha2
bboss7sp16:
	dc.b	$00,$02
	spno	$e8,$0d,$01d4,$f0	;top mid	b_bhb5
	spno	$e8,$05,$01b0,$e0	;top front	b_bha2
bboss7sp17:
	dc.b	$00,$02
	spno	$e8,$0d,$01dc,$f0	;top mid	b_bhb6
	spno	$e8,$05,$01b0,$e0	;top front	b_bha2
 ; laser
bboss7sp18:
	dc.b	$00,$02
	spno	$f8,$0d,$2006,$e0
	spno	$f8,$0d,$2806,$00
 ; piece o'shit
bboss7sp19:
	dc.b	$00,$01
	spno	$f8,$02,$2000,$e0		; b1		add $60
 ; bomb
bboss7sp20:
	dc.b	$00,$04
	spno	$e8,$0a,$0066,$e8
	spno	$e8,$0a,$0866,$00
	spno	$00,$0a,$1066,$e8
	spno	$00,$0a,$1866,$00


 IFNZ 0

afbsp00:
; AF_B1            Hsize 016 Vsize 016
	dc.b	$00,$01
	spno	$00,$05,$0000,$1c
afbsp01:
; AF_B2            Hsize 016 Vsize 016
	dc.b	$00,$01
	spno	$00,$05,$0004,$1c


;
;	Map table
;
boss04sp00:
; B1               Hsize 008 Vsize 024
	dc.b	$00,$01

	spno	$f4,$02,$0000,$fc

boss04sp01:
; B2               Hsize 008 Vsize 024
	dc.b	$00,$01

	spno	$f4,$02,$0003,$fc

boss04sp02:
; LAZER            Hsize 064 Vsize 016
	dc.b	$00,$02

	spno	$f8,$0d,$0006,$e0
	spno	$f8,$0d,$0806,$00

boss04sp03:
; EGG1             Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$000e,$f4

boss04sp04:
; EGG2             Hsize 016 Vsize 024
	dc.b	$00,$01

	spno	$f4,$06,$0017,$f8

boss04sp05:
; EGG3             Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8,$09,$001d,$f4

boss04sp06:
; EGG4             Hsize 016 Vsize 024
	dc.b	$00,$01

	spno	$f4,$06,$0023,$f8

boss04sp07:
; EGG5             Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$0029,$f4

boss04sp08:
; EGG6             Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0032,$f0

boss04sp09:
; EGG7             Hsize 048 Vsize 048
	dc.b	$00,$04

	spno	$e8,$0a,$0042,$e8
	spno	$e8,$0a,$004b,$00
	spno	$00,$0a,$0054,$e8
	spno	$00,$0a,$005d,$00

boss04sp10:
; BOM              Hsize 048 Vsize 048
	dc.b	$00,$04

	spno	$e8,$0a,$0066,$e8
	spno	$e8,$0a,$0866,$00
	spno	$00,$0a,$1066,$e8
	spno	$00,$0a,$1866,$00


boss04sp11:
; EGG0             Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$006f,$f4

boss04sp12:
; EGG00            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0078,$f8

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