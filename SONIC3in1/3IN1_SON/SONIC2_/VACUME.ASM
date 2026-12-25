;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	vacume,vacumeguy,bossvacchg,bossvacpat,bossvac
	xdef	bossbomb,explode
	xref	actwkchk2,patchg,actionsub,frameout,frameoutchk
	xref	speedset2,sinset,soundset,scoreup,emycol_d,speedset2
	xref	actwkchk,random,speedset
	

; Used by the boss mostly for movement

bflag1		equ	$2d
bflag2		equ	$2e		;1
loop		equ	$2f		;1: the number of dumps before refilling
xposi_m		equ	$30		;4:
yposi_m		equ	$38		;4:
;actwkadr	equ	$34		;4:
boss1_time	equ	$3c		;2:
boss1_flag	equ	$3e		;1:
boss_direc	equ	$3f		;1:

 ; For bflag1
SUCKINGBIT	equ	$0
HITBIT		equ	$1
DROPEARLYBIT	equ 	$2

 ; FOR bflag2
GETCHEMBIT	equ	$0		; 1 = getting chem. : 0 = not getting chem.
DROPBIT		equ	$1
CUPMOVEBIT	equ	$2		; 1 = move cup : 0 = don't move cup
CHEMFALLBIT	equ	$3		; 1 = chem. falling : 0 = chem. not falling 
RETRACTBIT	equ	$4		; 1 = retracting    : 0 = extending/still
OPENDOORBIT	equ	$5		; 1 = doors open    : 0 = doors closed
DEATHFLYBIT	equ	$6		; 1 = flying away hurt : 0 = normal
FIRSTPASS	equ	$7		; 1 = after first pass : 0 = before first pass

; Used for the boss parts only

numprts		equ	$2c
timer1		equ	$30		;1: timer for sucking
bs		equ	$31		;1; the offset for the suck sprite
scnt		equ	$32		;1
actwkadr	equ	$34		;4:
hosenum		equ	$38		;2
routine		equ	$3a		;2

MAXHOSES	equ	$c		; 12 hose segments
RO0		equ	$00		; r_no0
RO1		equ	$80		; r_no1

vacume:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	vacume_tbl(pc,d0.w),d1
	jmp	vacume_tbl(pc,d1.w)

vacume_tbl:
	dc.w	vacumegrow_master-vacume_tbl	;0 : grow the hose
	dc.w	vacumesuck_master-vacume_tbl	;1 : suck the chemical
	dc.w	vacumeshrink_master-vacume_tbl	;2 : shrink the hose
	dc.w	chemicalfill_master-vacume_tbl	;3 : fill the glass w/chemical 
	dc.w	chemicalpour_master-vacume_tbl	;4 : pour the chemical on sonic
	dc.w	showhoseprts-vacume_tbl		;5 : update the hose parts
	dc.w	cup_master-vacume_tbl		;6 : the moveable cup
	dc.w	sticktoboss-vacume_tbl		;7 : for the appendages
	dc.w	death-vacume_tbl		;8 : death of parts

GROWMASTER	equ	word*0
SUCKMASTER	equ	word*1
SHRINKMASTER	equ	word*2
FILLCUPMASTER	equ	word*3
POURMASTER	equ	word*4
HOSEPARTS	equ	word*5
CUPMASTER	equ	word*6
STICKTOBOSS	equ	word*7
DEATH		equ	word*8


death
	cmp.b	#-7,timer1(a0)
	beq.s	.here
	sub.b	#1,timer1(a0)
	bgt.w	actionsub
	bsr	explode
	move.b	#-7,timer1(a0)
	move.w	#30,timer2(a0)
.here
	subq.w	#1,timer2(a0)	
	bpl.w	actionsub
	move.w	xspeed(a0),d0
	add.w	d0,xposi(a0)

yset:
	move.l	yposi(a0),d3
	move.w	yspeed(a0),d0
	addi.w	#$0038,yspeed(a0)
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d3
	move.l	d3,yposi(a0)
	bra.w	frameoutchk


sticktoboss
	btst	#cd_die,cddat(a0)
	bne.s	.die
	move.l	actwkadr(a0),a1
	move.l	xposi(a1),xposi(a0)
	move.l	yposi(a1),yposi(a0)
	move.b	actflg(a1),actflg(a0)
	move.b	cddat(a1),cddat(a0)

	move.l	#bossvacchg,a1
	jsr	patchg
	jmp	actionsub

.die
	moveq	#34,d3
    ; Set up the holding tank
	move.b	#120,timer1(a0)			; time before parts start to fly
	move.l	actwkadr(a0),a1			; the bosses address
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	move.b	d3,patno(a0)
	move.b	#DEATH,r_no0(a0)
	jsr	random
	asr.w	#8,d0
	asr.w	#6,d0
	move.w	d0,xspeed(a0)
	move.w	#-$380,yspeed(a0)

	moveq	#2-1,d2
	addq	#1,d3
    ; Make the 2 pieces
.loop
	jsr	actwkchk
	bne.w	frameout				;z=0:ok	z=1:no
	move.b	#vacume_act,actno(a1)
	move.l	#bossvacpat,patbase(a1)
	move.b	d3,patno(a1)				; extension sprite
	move.b	#DEATH,r_no0(a1)			; death routine
	move.w	#$2460,sproffset(a1)	**
	move.b	#af_scra,actflg(a1)
	move.b	#$40/2,sprhsize(a1)	
	move.b	#2,sprpri(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	cddat(a0),cddat(a1)
	move.b	actflg(a0),actflg(a1)

	jsr	random
	asr.w	#8,d0
	asr.w	#6,d0
	move.w	d0,xspeed(a1)
	move.w	#-$380,yspeed(a1)
	swap	d0
	add.b	#30,d0
	and.w	#$7f,d0	
	move.b	d0,timer1(a1)
	addq	#1,d3
	dbra	d2,.loop
.done
	rts


********************************************************************************
********************************************************************************
;
; This routine grows the hose for the vacume.
; It calls growinit to initialise the routine, and
; grow to make each of the parts
;

vacumegrow_master:
	moveq	#0,d0
	move.b	r_no1(a0),d0			; Get the correct routine number
	move.w	grow_tbl(pc,d0.w),d1		; and jump there.
	jmp	grow_tbl(pc,d1.w)

grow_tbl:
	dc.w	vacumeinit-grow_tbl
	dc.w	vacumegrow-grow_tbl

vacumeinit:
	move.l	actwkadr(a0),a1			; We don't want to start this routine
	btst	#GETCHEMBIT,bflag2(a1)		; until the bosses movement is in the
	bne.s	.cnt				; get chem. stage, so we check his flag.
	rts
.cnt
	move.b	#4,loop(a1)
	move.w	xposi(a1),xposi(a0)		; The boss is in the get chem. stage, so
	move.w	yposi(a1),yposi(a0)		; adjust our position according to the
	add.w	#24,yposi(a0)			; bosses.
	move.w	#MAXHOSES,numprts(a0)		; Save the number of hose pieces.
	addq.b	#word,r_no1(a0)			; Update us to the next routine.
	move.l	a0,a1				; Do this so when we jump into the grow
	bra.s	cnt				; routine, out pointer is correct.
vacumegrow:
	jsr	actwkchk2			; Get a new hose piece.
	beq.s	.here
	rts
