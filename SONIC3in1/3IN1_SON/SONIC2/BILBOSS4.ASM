;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	bboss4

;;;	xref	speedset_m	;@@@

	xref	patchg,actionsub
	xref	actwkchk,dualmodesub,dualmodesub2
	xref	vacumeguy,bossvac,frameout
	xref	sinset,soundset,scoreup
	xref	emycol_d,speedset2,random,speedset
	xref	bossbomb,speedset_m,actwkchk2
	xref	bosspatchg

	xref	divdevset,bgmrestart,animalcgset
	xref	atariridesub,ridechksub

RIGHTLIMITX	equ	$2c00
CAGEPAT		equ	64

*****************************************************************************************
*****************************************************************************************

 **  **    **   *     * *     * ******* ******          ******    ***     ****    ****  
 **  **   ****  **   ** **   **  **  **  **  **          **  **  ** **   **  **  **  ** 
 **  **   ****  *** *** *** ***  **      **  **          **  ** **   **  ***     ***    
 ******  **  ** ******* *******  ****    *****           *****  **   **   ***     ***   
 **  **  ****** ** * ** ** * **  **      ** **           **  ** **   **     ***     *** 
 **  ** **    ****   ** **   **  **  **  **  **          **  **  ** **   **  **  **  ** 
 **  ** **    ****   ** **   ** ******* ***   **        ******    ***     ****    ****  
                                                                                        
*****************************************************************************************
*****************************************************************************************
*------------ playerwk2 use
playerflag	equ	$2a		;1: playerflag
*-----------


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


cddattemp	equ	$39		;1
cddat2		equ	$3a		;1

PILLARHIT	equ	$00
SIDEBIT		equ	$01

bboss4:
	moveq	#0,d0
	move.b	r_no0_ms(a0),d0
	move.w	bboss4_move_tbl(pc,d0.w),d1
	jmp	bboss4_move_tbl(pc,d1.w)

bboss4_move_tbl:	;r_no0
	dc.w	bboss4init-bboss4_move_tbl	;bboss4init	
	dc.w	bboss4move-bboss4_move_tbl	;bboss move
	dc.w	bboss4pillar-bboss4_move_tbl	;the pillar

PILLARX		equ	$2Ae0			; middle 2ad8
PILLARY		equ	$488			; middleish

PILLARLLX	equ	PILLARX-128-16
PILLARRRX	equ	PILLARX+128+16

BOSSPOINTER	equ	$2a
BOSSPOINTER2	equ	$38

bboss4init:
	tst.l	divdevwk+0
	beq.s	?grpsetok
	rts
?grpsetok:
	tst.w	playermode
	bne.s	?skip1
      ; normal mode
	move.w	playerwk+xposi,d0
	cmp.w	#$2a60,d0
	blt	?out
	cmp.w	#$2b60,d0
	bgt	?out
	cmpi.b	#$81,playerwk2+playerflag
	beq	?startboss
	move.w	playerwk2+xposi,d0
	cmp.w	#$2a60,d0
	blt	?out
	cmp.w	#$2b60,d0
	bgt	?out
	IFNZ 0
		bra	?startboss
	      ; sonic only or miles only mode
	 ?skip1:
		cmpi.w	#3,playermode
		bcc.s	?startboss
		move.w	playerwk+xposi,d0
		cmp.w	#$2a60,d0
		blt	?out
		cmp.w	#$2b60,d0
		bgt	?out
	ENDIF
 ?skip1:
?startboss:

	move.b	#1,scrollshake

 ; The Boss
	move.w	#$03e0,sproffset(a0)
	move.l	#bboss4pat,patbase(a0)
	or.b	#af_scra,actflg(a0)	
	move.b	#$40/2,sprhsize_ms(a0)	
	move.b	#2,sprpri(a0)
	move.b	#word*1,r_no0_ms(a0)
	move.w	#PILLARX,xposi(a0)
	move.w	#PILLARY-$100,yposi(a0)
	move.w	#PILLARX,bxposi_m
	move.w	#PILLARY-$100,byposi_m
	bset.b	#af_manyspr,actflg(a0)
	move.b	#3,manysprcnt(a0)
	move.b	#$0f,colino(a0)
	move.b	#8,colicnt_ms(a0)
	move.b	#8,patno_ms(a0)			; ship
	move.w	#-$380,yspeed1(a0)
	clr.b	bossstate
    ; Heads
	move.w	#PILLARX,sprpositbl(a0)		;xposi	sprite2
	move.w	#PILLARY,sprpositbl+2(a0)	;yposi	sprite2
	move.b	#0,sprpositbl+5(a0)		;patno  sprite2

    ; Hammer
	move.w	#PILLARX,sprpositbl+6(a0)	;xposi	sprite3
	move.w	#PILLARY,sprpositbl+8(a0)	;yposi	sprite3
	move.b	#9,sprpositbl+11(a0)		;patno  sprite3

    ; Flames
	move.w	#PILLARX,sprpositbl+12(a0)	;xposi	sprite4
	move.w	#PILLARY,sprpositbl+14(a0)	;yposi	sprite4
	move.b	#6,sprpositbl+17(a0)		;patno  sprite4

	move.w	#$100,byspeed_m

 ; The Pillars
	jsr	actwkchk	;@@@	bsr	actwkchk
	bne.w	?out
	move.b	#bboss4_act,(a1)
	move.l	#bboss4pillarpat,patbase(a1)
	or.b	#af_scra,actflg(a1)
	move.w	#$03e0,sproffset(a1)	
	move.b	#$20/2,sprhsize(a1)	
	move.b	#4,sprpri(a1)		
	move.w	#PILLARLLX,xposi(a1)
	move.w	#PILLARY+136,yposi(a1)
	addq.b	#word*2,r_no0_ms(a1)
	move.l	a0,BOSSPOINTER(a1)
	move.b	#0,patno(a1)
	move.b	#2,sprpri(a1)
	move.b	#$40/2,sprvsize(a1)
	move.l	a1,a2
	jsr	actwkchk2	;@@@	bsr.w	actwkchk2
	bne.s	?out
	moveq	#0,d0
	move.w	#$40/4-1,d1
