;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	bossdriller,drillerguy,driller

	xref	actionsub,patchg,actwkchk2,frameout,frameoutchk
	xref	speedset,speedset2,emycol_d,dualmodesub2
	xref	random,soundset,scoreup
	xref	bossbomb,explode

r_no2		equ	$2c
bflag1		equ	$2d		;1: bit flag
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
OFFSCREENLEFT	equ	$2720		; 2880
OFFSCREENRIGHT	equ	$2b08

bossdriller:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	bossdrillmove_tbl(pc,d0.w),d1
	jmp	bossdrillmove_tbl(pc,d1.w)
	
bossdrillmove_tbl:
	dc.w	moveonscreen-bossdrillmove_tbl		; 0*word
	dc.w	joincar-bossdrillmove_tbl
	dc.w	movecar-bossdrillmove_tbl
	dc.w	deathstart-bossdrillmove_tbl
	dc.w	deathdrop-bossdrillmove_tbl
	dc.w	flyaway-bossdrillmove_tbl

moveonscreen:
	move.b	#0,colino(a0)			; no collision while moveing on screen
	cmp.w	#JOINX,xposi(a0)
	ble.s	.done
	sub.w	#1,xposi(a0)
	bra	actionsub
.done
	move.w	#JOINX,xposi(a0)
	addq.b	#word,r_no1(a0)
	bra	actionsub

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
	bge.s	.joined
	add.w	#1,yposi(a0)
	bra	actionsub
.joined
	addq.b	#word,r_no2(a0)
	bset	#JOINEDBIT,bflag1(a0)
	move.w	#60,timer(a0)
	bra.w	actionsub

joinadjust:
	sub.w	#1,timer(a0)
	bpl	actionsub
	move.w	#-$200,xspeed(a0)
	addq.b	#word,r_no1(a0)
	move.b	#$0f,colino(a0)
	bset	#MOVEBIT,bflag1(a0)
	bra.w	actionsub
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
	bra	actionsub


deathstart:	
	subq.w	#1,boss1_time(a0)
	bpl	bossbomb
.jump:
	bset.b	#cd_right,cddat(a0)	
	bclr.b	#cd_die,cddat(a0)
	clr.w	xspeed(a0)		
	addq.b	#word,r_no1(a0)		
	move.w	#-38,boss1_time(a0)	
	move.w	#12,timer(a0)
*naka	tst.b	bossflag
*naka	bne.s	.end
*naka	move.b	#1,bossflag
*naka.end:
	rts

deathdrop:
	addq.w	#1,yposi(a0)
	subq.w	#1,timer(a0)
	bpl.w	actionsub
	addq.b	#word,r_no1(a0)
	move.b	#0,r_no2(a0)
	bra.w	actionsub

flyaway:
	moveq	#0,d0
	move.b	r_no2(a0),d0
	move.w	flyaway_tbl(pc,d0.w),d1
	jsr	flyaway_tbl(pc,d1.w)
	tst.b	bossflag
	bne	frameout
	bra	actionsub

flyaway_tbl:
	dc.w	initrotors-flyaway_tbl
	dc.w	takeoff-flyaway_tbl
	dc.w	runaway-flyaway_tbl
initrotors:
	bclr	#JOINEDBIT,bflag1(a0)
	bsr	actwkchk2
	bne.w	actionsub
	move.b	#driller_act,actno(a1)
	move.l	a0,actwkadr(a1)			; the bosses address into the rotor
	move.l	#bosshelipat,patbase(a1)	**
	move.w	#$25e8,sproffset(a1)	**
	bsr.w	dualmodesub2
	move.b	#af_scra,actflg(a1)
	move.b	#$40/2,sprhsize(a1)	
	move.b	#4,sprpri(a1)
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
	rts
takeoff:
	sub.w	#1,timer(a0)
	bpl.s	.end
	bset	#TAKEOFFBIT,bflag1(a0)
	move.w	#96,timer(a0)
	addq.b	#word,r_no2(a0)