.here
	move.l	a0,actwkadr(a1)			; Save the top hose pieces address into
cnt						; each hose piece.
	subq.w	#1,numprts(a0)			; One less piece to make.
	blt.s	.done				; If negative, have made all the pieces.
	move.b	#vacume_act,actno(a1)		; The Mother routine that action calls.
	move.l	#bossvacpat,patbase(a1)		; Where our pattern table is.
	move.w	#$2460,sproffset(a1)		; Palette/VDP name.
	move.b	#af_scra,actflg(a1)		; In the foreground.
	move.b	#$40/2,sprhsize(a1)		; ?????
	move.b	#5,sprpri(a1)			; Out priority in the list: Behind most things
	move.w	xposi(a0),xposi(a1)		; Our X and Y is based on the top hose piece.
	move.w	yposi(a0),yposi(a1)		; 
	move.w	numprts(a0),d0			; Our hose number is based on where
	sub.w	#MAXHOSES-1,d0			; we are in the list.
	neg.w	d0
	lsl.w	#3,d0				; *8
	move.w	d0,hosenum(a1)
	add.w	d0,yposi(a1)			; Our Y value is also adjusted accordingly
	move.b	#1,mstno(a1)			; Our anim. script
	cmp.b	#word,r_no1(a1)			; Adjust our routine number. If we are
	beq.w	showhoseprts			; the top piece, don't adjust until
	move.b	#HOSEPARTS,r_no0(a1)		; done, otherwise we want to show hose 
	bra.w	showhoseprts			; parts.
.done	
	move.b	#0,r_no1(a0)			; When all the pieces have been made,
	move.b	#SUCKMASTER,r_no0(a0)		; adjust our routine so we start the
	bra	showhoseprts			; vacume suck routine.

********************************************************************************
********************************************************************************

vacumesuck_master:
 	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	suck_tbl(pc,d0.w),d1
	jmp	suck_tbl(pc,d1.w)

suck_tbl:
	dc.w	vacumesuckinit-suck_tbl
	dc.w	vacumesuck-suck_tbl
	dc.w	sucktran-suck_tbl

vacumesuckinit:
	jsr	actwkchk2
	bne.w	showhoseprts
	move.b	#HOSEPARTS,r_no0(a0)		; showhoseprts
	move.b	#word*1,r_no0(a1)		; vacume suck master
	move.b	#word*1,r_no1(a1)		; vacume suck
	move.b	#vacume_act,actno(a1)
	move.l	#bossvacpat,patbase(a1)	
	move.w	#$2460,sproffset(a1)	
	move.b	#af_scra,actflg(a1)	
	move.b	#$40/2,sprhsize(a1)	
	move.b	#4,sprpri(a1)		
	move.b	#4,scnt(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.w	#(MAXHOSES-1)*8,d0
	move.b	d0,bs(a1)
	add.w	d0,yposi(a1)
	move.b	#2,mstno(a1)
	move.l	a0,actwkadr(a1)			; save the top hose pieces address 
	move.b	#18,timer1(a1)		; 18
	bra	showhoseprts


vacumesuck:
	move.l	actwkadr(a0),a1			; get the top hose pieces address
	move.l	actwkadr(a1),a2			; if the boss is dieing, kill
	btst	#cd_die,cddat(a2)		; the suck routine
	bne.w	frameout
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	sub.b	#1,timer1(a0)
	bne.s	.cnt
	move.b	#18,timer1(a0)		; 18
	sub.b	#8,bs(a0)
	bgt.s	.cnt
	bmi.s	.here
	move.b	#3,mstno(a0)
	move.b	#12,timer1(a0)		; 12
	bra.s	.cnt
.here
	move.b	#6,timer1(a0)
	move.b	#word*2,r_no1(a0)	; suck tran
	rts
.cnt
	moveq	#0,d0
	move.b	bs(a0),d0
	add.w	d0,yposi(a0)
	lea	bossvacchg,a1
	jsr	patchg
	jmp	actionsub

sucktran:
	sub.b	#1,timer1(a0)
	beq.s	.cnt
	rts
.cnt	
	subq.b	#1,scnt(a0)
	beq.s	.done
	cmp.b	#1,scnt(a0)
	bne.s	.cnt0

    ; The chemical drip
	jsr	actwkchk2
	bne.s	.cnt0
	move.b	#vacume_act,actno(a1)
	move.b	#FILLCUPMASTER,r_no0(a1)
	move.l	actwkadr(a0),a2			; the main hose part
	move.l	actwkadr(a2),actwkadr(a1)	; the boss goes into chem. fill
.cnt0
	move.b	#2,mstno(a0)
	move.b	#18,timer1(a0)
	move.b	#word*1,r_no1(a0)
	move.b	#(MAXHOSES-1)*8,bs(a0)
	rts
.done
	move.l	actwkadr(a0),a1			; the main hose parts
	move.b	#word*2,r_no0(a1)
	move.b	#(MAXHOSES-1)*8,bs(a1)
	bra	frameout
	

********************************************************************************
********************************************************************************

flag	equ	$3c

vacumeshrink_master:
	tst.b	flag(a0)
	bne.s	.done
	moveq	#0,d0
	move.b	bs(a0),d0
	add.w	yposi(a0),d0
	lea	actwk,a1
	moveq	#128-1,d1
.top
	cmp.w	yposi(a1),d0
	beq.s	.die
	lea	actwide(a1),a1
	dbra	d1,.top
	bra.s	showhoseprts
.here
	st	flag(a0)
	bra.s	showhoseprts
.die
	moveq	#0,d7
	move.b	#vacume_act,d7
	cmp.b	(a1),d7
	beq.s	.dd
	dbra	d1,.top
	bra.s	showhoseprts
.done	
	move.l	a0,a1
.dd
	bset	#cd_die,cddat(a1)
	sub.b	#8,bs(a0)
	beq.s	.here

********************************************************************************
********************************************************************************

showhoseprts:
	move.l	actwkadr(a0),a1			; the main hose piece
	move.l	actwkadr(a1),a2
	btst	#cd_die,cddat(a2)
	bne.s	.death
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	cmp.b	#bossba_act,actno(a1)
	bne.s	.cnt
	add.w	#24,yposi(a0)
.cnt
	btst	#cd_die,cddat(a0)
	bne.s	.die
	move.w	hosenum(a0),d0
	add.w	d0,yposi(a0)
	lea	bossvacchg,a1
	jsr	patchg
	jmp	actionsub

.die	
	bra	frameout

.death
	move.b	#DEATH,r_no0(a0)			; death routine
	jsr	random
	asr.w	#8,d0
	asr.w	#6,d0
	move.w	d0,xspeed(a0)
	move.w	#-$380,yspeed(a0)
	swap	d0
	add.b	#30,d0
	and.w	#$7f,d0	
	move.b	d0,timer1(a0)
	bra	actionsub


********************************************************************************
********************************************************************************

chemicalfill_master
	btst	#cd_die,cddat(a0)
	bne	frameout
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	fill_tbl(pc,d0.w),d1
	jmp	fill_tbl(pc,d1.w)

fill_tbl:
	dc.w	dripinit-fill_tbl
	dc.w	drip-fill_tbl
	dc.w	drop-fill_tbl