?loop:
	move.l	(a2,d0.w),(a1,d0.w)
	addq.w	#4,d0
	dbra	d1,?loop
	
	bset.b	#af_lrrev,actflg(a1)
	move.w	#PILLARRRX,xposi(a1)
?out	
	bsr	setupanim
	rts

setupanim:
	lea	bossanimbuffer,a2
	move.b	#$04,(a2)+		; lastmstno = 0, mstno = 4	ship
	move.b	#$00,(a2)+		; counter = 0, timer = 0
	move.b	#$00,(a2)+		; lastmstno = 1, msnto = 0	head
	move.b	#$00,(a2)+		; counter = 0, timer = 0
	move.b	#$02,(a2)+		; lastmstno = 0, msnto = 1	hammer
	move.b	#$00,(a2)+		; counter = 0, timer = 0		
	move.b	#$01,(a2)+		; lastmstno = 0, msnto = 2	afterburner
	move.b	#$00,(a2)+		; counter = 0, timer = 0
	rts


BOSSSTOPY	equ	$430		; REAL = $430

bboss4move:
	moveq	#0,d0
	move.b	r_no1_ms(a0),d0
	move.w	bboss4move_tbl(pc,d0.w),d1
	jmp	bboss4move_tbl(pc,d1.w)

bboss4move_tbl:	;r_no1_ms
	dc.w	bboss4enter-bboss4move_tbl
	dc.w	bboss4findpillar-bboss4move_tbl
	dc.w	bboss4hitpillar-bboss4move_tbl
	dc.w	bboss4transition-bboss4move_tbl
	dc.w	bboss4death-bboss4move_tbl
	dc.w	bboss4drop-bboss4move_tbl
	dc.w	bboss4runaway-bboss4move_tbl

bboss4enter:
	bsr	speedset_m
	bsr	boss4chkhit
	bsr	fixobjects

	cmpi.w	#BOSSSTOPY,byposi_m
	blt.s	?cnt
	move.w	#BOSSSTOPY,byposi_m
	add.b	#word,r_no1_ms(a0)
	move.w	#0,byspeed_m
	move.w	#-200,bxspeed_m
	st.b	variable1(a0)
?cnt
	lea	boss4chg,a1
	bsr	bosspatchg
	jmp	actionsub	;@@@	bra	actionsub

********************************************************************************

LEFTPILLARX	equ	PILLARX-48
RIGHTPILLARX	equ	PILLARX+48

bboss4findpillar:
	bsr	speedset_m
	bsr	boss4chkhit
	bsr	fixobjects

	tst.b	variable1(a0)
	bne.s	?cnt
	cmp.w	#RIGHTPILLARX,bxposi_m
	blt.s	?join
	bra.s	?laugh
?cnt	cmp.w	#LEFTPILLARX,bxposi_m
	bgt.s	?join
?laugh
	add.b	#word,r_no1_ms(a0)
	move.w	#0,bxspeed_m
?join
	lea	boss4chg,a1
	bsr	bosspatchg
	jmp	actionsub	;@@@	bra	actionsub

********************************************************************************

bboss4hitpillar:
	bsr	speedset_m
	bsr	boss4chkhit
	bsr	fixobjects

	cmpi.b	#$c0,boss_direc(a0)
	bne.s	?here
	lea	bossanimbuffer,a1
	and.b	#$f0,4(a1)			; change mstno to 3 of hammer
	or.b	#$03,4(a1)			;            
	addq.b	#word,r_no1_ms(a0)
	btst.b	#af_lrrev,actflg(a0)
	sne.b	variable1(a0)
	move.w	#30,btimer_ms
	move.b	#$bd,d0
	jsr	soundset	;@@@	bsr	soundset
