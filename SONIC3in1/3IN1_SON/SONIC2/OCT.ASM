;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	oct,octpat

	xref	patchg,frameoutchk,speedset,emycol_d,frameout
	xref	actionsub,actwkchk,speedset2

yposi_m	    equ	    $2a	;2:master y posi
timer	    equ	    $2c ;2:a timer

oct:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	oct_move_tbl(pc,d0.w),d1
		jmp	oct_move_tbl(pc,d1.w)
oct_move_tbl:
		dc.w	octinit-oct_move_tbl
		dc.w	octmove-oct_move_tbl
		dc.w	octeye-oct_move_tbl
		dc.w	octshot-oct_move_tbl

octshot:
	sub.w	#1,timer(a0)
	bmi.s	?cnt
	rts
?cnt
	jsr	speedset2	;@@@	bsr	speedset2
	lea	octchg,a1
	jsr	patchg	;@@@	bsr.w	patchg
	jmp	frameoutchk	;@@@	bra	frameoutchk
	

octeye:
	subq.w	#1,timer(a0)
	beq	frameout_	;@@@	beq	frameout
	jmp	actionsub	;@@@	bra	actionsub

frameout_:			;@@@
	jmp	frameout	;@@@

octinit:
	move.l	#octpat,patbase(a0)		; our pattern base 
	move.w	#$2538,sproffset(a0)		; what palette/where in the vdp we are
	ori.b	#af_scra,actflg(a0)		; in scroll a ????
	move.b	#10,colino(a0)			; change ?	********
	move.b	#4,sprpri(a0)			; our priority
	move.b	#$20/2,sprhsize(a0)		; change	********
	move.b	#11,sprvs(a0)
	move.b	#08,sprhs(a0)
	jsr	speedset	;@@@	bsr.w	speedset
	jsr	emycol_d
	tst.w	d1
	bpl.b	?end
	add.w	d1,yposi(a0)
	move.w	#0,yspeed(a0)
	addq.b	#word,r_no0(a0)
	move.w	xposi(a0),d0
	sub.w	playerwk+xposi,d0
	bpl.s	?end
	bchg.b	#cd_right,cddat(a0)
?end:
	move.w	yposi(a0),yposi_m(a0)
	rts



octmove:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	octmove_tbl(pc,d0.w),d1
	jsr	octmove_tbl(pc,d1.w)

	lea	octchg,a1			
	jsr	patchg	;@@@	bsr.w	patchg
	jmp	frameoutchk	;@@@	bra	frameoutchk

octmove_tbl:
	dc.w	octstand-octmove_tbl
	dc.w	octnirami-octmove_tbl
	dc.w	octfly-octmove_tbl
	dc.w	octstay-octmove_tbl
	dc.w	octdown-octmove_tbl

octstand:
	move.w	xposi(a0),d0
	sub.w	playerwk+xposi,d0
	cmp.w	#128,d0
	bgt.s	?done
	cmp.w	#-128,d0
	blt.s	?done
	addq.b	#word,r_no1(a0)
	move.b	#3,mstno(a0)
	move.w	#$20,timer(a0)
?done	
	rts

octnirami:
	subq.w	#$01,timer(a0)
	bmi.b	?to_fly
	rts
?to_fly:
	addq.b	#word,r_no1(a0)
	move.b	#4,mstno(a0)
	move.w	#-$0200,yspeed(a0)
	jmp	speedset2	;@@@	bra	speedset2

octfly:
	addi.w	#$0010,yspeed(a0)
	bpl.b	?to_stay
	jmp	speedset2	;@@@	bra	speedset2
?to_stay:
	addq.b	#word,r_no1(a0)
	move.w	#60,timer(a0)
	bra	set_octshot

octstay:
	subq.w	#$01,timer(a0)
	bmi.b	?to_down
	rts
?to_down:
	addq.b	#word,r_no1(a0)
	rts

octdown:
	addi.w	#$0010,yspeed(a0)
	move.w	yposi(a0),d0
	cmp.w	yposi_m(a0),d0
	bcc.b	?to_stand
	jmp	speedset2	;@@@	bra	speedset2
?to_stand:
	clr.b	r_no1(a0)
	clr.b	mstno(a0)
	clr.w	yspeed(a0)
	move.b	#$01,patno(a0)
	rts