dripinit:
	addq.b	#word,r_no1(a0)
	move.b	#vacume_act,actno(a0)
	move.l	#bossvacpat,patbase(a0)	
	move.w	#$6460,sproffset(a0)	
	move.b	#af_scra,actflg(a0)	
	move.b	#$40/2,sprhsize(a0)	
	move.b	#4,sprpri(a0)
	move.l	actwkadr(a0),a1			; the bosses address
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	move.b	#15,timer1(a0)
	move.b	#4,mstno(a0)

drip:
	subq.b	#1,timer1(a0)
	bne.s	.cnt
	move.b	#5,mstno(a0)
	move.b	#4,timer1(a0)
	addq.b	#word,r_no1(a0)
	sub.w	#36,yposi(a0)		
	sub.w	#2,xposi(a0)		
	rts
.cnt
	move.l	actwkadr(a0),a1			; the bosses address
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	move.b	cddat(a1),cddat(a0)
	move.b	actflg(a1),actflg(a0)
	
	lea	bossvacchg,a1
	jsr	patchg
	jmp	actionsub

drop:
	subq.b	#1,timer1(a0)
	bne.s	.cnt
	move.b	#0,r_no1(a0)
	move.l	actwkadr(a0),a1
	bset	#DROPBIT,bflag2(a1)		; a drop has hit bottom
	addq.b	#1,flag(a0)
	cmp.b	#12,flag(a0)
	bge	frameout
	rts
.cnt
	move.l	actwkadr(a0),a1			; the bosses address
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	sub.w	#36,yposi(a0)		
	sub.w	#2,xposi(a0)
	btst	#af_lrrev,actflg(a0)
	beq.s	.hh
	add.w	#4,xposi(a0)
.hh
	lea	bossvacchg,a1
	jsr	patchg
	jmp	actionsub

		
********************************************************************************
********************************************************************************

cupx_m	equ	$2e

cup_master
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	cup_tbl(pc,d0.w),d1
	jmp	cup_tbl(pc,d1.w)

cup_tbl:
	dc.w	cupinit-cup_tbl
	dc.w	cup-cup_tbl
	dc.w	bottom-cup_tbl
	dc.w	liquidchk-cup_tbl
	dc.w	bottom2-cup_tbl
	dc.w	breakcup-cup_tbl

cupinit:
	move.l	actwkadr(a0),a1			; the bosses address
	btst	#FIRSTPASS,bflag2(a1)
	bne.s	.worknai
	bset	#FIRSTPASS,bflag2(a1)
    ; Cup Bottom
	jsr	actwkchk2
	bne.s	.worknai
	move.b	#vacume_act,actno(a1)
	move.l	a0,actwkadr(a1)			; the cups address into the bottom piece
	move.l	#bossvacpat,patbase(a1)	**
	move.w	#$2460,sproffset(a1)	**
	move.b	#af_scra,actflg(a1)
	move.b	#$40/2,sprhsize(a1)	
	move.b	#4,sprpri(a1)
	move.l	xposi(a0),xposi(a1)
	move.l	yposi(a0),yposi(a1)
	add.b	#word*6,r_no0(a1)		; cup routine
	move.b	#word*2,r_no1(a1)		; cup parts routine
	move.b	#9,mstno(a1)			; the bottom
.worknai
    ; Liquid for filling up
	jsr	actwkchk2
	bne.s	.worknai2
	move.b	#vacume_act,actno(a1)
	move.l	a0,actwkadr(a1)			; the cups address into the liquid
	move.l	#bossvacpat,patbase(a1)	**
	move.w	#$6460,sproffset(a1)	**
	move.b	#af_scra,actflg(a1)
	move.b	#$40/2,sprhsize(a1)	
	move.b	#4,sprpri(a1)
	move.l	xposi(a0),xposi(a1)
	move.l	yposi(a0),yposi(a1)
	add.b	#word*6,r_no0(a1)		; cup routine
	move.b	#word*3,r_no1(a1)		; liquid check routine
.worknai2
	addq.b	#word,r_no1(a0)
	
cup:
	move.l	actwkadr(a0),a1			; the bosses address
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	sub.w	#56,yposi(a0)
	btst	#cd_die,cddat(a0)
	bne.s	.cupdie
	btst	#CUPMOVEBIT,bflag2(a1)		; If not suppose to be moveing,
	beq.s	.skip				; skip.
	bsr	movecup
	bsr	liquidfallchk
	bra.s	.out
.skip
	btst	#OPENDOORBIT,bflag2(a1)
	beq.s	.out

	subq.w	#1,timer2(a0)
	bne.s	.out
	bclr	#OPENDOORBIT,bflag2(a1)
	bset	#CHEMFALLBIT,bflag2(a1)
	bset	#RETRACTBIT,bflag2(a1)
.out
	move.l	actwkadr(a0),a1
	move.b	cddat(a1),cddat(a0)
	move.b	actflg(a1),actflg(a0)
	move.w	cupx_m(a0),d0
	btst	#af_lrrev,actflg(a0)
	beq.s	.cnt
	neg.w	d0
.cnt
	add.w	d0,xposi(a0)
	lea	bossvacchg,a1
	jsr	patchg
	jmp	actionsub


.cupdie
	move.b	#word*5,r_no1(a0)		; breakcup
	bra.s	.out

breakcup:
	move.l	d7,-(sp)
    ; Set up the cup sprite
	move.b	#30,timer1(a0)			; time before parts start to fly
	move.l	actwkadr(a0),a1			; the bosses address
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	sub.w	#56,yposi(a0)
	move.w	cupx_m(a0),d0
	btst	#af_lrrev,actflg(a0)
	beq.s	.cnt
	neg.w	d0
.cnt
	add.w	d0,xposi(a0)
	move.b	#32,patno(a0)
	move.b	#DEATH,r_no0(a0)
	jsr	random
	asr.w	#8,d0
	asr.w	#6,d0
	move.w	d0,xspeed(a0)
	move.w	#-$380,yspeed(a0)

    ; See how many pieces
	moveq	#0,d7
	move.w	cupx_m(a0),d0			; This will tell us how many pieces
	add.w	#24,d0				; of the arm are to be made.
	bge.s	.zero	
	add.w	#24,d0
	bge.s	.one
	add.w	#24,d0
	bge.s	.two
.three	
	addq	#1,d7
.two	
	addq	#1,d7
.one	
	addq	#1,d7
.zero
	subq	#1,d7
	bmi.w	.done
    ; Make the pieces
.loop
	jsr	actwkchk
	bne.w	frameout				;z=0:ok	z=1:no
	move.b	#vacume_act,actno(a1)
	move.l	#bossvacpat,patbase(a1)
	move.b	#33,patno(a1)				; extension sprite
	move.b	#DEATH,r_no0(a1)			; death routine
	move.w	#$2460,sproffset(a1)	**
	move.b	actflg(a0),actflg(a1)
	move.b	#$40/2,sprhsize(a1)	
	move.b	#2,sprpri(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	add.w	#$8,yposi(a1)
	move.w	d7,d2
	add.w	d2,d2
	move.w	tbl(pc,d2.w),d3
	btst	#af_lrrev,actflg(a0)
	beq.s	.cnt02
	neg.w	d3
.cnt02
	add.w	d3,xposi(a1)
	jsr	random
	asr.w	#8,d0
	asr.w	#6,d0
	move.w	d0,xspeed(a1)
	move.w	#-$380,yspeed(a1)
	swap	d0
	add.b	#30,d0
	and.w	#$7f,d0	
	move.b	d0,timer1(a1)
	dbra	d7,.loop