.end
	rts
runaway:
	subq.w	#1,yposi(a0)
	sub.w	#1,timer(a0)
	bpl.s	.out
	addq.w	#1,yposi(a0)
	addq.w	#2,xposi(a0)
	cmp.w	#OFFSCREENRIGHT,xposi(a0)
*naka	bgt.s	.out
	bcs.s	.out
	tst.b	bossflag
	bne.s	.out
	move.b	#1,bossflag
.out	
	rts

checkflip:
	move.w	xposi(a0),d0
	cmpi.w	#OFFSCREENLEFT,d0
	ble.s	.off
	cmpi.w	#OFFSCREENRIGHT,d0
	blt.s	.done
.off
	bchg	#cd_left,cddat(a0)
	bchg	#af_lrrev,actflg(a0)
	neg.w	xspeed(a0)
.done
	rts		

checkhit:
	cmpi.b	#word*3,r_no1(a0)	
	bcc.s	.jump2
	tst.b	cddat(a0)		
	bmi.s	.die
	tst.b	colino(a0)		
	bne.s	.jump2
	tst.b	boss1_flag(a0)		
	bne.s	.jump
	move.b	#32,boss1_flag(a0)	
	move.w	#$ac,d0			
	jsr	soundset
.jump:					
	lea	colorwk+$11*2,a1	
	moveq	#0,d0			
	tst.w	(a1)
	bne.s	.jump1
	move.w	#$eee,d0		
.jump1:
	move.w	d0,(a1)			
	subq.b	#1,boss1_flag(a0)
	bne.s	.jump2
	move.b	#$0f,colino(a0)		
.jump2:
	rts
.die:		
	moveq	#1000/10,d0
	bsr.w	scoreup
	move.b	#word*3,r_no1(a0)	
	move.w	#60*3-1,boss1_time(a0)	
	bset	#FIREBIT,bflag1(a0)
	rts


******************************************************************************************
******************************************************************************************

driller:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	driller_tbl(pc,d0.w),d1
	jmp	driller_tbl(pc,d1.w)

driller_tbl:
	dc.w	sticktoboss-driller_tbl
	dc.w	carbody-driller_tbl
	dc.w	tiremove-driller_tbl
	dc.w	drill-driller_tbl
	dc.w	growrotors-driller_tbl
	
STICKTOBOSS	equ	word*0
CARBODY		equ	word*1
TIREMOVE	equ	word*2
DRILL		equ	word*3
GROWROTORS	equ	word*4

growrotors:
	sub.w	#1,yposi(a0)
	sub.w	#1,timer(a0)
	bpl.w	actionsub
	move.b	#STICKTOBOSS,r_no0(a0)
	lea	bosshelichg,a1
	bsr	patchg
	bra.w	actionsub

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
	cmp.b	#bossba_act,(a1)
	bne.w	frameout
	btst	#JOINEDBIT,bflag1(a1)
	beq.s	.cnt
	move.b	#1,mstno(a0)
	move.w	#24,timer(a0)
	addq.b	#word,r_no1(a0)
.cnt
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	move.b	cddat(a1),cddat(a0)
	move.b	actflg(a1),actflg(a0)
	lea	bosshelichg,a1
	bsr	patchg
	bra.w	actionsub

retract:
	sub.w	#1,timer(a0)
	bpl.s	.done
	cmp.w	#-16,timer(a0)
	ble.w	frameout
	add.w	#1,yposi(a0)
	bra	actionsub
.done
	lea	bosshelichg,a1
	bsr	patchg
	bra.w	actionsub

