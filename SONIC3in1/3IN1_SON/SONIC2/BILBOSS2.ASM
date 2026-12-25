;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	bboss2

	xref	actwkchk2,patchg,actionsub,frameout,frameoutchk,bossbomb,frameout2
	xref	speedset2,sinset,soundset,scoreup,emycol_d,speedset2
	xref	actwkchk,random,speedset,dualmodesub,dualmodesub2	;@@@,soundset
	xref	divdevset,bgmrestart,animalcgset

RIGHTLIMITX	equ	$2ab0
CAGEPAT		equ	64
********************************************************************************
********************************************************************************

 **  ** ******* ****     ******           ****     **   ******  
 **  **  **  **  **        **            **  **   ****   **  ** 
 **  **  **      **        **           **        ****   **  ** 
 ******  ****    **        **           **       **  **  *****  
 **  **  **      **   *    **           **       ******  ** **  
 **  **  **  **  **  **    **            **  ** **    ** **  ** 
 **  ** ******* *******  ******           ****  **    *****   **

********************************************************************************
********************************************************************************
r_no2		equ	$2c
bflag1		equ	$2d		;1: bit flag
bflag2		equ	$2e		;1: flag where bits mean dif. things
xposi_m		equ	$30		;4:
actwkadr	equ	$34		;4:
yposi_m		equ	$38		;4
boss1_time	equ	$3c		;2:
boss1_flag	equ	$3e		;1:
boss_direc	equ	$3f		;1:
timer		equ	$2a		;2
yvar		equ	$2e		;2:

 ; for bflag1
JOINEDBIT	equ	$0
MOVEBIT		equ	$1
TAKEOFFBIT	equ	$2
FIREBIT		equ	$3

JOINY		equ	$41e
JOINX		equ	$29d0
OFFSCREENLEFT	equ	$28a0		; 2720
OFFSCREENRIGHT	equ	$2b08

BOSSSTARTX	equ	$2af0
BOSSSTARTY	equ	$378		; $2c0
                                                                
STICKTOBOSS	equ	word*2
CARBODY		equ	word*3
TIREMOVE	equ	word*4
DRILL		equ	word*5
GROWROTORS	equ	word*6

********************************************************************************

bboss2:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	bboss2_move_tbl(pc,d0.w),d1
	jmp	bboss2_move_tbl(pc,d1.w)

bboss2_move_tbl:	;r_no0
	dc.w	bboss2init-bboss2_move_tbl	;bboss2init	
	dc.w	bboss2move-bboss2_move_tbl	;movement
	dc.w	sticktoboss-bboss2_move_tbl
	dc.w	carbody-bboss2_move_tbl
	dc.w	tiremove-bboss2_move_tbl
	dc.w	drill-bboss2_move_tbl
	dc.w	growrotors-bboss2_move_tbl
	dc.w	bossbatop-bboss2_move_tbl	;bossbatop