.done
	move.l	(sp)+,d7
	bra	actionsub

tbl:
	dc.w	24,48,72

liquidfallchk:
	btst	#CHEMFALLBIT,bflag2(a1)		; If already falling, exit
	bne.w	.exit
	btst	#RETRACTBIT,bflag2(a1)		; If moveing in, exit.
	bne.w	.exit
	cmp.w	#-20,cupx_m(a0)
	blt.s	.cnt
	btst	#HITBIT,bflag1(a1)
	beq.w	.exit
	bclr	#HITBIT,bflag1(a1)
	bset	#DROPEARLYBIT,bflag1(a1)
	bra.s	.set
.cnt
	cmp.w	#-64,cupx_m(a0)
	bge.w	.exit
	move.w	playerwk+xposi,d1
	sub.w	#8,d1
	btst	#af_lrrev,actflg(a0)
	beq.s	.here
	add.w	cupx_m(a0),d1
	sub.w	xposi(a0),d1
	bgt.w	.exit
	cmpi.w	#-24,d1
	bge.s	.set
	rts
.here
	sub.w	cupx_m(a0),d1			; Otherwise, check our X versus
	sub.w	xposi(a0),d1			; sonics X and see if in the
	blt.s	.exit				; correct range. 
	cmp.w	#24,d1				; If not, exit.
	bgt.s	.exit				; Otherwise, it is time to fall
.set
	bset	#OPENDOORBIT,bflag2(a1)		; time to open the doors
	bclr	#CUPMOVEBIT,bflag2(a1)		; and stop the cup from moving
	move.w	#18,timer2(a0)			; timer to dump chem.

	jsr	actwkchk2
	bne.s	.exit
	move.b	#vacume_act,actno(a1)
	move.l	a0,actwkadr(a1)
	move.b	#CUPMASTER,r_no0(a1)
	move.b	#word*4,r_no1(a1)
	move.l	#bossvacpat,patbase(a1)	**
	move.w	#$2460,sproffset(a1)	**
	move.b	#af_scra,actflg(a1)
	move.b	#$40/2,sprhsize(a1)	
	move.b	#5,sprpri(a1)
	move.l	xposi(a0),xposi(a1)
	move.l	yposi(a0),yposi(a1)
	move.b	#11,mstno(a1)
	move.w	#36,timer2(a1)
.exit
	rts


movecup:
	moveq.w	#1,d0				; If retracting, we need to add 1
	btst	#RETRACTBIT,bflag2(a1)		; to our value, if extending, we
	bne.s	.cnt				; need to add -1.
	moveq.w	#-1,d0
.cnt
	cmp.w	#-16,cupx_m(a0)			; If cupx is -16, we are at the start.
	bne.s	.yo				; If not -16, see what to do.
	bclr	#RETRACTBIT,bflag2(a1)		; -16, so if retract bit is set, we
	beq.s	.yo				; just arrived, so clear the CUPMOVE bit.
	bclr	#CUPMOVEBIT,bflag2(a1)
	clr.b	r_no1(a0)			; Reinitialise us.
	move.l	a1,a2
	jsr	actwkchk2
	bne.s	.done
	move.b	#vacume_act,actno(a1)
	subq.b	#1,loop(a2)
	bne.s	.norm
	move.l	actwkadr(a0),actwkadr(a1); the bosses address into the hose
	move.l	#bossvacpat,patbase(a1)	**
	move.w	#$2460,sproffset(a1)	**
	move.b	#af_scra,actflg(a1)
	move.b	#$40/2,sprhsize(a1)	
	move.b	#4,sprpri(a1)
	move.l	xposi(a0),xposi(a1)
	move.l	yposi(a0),yposi(a1)
	bra.s	.done
.norm
	move.b	#FILLCUPMASTER,r_no0(a1)
	move.l	actwkadr(a0),actwkadr(a1)	; the boss
.done
	rts
.yo	
	move.w	cupx_m(a0),d1
	cmp.w	#-40,d1
	bge.s	.here
	cmp.w	#-64,d1
	bge.s	.here2
	move.b	#8,mstno(a0)
	cmp.w	#-88,d1
	blt.s	.here3
	bgt.s	.sub
	btst	#RETRACTBIT,bflag2(a1)
	beq.s	.exit
.sub
	add.w	d0,cupx_m(a0)
.exit
	rts
.here3
	move.w	#-88,cupx_m(a0)
	btst	#af_lrrev,actflg(a0)
	beq.s	.sub
	move.w	#88,cupx_m(a0)
	bra.s	.sub
.here2
	move.b	#7,mstno(a0)
	bra.s	.sub
.here	
	move.b	#6,mstno(a0)
	bra.s	.sub	
	

liquidchk:
	btst	#cd_die,cddat(a0)
	bne.w	frameout
	move.l	actwkadr(a0),a1			; the cups address
	move.l	actwkadr(a1),d0			; the bosses address
	beq	frameout			; if 0, the cup is dead
	move.l	d0,a1
	bclr	#CHEMFALLBIT,bflag2(a1)
	beq.s	.cnt1
	move.b	#POURMASTER,r_no0(a0)
	move.b	#0,r_no1(a0)
	bra.s	cupparts
.cnt1
	bclr	#DROPBIT,bflag2(a1)
	bne.s	.cnt
	tst.b	mstno(a0)
	bne.s	cupparts
	rts
.cnt
	tst.b	mstno(a0)
	bne.s	.cnt0
	move.b	#12-1,mstno(a0)
.cnt0
	add.b	#1,mstno(a0)
	cmp.b	#23,mstno(a0)
	blt.s	cupparts
	bclr	#GETCHEMBIT,bflag2(a1)
	bset	#CUPMOVEBIT,bflag2(a1)
	bra.s	cupparts

bottom:
	btst	#cd_die,cddat(a0)
	bne.w	frameout
	move.l	actwkadr(a0),a1
	move.l	actwkadr(a1),a1
	btst	#OPENDOORBIT,bflag2(a1)
	beq.s	cupparts
	cmp.b	#9,mstno(a0)
	bne.s	cupparts
	move.b	#10,mstno(a0)

cupparts:
	move.l	actwkadr(a0),a1
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	move.b	actflg(a1),actflg(a0)
	move.b	cddat(a1),cddat(a0)
	lea	bossvacchg,a1
	jsr	patchg
	jmp	actionsub

bottom2:
	btst	#cd_die,cddat(a0)
	bne.w	frameout
	subq.w	#1,timer2(a0)
	beq.w	frameout
	bra.s	cupparts

********************************************************************************
********************************************************************************

CHEMY	equ	$600				; the level of the chemical

chemicalpour_master
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	pour_tbl(pc,d0.w),d1
	jmp	pour_tbl(pc,d1.w)

pour_tbl:
	dc.w	pourinit-pour_tbl
	dc.w	pour-pour_tbl
	dc.w	chemballs-pour_tbl
	dc.w	hitbossinit-pour_tbl
	dc.w	hitboss-pour_tbl