?here
	lea	boss4chg,a1
	bsr	bosspatchg
	jmp	actionsub	;@@@	bra	actionsub

********************************************************************************

bboss4transition:
	cmpi.w	#20,btimer_ms
	bne.s	?skip
	bset.b	#PILLARHIT,variable2(a0)
	move.b	#1,bossstate
;;	move.b	#$cb,d0
;;	bsr	soundset
?skip:
	sub.w	#1,btimer_ms
	bpl.s	?join
	clr.b	bossstate
	move.b	#word*1,r_no1_ms(a0)
	bchg.b	#af_lrrev,actflg(a0)
	beq.s	?right
	move.w	#-200,bxspeed_m		;;;	ship speed
	bra.s	?join
?right
	move.w	#200,bxspeed_m		;;;
?join
	bsr	speedset_m
	bsr	boss4chkhit
	bsr	fixobjects
	lea	boss4chg,a1
	bsr	bosspatchg
	jmp	actionsub	;@@@	bra	actionsub

********************************************************************************
boss4chkhit:
	bsr	boss_ysub
	cmpi.b	#word*2,playerwk+r_no0	; sonic damage ?
	beq.s	?yesdamage
	cmpi.b	#word*2,playerwk2+r_no0	; fox damage ?
	bne.s	?skip
?yesdamage
	lea	bossanimbuffer,a1
	move.b	#$31,3(a1)			;  laugh heads
?skip
	cmp.b	#63,boss1_flag(a0)
	bne.s	?done
	lea	bossanimbuffer,a1
	move.b	#$c0,3(a1)			;  damage heads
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

	move.b	#64,boss1_flag(a0)	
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
	lea	bossanimbuffer,a1
	move.b	#$05,2(a1)			;  death heads
	move.b	#$00,3(a1)			;  death heads
	moveq	#CAGEPAT,d0		; cage pattern
	jsr	divdevset	;@@@	bsr	divdevset		; unpack cage charactor
	move.b	#5,sprpositbl+5(a0)		;set head to death
	rts

********************************************************************************

fixobjects:
	move.w	xposi(a0),d0
	move.w	yposi(a0),d1
	move.w	d0,sprpositbl(a0)		; heads
	move.w	d1,sprpositbl+2(a0)
	move.w	d0,sprpositbl+12(a0)		; flame
	move.w	d1,sprpositbl+14(a0)

	tst.b	bflag2(a0)
	bne.s	?flyaway
	move.w	d0,sprpositbl+6(a0)		; hammer
	move.w	d1,sprpositbl+8(a0)
	move.w	d1,yposi1(a0)
	rts
?flyaway	
	cmp.w	#60*2,btimer_ms
	bgt.s	?done
	sub.w	#1,sprpositbl+6(a0)		; hammer
	move.l	yposi1(a0),d0
	move.w	yspeed1(a0),d1
	addi.w	#$0038,yspeed1(a0)
	ext.l	d1
	asl.l	#8,d1
	add.l	d1,d0
	move.l	d0,yposi1(a0)
	move.w	yposi1(a0),sprpositbl+8(a0)	; hammer
	cmp.w	#$540,sprpositbl+8(a0)
	blt.s	?done
	move.w	#0,yspeed1(a0)
?done
	rts
********************************************************************************
 IFNZ 0
bosspatchg:
	moveq	#0,d6
	move.l	a1,a4
	lea	bossanimbuffer,a2
	lea	patno_ms(a0),a3
	tst.b	(a3)			; if patno_ms = 0, nothing to display
	bne.s	?here
	addq	#2,a2
	bra.s	?skip
?here
	bsr	?loop
?skip
	moveq	#0,d6
	move.b	manysprcnt(a0),d6
	subq	#1,d6
	bmi.s	?out
	lea	sprpositbl+5(a0),a3
?loop
	move.l	a4,a1
	moveq	#0,d0
	moveq	#0,d1
	moveq	#0,d2
	moveq	#0,d4
	move.b	(a2)+,d0		; last mstno / mstno
	move.b	d0,d1
	lsr.b	#4,d1			; d1 = last
	and.b	#$0f,d0			; d0 = current
	move.b	d0,d2
	cmp.b	d0,d1
	beq.s	?jump0
	st	d4
?jump0
	move.b	d0,d5
	lsl.b	#4,d5
	or.b	d0,d5			; d5 = last mstno / mstno

	move.b	(a2)+,d0		; counter / timer
	move.b	d0,d1			; d1 = counter
	lsr.b	#4,d1
	tst.b	d4
	beq.s	?cc
	moveq	#0,d0
	moveq	#0,d1