carbody:
	move.l	actwkadr(a0),a1
	cmp.b	#bossba_act,(a1)
	bne.w	frameout
	btst	#MOVEBIT,bflag1(a1)
	beq.w	actionsub
	btst	#TAKEOFFBIT,bflag1(a1)
	bne.w	.done
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	add.w	#8,yposi(a0)
	move.b	cddat(a1),cddat(a0)
	move.b	actflg(a1),actflg(a0)
	bra.w	actionsub
.done
	move.b	#8,patno(a0)
	move.b	#0,sprpri(a0)
	bra.w	actionsub


tiremove:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	tiremove_tbl(pc,d0.w),d1
	jmp	tiremove_tbl(pc,d1.w)
	
tiremove_tbl:
	dc.w	tiresit-tiremove_tbl
	dc.w	tireroll-tiremove_tbl
	dc.w	tireexplode-tiremove_tbl
	dc.w	tirebounce-tiremove_tbl

tiresit:
	move.l	actwkadr(a0),a1
	cmp.b	#bossba_act,(a1)
	bne.w	frameout
	btst	#MOVEBIT,bflag1(a1)
	beq.w	actionsub
	addq.b	#word,r_no1(a0)
	bra.w	actionsub

tireroll:
	move.l	actwkadr(a0),a1
	cmp.b	#bossba_act,(a1)
	bne.w	frameout

	move.b	cddat(a1),cddat(a0)
	move.b	actflg(a1),actflg(a0)
	tst.b	cddat(a0)
	bpl.s	.cnt
	addq.b	#word,r_no1(a0)
.cnt
	bsr	checkflip
	bsr	speedset
	jsr	emycol_d
	tst.w	d1
	bpl.s	.skip
	add.w	d1,yposi(a0)
.skip
	move.w	#$100,yspeed(a0)
	cmp.b	#1,sprpri(a0)
	bne.s	.done
	move.w	yposi(a0),d0
	move.l	actwkadr(a0),a1
	add.w	d0,yvar(a1)
.done
	lea	bossdrillchg,a1
	bsr	patchg
	bra.w	actionsub

tireexplode:
	sub.w	#1,timer(a0)
	bpl.w	actionsub	
	addq.b	#word,r_no1(a0)
	move.w	#10,timer(a0)
	move.w	#-$300,yspeed(a0)
;;	bsr	explode			; will need later
	cmp.b	#1,sprpri(a0)
	beq.w	actionsub
	neg.w	xspeed(a0)
	bra.w	actionsub
	
tirebounce:
	subq.w	#1,timer(a0)
	bpl.w	actionsub
	bsr	speedset
	bsr	emycol_d	
	tst.w	d1
	bpl.s	.end
	move.w	#-$200,yspeed(a0)
	add.w	d1,yposi(a0)
.end
	bra	frameoutchk	


drill:
	move.l	actwkadr(a0),a1
	cmp.b	#bossba_act,(a1)
	bne.w	frameout
	btst	#FIREBIT,bflag1(a1)
	bne.s	.movedrill
	bsr	checkshoot
	btst	#MOVEBIT,bflag1(a1)
	beq.w	actionsub
	move.b	#$80+11,colino(a0)	; new
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	move.b	cddat(a1),cddat(a0)
	move.b	actflg(a1),actflg(a0)
	add.w	#16,yposi(a0)
	move.w	#-54,d0
	btst	#cd_left,cddat(a0)
	beq.s	.cnt
	neg.w	d0
.cnt
	add.w	d0,xposi(a0)
	lea	bossdrillchg,a1
	bsr	patchg
	bra.w	actionsub

.movedrill
	move.w	#-3,d0
	btst	#cd_left,cddat(a0)
	beq.s	.cnt3
	neg.w	d0
.cnt3
	add.w	d0,xposi(a0)
	lea	bossdrillchg,a1
	bsr	patchg
	bra.w	actionsub

checkshoot:
	cmp.b	#1,colicnt(a1)
	beq.s	.chkset
	rts
.chkset
	move.w	xposi(a0),d0
	sub.w	playerwk+xposi,d0
	bpl.s	.left