pourinit:
	addq.b	#word,r_no1(a0)
	move.b	#$20,sprvs(a0)
	move.b	#25,mstno(a0)
	move.w	#$0,yspeed(a0)		
	
	move.l	actwkadr(a0),a1			; the cups address
	move.l	actwkadr(a1),a1			; the bosses address
	btst	#DROPEARLYBIT,bflag1(a1)
	beq.s	pour
	bclr	#DROPEARLYBIT,bflag1(a1)
	move.b	#word*3,r_no1(a0)
	move.w	#10-1,timer2(a0)

pour:
	bsr	speedset
	jsr	emycol_d
	tst.w	d1
	bmi.s	.done				; check for falling into chem.
	cmp.w	#CHEMY,yposi(a0)
	bge.s	leave

	lea	bossvacchg,a1
	jsr	patchg
	jmp	actionsub		

.done	
	add.w	d1,yposi(a0)			; adjust to the level
	move.l	actwkadr(a0),a1			; the cups address
	move.l	actwkadr(a1),a1			; the bosses address
	bset	#CUPMOVEBIT,bflag2(a1)		; the cup can now move
	bset	#RETRACTBIT,bflag2(a1)		; and should retract
	move.b	#FINDCHEM,r_no1(a1)		; We want to refill now.
	addq.b	#word,r_no1(a0)			; Want to make chem. balls
	move.b	#0,userflag(a0)
	jmp	actionsub	;????
leave
	move.l	actwkadr(a0),a1			; the cups address
	move.l	actwkadr(a1),a1			; the bosses address
	bset	#CUPMOVEBIT,bflag2(a1)		; the cup can now move
	bset	#RETRACTBIT,bflag2(a1)		; and should retract
	move.b	#FINDCHEM,r_no1(a1)		; We want to refill now.
	bra.w	frameout

hitbossinit:
	sub.w	#1,timer2(a0)
	bpl.s	.cnt
	move.b	#2,sprpri(a0)
	move.b	#37,patno(a0)
	move.l	actwkadr(a0),a1
	move.l	actwkadr(a1),a1
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)	
	addq.b	#word,r_no1(a0)
	move.b	#8,pattim(a0)
	bra.s	hitboss
.cnt
	bsr	speedset2
	lea	bossvacchg,a1
	jsr	patchg
	jmp	actionsub		

hitboss
	sub.b	#1,pattim(a0)
	bpl.s	.cnt
	add.b	#1,patno(a0)
	move.b	#8,pattim(a0)
	cmpi.b	#39,patno(a0)
	bgt.w	leave
	blt.s	.cnt
	add.b	#12,pattim(a0)
.cnt
	move.l	actwkadr(a0),a1
	move.l	actwkadr(a1),a1
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)	
	jmp	actionsub		



chemballs:
	moveq	#0,d0
	move.b	userflag(a0),d0
	bne.w	.main
.init
	add.w	#24,yposi(a0)
	add.w	#12,xposi(a0)
	btst	#af_lrrev,actflg(a0)
	beq.s	.yoo
	sub.w	#24,xposi(a0)
.yoo
	move.b	#4,sprvs(a0)
	move.b	#4,sprhs(a0)
	addq.b	#1,userflag(a0)
	move.b	#9,patno(a0)
	move.b	yspeed(a0),d0
	lsr.b	#1,d0
	move.b	d0,yspeed(a0)
	neg.w	yspeed(a0)
	jsr	random
	asr.w	#6,d0
	bmi.s	.here0
	add.w	#$200,d0
.here0	
	add.w	#-$100,d0
	move.w	d0,xspeed(a0)

	moveq	#2-1,d3
.loop
	jsr	actwkchk2
	bne.w	.end
	move.b	#vacume_act,actno(a1)
	move.l	a0,actwkadr(a1)			; the bosses address into the vacume
	move.l	#bossvacpat,patbase(a1)	**
	move.w	#$6460,sproffset(a1)	**
	move.b	#af_scra,actflg(a1)
	move.b	#$40/2,sprhsize(a1)	
	move.b	#2,sprpri(a1)
	move.l	xposi(a0),xposi(a1)
	move.l	yposi(a0),yposi(a1)
	move.b	#4,sprvs(a1)
	move.b	#4,sprhs(a1)
	move.b	#9,patno(a1)
	move.b	#POURMASTER,r_no0(a1)
	move.b	#word*2,r_no1(a1)	
	move.b	#1,userflag(a1)
	move.w	yspeed(a0),yspeed(a1)
	jsr	random
	asr.w	#6,d0
	bmi.s	.here
	add.w	#$200,d0
.here	
	add.w	#-$100,d0
	move.w	d0,xspeed(a1)
	swap	d0
	and.w	#$0300,d0
	add.w	d0,yspeed(a1)
	dbra	d3,.loop
.end
	bra	actionsub	
.main
	bsr	speedset
	jsr	emycol_d
	tst.w	d1
	bmi.s	.hit
	bra	frameoutchk
.hit	
	add.w	d1,yposi(a0)
	move.b	yspeed(a0),d0
	lsr.b	#1,d0
	move.b	d0,yspeed(a0)
	neg.w	yspeed(a0)
	bra	actionsub

********************************************************************************
********************************************************************************
********************************************************************************
********************************************************************************


vacumeguy:
	jsr	actwkchk2
	bne.s	.worknai

    ; Vacume Pack
	move.b	#vacume_act,actno(a1)
	move.l	a0,actwkadr(a1)			; the bosses address into the vacume
	move.l	#bossvacpat,patbase(a1)	**
	move.w	#$2460,sproffset(a1)	**
	move.b	#af_scra,actflg(a1)
	move.b	#$40/2,sprhsize(a1)	
	move.b	#2,sprpri(a1)
	move.l	xposi(a0),xposi(a1)
	move.l	yposi(a0),yposi(a1)
	move.b	#STICKTOBOSS,r_no0(a1)
.worknai
    ; Cup
	jsr	actwkchk2
	bne.s	.worknai2
	move.b	#vacume_act,actno(a1)
	move.l	a0,actwkadr(a1)			; the bosses address into the cup
	move.l	#bossvacpat,patbase(a1)	**
	move.w	#$2460,sproffset(a1)	**
	move.b	#af_scra,actflg(a1)
	move.b	#$40/2,sprhsize(a1)	
	move.b	#4,sprpri(a1)
	move.l	xposi(a0),xposi(a1)
	move.l	yposi(a0),yposi(a1)
	sub.w	#56,yposi(a1)
	sub.w	#16,xposi(a1)
	move.w	#-16,cupx_m(a1)
	add.b	#CUPMASTER,r_no0(a1)
	move.b	#6,mstno(a1)

.worknai2

    ; Hose
	jsr	actwkchk2
	bne.s	.out
	move.b	#vacume_act,actno(a1)
	move.l	a0,actwkadr(a1)			; the bosses address into the hose
	move.l	#bossvacpat,patbase(a1)	**
	move.w	#$2460,sproffset(a1)	**
	move.b	#af_scra,actflg(a1)
	move.b	#$40/2,sprhsize(a1)	
	move.b	#4,sprpri(a1)
	move.l	xposi(a0),xposi(a1)
	move.l	yposi(a0),yposi(a1)
.out
	rts

********************************************************************************
********************************************************************************
********************************************************************************
********************************************************************************

bossvac:
	bsr	checkflip
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	bossvacmove_tbl(pc,d0.w),d1
	jmp	bossvacmove_tbl(pc,d1.w)
	
