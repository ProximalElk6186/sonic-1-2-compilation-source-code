;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	bfish,bfish2,bfishpat,bfish2pat,waterspeedset
	xref	actionsub,frameout,speedset,speedset2,fcol,patchg,jumpcolchk
	xref	actwkchk,emycol_d,soundset,frameoutchk
	
;------------------------------------------------------------------------------
movecounter	equ	$30			; the number of pixels moved
movecounter_m	equ	$32			; the max to move
yposi_m		equ	$34			; the y position master
jumpvel		equ	$36			; the jump velocity
jumpcounter	equ	$3a			; the jump counter
jumpcounter_m 	equ	$3c			; the jump counter master
movedec		equ	$3e			; the amount to dec. the move counter
jumpedyet	equ	$2a			; the jump flag

GRAVITY		equ	$1800			; gravity
WATERG		equ	$1000			; water resistance

**********************************************************************************
*			The master fish routine
		
bfish:
bfish2:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	fish2_move_tbl(pc,d0.w),d1
		jmp	fish2_move_tbl(pc,d1.w)
fish2_move_tbl:
		dc.w	fish2init-fish2_move_tbl
		dc.w	fish2move-fish2_move_tbl
		dc.w	fish2jump-fish2_move_tbl



**********************************************************************************
	; INITIALIZE THE FISH ROUTINE

fish2init:
	addq.b	#word,r_no0(a0)			; so we do fishmove next
	move.l	#bfishpat,patbase(a0)		; our pattern base change *******
	move.w	#$2530,sproffset(a0)		; what palette/where in the vdp we are
	ori.b	#af_scra,actflg(a0)		; in scroll a ????
	move.b	#10,colino(a0)			; change	********
	move.b	#4,sprpri(a0)			; our priority
	move.b	#$20/2,sprhsize(a0)		; change	********
	moveq	#0,d0				; high nibble of user flag is when to jump, 
	move.b	userflag(a0),d0			; low nibble is how far to swim
	move.b	d0,d1				; userflag is defined in the proper zoneact.lib
	and.w	#$f0,d1				; mask off low nibble
	add.w	d1,d1				; mult. by 4 because of speed
	add.w	d1,d1	
	move.w	d1,jumpcounter(a0)		; put it in the jump counter
	move.w	d1,jumpcounter_m(a0)		; and the master jump counter
	and.w	#$f,d0				; mask off high nibble
	lsl.w	#6,d0				; shift because of speed
	subq.w	#1,d0				; for counter
	move.w	d0,movecounter(a0)		; put it in the movement counter
	move.w	d0,movecounter_m(a0)		; and the master movement counter

	move.w	#-$080,xspeed(a0)		; swimming speed
	move.l	#-$48000,jumpvel(a0)		; jumping velocity
	move.w	yposi(a0),yposi_m(a0)		; save the starting y position
	bset.b	#cd_water,cddat(a0)
	btst.b	#cd_right,cddat(a0)		; see which direction
	beq.s	.jump
	neg.w	xspeed(a0)
.jump:

**********************************************************************************
	; THE FISHES MOVEMENT - LEFT/RIGHT

fish2move:
	cmp.w	#-1,jumpcounter(a0)		; if the jump counter = -1 have already jumped
	beq.s	.skip				; so skip the dec.
	subq.w	#1,jumpcounter(a0)		; otherwise, dec. the jump counter
.skip	subq.w	#1,movecounter(a0)		; dec. the movement counter
	bpl.s	.jump				    ; if it's positive, don't turn around
	move.w	movecounter_m(a0),movecounter(a0)   ; otherwise, turn around - reset move counter
	neg.w	xspeed(a0)			; set the swim speed
	bchg.b	#cd_right,cddat(a0)		; change the direction
	move.b	#1,mstno+1(a0)			; ????? BUT NEED IT!!!!
	move.w	jumpcounter_m(a0),jumpcounter(a0)   ; reset the jump counter
.jump:
	lea	fishchg,a1			; see if we need to update the pattern
	bsr.w	patchg
	bsr	speedset2			; set our speed (w/out gravity)
	tst.w	jumpcounter(a0)			; if jump counter is greater than 0
	bgt	frameoutchk			; or equals -1, continue.
	cmp.w	#-1,jumpcounter(a0)
	beq	frameoutchk
						; otherwise jump!
	move.l	#-$48000,jumpvel(a0)		; set the jumping velocity	
	addq.b	#word,r_no0(a0)			; for the next routine
	move.w	#-1,jumpcounter(a0)		; set to -1 to let know we have jumped
	move.b	#2,mstno(a0)			; set the up 45 pattern
	move.w	#1,movedec(a0)
	bra.w	frameoutchk


