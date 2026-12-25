;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	stego,stegopat

	xref	patchg,frameoutchk,speedset,emycol_d,frameout
	xref	actionsub,actwkchk,speedset2

stego_time	equ	$30
stego_flag	equ	$32

stego:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	stego_move_tbl(pc,d0.w),d1
		jmp	stego_move_tbl(pc,d1.w)
stego_move_tbl:
		dc.w	stegoinit-stego_move_tbl
		dc.w	stegomove-stego_move_tbl


stegoinit:
	move.l	#stegopat,patbase(a0)		; our pattern base 
	move.w	#$23b2,sproffset(a0)		; what palette/where in the vdp we are
	ori.b	#af_scra,actflg(a0)		; in scroll a ????
	move.b	#10,colino(a0)			; change ?	********
	move.b	#4,sprpri(a0)			; our priority
	move.b	#$30/2,sprhsize(a0)		; change	********
	move.b	#16,sprvs(a0)
	move.b	#24,sprhs(a0)
	bsr.w	speedset
	jsr	emycol_d
	tst.w	d1
	bpl.s	.end
	add.w	d1,yposi(a0)
	move.w	#0,yspeed(a0)
	addq.b	#word,r_no0(a0)
.end:
	rts

stegomove:
	moveq	#0,d0
	move.b	r_no1(a0),d0			; which routine?
	move.w	stegomove_tbl(pc,d0.w),d1	; get the routine from the table
	jsr	stegomove_tbl(pc,d1.w)		; and jump there
	lea	stegochg,a1
	bsr.w	patchg				; set the new pattern
	bra.w	frameoutchk


stegomove_tbl:
	dc.w	stego_0-stegomove_tbl		; stopped
	dc.w	stego_1-stegomove_tbl		; moveing

stego_0:	;wait					; I'm at an edge so wait one second
	subq.w	#1,stego_time(a0)		; before turning around.
	bpl.s	.jump				; not one sec. so jump to end
	addq.b	#word,r_no1(a0)			; time's up, so set up next routine
	move.w	#-$80,xspeed(a0)		; set the speed
	move.b	#0,mstno(a0)			; set the pattern
	bchg.b	#cd_right,cddat(a0)		; set the direction
	bne.s	.jump
	neg.w	xspeed(a0)			; make the speed correct
.jump:
	rts

stego_1:	;move					; I'm moving
	bsr	checksonic			; see if sonic is close
	bsr.w	speedset			; set my position/speed
	jsr	emycol_d			; see what I've hit
	cmpi.w	#-8,d1				
	blt.s	.jump2				; at an edge so stop
	cmpi.w	#12,d1
	bge.s	.end				; at an edge so stop
	move.w	#0,yspeed(a0)
	add.w	d1,yposi(a0)			; set my positiom
.end:
	rts

.jump2:						; AT AN EDGE SO STOP
	subq.b	#word,r_no1(a0)			; set up for next routine
	move.w	#60-1,stego_time(a0)		; set the wait timer (1 sec)
	move.w	xspeed(a0),d0
	ext.l	d0
	asl.l	#8,d0
	sub.l	d0,xposi(a0)		; adjust my x
	move.w	#$000,xspeed(a0)		; set my speed to 0
	move.b	#1,mstno(a0)			; set my animation to still anim.
	rts

checksonic:
	move.w	xposi(a0),d0
	sub.w	playerwk+xposi,d0
	bmi.s	.rt
.lft	
	cmp.w	#96,d0
	bgt.s	.out
	btst	#cd_left,cddat(a0)
	bne.s	.out0
	move.b	#2,mstno(a0)
	move.w	#-$200,xspeed(a0)
.out
	rts
.out0
	move.b	#0,mstno(a0)
	move.w	#$80,xspeed(a0)
	rts
.rt
	cmp.w	#-96,d0
	blt.s	.out
	btst	#cd_left,cddat(a0)
	beq.s	.out1
	move.b	#2,mstno(a0)
	move.w	#$200,xspeed(a0)
	rts
.out1
	move.b	#0,mstno(a0)
	move.w	#-$80,xspeed(a0)
	rts


stegochg:
	dc.w	stegochg00-stegochg
	dc.w	stegochg01-stegochg
	dc.w	stegochg02-stegochg