bossvacmove_tbl:
	dc.w	moveonscreen-bossvacmove_tbl	; 0*word
	dc.w	findchemical-bossvacmove_tbl	; 1*word
	dc.w	getchemical-bossvacmove_tbl	; 2*word
	dc.w	dumponsonic-bossvacmove_tbl	; 3*word
	dc.w	bosshit-bossvacmove_tbl		; 4*word
	dc.w	bossdrop-bossvacmove_tbl	; 5*word
	dc.w	bossrunaway-bossvacmove_tbl	; 6*word

MOVEONSCREEN	equ	word*0
FINDCHEM	equ	word*1
GETCHEM		equ	word*2
DUMPCHEM	equ	word*3


checkflip
	cmpi.b	#word*4,r_no1(a0)
	bge.s	.done
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	bgt.s	.right
.left
	bclr	#cd_left,cddat(a0)
.done
	rts
.right
	bset	#cd_left,cddat(a0)
	rts
junk
	rts

bosshit:	
	subq.w	#1,boss1_time(a0)
	bpl.w	bossbomb
.jump:
	bset.b	#cd_right,cddat(a0)	
	bclr.b	#cd_die,cddat(a0)
	clr.w	xspeed(a0)		
	addq.b	#word,r_no1(a0)		
	move.w	#-38,boss1_time(a0)	
	tst.b	bossflag
	bne.s	.end
	move.b	#1,bossflag
.end:
	rts

bossdrop:
		addq.w	#01,boss1_time(a0)
		beq.s	.turn		
		bpl.s	.rise_up	
.falling:
		addi.w	#$18,yspeed(a0)		;加速しながら落ちる。
		bra.s	.exit
.turn:
		clr.w	yspeed(a0)
		bra.s	.exit
.rise_up:
		cmpi.w	#48,boss1_time(a0)	;上昇終わりか？
		bcs.s	.go_up	;上昇中
		beq.s	.fire	;アフタバーナー点火
		cmpi.w	#56,boss1_time(a0)
		bcs.s	.exit
		addq.b	#word,r_no1(a0)		;モードを進める。
		bra.s	.exit
.go_up:
		subi.w	#$08,yspeed(a0)		;加速しながら上がる。
		bra.s	.exit
.fire:
		clr.w	yspeed(a0)		;上昇終了。
;;		move.w	#$81,d0
;;		jsr	bgmset
.exit:
		bsr.w	speedset_m		;移動
		bra.w	boss_ysub


bossrunaway:	
	bset	#DEATHFLYBIT,bflag2(a0)
	move.w	#$400,xspeed(a0)	
	move.w	#-$040,yspeed(a0)	
	cmpi.w	#$2ac0,scralim_right	
*	cmpi.w	#$02c0,scralim_right
	beq.s	.jump
	addq.w	#2,scralim_right	
	bra.s	.jump2
.jump:
	tst.b	actflg(a0)		
*	bpl.w	frameout		
	bpl.s	.frameout
.jump2:
	bsr.w	speedset_m		
	bra.w	boss_ysub
.frameout:
	addq.l	#4,sp
	jmp	frameout



STOPYVAL	equ	$5a0

moveonscreen:
	move.w	#$100,yspeed(a0)
	bsr.w	speedset_m
	cmpi.w	#STOPYVAL,yposi_m(a0)	
	bne.s	.end
	move.w	#$000,yspeed(a0)	
	addq.b	#word,r_no1(a0)		
.end:

********************************************************************************

boss_ysub:	;
	move.b	boss_direc(a0),d0	
	jsr	sinset			
	asr.w	#6,d0			
	add.w	yposi_m(a0),d0		
	move.w	d0,yposi(a0)		
	move.w	xposi_m(a0),xposi(a0)	
	addq.b	#2,boss_direc(a0)	
	;
	cmpi.b	#word*4,r_no1(a0)	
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
	bclr	#HITBIT,bflag1(a0)
.jump2:
	rts
.die:		
	moveq	#1000/10,d0
	bsr.w	scoreup
	move.b	#word*4,r_no1(a0)	
	move.w	#60*3-1,boss1_time(a0)	
	rts

********************************************************************************

speedset_m:	;xposi_m & yposi_m 
	move.l	xposi_m(a0),d2
	move.l	yposi_m(a0),d3
	move.w	xspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d2
	move.w	yspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	add.l	d0,d3
	move.l	d2,xposi_m(a0)
	move.l	d3,yposi_m(a0)
	rts

********************************************************************************

bossbomb:	
	move.b	systemtimer+3,d0	
	andi.b	#7,d0			
	bne.s	.jump
	jsr	actwkchk
	bne.s	.worknai		;z=0:ok	z=1:no
	move.b	#billbomb_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	jsr	random
	move.w	d0,d1
	moveq	#0,d1
	move.b	d0,d1
	lsr.b	#2,d1
	subi.w	#$40/2,d1
	add.w	d1,xposi(a1)
	lsr.w	#8,d0
	lsr.b	#2,d0
	subi.w	#$40/2,d0
	add.w	d0,yposi(a1)
.worknai:
.jump:	
	rts

explode:
	jsr	actwkchk
	bne.s	.worknai2		;z=0:ok	z=1:no
	move.b	#billbomb_act,actno(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
.worknai2:
	rts

********************************************************************************

CHEMXPOSI1	equ	$580
CHEMXPOSI2	equ	$680
CHEMXPOSI3	equ	$780
CHEMYPOSI	equ	$5a0

POINT1		equ	(CHEMXPOSI2-CHEMXPOSI1)/2+CHEMXPOSI1
POINT2		equ	(CHEMXPOSI3-CHEMXPOSI2)/2+CHEMXPOSI2

timer2		equ	$2a

findchemical
	cmp.w	#POINT1,xposi_m(a0)
	blt.s	.first
	cmp.w	#POINT2,xposi_m(a0)
	blt.s	.second
.third
	move.w	#CHEMXPOSI3,d0
	bra.s	.norm
.second
	move.w	#CHEMXPOSI2,d0
	bra.s	.norm
.first	
	move.w	#CHEMXPOSI1,d0
.norm
	move.w	#$38,d1
	btst	#af_lrrev,actflg(a0)
	beq.s	.join
	neg.w	d1
.join
	add.w	d1,d0
	cmp.w	xposi_m(a0),d0
	beq.s	.here
	bgt.s	.r
	move.w	#-$80,xspeed(a0)	
	bra.s	.cnt
.r
	move.w	#$80,xspeed(a0)
.cnt
	bsr.w	speedset_m
	bra.w	boss_ysub
.here
	cmpi.w	#CHEMYPOSI,yposi_m(a0)	
	bne.w	boss_ysub
	move.w	#$000,xspeed(a0)
	move.w	#$000,yspeed(a0)
	addq.b	#word,r_no1(a0)		
	btst	#CUPMOVEBIT,bflag2(a0)		; if the cup is already moveing
	beq.s	.here2				; i have already got the chem.
	bclr	#GETCHEMBIT,bflag2(a0)
	bra.w	boss_ysub
.here2
	bset	#GETCHEMBIT,bflag2(a0)		; this starts the suck routine
	bra.w	boss_ysub


********************************************************************************

getchemical:
	btst	#GETCHEMBIT,bflag2(a0)
	beq.s	.done
	bra.w	boss_ysub
