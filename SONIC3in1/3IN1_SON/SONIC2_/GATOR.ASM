;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	gator,gatorpat

	xref	patchg,frameoutchk,speedset,emycol_d,frameout
	xref	actionsub,actwkchk,random,sinset,speedset2

gator_time	equ	$30
gator_flag	equ	$32

gator:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	gator_move_tbl(pc,d0.w),d1
		jmp	gator_move_tbl(pc,d1.w)
gator_move_tbl:
		dc.w	gatorinit-gator_move_tbl
		dc.w	gatormove-gator_move_tbl

gatorinit:
	move.l	#gatorpat,patbase(a0)		; our pattern base 
	move.w	#$2300,sproffset(a0)		; what palette/where in the vdp we are
	ori.b	#af_scra,actflg(a0)		; in scroll a ????
	move.b	#10,colino(a0)			; change ?	********
	move.b	#4,sprpri(a0)			; our priority
	move.b	#$20/2,sprhsize(a0)		; change	********
	move.b	#16,sprvs(a0)
	move.b	#08,sprhs(a0)
	bsr.w	speedset
	jsr	emycol_d
	tst.w	d1
	bpl.s	.end
	add.w	d1,yposi(a0)
	move.w	#0,yspeed(a0)
	addq.b	#word,r_no0(a0)
.end:
	rts


gatormove:
	moveq	#0,d0
	move.b	r_no1(a0),d0			; which routine?
	move.w	gatormove_tbl(pc,d0.w),d1	; get the routine from the table
	jsr	gatormove_tbl(pc,d1.w)		; and jump there
	lea	gatorchg,a1
	bsr.w	patchg				; set the new pattern
	bra	frameoutchk

gatormove_tbl:
	dc.w	gator_0-gatormove_tbl		; stopped
	dc.w	gator_1-gatormove_tbl		; moveing

gator_0:	;wait					; I'm at an edge so wait one second
	subq.w	#1,gator_time(a0)		; before turning around.
	bpl.s	.jump				; not one sec. so jump to end
	addq.b	#word,r_no1(a0)			; time's up, so set up next routine
	move.w	#-$c0,xspeed(a0)		; set the speed
	move.b	#0,mstno(a0)			; set the pattern
	bchg.b	#cd_right,cddat(a0)		; set the direction
	bne.s	.jump
	neg.w	xspeed(a0)			; make the speed correct
.jump:
	rts

gator_1:	;move					; I'm moving
	bsr	checksonic			; see if sonic is close
	bsr.w	speedset2			; set my position/speed
	jsr	emycol_d			; see what I've hit
	cmpi.w	#-8,d1				
	blt.s	.jump2				; at an edge so stop
	cmpi.w	#12,d1
	bge.s	.jump2				; at an edge so stop
	add.w	d1,yposi(a0)			; set my positiom

.end:	rts

.jump2:						; AT AN EDGE SO STOP
	subq.b	#word,r_no1(a0)			; set up for next routine
	move.w	#60-1,gator_time(a0)		; set the wait timer (1 sec)
	move.w	#$000,xspeed(a0)		; set my speed to 0
	move.b	#1,mstno(a0)			; set my animation to still anim.
	rts

checksonic:
	move.w	xposi(a0),d0
	sub.w	playerwk+xposi,d0
	bmi.s	.rt
.lft	
	cmp.w	#64,d0
	bgt.s	.out
	btst	#cd_left,cddat(a0)
	beq.s	.set
	rts
.rt
	cmp.w	#-64,d0
	blt.s	.out
	btst	#cd_left,cddat(a0)
	beq.s	.out
.set
	move.b	#2,mstno(a0)
	rts
.out
	move.b	#0,mstno(a0)
	rts

gatorchg:
	dc.w	gatorchg00-gatorchg
	dc.w	gatorchg01-gatorchg
	dc.w	gatorchg02-gatorchg

gatorchg00:
	dc.b	4-1
	dc.b	00,04,02,03,01,05,-1

gatorchg01:
	dc.b	16-1
	dc.b	00,-1

gatorchg02:
	dc.b	4-1
	dc.b	06,10,08,09,07,11,-1
	even

gatorpat:
	dc.w	gatorsp00-gatorpat
	dc.w	gatorsp01-gatorpat
	dc.w	gatorsp02-gatorpat
	dc.w	gatorsp03-gatorpat
	dc.w	gatorsp04-gatorpat
	dc.w	gatorsp05-gatorpat

	dc.w	gatorsp06-gatorpat
	dc.w	gatorsp07-gatorpat
	dc.w	gatorsp08-gatorpat
	dc.w	gatorsp09-gatorpat
	dc.w	gatorsp10-gatorpat
	dc.w	gatorsp11-gatorpat