?cc	and.b	#$f,d0			; d0 = timer
	sub.b	#1,d0	
	bpl.s	?end
	add.w	d2,d2			; d2 = mstno
	adda.w	(a1,d2.w),a1
	move.b	(a1),d0			; timer
	move.b	1(a1,d1.w),d2
	bmi.s	?sub
?send	
	and.b	#$7f,d2
	move.b	d2,(a3)
?send2
	add.b	#1,d1
?end
	lsl.b	#4,d1
	or.b	d1,d0
	move.b	d0,-1(a2)		; counter/ timer
	move.b	d5,-2(a2)		; last mstno/ mstno
	add.w	#6,a3
	dbra	d6,?loop
?out
	rts

?sub	addq.b	#1,d2
	bne.s	?sub2
	move.b	#0,d1		; counter
	move.b	1(a1),d2	; patno
	bra.s	?send
?sub2:
	addq.b	#1,d2
	bne.b	?sub3
;-2 add 1 to routine
	add.b	#word,r_no1_ms(a0)	; set the routine number
	rts
?sub3
	addq.b	#1,d2
	bne.b	?sub4
;-3 change mstno to next number in list
	and.b	#$f0,d5
	or.b	2(a1,d1.w),d5
	bra.s	?end
?sub4
	addq.b	#1,d2
	bne.b	?sub5
;-4 loop back to next number in list (not to beginning)
	moveq	#0,d3
	move.b	2(a1,d1.w),d1		; counter
	move.b	1(a1,d1.w),d2		; patno
	bra.s	?send
?sub5
	rts
 ENDIF
********************************************************************************
bboss4death:
	st	bflag2(a0)
	subq.w	#1,btimer_ms
	bmi.s	?jump
	bsr	bossbomb	
	bra.s	?done
?jump
	move.b	#3,manysprcnt(a0)		; get rid of the flames
	lea	bossanimbuffer,a2
	move.b	#$01,4(a2)		; lastmstno = 0, msnto = 2	afterburner
	move.b	#$00,5(a2)		; counter = 0, timer = 0

	move.b	#$00,2(a2)			;  wind head
	move.b	#$00,3(a2)
	bset.b	#af_lrrev,actflg(a0)	
	clr.w	bxspeed_m		
	clr.w	byspeed_m		
	addq.b	#word,r_no1_ms(a0)		
	move.w	#-18,btimer_ms			; 38
?done
	move.w	byposi_m,yposi(a0)
	move.w	bxposi_m,xposi(a0)
	lea	boss4chg,a1
	bsr	bosspatchg
	bsr	fixobjects
	jmp	actionsub	;@@@	bra	actionsub

bboss4drop:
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
		lea	boss4chg,a1
		bsr	bosspatchg
		bsr	fixobjects
		jmp	actionsub	;@@@		bra	actionsub


bboss4runaway:	
	move.w	#$400,bxspeed_m	
	move.w	#-$040,byspeed_m	
	cmpi.w	#RIGHTLIMITX,scralim_right
	bcc.b	?jump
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
	lea	boss4chg,a1
	bsr	bosspatchg
	bsr	fixobjects
	jmp	actionsub	;@@@	bra	actionsub
?frameout:
	jmp	frameout

********************************************************************************
********************************************************************************

;; 0 = right

timer		equ	$30		;2
actwkadr	equ	$34		;4:
shake		equ	$38		;1

bboss4pillar:
	moveq	#0,d0
	move.l	BOSSPOINTER(a0),a1
	cmp.b	#word*4,r_no1_ms(a1)
	blt.s	?cnt
	move.b	#word*2,r_no1(a0)
?cnt
	move.b	r_no1(a0),d0
	move.w	bboss4pillar_tbl(pc,d0.w),d1
	jmp	bboss4pillar_tbl(pc,d1.w)

bboss4pillar_tbl:	;r_no1
	dc.w	bboss4pillar0-bboss4pillar_tbl		;0	rise
	dc.w	bboss4pillar1-bboss4pillar_tbl		;1	sit
	dc.w	bboss4pillardie-bboss4pillar_tbl	;2	die
	dc.w	bboss4arrow-bboss4pillar_tbl		;3	arrow
	dc.w	bboss4pillareye-bboss4pillar_tbl	;4	eye

bboss4pillar0:
	bsr	ridechk
	move.b	systemtimer+3,d0
	andi.b	#31,d0
	bne.s	?skip
	move.w	#$e1,d0			*ground up down se
	jsr	soundset	;@@@	bsr	soundset
?skip:
	sub.w	#1,yposi(a0)
	cmp.w	#PILLARY,yposi(a0)
	bgt.s	?out
	addq.b	#word,r_no1(a0)
	move.b	#0,scrollshake
?out
	jmp	actionsub	;@@@	bra	actionsub