.done
	addq.b	#word,r_no1(a0)
	bra.w	boss_ysub

********************************************************************************

MAXXPOSI	equ	CHEMXPOSI3+$40
MINXPOSI	equ	CHEMXPOSI1-$28

dumponsonic:

	move.w	playerwk+xposi,d0
	add.w	#76,d0
	cmp.w	xposi_m(a0),d0
	bgt.s	.right
	beq.w	boss_ysub

	sub.l	#$8000,xposi_m(a0)
	cmp.w	#MINXPOSI,xposi_m(a0)
	bgt.w	boss_ysub
	move.w	#MINXPOSI,xposi_m(a0)
	bra.w	boss_ysub
.right
	add.l	#$8000,xposi_m(a0)
	cmp.w	#MAXXPOSI,xposi_m(a0)
	blt.w	boss_ysub
	move.w	#MAXXPOSI,xposi_m(a0)
	bra.w	boss_ysub

********************************************************************************
********************************************************************************
********************************************************************************
********************************************************************************


bossvacchg:
	dc.w	bossvacchg00-bossvacchg,bossvacchg01-bossvacchg
	dc.w	bossvacchg02-bossvacchg,bossvacchg03-bossvacchg
	dc.w	bossvacchg04-bossvacchg,bossvacchg05-bossvacchg
	dc.w	bossvacchg06-bossvacchg,bossvacchg07-bossvacchg
	dc.w	bossvacchg08-bossvacchg,bossvacchg09-bossvacchg
	dc.w	bossvacchg10-bossvacchg,bossvacchg11-bossvacchg
	dc.w	bossvacchg12-bossvacchg,bossvacchg13-bossvacchg
	dc.w	bossvacchg14-bossvacchg,bossvacchg15-bossvacchg
	dc.w	bossvacchg16-bossvacchg,bossvacchg17-bossvacchg
	dc.w	bossvacchg18-bossvacchg,bossvacchg19-bossvacchg
	dc.w	bossvacchg20-bossvacchg,bossvacchg21-bossvacchg
	dc.w	bossvacchg22-bossvacchg,bossvacchg23-bossvacchg
	dc.w	bossvacchg24-bossvacchg,bossvacchg25-bossvacchg
	dc.w	bossvacchg26-bossvacchg

bossvacchg00:				; vacume pack
	dc.b	16-1
	dc.b	00,-1

bossvacchg01:				; hose piece
	dc.b	16-1
	dc.b	01,-1

bossvacchg02:				; hose suck pieces
	dc.b	6-1
	dc.b	02,03,02,-1

bossvacchg03:
	dc.b	6-1
	dc.b	02,03,-1

bossvacchg04:
	dc.b	3-1
	dc.b	04,05,06,07,08,-1	; drip

bossvacchg05:
	dc.b	4-1			; drop
	dc.b	09,-1

bossvacchg06:				; cup/1 extension
	dc.b	16-1
	dc.b	10,-1

bossvacchg07				; cup/2 extensions
	dc.b	16-1
	dc.b	28,-1

bossvacchg08:				; cup/3 extensions
	dc.b	16-1
	dc.b	30,-1

bossvacchg09:				; the bottom of the cup
	dc.b	16-1
	dc.b	11,-1

bossvacchg10:
	dc.b	4-1			; bottom of cup doors
	dc.b	12,12,13,13,13,13,13,12,12,-3,09

bossvacchg11:				; bottom of cup doors
	dc.b	4-1
	dc.b	14,14,15,15,15,15,15,14,14,-1


bossvacchg12:				; the chem. in the cup
	dc.b	16-1
	dc.b	16,-1
bossvacchg13:
	dc.b	16-1
	dc.b	17,-1
bossvacchg14:
	dc.b	16-1
	dc.b	18,-1
bossvacchg15:
	dc.b	16-1
	dc.b	19,-1
bossvacchg16:
	dc.b	16-1
	dc.b	20,-1
bossvacchg17:
	dc.b	16-1
	dc.b	21,-1
bossvacchg18:
	dc.b	16-1
	dc.b	22,-1
bossvacchg19:
	dc.b	16-1
	dc.b	23,-1
bossvacchg20:
	dc.b	16-1
	dc.b	24,-1
bossvacchg21:
	dc.b	16-1
	dc.b	25,-1
bossvacchg22:
	dc.b	16-1
	dc.b	26,-1
bossvacchg23:
	dc.b	16-1
	dc.b	27,-1

bossvacchg24:				; cup/2 extensions
	dc.b	16-1
	dc.b	28,-1


bossvacchg25:				; chem. falling
	dc.b	2-1
	dc.b	29,31,-1

bossvacchg26:				; cup/3 extensions
	dc.b	16-1
	dc.b	30,-1
	even

bossvacpat:
	dc.w	bossvacpat00-bossvacpat,bossvacpat01-bossvacpat
	dc.w	bossvacpat02-bossvacpat,bossvacpat03-bossvacpat
	dc.w	bossvacpat04-bossvacpat,bossvacpat05-bossvacpat
	dc.w	bossvacpat06-bossvacpat,bossvacpat07-bossvacpat
	dc.w	bossvacpat08-bossvacpat,bossvacpat09-bossvacpat
	dc.w	bossvacpat10-bossvacpat,bossvacpat11-bossvacpat
	dc.w	bossvacpat12-bossvacpat,bossvacpat13-bossvacpat
	dc.w	bossvacpat14-bossvacpat,bossvacpat15-bossvacpat
	dc.w	bossvacpat16-bossvacpat,bossvacpat17-bossvacpat
	dc.w	bossvacpat18-bossvacpat,bossvacpat19-bossvacpat
	dc.w	bossvacpat20-bossvacpat,bossvacpat21-bossvacpat
	dc.w	bossvacpat22-bossvacpat,bossvacpat23-bossvacpat
	dc.w	bossvacpat24-bossvacpat,bossvacpat25-bossvacpat
	dc.w	bossvacpat26-bossvacpat,bossvacpat27-bossvacpat
	dc.w	bossvacpat28-bossvacpat,bossvacpat29-bossvacpat
	dc.w	bossvacpat30-bossvacpat,bossvacpat31-bossvacpat
	dc.w	bossvacpat32-bossvacpat,bossvacpat33-bossvacpat
	dc.w	bossvacpat34-bossvacpat,bossvacpat35-bossvacpat
	dc.w	bossvacpat36-bossvacpat,bossvacpat37-bossvacpat
	dc.w	bossvacpat38-bossvacpat,bossvacpat39-bossvacpat

bossvacpat00:				; holding tank/faucet
	dc.b	$00,$03
	spno	$b8,$0d,$0000,$f8	; faucet
	spno	$c8,$0a,$0008,$08	; holding tank
	spno	$e0,$05,$0011,$10	; connector
	
		
bossvacpat01:
	dc.b	$00,$01			; hose piece
	spno	$fc,$00,$0024,$fc
	
	
bossvacpat02:				; hose suck 1
	dc.b	$00,$01
	spno	$fc,$04,$0025,$f5

bossvacpat03:				; hose suck 2
	dc.b	$00,$01
	spno	$fc,$04,$0027,$f6

bossvacpat04:				; drip 1
	dc.b	$00,$01
	spno	$c4,$00,$0036,$fb

bossvacpat05:				; drip 2
	dc.b	$00,$01
	spno	$c4,$00,$0037,$fb

