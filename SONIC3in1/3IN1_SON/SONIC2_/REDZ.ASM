;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	redz,redzpat
	xref	actionsub,frameout,speedset2,patchg
	xref	emycol_d,actwkchk,speedset,frameout

redz_time	equ	$30
redz_flag	equ	$32

redz:
	moveq	#0,d0
	move.b	r_no0(a0),d0			; what routine
	move.w	redz_move_tbl(pc,d0.w),d1	; get it from the table
	jmp	redz_move_tbl(pc,d1.w)		; and jump there
redz_move_tbl:
	dc.w	redzinit-redz_move_tbl
	dc.w	redzmove-redz_move_tbl
	dc.w	redzdie-redz_move_tbl
redzinit:
	move.l	#redzpat,patbase(a0)		; the pattern base
	move.w	#$0500,sproffset(a0)		; vdp cell number
	move.b	#af_scra,actflg(a0)		; ???? what playefield a or b ????
	move.b	#4,sprpri(a0)			; his pri - in front of sonic?
	move.b	#$20/2,sprhsize(a0)		; horizontal size	
	move.b	#16,sprvs(a0)			; offset to vert. edge
	move.b	#06,sprhs(a0)			; offset to horz. edge
	move.b	#12,colino(a0)			; ******* change *******
	bsr.w	speedset			; set the speed
	jsr	emycol_d			; hit the ground?
	tst.w	d1
	bpl.s	.end				; haven't hit yet so go to end
	add.w	d1,yposi(a0)			; have hit so reset position
	move.w	#0,yspeed(a0)			; quit falling
	addq.b	#word,r_no0(a0)			; set up for next routine
	bchg.b	#cd_right,cddat(a0)		; start out facing left
.end:
	rts
redzmove:
	moveq	#0,d0
	move.b	r_no1(a0),d0			; which routine?
	move.w	redzmove_tbl(pc,d0.w),d1	; get the routine from the table
	jsr	redzmove_tbl(pc,d1.w)		; and jump there
	lea	redzchg,a1
	bsr.w	patchg				; set the new pattern
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0			; check to see if on the screen
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0			; off screen(frame) 
	bhi.w	.frameout			; on screen
	bra.w	actionsub
.frameout:					; OFF SCREEN
	lea	flagworkcnt,a2			
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.s	.frameout2
	bclr.b	#7,2(a2,d0.w)
.frameout2:
	bra.w	frameout			; take me out of the sprite list

redzmove_tbl:
	dc.w	redz_0-redzmove_tbl
	dc.w	redz_1-redzmove_tbl

redz_0:	;wait					; I'm at an edge so wait one second
	subq.w	#1,redz_time(a0)		; before turning around.
	bpl.s	.jump				; not one sec. so jump to end
	addq.b	#word,r_no1(a0)			; time's up, so set up next routine
	move.w	#-$80,xspeed(a0)		; set the speed
	move.b	#1,mstno(a0)			; set the pattern
	bchg.b	#cd_right,cddat(a0)		; set the direction
	bne.s	.jump
	neg.w	xspeed(a0)			; make the speed correct
.jump:
	rts

redz_1:	;move					; I'm moving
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
	move.w	#60-1,redz_time(a0)		; set the wait timer (1 sec)
	move.w	#$000,xspeed(a0)		; set my speed to 0
	move.b	#0,mstno(a0)			; set my animation to still anim.
	rts

redzdie:					; I have died so take me out of the list
	bra.w	frameout




redzchg:
	dc.w	redzchg0-redzchg,redzchg1-redzchg

redzchg0:
	dc.b	10-1	;timer
	dc.b	01,-1
redzchg1:
	dc.b	10-1	;timer
	dc.b	00,01,02,01,-1
	even
;------------------------------------------------------------------------------
redzpat:
	dc.w	redzsp0-redzpat
	dc.w	redzsp1-redzpat
	dc.w	redzsp2-redzpat

;
;	Map table
;
redzsp0:
; 01               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0000,$f0

redzsp1:
; 02               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0010,$f0

redzsp2:
; 03               Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0020,$f0