bboss4pillar1:
	bsr	ridechk
	move.l	BOSSPOINTER(a0),a3
	btst.b	#PILLARHIT,variable2(a3)
	beq.s	?cnt
	tst.b	variable1(a3)
	beq.s	?left
	btst.b	#af_lrrev,actflg(a0)
	beq.s	?cnt
	bra.s	?go
?left	
	btst.b	#af_lrrev,actflg(a0)
	bne.s	?cnt
?go
	bclr.b	#PILLARHIT,variable2(a3)
	bsr	makeeyearrow
	st	shake(a0)
?cnt
	bsr	chkshake
	jmp	actionsub	;@@@	bra	actionsub

chkshake:
	tst.b	shake(a0)
	beq.s	?out
	tst.w	timer(a0)
	bgt.s	?sub
	move.w	#31,timer(a0)
?sub
	sub.w	#1,timer(a0)
	bgt.s	?done
	sf	shake(a0)	
	move.w	#0,timer(a0)
	tst.b	variable1(a3)
	bne.s	?right
	move.w	#PILLARLLX,xposi(a0)
	bra.s	?here
?right
	move.w	#PILLARRRX,xposi(a0)
?here
	move.w	#PILLARY,yposi(a0)
	bra.s	?out
?done
	move.w	#PILLARLLX,d1
	tst.b	variable1(a3)
	beq.s	?ok
	move.w	#PILLARRRX,d1
?ok
	move.b	systemtimer+3,d0
	and.w	#$1,d0
	add.w	d0,d0
	add.w	tbl(pc,d0.w),d1
	move.w	d1,xposi(a0)
	move.w	#PILLARY,d1
	add.w	tbl(pc,d0.w),d1
	move.w	d1,yposi(a0)
?out
	rts

tbl:
	dc.w	$0001,-$0001

 ; the eye/arrow
makeeyearrow:
	jsr	actwkchk			; the eye	;@@@	bsr	actwkchk			; the eye
	bne.w	?out

	move.b	#bboss4_act,actno(a1)		; boss act
	move.b	#word*2,r_no0_ms(a1)		; but with pillar mstno0
	move.b	#word*4,r_no1(a1)		; and eye mstno1
	move.l	#bboss4pillarpat,patbase(a1)
	move.w	#$03e0,sproffset(a1)
	or.b	#af_scra,actflg(a1)

	moveq	#0,d6
	move.b	#2,patno(a1)			; the eye normal
	move.w	#$2a6a,xposi(a1)		; the eye left x position
	tst.b	variable1(a3)
	beq.s	?join

	st	d6
	move.w	#$2b56,xposi(a1)		; the eye right x position
	bset.b	#af_lrrev,actflg(a1)
?join
	move.w	#40,timer(a1)
	jsr	random	;@@@	bsr	random
	and.w	#$3,d0
	add.w	d0,d0
	move.w	eyetable(pc,d0.w),yposi(a1)	; the eye y
	move.l	a1,a2

	jsr	actwkchk			; the arrow	;@@@	bsr	actwkchk			; the arrow
	bne.s	?out
	move.b	#bboss4_act,actno(a1)		; boss act
	move.b	#word*2,r_no0_ms(a1)		; but with pillar mstno0
	move.b	#word*3,r_no1(a1)		; and arrow mstno1
	move.l	a2,actwkadr(a1)
	move.b	d6,userflag(a1)			; 0 = left ; set means right
	move.l	a3,BOSSPOINTER2(a1)
?out
	rts

eyetable:
	dc.w	$458,$478,$498,$4b8

bboss4pillardie:
	move.b	#1,scrollshake
	add.w	#1,yposi(a0)
	cmp.w	#PILLARY+136,yposi(a0)
	blt.s	?out
	move.b	#0,scrollshake
	jmp	frameout	;@@@	bra	frameout
?out
	jmp	actionsub	;@@@	bra	actionsub
	
bboss4pillareye:
	sub.w	#1,timer(a0)
	beq	frameout_	;@@@	beq	frameout
	jmp	actionsub	;@@@	bra	actionsub

; d1 = x length
; d2 = y length
; d3 = y offset
; d4 = xposi
;PILLARX		equ	$2AD8			; middle
;PILLARY		equ	$488			; middleish

ridechk:
	move.w	#($30+22)/2,d1
	move.w	#$88/2,d2
	move.w	#$88/2+1,d3
	move.w	xposi(a0),d4
	move.w	yposi(a0),-(sp)
	add.w	#4,yposi(a0)
	jsr	atariridesub	;@@@	bsr	atariridesub
	move.w	(sp)+,yposi(a0)
	rts
********************************************************************************
********************************************************************************

r_no2	equ	$2a
atimer	equ	$30

bboss4arrow:
	moveq	#0,d0
	move.l	BOSSPOINTER2(a0),a1	
	cmp.b	#word*4,r_no1_ms(a1)
	blt.s	?cnt
	move.b	#word*3,r_no2(a0)