**********************************************************************************
	; THE FISHES JUMP

fish2jump:
	move.w	#$390,waterposi			; will take out ****************
	lea	fishchg,a1			; see if we need to update the pattern
	bsr.w	patchg
	move.w	movedec(a0),d0
	sub.w	d0,movecounter(a0)		; sub. the correct amount while jumping
	bsr.w	waterspeedset			; set the speed/positions for jumping in water
	tst.l	jumpvel(a0)			; if jump velocity is neg., still going up
	bpl.s	.level				; if plus, goin down
	move.w	yposi(a0),d0			; out of the water if my y is less
	cmp.w	waterposi,d0			; than the waters
	bgt	frameoutchk
	move.b	#3,mstno(a0)			; set faster animation for out of the water
	bclr.b	#cd_water,cddat(a0)		; clear, because no longer in the water
	tst.b	jumpedyet(a0)			; if 0, haven't jumped yet
	bne	frameoutchk			; otherwise, have laready junped so continue
		; THE SPLASH WILL GO HERE   ********
	move.w	xspeed(a0),d0			; double the x speed
	asl.w	#1,d0
	move.w	d0,xspeed(a0)
	addq.w	#1,movedec(a0)			; the amount to subtract from the movecounter
	st	jumpedyet(a0)			; let know we've already jumped
	bra	frameoutchk

.level	move.w	yposi(a0),d0			; have reached the top, so put in level patterns
	cmp.w	waterposi,d0			; check to see if still above the water 
	bgt.s	.below
	move.b	#1,mstno(a0)			; above the water so set the fast animation
	bra	frameoutchk
.below	move.b	#0,mstno(a0)			; below the water, so set the slow animation
	bset.b	#cd_water,cddat(a0)		; and the water bit flag.
	bne.s	.join		
	move.l	jumpvel(a0),d0
	asr.l	#1,d0
	move.l	d0,jumpvel(a0)
	nop	; THE SPLASH WILL GO HERE  ********
.join	move.w	yposi_m(a0),d0			; and see if we are back at the starting position
	cmp.w	yposi(a0),d0
	bgt	frameoutchk			; no so we're done.
	subq.b	#word,r_no0(a0)			; yes, so set for next routine
	tst.b	jumpedyet(a0)			; if haven't jumped, don't need to reset
	beq	frameoutchk			; the x speed, or the jumped flag
	move.w	xspeed(a0),d0			; otherwise, halve the x speed
	asr.w	#1,d0
	move.w	d0,xspeed(a0)
	sf	jumpedyet(a0)			; and reset the jumped flag
	bra	frameoutchk			; and continue


**********************************************************************************
*	Sets the speed while under water

waterspeedset:
		move.l	xposi(a0),d2
		move.l	yposi(a0),d3
		move.w	xspeed(a0),d0
		ext.l	d0
		asl.l	#8,d0
		add.l	d0,d2
		add.l	jumpvel(a0),d3
		btst	#cd_water,cddat(a0)
		beq.s	.cnt
		tst.l	jumpvel(a0)
		bpl.s	.sub
		addi.l	#WATERG,jumpvel(a0)
		addi.l	#WATERG,jumpvel(a0)
.sub		subi.l	#WATERG,jumpvel(a0)
.cnt		addi.l	#GRAVITY,jumpvel(a0)
		move.l	d2,xposi(a0)
		move.l	d3,yposi(a0)
		rts


;------------------------------------------------------------------------------
fishchg:
	dc.w	fishchg0-fishchg,fishchg1-fishchg
	dc.w	fishchg2-fishchg,fishchg3-fishchg
fishchg0:
	dc.b	15-1	;timer
	dc.b	00,01,-1
fishchg1:
	dc.b	4-1
	dc.b	00,01,-1		
fishchg2:
	dc.b	15-1	;timer
	dc.b	02,03,-1
fishchg3:
	dc.b	04-1	;timer
	dc.b	02,03,-1
	even
;------------------------------------------------------------------------------
;
;	Map table
;
bfish2pat:
bfishpat:
	dc.w	fish1sp0-bfishpat
	dc.w	fish1sp1-bfishpat
	dc.w	fish1sp2-bfishpat
	dc.w	fish1sp3-bfishpat

fish1sp0:
; 01               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0000,$f0

fish1sp1:
; 02               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0010,$f0

fish1sp2:
; 03               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0020,$f0

fish1sp3:
; 04               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0030,$f0

	even