.right
	btst	#cd_left,cddat(a1)
	bne.s	.set
	rts
.left
	btst	#cd_left,cddat(a1)
	beq.s	.set
	rts
.set
	bset	#FIREBIT,bflag1(a1)
	rts	


makewheels:
	jsr	actwkchk2
	bne.s	.worknai1
    ; The back tire
	move.b	#driller_act,actno(a1)
	move.l	a0,actwkadr(a1)			; the bosses address into the rotor blade
	move.l	#bossdrillpat,patbase(a1)	**
	move.w	#$2400,sproffset(a1)	**
	bsr.w	dualmodesub2
	move.b	#af_scra,actflg(a1)
	move.b	#$20/2,sprhsize(a1)	
	move.b	#1,sprpri(a1)
	move.b	#16,sprvs(a1)
	move.b	#16,sprhs(a1)
	move.l	xposi(a0),xposi(a1)
	move.l	yposi(a0),yposi(a1)
	add.w	#28,xposi(a1)
	add.w	#12,yposi(a1)
	move.w	#-$200,xspeed(a1)
	move.b	#TIREMOVE,r_no0(a1)
	move.b	#4,patno(a1)
	move.b	#1,mstno(a1)
	move.w	#22,timer(a1)
.worknai1
	jsr	actwkchk2
	bne.s	.worknai2
    ; The front tire
	move.b	#driller_act,actno(a1)
	move.l	a0,actwkadr(a1)			; the bosses address into the rotor blade
	move.l	#bossdrillpat,patbase(a1)	**
	move.w	#$2400,sproffset(a1)	**
	bsr.w	dualmodesub2
	move.b	#af_scra,actflg(a1)
	move.b	#$20/2,sprhsize(a1)	
	move.b	#1,sprpri(a1)
	move.b	#16,sprvs(a1)
	move.b	#16,sprhs(a1)
	move.l	xposi(a0),xposi(a1)
	move.l	yposi(a0),yposi(a1)
	add.w	#-12,xposi(a1)
	add.w	#12,yposi(a1)
	move.w	#-$200,xspeed(a1)
	move.b	#TIREMOVE,r_no0(a1)
	move.b	#4,patno(a1)
	move.b	#1,mstno(a1)
	move.w	#75,timer(a1)
.worknai2
	jsr	actwkchk2
	bne.s	.worknai3
    ; The front hidden tire
	move.b	#driller_act,actno(a1)
	move.l	a0,actwkadr(a1)			; the bosses address into the rotor blade
	move.l	#bossdrillpat,patbase(a1)	**
	move.w	#$2400,sproffset(a1)	**
	bsr.w	dualmodesub2
	move.b	#af_scra,actflg(a1)
	move.b	#$20/2,sprhsize(a1)	
	move.b	#2,sprpri(a1)			
	move.b	#16,sprvs(a1)
	move.b	#16,sprhs(a1)
	move.l	xposi(a0),xposi(a1)
	move.l	yposi(a0),yposi(a1)
	add.w	#-44,xposi(a1)
	add.w	#12,yposi(a1)
	move.w	#-$200,xspeed(a1)
	move.b	#TIREMOVE,r_no0(a1)
	move.b	#6,patno(a1)
	move.b	#2,mstno(a1)
	move.w	#48,timer(a1)
.worknai3
	jsr	actwkchk2
	bne.s	.worknai4
    ; The drill
	move.b	#driller_act,actno(a1)
	move.l	a0,actwkadr(a1)			; the bosses address into the rotor blade
	move.l	#bossdrillpat,patbase(a1)	**
	move.w	#$2400,sproffset(a1)	**
	bsr.w	dualmodesub2
	move.b	#af_scra,actflg(a1)
	move.b	#$20/2,sprhsize(a1)	
	move.b	#1,sprpri(a1)
	move.l	xposi(a0),xposi(a1)
	move.l	yposi(a0),yposi(a1)
	add.w	#-54,xposi(a1)
	add.w	#8,yposi(a1)
	move.b	#DRILL,r_no0(a1)
	move.b	#1,patno(a1)
	move.b	#0,mstno(a1)