bossvacpat06:				; drip 3
	dc.b	$00,$01
	spno	$c4,$00,$0038,$fb

bossvacpat07:				; drip 4
	dc.b	$00,$01
	spno	$c4,$01,$0039,$fb

bossvacpat08:				; drip 5
	dc.b	$00,$01
	spno	$c4,$01,$003b,$fb

bossvacpat09:				; drop
	dc.b	$00,$01
	spno	$fc,$00,$003d,$fc

bossvacpat10:				; used with pat00
	dc.b	$00,$02
	spno	$00,$0e,$0015,$00	; cup
	spno	$08,$08,$0021,$18	; extension

    ; The bottom of the cups
bossvacpat11:
	dc.b	$00,$01			; the bottom of the cup
	spno	$18,$08,$0029,$00
bossvacpat12	
	dc.b	$00,$01
	spno	$18,$08,$002c,$00
bossvacpat13	
	dc.b	$00,$01
	spno	$18,$08,$002f,$08
bossvacpat14	
	dc.b	$00,$01
	spno	$18,$04,$0032,$fc
bossvacpat15
	dc.b	$00,$01
	spno	$18,$04,$0034,$fc
		
    ; The liquid being filled
bossvacpat16	
	dc.b	$00,$01
	spno	$10,$08,$0063,$00
bossvacpat17	
	dc.b	$00,$01
	spno	$10,$08,$0066,$00
bossvacpat18	
	dc.b	$00,$01
	spno	$10,$08,$0069,$00
bossvacpat19	
	dc.b	$00,$01
	spno	$10,$08,$006c,$00
bossvacpat20	
	dc.b	$00,$02
	spno	$10,$08,$006c,$00
	spno	$08,$08,$0063,$00
bossvacpat21	
	dc.b	$00,$02
	spno	$10,$08,$006c,$00
	spno	$08,$08,$0066,$00
bossvacpat22	
	dc.b	$00,$02
	spno	$10,$08,$006c,$00
	spno	$08,$08,$0069,$00
bossvacpat23	
	dc.b	$00,$02
	spno	$10,$08,$006c,$00
	spno	$08,$08,$006c,$00
bossvacpat24	
	dc.b	$00,$03
	spno	$10,$08,$006c,$00
	spno	$08,$08,$006c,$00
	spno	$00,$08,$0063,$00
bossvacpat25	
	dc.b	$00,$03
	spno	$10,$08,$006c,$00
	spno	$08,$08,$006c,$00
	spno	$00,$08,$0066,$00
bossvacpat26	
	dc.b	$00,$03
	spno	$10,$08,$006c,$00
	spno	$08,$08,$006c,$00
	spno	$00,$08,$0069,$00
bossvacpat27	
	dc.b	$00,$03
	spno	$10,$08,$006c,$00
	spno	$08,$08,$006c,$00
	spno	$00,$08,$006c,$00

bossvacpat28:				; used with pat00
	dc.b	$00,$03
	spno	$00,$0e,$0015,$00	; long cup
	spno	$08,$08,$0021,$18	; extension
	spno	$08,$08,$0021,$30	; extension


bossvacpat29:				; the chemical falling
	dc.b	$00,$01
	spno	$00,$0b,$003e,$00


bossvacpat30:				; used with pat00
	dc.b	$00,$04
	spno	$00,$0e,$0015,$00	; cup
	spno	$08,$08,$0021,$18	; extension
	spno	$08,$08,$0021,$30	; extension
	spno	$08,$08,$0021,$48	; extension

bossvacpat31:				; the chemical falling flipped
	dc.b	$00,$01
	spno	$00,$0b,$083e,$00

bossvacpat32:				; 
	dc.b	$00,$01
	spno	$00,$0e,$0015,$00	; cup

bossvacpat33:				; 
	dc.b	$00,$01
	spno	$00,$08,$0021,$00	; extension

bossvacpat34:				
	dc.b	$00,$01
	spno	$b8,$0d,$0000,$f8	; faucet

bossvacpat35:				
	dc.b	$00,$01
	spno	$c8,$0a,$0008,$08	; holding tank

bossvacpat36:				
	dc.b	$00,$01
	spno	$e0,$05,$0011,$10	; connector


bossvacpat37:
	dc.b	$00,$01
	spno	$e0,$0a,$004a,$f0
bossvacpat38:
	dc.b	$00,$01
	spno	$e8,$0d,$0053,$f0
bossvacpat39:
	dc.b	$00,$01
	spno	$e8,$0d,$005b,$f0


	IFNE 0
;
;	Map table
;
zdbsp00:
; B_ZD_M1          Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0000,$f0

zdbsp01:
; B_ZD_M2          Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$0008,$f4

zdbsp02:
; B_ZD_M3          Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0011,$f8

zdbsp03:
; B_ZD_CUP         Hsize 032 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0e,$0015,$f0

zdbsp04:
; B_ZD_ARM         Hsize 024 Vsize 008
	dc.b	$00,$01

	spno	$fc,$08,$0021,$f4

zdbsp05:
; B_ZD_POMP1       Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$0024,$fc

zdbsp06:
; B_ZD_POMP2       Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$fc,$04,$0025,$f8

zdbsp07:
; B_DZ_POMP3       Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$fc,$04,$0027,$f8

zdbsp08:
; B_ZD_COVER0      Hsize 024 Vsize 008
	dc.b	$00,$01

	spno	$fc,$08,$0029,$f4

zdbsp09:
; B_ZD_COVER1      Hsize 024 Vsize 008
	dc.b	$00,$01

	spno	$fc,$08,$002c,$f4

zdbsp10:
; B_ZD_COVER2      Hsize 024 Vsize 008
	dc.b	$00,$01

	spno	$fc,$08,$002f,$f4

zdbsp11:
; B_ZD_COVER3      Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$fc,$04,$0032,$f8

zdbsp12:
; B_ZD_COVER4      Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$fc,$04,$0034,$f8

zdbsp13:
; B_ZD_DROP1       Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$0036,$fc

zdbsp14:
; B_ZD_DROP2       Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$0037,$fc

zdbsp15:
; B_ZD_DROP3       Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$0038,$fc

zdbsp16:
; B_ZD_DROP4       Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$0039,$fc

zdbsp17:
; B_ZD_DROP5       Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$003b,$fc

zdbsp18:
; B_ZD_DROP6       Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$003d,$fc

zdbsp19:
; B_ZD_DROP7       Hsize 024 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0b,$003e,$f4

zdbsp20:
; B_ZD_DROP8       Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$004a,$f4

zdbsp21:
; B_ZD_DROP9       Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0053,$f0

zdbsp22:
; B_ZD_DROP10      Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$005b,$f0

zdbsp23:
; B_ZD_CM1         Hsize 024 Vsize 008
	dc.b	$00,$01

	spno	$fc,$08,$0063,$f4

zdbsp24:
; B_ZD_CM2         Hsize 024 Vsize 008
	dc.b	$00,$01

	spno	$fc,$08,$0066,$f4

zdbsp25:
; B_ZD_CM3         Hsize 024 Vsize 008
	dc.b	$00,$01

	spno	$fc,$08,$0069,$f4

zdbsp26:
; B_ZD_CM4         Hsize 024 Vsize 008
	dc.b	$00,$01

	spno	$fc,$08,$006c,$f4

	ENDC