?cnt
	move.b	r_no2(a0),d0
	move.w	bboss4arrow_tbl(pc,d0.w),d1
	jmp	bboss4arrow_tbl(pc,d1.w)

bboss4arrow_tbl:	;r_no2
	dc.w	bboss4arrowinit-bboss4arrow_tbl		; 0
	dc.w	bboss4arrowmove-bboss4arrow_tbl		; 1
	dc.w	bboss4arrowwiggle-bboss4arrow_tbl	; 2
	dc.w	bboss4arrowfall-bboss4arrow_tbl		; 3
	dc.w	bboss4arrowdie-bboss4arrow_tbl		; 4

bboss4arrowinit:
	move.l	#bboss4pillarpat,patbase(a0)		
	move.w	#$03e0,sproffset(a0)	
	or.b	#af_scra,actflg(a0)	
	move.b	#$120/2,sprhsize_ms(a0)	
	move.b	#4,sprpri(a0)		
	addq.b	#word,r_no2(a0)
	move.l	actwkadr(a0),a1
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	move.w	#4,yspeed(a0)
	move.b	#4,patno(a0)
	add.w	#9,yposi(a0)
	tst.b	userflag(a0)
	beq.s	?left
	bset	#cd_left,cddat(a0)
	bset.b	#af_lrrev,actflg(a0)
	move.w	#-3,xspeed(a0)			;;;;; arrow speed
	bra.s	?join
?left	move.w	#3,xspeed(a0)
?join
	move.b	#$80+48,colino(a0)
	rts	

LEFTEDGE	equ	PILLARX-105
RIGHTEDGE	equ	PILLARX+105
OFFBOTTOM	equ	$4f0

bboss4arrowmove:
	btst	#cd_die,cddat(a0)
	beq.s	?cnt
	move.b	#word*4,r_no2(a0)
?cnt
	move.w	xposi(a0),d0
	add.w	xspeed(a0),d0
	tst.w	xspeed(a0)
	bpl.s	?right
	cmp.w	#LEFTEDGE,d0
	bgt.s	?done
	move.w	#LEFTEDGE,d0
	bra.s	?out	
?right
	cmp.w	#RIGHTEDGE,d0
	blt.s	?done
	move.w	#RIGHTEDGE,d0
?out
	add.b	#word,r_no2(a0)
	move.w	d0,xposi(a0)
	move.b	#$dd,d0
	jsr	soundset	;@@@	bsr	soundset
	jmp	actionsub	;@@@	bra	actionsub
?done
	move.w	d0,xposi(a0)
	jmp	actionsub	;@@@	bra	actionsub

bboss4arrowwiggle:
	move.b	#0,colino(a0)
	btst	#cd_die,cddat(a0)
	beq.s	?cnt
	add.b	#word,r_no2(a0)
?cnt
	bsr	standchk
	lea	bboss4pillarchg,a1
	jsr	patchg	;@@@	bsr	patchg
	jmp	actionsub	;@@@	bra.w	actionsub

bboss4arrowfall:
	bsr	fallchk
	move.w	yposi(a0),d0
	add.w	yspeed(a0),d0
	cmp.w	#OFFBOTTOM,d0
	bgt.w	frameout_	;@@@	bgt.w	frameout
	move.w	d0,yposi(a0)
	jmp	actionsub	;@@@	bra	actionsub

bboss4arrowdie:
frameout_:	jmp	frameout	;@@@	bra	frameout

standchk:
	tst.w	atimer(a0)
	bne.s	?done
	move.w	#($20+22)/2,d1
	move.w	#$2/2,d2
	move.w	#$2/2+1,d3
	move.w	xposi(a0),d4
	jsr	ridechksub	;@@@	bsr	ridechksub
	btst	#cd_rideon,cddat(a0)
	beq.s	?out
	move.w	#31,atimer(a0)
?done
	sub.w	#1,atimer(a0)
	bne.s	?out
	move.b	#word*3,r_no2(a0)
?out
	rts

fallchk:
	bclr.b	#cd_rideon,cddat(a0)
	beq.b	?jump
	lea	playerwk,a1
	bsr.b	?sub
?jump:
	bclr.b	#cd_rideon2,cddat(a0)
	beq.b	?jump1
	lea	playerwk2,a1
?sub
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a1)
?jump1
	rts


********************************************************************************
********************************************************************************

bboss4pillarchg:
	dc.w	bboss4pillarchg0-bboss4pillarchg
	dc.w	bboss4pillarchg1-bboss4pillarchg

bboss4pillarchg0:
	dc.b	2-1
	dc.b	4,6,5,4,6,4,5,4,6,4
	dc.b	4,6,5,4,6,4,5,4,6,4,-3,1
bboss4pillarchg1:
	dc.b	16-1
	dc.b	4,4,4,4,4,4,4,4,4,4
	dc.b	4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,-7