bboss2init:
    ; The Base of the ship
	move.l	#bossbapat,patbase(a0)	
	move.w	#$23a0,sproffset(a0)	
	or.b	#af_scra,actflg(a0)	
	move.b	#$81,userflag(a0)
	move.w	#$29d0,xposi(a0)		; the car
	move.w	#$426,yposi(a0)		; the car
	move.b	#$40/2,sprhsize(a0)	
	move.b	#$28/2,sprvsize(a0)
	move.b	#4,sprpri(a0)		
	move.b	#$0f,colino(a0)
	move.b	#8,colicnt(a0)
	addq.b	#word,r_no0(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)

	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	jsr	actwkchk2
	bne.w	?worknai0
	
    ; The Top of the ship (Robotnic's head)
	move.b	#bboss2_act,actno(a1)
	move.l	a0,actwkadr(a1)
	move.l	a1,actwkadr(a0)
	move.l	#bossbapat,patbase(a1)
	move.w	#$03a0,sproffset(a1)
	move.b	#af_scra,actflg(a1)	
	move.b	#$40/2,sprhsize(a1)	
	move.b	#4,sprpri(a1)		
	move.l	xposi(a0),xposi(a1)
	move.l	yposi(a0),yposi(a1)
	move.b	#word*7,r_no0(a1)		****
	move.b	#1,mstno(a1)
	move.b	actflg(a0),actflg(a1)
?worknai0
	jsr	actwkchk2
	bne.s	?worknai1
    ; The Driller-car
	move.b	#bboss2_act,actno(a1)
	move.l	a0,actwkadr(a1)			; the bosses address into the hose
	move.l	#bossdrillpat,patbase(a1)
	move.w	#$0400,sproffset(a1)	
	jsr	dualmodesub2	;@@@	bsr.w	dualmodesub2
	move.b	#af_scra,actflg(a1)
	move.b	#$60/2,sprhsize(a1)	
	move.b	#$20/2,sprvsize(a1)
	move.b	#3,sprpri(a1)
	move.w	#BOSSSTARTX,xposi(a1)
	move.l	yposi(a0),yposi(a1)
	move.b	#CARBODY,r_no0(a1)	

?worknai1
	bsr	makewheels
	sub.w	#8,yposi_m(a0)
	move.w	#BOSSSTARTX,xposi(a0)
	move.w	#BOSSSTARTY-$80,yposi(a0)

	jsr	actwkchk2
	bne.s	?worknai2
    ; The rotor/blades 
	move.b	#bboss2_act,actno(a1)
	move.l	a0,actwkadr(a1)			; the bosses address into the rotor
	move.l	#bosshelipat,patbase(a1)	**
	move.w	#$256c,sproffset(a1)	**
	jsr	dualmodesub2	;@@@	bsr.w	dualmodesub2
	move.b	#af_scra,actflg(a1)
	move.b	#$80/2,sprhsize(a1)	
	move.b	#3,sprpri(a1)			
	move.l	xposi(a0),xposi(a1)
	move.l	yposi(a0),yposi(a1)
	move.w	#30,timer(a1)
	move.b	#STICKTOBOSS,r_no0(a1)		****
?worknai2
	rts
	
makewheels:
	jsr	actwkchk2
	bne.s	?worknai1
    ; The back tire
	move.b	#bboss2_act,actno(a1)
	move.l	a0,actwkadr(a1)			; the bosses address into the rotor blade
	move.l	#bossdrillpat,patbase(a1)
	move.w	#$2400,sproffset(a1)
	jsr	dualmodesub2	;@@@	bsr.w	dualmodesub2
	move.b	#af_scra,actflg(a1)
	move.b	#$20/2,sprhsize(a1)	
	move.b	#2,sprpri(a1)
	move.b	#16,sprvs(a1)
	move.b	#16,sprhs(a1)
	move.w	#BOSSSTARTX,xposi(a1)
	move.l	yposi(a0),yposi(a1)
	add.w	#28,xposi(a1)
	add.w	#12,yposi(a1)
;;;;	move.w	#-$200,xspeed(a1)
	move.b	#TIREMOVE,r_no0(a1)		****
	move.b	#4,patno(a1)
	move.b	#1,mstno(a1)
	move.w	#10,timer(a1)
	move.b	#0,userflag(a1)
?worknai1
	jsr	actwkchk2
	bne.s	?worknai2
    ; The front tire
	move.b	#bboss2_act,actno(a1)
	move.l	a0,actwkadr(a1)			; the bosses address into the rotor blade
	move.l	#bossdrillpat,patbase(a1)	**
	move.w	#$2400,sproffset(a1)	**
	jsr	dualmodesub2	;@@@	bsr.w	dualmodesub2
	move.b	#af_scra,actflg(a1)
	move.b	#$20/2,sprhsize(a1)	
	move.b	#2,sprpri(a1)
	move.b	#16,sprvs(a1)
	move.b	#16,sprhs(a1)
	move.w	#BOSSSTARTX,xposi(a1)
	move.l	yposi(a0),yposi(a1)
	add.w	#-12,xposi(a1)
	add.w	#12,yposi(a1)
;;;;	move.w	#-$200,xspeed(a1)
	move.b	#TIREMOVE,r_no0(a1)		****
	move.b	#4,patno(a1)
	move.b	#1,mstno(a1)
	move.w	#10,timer(a1)
	move.b	#1,userflag(a1)
?worknai2
	jsr	actwkchk2
	bne.s	?worknai3
    ; The front hidden tire
	move.b	#bboss2_act,actno(a1)
	move.l	a0,actwkadr(a1)			; the bosses address into the rotor blade
	move.l	#bossdrillpat,patbase(a1)	**
	move.w	#$2400,sproffset(a1)	**
	jsr	dualmodesub2	;@@@	bsr.w	dualmodesub2
	move.b	#af_scra,actflg(a1)
	move.b	#$20/2,sprhsize(a1)	
	move.b	#3,sprpri(a1)			
	move.b	#16,sprvs(a1)
	move.b	#16,sprhs(a1)
	move.w	#BOSSSTARTX,xposi(a1)
	move.l	yposi(a0),yposi(a1)
	add.w	#-44,xposi(a1)
	add.w	#12,yposi(a1)
;;;;	move.w	#-$200,xspeed(a1)
	move.b	#TIREMOVE,r_no0(a1)
	move.b	#6,patno(a1)
	move.b	#2,mstno(a1)
	move.w	#10,timer(a1)
	move.b	#2,userflag(a1)
?worknai3
	jsr	actwkchk2
	bne.s	?worknai4
    ; The drill
	move.b	#bboss2_act,actno(a1)
	move.l	a0,actwkadr(a1)			; the bosses address into the rotor blade
	move.l	#bossdrillpat,patbase(a1)	**
	move.w	#$2400,sproffset(a1)	**
	jsr	dualmodesub2	;@@@	bsr.w	dualmodesub2
	move.b	#af_scra,actflg(a1)
	move.b	#$40/2,sprhsize(a1)	
	move.b	#2,sprpri(a1)
	move.w	#BOSSSTARTX,xposi(a1)
	move.l	yposi(a0),yposi(a1)
	add.w	#-54,xposi(a1)
	add.w	#8,yposi(a1)
	move.b	#DRILL,r_no0(a1)
	move.b	#1,patno(a1)
	move.b	#0,mstno(a1)
?worknai4
	rts

******************************************************************************************
******************************************************************************************

bboss2move:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	bboss2move_tbl(pc,d0.w),d1
	jmp	bboss2move_tbl(pc,d1.w)
	
bboss2move_tbl:
	dc.w	moveonscreen-bboss2move_tbl		; 0*word
	dc.w	joincar-bboss2move_tbl
	dc.w	movecar-bboss2move_tbl
	dc.w	deathstart-bboss2move_tbl
	dc.w	deathdrop-bboss2move_tbl
	dc.w	flyaway-bboss2move_tbl


moveonscreen:
;;	cmp.w	#$28f0,scralim_left
;;	bcs	actionsub	

	move.b	#0,colino(a0)			; no collision while moveing on screen
	cmp.w	#JOINX,xposi(a0)
	ble.s	?done
	sub.w	#1,xposi(a0)
	add.w	#1,yposi(a0)	
	bra	actionsub_	;@@@	bra	actionsub
?done
	move.w	#JOINX,xposi(a0)
	addq.b	#word,r_no1(a0)
	bra	actionsub_	;@@@	bra	actionsub

joincar:
	moveq	#0,d0
	move.b	r_no2(a0),d0
	move.w	join_tbl(pc,d0.w),d1
	jmp	join_tbl(pc,d1.w)
join_tbl:
	dc.w	joinland-join_tbl
	dc.w	joinadjust-join_tbl

joinland:
	cmp.w	#JOINY,yposi(a0)
	bge.s	?joined
	add.w	#1,yposi(a0)
	bra	actionsub_	;@@@	bra	actionsub
?joined
	addq.b	#word,r_no2(a0)
	bset	#JOINEDBIT,bflag1(a0)
	move.w	#60,timer(a0)
	bra.w	actionsub_	;@@@	bra.w	actionsub

joinadjust:
	sub.w	#1,timer(a0)
	bpl.w	actionsub_	;@@@	bpl.w	actionsub
	move.w	#-$200,xspeed(a0)
	addq.b	#word,r_no1(a0)
	move.b	#$0f,colino(a0)
	bset	#MOVEBIT,bflag1(a0)
	bra.w	actionsub_	;@@@	bra.w	actionsub

movecar:
	bsr	checkhit
	bsr	checkflip
	move.w	yvar(a0),d0	
	lsr.w	#1,d0
	sub.w	#20,d0
	move.w	d0,yposi(a0)
	move.w	#0,yvar(a0)
	move.l	xposi(a0),d2
	move.w	xspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d2
	move.l	d2,xposi(a0)
	bra	actionsub_	;@@@	bra	actionsub


deathstart:	
	subq.w	#1,boss1_time(a0)
	bmi.s	?jump
	bsr	bossbomb

	jsr	speedset	;@@@	bsr	speedset
	jsr	emycol_d	;@@@	bsr	emycol_d
	tst.w	d1
	bpl.w	actionsub_	;@@@	bpl.s	actionsub
	add.w	d1,yposi(a0)
	move.w	#0,yspeed(a0)
	bra	actionsub_	;@@@	bra	actionsub
?jump:
;;;;	bclr.b	#cd_die,cddat(a0)
	clr.w	xspeed(a0)		
	addq.b	#word,r_no1(a0)		
	move.w	#-38,boss1_time(a0)	
	move.w	#12,timer(a0)
	bra.w	actionsub_	;@@@	bra.w	actionsub

deathdrop:
	subq.w	#1,timer(a0)
	bpl.w	actionsub_	;@@@	bpl.w	actionsub
	addq.b	#word,r_no1(a0)
	move.b	#0,r_no2(a0)
	bra.w	actionsub_	;@@@	bra.w	actionsub

flyaway:
	moveq	#0,d0
	move.b	r_no2(a0),d0
	move.w	flyaway_tbl(pc,d0.w),d1
	jsr	flyaway_tbl(pc,d1.w)
	bra	actionsub_	;@@@	bra	actionsub

flyaway_tbl:
	dc.w	initrotors-flyaway_tbl
	dc.w	takeoff-flyaway_tbl
	dc.w	runaway-flyaway_tbl
initrotors:
	bclr	#JOINEDBIT,bflag1(a0)
	jsr	actwkchk2	;@@@	bsr	actwkchk2
	bne.w	?out
	move.b	#bboss2_act,actno(a1)
	move.l	a0,actwkadr(a1)			; the bosses address into the rotor
	move.l	#bosshelipat,patbase(a1)
	move.w	#$256c,sproffset(a1)	
	jsr	dualmodesub2	;@@@	bsr.w	dualmodesub2
	move.b	#af_scra,actflg(a1)
	move.b	#$40/2,sprhsize(a1)	
	move.b	#3,sprpri(a1)
	move.l	xposi(a0),xposi(a1)
	move.l	yposi(a0),yposi(a1)
	add.w	#12,yposi(a1)
	move.b	cddat(a0),cddat(a1)
	move.b	actflg(a0),actflg(a1)
	move.b	#GROWROTORS,r_no0(a1)
	move.b	#2,mstno(a1)
	move.w	#16,timer(a1)

	move.w	#50,timer(a0)
	addq.b	#word,r_no2(a0)
	jsr	bgmrestart	;@@@	bsr	bgmrestart
	move.b	#1,bossflag
?out
	rts
takeoff:
	sub.w	#1,timer(a0)
	bpl.s	?end
	bset	#TAKEOFFBIT,bflag1(a0)
	move.w	#96,timer(a0)
	addq.b	#word,r_no2(a0)
	jsr	animalcgset	;@@@	bsr	animalcgset
?end
	rts
runaway:
	sub.w	#1,timer(a0)
	bpl.s	?out
	bset.b	#cd_right,cddat(a0)	
	bset.b	#af_lrrev,actflg(a0)	
	addq.w	#6,xposi(a0)
	bra.s	?skip
?out	
	subq.w	#1,yposi(a0)
?skip
	cmpi.w	#RIGHTLIMITX,scralim_right	
	bcc.b	?jump
	addq.w	#2,scralim_right
	bra.s	?out2
?jump:
	tst.b	actflg(a0)		
	bmi.s	?out2
	addq	#4,sp
	move.l	actwkadr(a0),a1
	jsr	frameout2	;@@@	bsr	frameout2
	jmp	frameout	;@@@	bra	frameout
?out2
	rts
checkflip:
	move.w	xposi(a0),d0
	cmpi.w	#OFFSCREENLEFT,d0
	ble.s	?off
	cmpi.w	#OFFSCREENRIGHT,d0
	blt.s	?done
?off
	bchg	#cd_left,cddat(a0)
	bchg	#af_lrrev,actflg(a0)
	neg.w	xspeed(a0)
?done
	rts		

checkhit:
	cmpi.b	#word*3,r_no1(a0)	
	bcc.b	?jump2
	tst.b	cddat(a0)		
	bmi.b	?die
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
	move.b	#word*3,r_no1(a0)	
	move.w	#0,xspeed(a0)
	move.w	#-$0180,yspeed(a0)
 	move.w	#60*3-1,boss1_time(a0)	
	bset	#FIREBIT,bflag1(a0)
	move.l	actwkadr(a0),a1
	move.b	#4,mstno(a1)
	move.b	#6,patno(a1)
	moveq	#CAGEPAT,d0		; cage pattern
	jmp	divdevset	;@@@	bra.w	divdevset		; unpack cage charactor
	rts


******************************************************************************************
******************************************************************************************

growrotors:
	sub.w	#1,yposi(a0)
	sub.w	#1,timer(a0)
	bpl.w	actionsub_	;@@@	bpl.w	actionsub
	move.b	#STICKTOBOSS,r_no0(a0)
	lea	bosshelichg,a1
	jsr	patchg	;@@@	bsr	patchg
	bra.w	actionsub_	;@@@	bra.w	actionsub

******************************************************************************************
******************************************************************************************

sticktoboss:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	stick_tbl(pc,d0.w),d1
	jmp	stick_tbl(pc,d1.w)
stick_tbl:
	dc.w	normal-stick_tbl
	dc.w	retract-stick_tbl
normal:
	move.l	actwkadr(a0),a1
	cmp.b	#bboss2_act,(a1)
	bne.w	frameout_	;@@@	bne.w	frameout
	btst	#JOINEDBIT,bflag1(a1)
	beq.s	?cnt
	move.b	#1,mstno(a0)
	move.w	#24,timer(a0)
	addq.b	#word,r_no1(a0)
	move.b	#$f8,d0
	jsr	soundset	;@@@	bsr	soundset
	bra.s	?skip
?cnt
	move.b	systemtimer+3,d0
	andi.b	#31,d0
	bne.s	?skip
	move.b	#$de,d0
	jsr	soundset	;@@@	bsr	soundset
?skip	
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	move.b	cddat(a1),cddat(a0)
	move.b	actflg(a1),actflg(a0)
	
	lea	bosshelichg,a1
	jsr	patchg	;@@@	bsr	patchg
	bra.w	actionsub_	;@@@	bra.w	actionsub

retract:
	sub.w	#1,timer(a0)
	bpl.s	?done
	cmp.w	#-16,timer(a0)
	ble.w	frameout_	;@@@	ble.w	frameout
	move.b	#4,sprpri(a0)
	add.w	#1,yposi(a0)
	bra	actionsub_	;@@@	bra	actionsub
?done
	lea	bosshelichg,a1
	jsr	patchg	;@@@	bsr	patchg
	bra.w	actionsub_	;@@@	bra.w	actionsub

******************************************************************************************
******************************************************************************************

carbody:
	tst.b	r_no1(a0)
	bne.s	?cb2
?cb1
	cmp.w	#$28f0,scralim_left
	bcs	actionsub_	;@@@	bcs	actionsub

	cmp.w	#JOINX,xposi(a0)
	ble.s	?done
	sub.w	#1,xposi(a0)
	bra	actionsub_	;@@@	bra	actionsub
?done
	move.w	#JOINX,xposi(a0)
	addq.b	#word,r_no1(a0)
	bra	actionsub_	;@@@	bra	actionsub

?cb2
	move.l	actwkadr(a0),a1
	btst	#MOVEBIT,bflag1(a1)
	beq.w	actionsub_	;@@@	beq.w	actionsub
	btst	#TAKEOFFBIT,bflag1(a1)
	bne.w	actionsub_	;@@@	bne.w	actionsub
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	add.w	#8,yposi(a0)
	move.b	cddat(a1),cddat(a0)
	bmi.w	actionsub_	;@@@	bmi.s	actionsub
	move.b	actflg(a1),actflg(a0)
	bra.w	actionsub_	;@@@	bra.w	actionsub
******************************************************************************************
******************************************************************************************

tiremove:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	tiremove_tbl(pc,d0.w),d1
	jmp	tiremove_tbl(pc,d1.w)
	
tiremove_tbl:
	dc.w	tireintro-tiremove_tbl
	dc.w	tiresit-tiremove_tbl
	dc.w	tireroll-tiremove_tbl
	dc.w	tireexplode-tiremove_tbl
	dc.w	tirebounce-tiremove_tbl

tireintro:
	cmp.w	#$28f0,scralim_left
	bcs	actionsub_	;@@@	bcs	actionsub

	move.w	#$100,yspeed(a0)
	cmp.b	#1,userflag(a0)
	bgt.s	?two
	beq.s	?one
?zero	cmp.w	#JOINX+28,xposi(a0)
	ble.s	?done0
	sub.w	#1,xposi(a0)
	bra.s	?out
?one	cmp.w	#JOINX-12,xposi(a0)
	ble.s	?done1
	sub.w	#1,xposi(a0)
	bra.s	?out
?two	cmp.w	#JOINX-44,xposi(a0)
	ble.s	?done2	
	sub.w	#1,xposi(a0)
	bra.s	?out
?done0
	move.w	#JOINX+28,xposi(a0)
	addq.b	#word,r_no1(a0)
	bra.s	?out
?done1	move.w	#JOINX-12,xposi(a0)
	addq.b	#word,r_no1(a0)
	bra.s	?out
?done2	move.w	#JOINX-44,xposi(a0)
	addq.b	#word,r_no1(a0)
?out
	jsr	speedset	;@@@	bsr	speedset
	jsr	emycol_d
	tst.w	d1
	bpl.b	?skip
	add.w	d1,yposi(a0)
?skip
	tst.b	r_no1(a0)
	beq.s	?skip2
	move.w	#-$200,xspeed(a0)
?skip2
	lea	bossdrillchg,a1
	jsr	patchg	;@@@	bsr	patchg
	bra	actionsub_	;@@@	bra	actionsub

tiresit:
	move.l	actwkadr(a0),a1
	cmp.b	#bboss2_act,(a1)
	bne.w	frameout_	;@@@	bne.w	frameout
	btst	#MOVEBIT,bflag1(a1)
	beq.w	actionsub_	;@@@	beq.w	actionsub
	addq.b	#word,r_no1(a0)
	cmp.b	#2,sprpri(a0)
	bne.s	?done
	move.w	yposi(a0),d0
	move.l	actwkadr(a0),a1
	add.w	d0,yvar(a1)
?done
	bra.w	actionsub_	;@@@	bra.w	actionsub

tireroll:
	move.l	actwkadr(a0),a1
	cmp.b	#bboss2_act,(a1)
	bne.w	frameout_	;@@@	bne.w	frameout

	move.b	cddat(a1),cddat(a0)
	move.b	actflg(a1),actflg(a0)
	tst.b	cddat(a0)
	bpl.s	?cnt
	addq.b	#word,r_no1(a0)
?cnt
	bsr	checkflip
	jsr	speedset	;@@@	bsr	speedset
	jsr	emycol_d
	tst.w	d1
	bpl.b	?skip
	add.w	d1,yposi(a0)
?skip
	move.w	#$100,yspeed(a0)
	cmp.b	#2,sprpri(a0)
	bne.s	?done
	move.w	yposi(a0),d0
	move.l	actwkadr(a0),a1
	add.w	d0,yvar(a1)
?done
	lea	bossdrillchg,a1
	jsr	patchg	;@@@	bsr	patchg
	bra.w	actionsub_	;@@@	bra.w	actionsub

tireexplode:
	sub.w	#1,timer(a0)
	bpl.w	actionsub_	;@@@	bpl.w	actionsub
	addq.b	#word,r_no1(a0)
	move.w	#10,timer(a0)
	move.w	#-$300,yspeed(a0)
	cmp.b	#2,sprpri(a0)
	beq.w	actionsub_	;@@@	beq.w	actionsub
	neg.w	xspeed(a0)
	bra.w	actionsub_	;@@@	bra.w	actionsub
	
tirebounce:
	subq.w	#1,timer(a0)
	bpl.w	actionsub_	;@@@	bpl.w	actionsub
	jsr	speedset	;@@@	bsr	speedset
	jsr	emycol_d	;@@@	bsr	emycol_d
	tst.w	d1
	bpl.b	?end
	move.w	#-$200,yspeed(a0)
	add.w	d1,yposi(a0)
?end
	jmp	frameoutchk	;@@@	bra	frameoutchk

******************************************************************************************
******************************************************************************************

drill:
	tst.b	r_no1(a0)
	bne.s	?d2
?d1
	cmp.w	#$28f0,scralim_left
	bcs	actionsub_	;@@@	bcs	actionsub

	cmp.w	#JOINX-54,xposi(a0)
	ble.s	?done
	sub.w	#1,xposi(a0)
	bra	actionsub_	;@@@	bra	actionsub
?done
	move.w	#JOINX-54,xposi(a0)
	addq.b	#word,r_no1(a0)
	bra	actionsub_	;@@@	bra	actionsub

?d2

	move.l	actwkadr(a0),a1
	cmp.b	#bboss2_act,(a1)
	bne.w	frameout_	;@@@	bne.w	frameout
	btst	#FIREBIT,bflag1(a1)
	bne.s	?movedrill
	bsr	checkshoot
	btst	#MOVEBIT,bflag1(a1)
	beq.w	actionsub_	;@@@	beq.w	actionsub
	move.b	#$80+11,colino(a0)	; new
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	move.b	cddat(a1),cddat(a0)
	move.b	actflg(a1),actflg(a0)
	add.w	#16,yposi(a0)
	move.w	#-54,d0
	btst	#cd_left,cddat(a0)
	beq.s	?cnt
	neg.w	d0
?cnt
	add.w	d0,xposi(a0)
	lea	bossdrillchg,a1
	jsr	patchg	;@@@	bsr	patchg
	bra.w	actionsub_	;@@@	bra.w	actionsub

?movedrill
	move.w	#-3,d0
	btst	#cd_left,cddat(a0)
	beq.s	?cnt3
	neg.w	d0
?cnt3
	add.w	d0,xposi(a0)
	lea	bossdrillchg,a1
	jsr	patchg	;@@@	bsr	patchg
	bra.w	actionsub_	;@@@	bra.w	actionsub

checkshoot:
	cmp.b	#1,colicnt(a1)
	beq.s	?chkset
	rts
?chkset
	move.w	xposi(a0),d0
	sub.w	playerwk+xposi,d0
	bpl.s	?left
?right
	btst	#cd_left,cddat(a1)
	bne.s	?set
	rts
?left
	btst	#cd_left,cddat(a1)
	beq.s	?set
	rts
?set
	bset	#FIREBIT,bflag1(a1)
	rts	

******************************************************************************************
******************************************************************************************

bossbatop:
	move.l	actwkadr(a0),a1
	move.l	xposi(a1),xposi(a0)
	move.l	yposi(a1),yposi(a0)
	move.b	cddat(a1),cddat(a0)
	move.b	actflg(a1),actflg(a0)
	move.b	boss1_flag(a1),d0
	cmpi.b	#31,d0
	bne.s	?skip
	move.b	#2,mstno(a0)
?skip
	cmpi.b	#word*2,playerwk+r_no0	; sonic damage ?
	beq.s	?yesdamage
	cmpi.b	#word*2,playerwk2+r_no0	; fox damage ?
	bne.s	?skip2
?yesdamage
	cmpi.b	#2,mstno(a0)
	beq.s	?skip2
	move.b	#3,mstno(a0)
?skip2
	lea	bossbachg,a1
	jsr	patchg
	jmp	actionsub

******************************************************************************************
******************************************************************************************

bosshelichg:
	dc.w	bosshelichg0-bosshelichg
	dc.w	bosshelichg1-bosshelichg
	dc.w	bosshelichg2-bosshelichg

bosshelichg0:
	dc.b	2-1
	dc.b	5,6,-1

bosshelichg1:
	dc.b	2-1
	dc.b	1,1,1,2,2,2,3,3,3,4,4,4
	dc.b	0,0,0,0,0,0,0,0,-1

bosshelichg2:
	dc.b	2-1
	dc.b	0,0,0,0,0,0,0,0
	dc.b	4,4,4,3,3,3,2,2,2,1,1,1,5,6,-2,2
;;;	even

******************************************************************************************

bosshelipat:
	dc.w	bosshelisp00-bosshelipat
	dc.w	bosshelisp01-bosshelipat
	dc.w	bosshelisp02-bosshelipat
	dc.w	bosshelisp03-bosshelipat
	dc.w	bosshelisp04-bosshelipat
	dc.w	bosshelisp05-bosshelipat
	dc.w	bosshelisp06-bosshelipat

bosshelisp00:
	dc.b	$00,$01				; rotor 0
	spno	$d8,$05,$0000,$02
bosshelisp01:
	dc.b	$00,$05				; 4x4
	spno	$d8,$05,$0004,$02
	spno	$d8,$0d,$000c,$12
	spno	$d8,$0d,$000c,$32
	spno	$d8,$0d,$000c,$e2
	spno	$d8,$0d,$000c,$c2
bosshelisp02:					
	dc.b	$00,$05				; 2x4,2x2
	spno	$d8,$05,$0004,$02
	spno	$d8,$0d,$000c,$12
	spno	$d8,$05,$0008,$32
	spno	$d8,$0d,$000c,$e2
	spno	$d8,$05,$0008,$d2
bosshelisp03:
	dc.b	$00,$03				; 2x4
	spno	$d8,$05,$0004,$02
	spno	$d8,$0d,$000c,$12
	spno	$d8,$0d,$000c,$e2
bosshelisp04:					
	dc.b	$00,$03				; 2x2
	spno	$d8,$05,$0004,$02
	spno	$d8,$05,$0008,$12
	spno	$d8,$05,$0008,$f2
bosshelisp05:					
	dc.b	$00,$03
	spno	$d8,$05,$0000,$02
	spno	$d8,$0d,$000c,$12
	spno	$d8,$0d,$000c,$32
bosshelisp06:
	dc.b	$00,$03
	spno	$d8,$05,$0004,$02
	spno	$d8,$0d,$000c,$e2
	spno	$d8,$0d,$000c,$c2

******************************************************************************************
******************************************************************************************

bossdrillchg:
	dc.w	bossdrillchg0-bossdrillchg
	dc.w	bossdrillchg1-bossdrillchg
	dc.w	bossdrillchg2-bossdrillchg

bossdrillchg0:
	dc.b	6-1				; car w/drill
	dc.b	1,2,3,-1
bossdrillchg1:					; visible tires
	dc.b	2-1
	dc.b	4,5,-1
bossdrillchg2:					; hidden tire
	dc.b	2-1
	dc.b	6,7,-1
;;;	even

******************************************************************************************

bossdrillpat:
	dc.w	bossdrillsp0-bossdrillpat	; car w/wheels,drill1
	dc.w	bossdrillsp1-bossdrillpat	; car drill1
	dc.w	bossdrillsp2-bossdrillpat	; car drill2
	dc.w	bossdrillsp3-bossdrillpat	; car drill3
	dc.w	bossdrillsp4-bossdrillpat	; tire 1
	dc.w	bossdrillsp5-bossdrillpat	; tire 1 (flipped)
	dc.w	bossdrillsp6-bossdrillpat	; tire 2 
	dc.w	bossdrillsp7-bossdrillpat	; tire 2 (flipped)

bossdrillsp0:
	dc.b	$00,$03
 	spno	$f0,$0f,$0000,$d0
	spno	$f0,$0f,$0010,$f0
	spno	$f0,$0f,$0020,$10

bossdrillsp1:
	dc.b	$00,$01				; drill 1
	spno	$f0,$0f,$0030,$f0
bossdrillsp2:
	dc.b	$00,$01				; drill 2
	spno	$f0,$0f,$0040,$f0
bossdrillsp3:
	dc.b	$00,$01				; drill 3
	spno	$f0,$0f,$0050,$f0

bossdrillsp4:					; tire 1
	dc.b	$00,$01
	spno	$f0,$0f,$0060,$f0

bossdrillsp5:					; tire 1 (vflipped)
	dc.b	$00,$01
	spno	$f0,$0f,$1060,$f0

bossdrillsp6:					; tire 2
	dc.b	$00,$01
	spno	$f0,$0f,$0070,$f0
bossdrillsp7:					; tire 2 (vflipped)
	dc.b	$00,$01
	spno	$f0,$0f,$1070,$f0

******************************************************************************************
******************************************************************************************

bossbachg:
	dc.w	bossbachg1-bossbachg
	dc.w	bossbachg2-bossbachg
	dc.w	bossbachg3-bossbachg
	dc.w	bossbachg4-bossbachg
	dc.w	bossbachg5-bossbachg

bossbachg1:
	dc.b	16-1
	dc.b	00,-1

bossbachg2:
	dc.b	8-1
	dc.b	01,02,-1

bossbachg3:
	dc.b	8-1
	dc.b	05,05,05,05,05,05,-3,1

bossbachg4:
	dc.b	8-1
	dc.b	03,04,03,04,03,04,-3,1

bossbachg5:
	dc.b	16-1
	dc.b	06,06,06,06,06,06,06,06,06,06,-3,1


;;;	even

********************************************************************************

bossbapat:
	dc.w	bossbasp00-bossbapat
	dc.w	bossbasp01-bossbapat
	dc.w	bossbasp02-bossbapat
	dc.w	bossbasp03-bossbapat
	dc.w	bossbasp04-bossbapat
	dc.w	bossbasp05-bossbapat
	dc.w	bossbasp06-bossbapat

bossbasp00:					; base
	dc.b	$00,$04				
	spno	$f8,$05,$0000,$e0		; front high
	spno	$08,$05,$0004,$e0		; front low
	spno	$f8,$0f,$0008,$f0		; middle
	spno	$f8,$07,$0018,$10		; back

bossbasp01:					; top A
	dc.b	$00,$04
	spno	$e8,$05,$0028,$e0		; front
	spno	$e8,$0d,$0030,$f0		; middle
	spno	$e8,$05,$0024,$10		; back
	spno	$d8,$05,$0020,$02		; top

bossbasp02:					; top B
	dc.b	$00,$04
	spno	$e8,$05,$0028,$e0		; front
	spno	$e8,$0d,$0038,$f0		; middle
	spno	$e8,$05,$0024,$10		; back
	spno	$d8,$05,$0020,$02		; top

bossbasp03:					; top laugh A
	dc.b	$00,$04
	spno	$e8,$05,$0028,$e0		; front
	spno	$e8,$0d,$0040,$f0		; middle
	spno	$e8,$05,$0024,$10		; back
	spno	$d8,$05,$0020,$02		; top

bossbasp04:					; top laugh B
	dc.b	$00,$04
	spno	$e8,$05,$0028,$e0		; front
	spno	$e8,$0d,$0048,$f0		; middle
	spno	$e8,$05,$0024,$10		; back
	spno	$d8,$05,$0020,$02		; top

bossbasp05:					; top hurt
	dc.b	$00,$04
	spno	$e8,$05,$0028,$e0		; front
	spno	$e8,$0d,$0050,$f0		; middle
	spno	$e8,$05,$0024,$10		; back
	spno	$d8,$05,$0020,$02		; top

bossbasp06:					; top dead
	dc.b	$00,$04
	spno	$e8,$05,$0028,$e0		; front
	spno	$e8,$0d,$0058,$f0		; middle
	spno	$e8,$05,$0024,$10		; back
	spno	$d8,$05,$0020,$02		; top

frameout_:
	jmp	frameout
actionsub_:
	jmp	actionsub

	end