.worknai4
	rts
******************************************************************************************
******************************************************************************************

BOSSSTARTX	equ	$2a00
BOSSSTARTY	equ	$2c0

drillerguy
	jsr	actwkchk2
	bne.s	.worknai
    ; The Driller-car
	move.b	#driller_act,actno(a1)
	move.l	a0,actwkadr(a1)			; the bosses address into the hose
	move.l	#bossdrillpat,patbase(a1)	**
	move.w	#$0400,sproffset(a1)	**
	bsr.w	dualmodesub2
	move.b	#af_scra,actflg(a1)
	move.b	#$40/2,sprhsize(a1)	
	move.b	#2,sprpri(a1)
	move.l	xposi(a0),xposi(a1)
	move.l	yposi(a0),yposi(a1)
	move.b	#CARBODY,r_no0(a1)

.worknai
	bsr	makewheels
	sub.w	#8,yposi_m(a0)
	move.w	#BOSSSTARTX,xposi(a0)
	move.w	#BOSSSTARTY,yposi(a0)

	jsr	actwkchk2
	bne.s	.worknai2
    ; The rotor/blades 
	move.b	#driller_act,actno(a1)
	move.l	a0,actwkadr(a1)			; the bosses address into the rotor
	move.l	#bosshelipat,patbase(a1)	**
	move.w	#$25e8,sproffset(a1)	**
	bsr.w	dualmodesub2
	move.b	#af_scra,actflg(a1)
	move.b	#$40/2,sprhsize(a1)	
	move.b	#4,sprpri(a1)
	move.l	xposi(a0),xposi(a1)
	move.l	yposi(a0),yposi(a1)
	move.w	#30,timer(a1)
	move.b	#STICKTOBOSS,r_no0(a1)
.worknai2

	rts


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
	even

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

 IFNE 0
;
;	Map table
;
bosshsp0:
; HELI_1           Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0000,$f8

bosshsp1:
; HELI_2           Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0004,$f8

bosshsp2:
; HELI_3           Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0008,$f8

bosshsp3:
; HELI_4           Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$000c,$f0
 ENDC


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
	even

bossdrillpat:
	dc.w	bossdrillsp0-bossdrillpat	; car w/wheels,drill1
	dc.w	bossdrillsp1-bossdrillpat	; car drill1
	dc.w	bossdrillsp2-bossdrillpat	; car drill2
	dc.w	bossdrillsp3-bossdrillpat	; car drill3
	dc.w	bossdrillsp4-bossdrillpat	; tire 1
	dc.w	bossdrillsp5-bossdrillpat	; tire 1 (flipped)
	dc.w	bossdrillsp6-bossdrillpat	; tire 2 
	dc.w	bossdrillsp7-bossdrillpat	; tire 2 (flipped)
	dc.w	bossdrillsp8-bossdrillpat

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

bossdrillsp8:
	dc.b	$00,$03
 	spno	$f0,$0f,$8000,$d0
	spno	$f0,$0f,$8010,$f0
	spno	$f0,$0f,$8020,$10


 IFNE 0
;
;	Map table
;
bosshelisp00:
; BODY             Hsize 096 Vsize 032
	dc.b	$00,$03

	spno	$f0,$0f,$0000,$d0
	spno	$f0,$0f,$0010,$f0
	spno	$f0,$0f,$0020,$10

bosshelisp01:
; D_1              Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0030,$f0

bosshelisp02:
; D_2              Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0040,$f0

bosshelisp03:
; D_3              Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0050,$f0

bosshelisp04:
; T_1              Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0060,$f0

bosshelisp05:
; T_2              Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0070,$f0
 ENDC