set_octshot:
	jsr	actwkchk
	bne.s	?end
	move.b	#oct_act,actno(a1)
	move.b	#word*3,r_no0(a1)		; the shot routine
	move.l	#octpat,patbase(a1)		; our pattern base 
	move.w	#$2538,sproffset(a1)		; what palette/where in the vdp we are
	move.b	#4,sprpri(a1)			; our priority
	move.b	#$20/2,sprhsize(a1)		; change	********
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.w	#15,timer(a1)
	move.b	actflg(a0),actflg(a1)
	move.b	cddat(a0),cddat(a1)
	move.b	#2,mstno(a1)
	move.b	#24+$80,colino(a1)
	move.w	#-$200,xspeed(a1)	
	btst	#af_lrrev,actflg(a1)
	beq.s	?end
	neg.w	xspeed(a1)
?end
	rts





octchg:
	dc.w	octchg00-octchg
	dc.w	octchg01-octchg
	dc.w	octchg02-octchg
	dc.w	octchg03-octchg
	dc.w	octchg04-octchg

octchg00:
	dc.b	16-1
	dc.b	01,00,-1

octchg01:
	dc.b	4-1
	dc.b	01,02,03,-1

octchg02:
	dc.b	3-1
	dc.b	05,06,-1
;;;	even

octchg03:
	dc.b	16-1
	dc.b	04,-1
;;;	even

octchg04:
	dc.b	08-1
	dc.b	00,01,-3,01
;;;	even

octpat:
	dc.w	octsp00-octpat
	dc.w	octsp01-octpat
	dc.w	octsp02-octpat
	dc.w	octsp03-octpat
	dc.w	octsp04-octpat
	dc.w	octsp05-octpat
	dc.w	octsp06-octpat
;
;	Map table
;
octsp00:
; OCT1             Hsize 032 Vsize 032
	dc.b	$00,$02

	spno	$eb,$0d,$0000,$f0
	spno	$fb,$0d,$0008,$f0

octsp01:
; OCT2             Hsize 048 Vsize 032
	dc.b	$00,$03

	spno	$f0,$0d,$0000,$f0
	spno	$00,$09,$0010,$e8
	spno	$00,$09,$0016,$00

octsp02:
; OCT3             Hsize 048 Vsize 032
	dc.b	$00,$03

	spno	$f0,$0d,$0000,$f0
	spno	$00,$09,$001c,$e8
	spno	$00,$09,$0022,$00

octsp03:
; OCT4             Hsize 048 Vsize 032
	dc.b	$00,$03

	spno	$f0,$0d,$0000,$f0
	spno	$00,$09,$0028,$e8
	spno	$00,$09,$002e,$00

octsp04:
; EYE              Hsize 008 Vsize 016
	dc.b	$00,$04

	spno	$f0,$01,$0034,$f7
	spno	$f0,$0d,$0000,$f0
	spno	$00,$09,$0010,$e8
	spno	$00,$09,$0016,$00

octsp05:
; BL1              Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f2,$01,$0036,$f0

octsp06:
; BL2              Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f2,$01,$0038,$f0




;	sub.l	#$18000,yposi(a0)
;	move.w	yposi_m(a0),d0
;	sub.w	yposi(a0),d0
;	cmp.w	#32,d0
;	ble.s	?end
;	addq.b	#word,r_no1(a0)
;	move.w	#0,timer(a0)
;?end
;	rts
;
;octshoot:
;	sub.w	#1,timer(a0)
;	beq.w	?out
;	bpl.w	?end
;	move.w	#30,timer(a0)
;
;    ; The eye
;	jsr	actwkchk
;	bne.s	?end0
;	move.b	#oct_act,actno(a1)
;	move.b	#word*2,r_no0(a1)		; the eye routine
;	move.l	#octpat,patbase(a1)		; our pattern base 
;	move.b	#4,patno(a1)
;	move.w	#$2538,sproffset(a1)		; what palette/where in the vdp we are
;	move.b	#3,sprpri(a1)			; our priority
;	move.b	#$20/2,sprhsize(a1)		; change	********
;	move.w	xposi(a0),xposi(a1)
;	move.w	yposi(a0),yposi(a1)
;	move.w	#30,timer(a1)
;	move.b	actflg(a0),actflg(a1)
;	move.b	cddat(a0),cddat(a1)
;?end0
;    ; The shot