gatorsp00:
	dc.b	$00,$04
	spno	$f8,$0e,$0000,$e4			; head 1
	spno	$f8,$05,$0018,$04			; back
	spno	$00,$01,$001c,$04			; fr. tread 1
	spno	$00,$05,$0020,$0c			; r. tread 1

gatorsp01:
	dc.b	$00,$04
	spno	$f8,$0e,$0000,$e4			; head 1
	spno	$f8,$05,$0018,$04			; back
	spno	$00,$01,$001c,$04			; fr. tread 1
	spno	$00,$05,$0024,$0c			; r. tread 2

gatorsp02:
	dc.b	$00,$04
	spno	$f8,$0e,$0000,$e4			; head 1
	spno	$f8,$05,$0018,$04			; back
	spno	$00,$01,$001c,$04			; fr. tread 1
	spno	$00,$05,$0028,$0c			; r. tread 3

gatorsp03:
	dc.b	$00,$04
	spno	$f8,$0e,$0000,$e4			; head 1
	spno	$f8,$05,$0018,$04			; back
	spno	$00,$01,$001e,$04			; fr. tread 2
	spno	$00,$05,$0020,$0c			; r. tread 1

gatorsp04:
	dc.b	$00,$04
	spno	$f8,$0e,$0000,$e4			; head 1
	spno	$f8,$05,$0018,$04			; back
	spno	$00,$01,$001e,$04			; fr. tread 2
	spno	$00,$05,$0024,$0c			; r. tread 2

gatorsp05:
	dc.b	$00,$04
	spno	$f8,$0e,$0000,$e4			; head 1
	spno	$f8,$05,$0018,$04			; back
	spno	$00,$01,$001e,$04			; fr. tread 2
	spno	$00,$05,$0028,$0c			; r. tread 3

gatorsp06:
	dc.b	$00,$04
	spno	$f0,$0b,$000c,$ec			; head 2
	spno	$f8,$05,$0018,$04			; back
	spno	$00,$01,$001c,$04			; fr. tread 1
	spno	$00,$05,$0020,$0c			; r. tread 1

gatorsp07:
	dc.b	$00,$04
	spno	$f0,$0b,$000c,$ec			; head 2
	spno	$f8,$05,$0018,$04			; back
	spno	$00,$01,$001c,$04			; fr. tread 1
	spno	$00,$05,$0024,$0c			; r. tread 2

gatorsp08:
	dc.b	$00,$04
	spno	$f0,$0b,$000c,$ec			; head 2
	spno	$f8,$05,$0018,$04			; back
	spno	$00,$01,$001c,$04			; fr. tread 1
	spno	$00,$05,$0028,$0c			; r. tread 3

gatorsp09:
	dc.b	$00,$04
	spno	$f0,$0b,$000c,$ec			; head 2
	spno	$f8,$05,$0018,$04			; back
	spno	$00,$01,$001e,$04			; fr. tread 2
	spno	$00,$05,$0020,$0c			; r. tread 1

gatorsp10:
	dc.b	$00,$04
	spno	$f0,$0b,$000c,$ec			; head 2
	spno	$f8,$05,$0018,$04			; back
	spno	$00,$01,$001e,$04			; fr. tread 2
	spno	$00,$05,$0024,$0c			; r. tread 2

gatorsp11:
	dc.b	$00,$04
	spno	$f0,$0b,$000c,$ec			; head 2
	spno	$f8,$05,$0018,$04			; back
	spno	$00,$01,$001e,$04			; fr. tread 2
	spno	$00,$05,$0028,$0c			; r. tread 3

	
 IFNE 0
;
;	Map table
;
gatorsp00:
; HEAD.01          Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f8,$0e,$0000,$f0

gatorsp01:
; HEAD.02          Hsize 024 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0b,$000c,$f4

gatorsp02:
; BACK             Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0018,$f8

gatorsp03:
; FR.TREAD.01      Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$001c,$fc

gatorsp04:
; FR.TREAD.02      Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$001e,$fc

gatorsp05:
; R.TREAD.01       Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0020,$f8

gatorsp06:
; R.TREAD.02       Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0024,$f8

gatorsp07:
; R.TREAD.03       Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0028,$f8
 ENDC
	