;;;	even

bboss4pillarpat:
	dc.w	pbboss0fsp00-bboss4pillarpat		;
	dc.w	pbboss0fsp01-bboss4pillarpat
	dc.w	pbboss0fsp02-bboss4pillarpat
	dc.w	pbboss0fsp03-bboss4pillarpat
	dc.w	pbboss0fsp04-bboss4pillarpat
	dc.w	pbboss0fsp05-bboss4pillarpat
	dc.w	pbboss0fsp06-bboss4pillarpat

 ; Pillar with 5 pieces
pbboss0fsp00:
	dc.b	$00,$05
	spno	$28,$0f,$2088,$00
	spno	$08,$0f,$2088,$00
	spno	$e8,$0f,$2088,$00
	spno	$c8,$0f,$2088,$00
	spno	$c0,$0c,$2084,$00
 ; Pillar with 5 pieces flipped
pbboss0fsp01:
 IFNZ 0
	dc.b	$00,$05
	spno	$28,$0f,$288b,$f0
	spno	$08,$0f,$288b,$f0
	spno	$e8,$0f,$288b,$f0
	spno	$c8,$0f,$288b,$f0
	spno	$c0,$0c,$2887,$f0
 ENDIF
 ; The eye
pbboss0fsp02:
	dc.b	$00,$01
	spno	$fc,$04,$2098,$f8
 ; The eye flipped
pbboss0fsp03:
 IFNZ 0
	dc.b	$00,$01
	spno	$fc,$04,$289b,$f8
 ENDIF
 ; The arrow
pbboss0fsp04:
	dc.b	$00,$01
	spno	$fc,$0c,$209a,$f0
pbboss0fsp05:
	dc.b	$00,$01
	spno	$fc,$0c,$209e,$f0
pbboss0fsp06:
	dc.b	$00,$01
	spno	$fc,$0c,$20a2,$f0

********************************************************************************
********************************************************************************

boss4chg:
	dc.w	boss4chg00-boss4chg	;headinwind
	dc.w	boss4chg01-boss4chg	;afterburner
	dc.w	boss4chg02-boss4chg	;hammer
	dc.w	boss4chg03-boss4chg	;hammer
	dc.w	boss4chg04-boss4chg	; ship
	dc.w	boss4chg05-boss4chg	; death head

 ;heads in wind
boss4chg00:
	dc.b	8-1
	dc.b	0,1,-1,2,3,2,3,2,3,2,3,-1,4,4,4,4,4,4,4,4,-1
	;	0 nor  3 laugh            12 damage   
 ;afterburner
boss4chg01:
	dc.b	2-1
	dc.b	6,7,-1
 ;hammer
boss4chg02:
	dc.b	16-1
	dc.b	9,-1
boss4chg03:
	dc.b	3-1
	dc.b	10,10,11,11,11,11,11,10,10,-3,2	
 ;ship
boss4chg04:
	dc.b	16-1
	dc.b	8,-1
boss4chg05:
	dc.b	8-1
	dc.b	5,-1

;;;	even

********************************************************************************
bboss4pat:
	dc.w	boss4sp00-bboss4pat
	dc.w	boss4sp01-bboss4pat
	dc.w	boss4sp02-bboss4pat
	dc.w	boss4sp03-bboss4pat
	dc.w	boss4sp04-bboss4pat
	dc.w	boss4sp05-bboss4pat
	dc.w	boss4sp06-bboss4pat
	dc.w	boss4sp07-bboss4pat
	dc.w	boss4sp08-bboss4pat
	dc.w	boss4sp09-bboss4pat
	dc.w	boss4sp10-bboss4pat
	dc.w	boss4sp11-bboss4pat
		
 ; The heads
boss4sp00:
	dc.b	$00,$02
	spno	$e8,$0d,$0150,$e8	;top mid	b_bhb1 $120
	spno	$e8,$05,$0148,$d8	;top front	b_bha1
boss4sp01:
	dc.b	$00,$02
	spno	$e8,$0d,$0158,$e8	;top mid	b_bhb2
	spno	$e8,$05,$0148,$d8	;top front	b_bha1
boss4sp02:
	dc.b	$00,$02
	spno	$e8,$0d,$0160,$e8	;top mid	b_bhb3
	spno	$e8,$05,$014c,$d8	;top front	b_bha2
boss4sp03:
	dc.b	$00,$02
	spno	$e8,$0d,$0168,$e8	;top mid	b_bhb4
	spno	$e8,$05,$014c,$d8	;top front	b_bha2
boss4sp04:
	dc.b	$00,$02
	spno	$e8,$0d,$0170,$e8	;top mid	b_bhb5
	spno	$e8,$05,$014c,$d8	;top front	b_bha2