stegochg00:
	dc.b	3-1
	dc.b	00,00,00,03,03,04
	dc.b	01,01,02,05,05,05,-1

stegochg01:
	dc.b	16-1
	dc.b	00,-1

stegochg02:
	dc.b	3-1
	dc.b	06,07,-1
	even

stegopat:
	dc.w	stegosp00-stegopat
	dc.w	stegosp01-stegopat
	dc.w	stegosp02-stegopat
	dc.w	stegosp03-stegopat
	dc.w	stegosp04-stegopat
	dc.w	stegosp05-stegopat

	dc.w	stegosp06-stegopat
	dc.w	stegosp07-stegopat

stegosp00:
	dc.b	$00,$05
	spno	$f0,$05,$0000,$f0		; head 0
	spno	$f0,$05,$0004,$00		; body
	spno	$f8,$01,$0008,$e8		; nose
	spno	$00,$05,$000a,$f0		; arm 0
	spno	$00,$09,$0022,$00		; wheel 0

stegosp01:
	dc.b	$00,$05
	spno	$f0,$05,$0000,$f0		; head 0
	spno	$f0,$05,$0004,$00		; body
	spno	$f8,$01,$0008,$e8		; nose
	spno	$00,$05,$000e,$f0		; arm 1
	spno	$00,$09,$0022,$00		; wheel 0

stegosp02:
	dc.b	$00,$05
	spno	$f0,$05,$0000,$f0		; head 0
	spno	$f0,$05,$0004,$00		; body
	spno	$f8,$01,$0008,$e8		; nose
	spno	$00,$05,$0012,$f0		; arm 2
	spno	$00,$09,$0022,$00		; wheel 0

stegosp03:
	dc.b	$00,$05
	spno	$f0,$05,$0000,$f0		; head 0
	spno	$f0,$05,$0004,$00		; body
	spno	$f8,$01,$0008,$e8		; nose
	spno	$00,$05,$000a,$f0		; arm 0
	spno	$00,$09,$0028,$00		; wheel 1

stegosp04:
	dc.b	$00,$05
	spno	$f0,$05,$0000,$f0		; head 0
	spno	$f0,$05,$0004,$00		; body
	spno	$f8,$01,$0008,$e8		; nose
	spno	$00,$05,$000e,$f0		; arm 1
	spno	$00,$09,$0028,$00		; wheel 1

stegosp05:
	dc.b	$00,$05
	spno	$f0,$05,$0000,$f0		; head 0
	spno	$f0,$05,$0004,$00		; body
	spno	$f8,$01,$0008,$e8		; nose
	spno	$00,$05,$0012,$f0		; arm 2
	spno	$00,$09,$0028,$00		; wheel 1
	
stegosp06:
	dc.b	$00,$04
	spno	$f0,$0b,$0016,$e8		; head 1
	spno	$f0,$05,$0004,$00		; body
	spno	$00,$09,$0022,$00		; wheel 0
	spno	$fb,$01,$002e,$1a		; rocket 0

stegosp07:
	dc.b	$00,$04
	spno	$f0,$0b,$0016,$e8		; head 1
	spno	$f0,$05,$0004,$00		; body
	spno	$00,$09,$0028,$00		; wheel 1
	spno	$fb,$01,$0030,$1a		; rocket 1
	

 IFNE 0
;
;	Map table
;
stegosp00:
; BODY             Hsize 032 Vsize 016
	dc.b	$00,$02

	spno	$f8,$05,$0000,$f0
	spno	$f8,$05,$0004,$00

stegosp01:
; NOSE             Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$0008,$fc

stegosp02:
; ARM.1            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$000a,$f8

stegosp03:
; ARM.2            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$000e,$f8

stegosp04:
; ARM.3            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0012,$f8

stegosp05:
; HEAD             Hsize 024 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0b,$0016,$f4

stegosp06:
; WHEEL.1          Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8,$09,$0022,$f4

stegosp07:
; WHEEL.2          Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8,$09,$0028,$f4

stegosp08:
; ROCKET.1         Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$002e,$fc

stegosp09:
; ROCKET.2         Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$0030,$fc

 ENDC