boss4sp05:
	dc.b	$00,$02
	spno	$e8,$0d,$0178,$e8	;top mid	b_bhb6
	spno	$e8,$05,$014c,$d8	;top front	b_bha2

 ; The afterburner
boss4sp06:	
	dc.b	$00,$02
	spno	$18,$05,$007e,$e8
	spno	$18,$05,$007e,$08
boss4sp07:	
	dc.b	$00,$02
	spno	$18,$04,$0082,$e8
	spno	$18,$04,$0082,$08

 ; The ship
boss4sp08:
	dc.b	$00,$07
	spno	$d8,$05,$0140,$fa	;top		b_bm5
	spno	$e8,$05,$0144,$08	;top back	b_bm6
	spno	$00,$00,$206f,$d0	;bottom front	arm00	 add $60
	spno	$f8,$06,$2070,$d8
	spno	$f8,$0f,$2128,$e8	;bottom mid	b_bm3	 no add
	spno	$f8,$07,$2076,$e8	;afterburner	bust
	spno	$f8,$07,$2076,$08	;afterburner	bust

 ; The hammers
boss4sp09:
	dc.b	$00,$05
	spno	$ea,$0f,$2000,$9c
	spno	$d2,$0a,$2010,$a4
	spno	$d2,$0b,$2019,$bc
	spno	$f2,$05,$2025,$bc
	spno	$f8,$05,$2065,$c0	;bottom front	arm1	 add $60
boss4sp10:
	dc.b	$00,$05
	spno	$f1,$0f,$2029,$9d
	spno	$d9,$0a,$2039,$a5
	spno	$e1-8,$07,$2042,$c5-8
	spno	$f1+8,$02,$204a,$bd
	spno	$f8,$05,$2069,$c0	; bottom front 	arm2
boss4sp11:
	dc.b	$00,$03
	spno	$ec,$0f,$204d,$a0
	spno	$0c,$0d,$205d,$a0
	spno	$00,$04,$206d,$c0	; bottom front	arm3

 IFNZ 0
;
;	Map table
;
bossbasp02:
; B_BM3            Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0008,$f0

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
boss0fsp00:
; HANMER-1         Hsize 056 Vsize 056
	dc.b	$00,$04

	spno	$fc,$0f,$0000,$e4
	spno	$e4,$0a,$0010,$ec
	spno	$e4,$0b,$0019,$04
	spno	$04,$05,$0025,$04

boss0fsp01:
; HANMER-2         Hsize 048 Vsize 056
	dc.b	$00,$04

	spno	$fc,$0f,$0029,$e8
	spno	$e4,$0e,$0039,$f0
	spno	$ec,$02,$0045,$10
	spno	$fc,$03,$0048,$08

boss0fsp02:
; HANMER-3         Hsize 032 Vsize 048
	dc.b	$00,$02

	spno	$e8,$0f,$004c,$f0
	spno	$08,$0d,$005c,$f0

boss0fsp03:
; ARM-1            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0064,$f8

boss0fsp04:
; ARM-2            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0068,$f8

boss0fsp05:
; ARM-3            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$006c,$f8

boss0fsp06:
; ARM-00           Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$0070,$f4

boss0fsp07:
; BUST             Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$f0,$07,$0079,$f8

boss0fsp08:
; BF-1             Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0081,$f8

boss0fsp09:
; BF-2             Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$fc,$04,$0085,$f8

boss0fsp10:
; ST-1             Hsize 032 Vsize 008
	dc.b	$00,$01

	spno	$fc,$0c,$0087,$f0

boss0fsp11:
; ST-2             Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$008b,$f0

boss0fsp12:
; ST-3             Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$fc,$04,$009b,$f8

boss0fsp13:
; ARROW-1          Hsize 032 Vsize 008
	dc.b	$00,$01

	spno	$fc,$0c,$009d,$f0

boss0fsp14:
; ARROW-2          Hsize 032 Vsize 008
	dc.b	$00,$01

	spno	$fc,$0c,$00a1,$f0

boss0fsp15:
; ARROW-3          Hsize 032 Vsize 008
	dc.b	$00,$01

	spno	$fc,$0c,$00a5,$f0

boss0fsp16:
; B_BM3            Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$00a9,$f0

boss0fsp17:
; B_BM5            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$00b9,$f8

boss0fsp18:
; B_BM6            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$00bd,$f8

boss0fsp19:
; B_BHA1           Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$00c1,$f8

boss0fsp20:
; B_BHA2           Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$00c5,$f8

boss0fsp21:
; B_BHB1           Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$00c9,$f0

boss0fsp22:
; B_BHB2           Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$00d1,$f0

boss0fsp23:
; B_BHB3           Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$00d9,$f0

boss0fsp24:
; B_BHB4           Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$00e1,$f0

boss0fsp25:
; B_BHB5           Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$00e9,$f0

boss0fsp26:
; B_BHB6           Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$00f1,$f0

 ENDIF
