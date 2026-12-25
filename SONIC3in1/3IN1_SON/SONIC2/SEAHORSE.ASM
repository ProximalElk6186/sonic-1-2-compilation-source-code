;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	seahorse,horsepat
	xref	patchg,frameoutchk,speedset2,actwkchk,frameout
	xref	actionsub,speedset,emycol_d
	xref	chk_pl_dir,chk_max_speed,clr_speed

yposi_m		equ	$2a
floatflag	equ	$2c
shotflag	equ	$2d
floatcounter	equ	$2e
floatcounter_m	equ	$30
movecounter	equ	$32
movecounter_m	equ	$34
wings		equ	$36	;4
lastwaterposi	equ	$3a	;2
timer_wk	equ	$3c

********************************************************************************
********************************************************************************
********************************************************************************
********************************************************************************
*
*    These routines are for seahorse only!
*

seahorse:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	seahorse_move_tbl(pc,d0.w),d1
		jmp	seahorse_move_tbl(pc,d1.w)
seahorse_move_tbl:
		dc.w	seahorseinit-seahorse_move_tbl
		dc.w	seahorsemove-seahorse_move_tbl
		dc.w	seahorsewings-seahorse_move_tbl
		dc.w	seahorseshot-seahorse_move_tbl
;		dc.w	shotdrops-seahorse_move_tbl
;		dc.w	oilslip-seahorse_move_tbl

********************************************************************************

seahorseinit:

    ; This is for the head
	addq.b	#word,r_no0(a0)			; so we do seahorsemove next
	move.l	#horsepat,patbase(a0)		; our pattern base 
	move.w	#$2500,sproffset(a0)		; what palette/where in the vdp we are
	ori.b	#af_scra,actflg(a0)		; in scroll a ????
	move.b	#10,colino(a0)			; change ?	********
	move.b	#4,sprpri(a0)			; our priority
	move.b	#$20/2,sprhsize(a0)		; change	********
       	move.w	#-$100,xspeed(a0)
	move.b	userflag(a0),d0			; low nibble is how far to swim
	move.b	d0,d1				; userflag is defined in the proper zoneact?lib
	and.w	#$f0,d1				; mask off low nibble
	lsl.w	#4,d1
	move.w	d1,floatcounter(a0)		; put it in the float counter
	move.w	d1,floatcounter_m(a0)		; and the master float counter
	and.w	#$f,d0				; mask off high nibble
	lsl.w	#4,d0				; shift because of speed used to be 6
	subq.w	#1,d0				; for counter
	move.w	d0,movecounter(a0)		; put it in the movement counter
	move.w	d0,movecounter_m(a0)		; and the master movement counter
	move.w	yposi(a0),yposi_m(a0)		; the master y position
	move.w	waterposi,lastwaterposi(a0)	; to float with
	move.b	#$03,floatcounter(a0)

    ; This sets up the wings
	jsr	actwkchk	;@@@	bsr.w	actwkchk
	bne.b	?worknai			;z=0:ok	z=1:no
	move.b	#seahorse_act,actno(a1)
	move.b	#word*2,r_no0(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	addi.w	#$a,xposi(a1)
	addi.w	#-6,yposi(a1)
	move.l	#horsepat,patbase(a1)		; our pattern base change *******
	move.w	#$2500,sproffset(a1)		; what palette/where in the vdp we are
	ori.b	#af_scra,actflg(a1)		; in scroll a ????
	move.b	#3,sprpri(a1)			; our priority
	move.b	cddat(a0),cddat(a1)
	move.b	#3,mstno(a1)
	move.l	a1,wings(a0)
	move.l	a0,wings(a1)

	bset.b	#cd_water,cddat(a0)
?worknai:

********************************************************************************

seahorsemove:
	lea	horsechg,a1			; see if we need to update the pattern
	jsr	patchg	;@@@	bsr.w	patchg
;;;;	move.w	#$39c,waterposi			; ********** TAKE OUT ************
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	seahorsemove_tbl(pc,d0.w),d1
	jsr	seahorsemove_tbl(pc,d1.w)

	bsr	fixwings
	jmp	frameoutchk	;@@@	bra	frameoutchk			; or equals -1, continue.

seahorsemove_tbl:
	dc.w	seahorsewait-seahorsemove_tbl
	dc.w	seahorseswim-seahorsemove_tbl
	dc.w	seahorsefloat-seahorsemove_tbl
	dc.w	shotdrops-seahorsemove_tbl
;	dc.w	seahorseattack-seahorsemove_tbl

********************************************************************************

seahorsewings:
	move.l	wings(a0),a1
	tst.b	(a1)
	beq.w	frameout_	;@@@	beq.w	frameout
	cmp.b	#seahorse_act,(a1)
	bne.w	frameout_	;@@@	bne.w	frameout
	btst	#cd_die,cddat(a1)
	bne.w	frameout_	;@@@	bne.w	frameout
	lea	horsechg,a1
	jsr	patchg	;@@@	bsr.w	patchg
	jmp	actionsub	;@@@	bra.w	actionsub


********************************************************************************

seahorseshot:
	jsr	speedset2	;@@@	bsr	speedset2
	lea	horsechg,a1
	jsr	patchg	;@@@	bsr.w	patchg
	jmp	frameoutchk	;@@@	bra	frameoutchk

********************************************************************************
seahorsewait:
	tst.b	actflg(a0)
	bmi.b	?to_swim
	rts
?to_swim:
	addq.b	#word,r_no1(a0)
	rts

********************************************************************************
seahorseswim:
;	bsr	new
	bsr	chkfloat
	rts

********************************************************************************

seahorsefloat:
;	bsr	new
	bsr	chkfltdone
	bsr	chkatack
	rts

********************************************************************************


chkatack:
	tst.b	shotflag(a0)
	bne.w	?ret
	st.b	shotflag(a0)
	jsr	chk_pl_dir	;@@@	bsr	chk_pl_dir
	tst.w	d1
	beq.b	?ret
	cmpi.w	#-$10,d1
	bcc.b	?ret
	jsr	actwkchk	;@@@	bsr.w	actwkchk
	bne.b	?ret			;z=0:ok	z=1:no
	move.b	#seahorse_act,actno(a1)
	move.b	#word*3,r_no0(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.l	#horsepat,patbase(a1)		; our pattern base 
	move.w	#$2500,sproffset(a1)		; what palette/where in the vdp we are
	ori.b	#af_scra,actflg(a1)		; in scroll a ????
	move.b	#3,sprpri(a1)			; our priority
	move.b	#24+$80,colino(a1)
	move.b	#2,mstno(a1)
	move.w	#10,d0		
	move.w	#16,d1		
	move.w	#-$300,d2
	btst	#cd_left,cddat(a0)
	beq.s	?ok
	neg.w	d1
	neg.w	d2
?ok	sub.w	d0,yposi(a1)
	sub.w	d1,xposi(a1)
	move.w	d2,xspeed(a1)
	move.w	#$0200,yspeed(a1)
?ret:
	rts

chkfloat:
		subq.b	#$01,timer_wk(a0)
		bmi.b	?to_wait

	*** CHECK DIRECTION ***
		jsr	chk_pl_dir	;@@@		bsr	chk_pl_dir

	*** CHECK REVERCE ***
		bclr	#cd_left,cddat(a0)
		tst.w	d0
		beq.b	?100
		bset	#cd_right,cddat(a0)
	?100:

	*** ADD SPEED ***
		move.w	?speed_tbl(pc,d0.w),d2
		add.w	d2,xspeed(a0)
		move.w	?speed_tbl(pc,d1.w),d2
		add.w	d2,yspeed(a0)
		move.w	#$0100,d0
		move.w	d0,d1
		jsr	chk_max_speed	;@@@		bsr	chk_max_speed
		jmp	speedset2	;@@@		bra	speedset2

	?speed_tbl:
		dc.w	-$0010,$0010

	?to_wait:
		addq.b	#word,r_no1(a0)
		move.b	#$20,timer_wk(a0)
		jmp	clr_speed	;@@@		bra	clr_speed

chkfltdone:
		subq.b	#$01,timer_wk(a0)
		bmi.b	?to_move
		rts
	?to_move:
		subq.b	#$01,floatcounter(a0)
		bmi.b	?to_fout
		subq.b	#word,r_no1(a0)
		move.w	#-$0100,yspeed(a0)
		move.b	#$80,timer_wk(a0)
		clr.b	shotflag(a0)
		rts
	?to_fout:
		move.b	#$06,r_no1(a0)
		move.w	#-$0200,xspeed(a0)
		clr.w	yspeed(a0)
		rts


shotdrops:
	jmp	speedset2	;@@@	bra	speedset2



fixwings
	moveq	#$a,d0			; for x
	moveq	#-6,d1			; for y
	
	move.l	wings(a0),a1
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	cddat(a0),cddat(a1)
	move.b	cdsts(a0),cdsts(a1)
	move.b	actflg(a0),actflg(a1)

	btst	#cd_right,cddat(a1)
	beq.s	?normal
	neg.w	d0			; x
?normal	add.w	d0,xposi(a1)
	add.w	d1,yposi(a1)		; y
return:
	rts





********************************************************************************
********************************************************************************
********************************************************************************
********************************************************************************

horsechg:
	dc.w	seahorsechg0-horsechg,seahorsechg1-horsechg	; 0,1
	dc.w	horsechg2-horsechg,seahorsechg3-horsechg	; 2,3
	dc.w	seahorsechg4-horsechg,seahorsechg5-horsechg	; 4,5
;;	dc.w	skyhorsechg0-horsechg,skyhorsechg1-horsechg	; 6,7

seahorsechg0:					; seahorse swimming
	dc.b	15-1	;timer
	dc.b	00,-1
seahorsechg1:
	dc.b	6-1				; attacking as seahorse
	dc.b	03,04,03,04,03,04,-1		
horsechg2:
	dc.b	4-1	;timer			; the oil shot
	dc.b	05,06,07,06,-1

seahorsechg3:
	dc.b	4-1	;timer			; the wings
	dc.b	01,02,-1

seahorsechg4:					; the drops
	dc.b	2-1
	dc.b	05,-1

seahorsechg5:					; the oil
	dc.b	15-1
	dc.b	08,-1
 IFNZ 0
skyhorsechg0:					; sky horse flying
	dc.b	2-1		;timer	
	dc.b	09,10,-1

skyhorsechg1:					; attacking as sky horse
	dc.b	6-1
	dc.b	11,12,11,12,11,12,-1		
 ENDIF
;;;	even

horsepat:
	dc.w	seahorsesp00-horsepat		; 0 swim 1
	dc.w	seahorsesp01-horsepat		; 1 wings 0
	dc.w	seahorsesp02-horsepat		; 2 wings 1
	dc.w	seahorsesp03-horsepat		; 3 attack 1
	dc.w	seahorsesp04-horsepat		; 4 attack 2
	dc.w	horsesp05-horsepat		; 5 shot 1     used by both
	dc.w	horsesp06-horsepat		; 6 shot 2     seahorse and
	dc.w	horsesp07-horsepat		; 7 shot 3     skyhorse
	dc.w	horsesp08-horsepat		; 8 oil slip
 IFNZ 0
	dc.w	skyhorsesp00-horsepat		; 9  fly 1
	dc.w	skyhorsesp01-horsepat		; 10 fly 2
	dc.w	skyhorsesp02-horsepat		; 11 attack 1
	dc.w	skyhorsesp03-horsepat		; 12 attack 2
 ENDIF

seahorsesp00:					; swim 1
	dc.b	$00,$03		
	spno	-24,$0d,$0000,$f0		; head 1
	spno	$f8,$09,$0008,$f8	; body 1
	spno	$08,$05,$000e,$f8	; body 4

seahorsesp01:					; wing 0
	dc.b	$00,$01
	spno	$f8,$05,$0022,$f8

seahorsesp02:					; wing 1
	dc.b	$00,$01				
	spno	$f8,$05,$0026,$f8

seahorsesp03:					;attack 1
	dc.b	$00,$03
	spno	$e8,$0d,$0012,$f0	; head 2
;;	spno	-24,$09,$0008,$f0		; head 2
;;	spno	-24,$01,$000e,$08		; head share
	spno	$f8,$09,$0008,$f8	; body 1
	spno	$08,$05,$000e,$f8	; body 4

seahorsesp04:					; attack 2
	dc.b	$00,$03
	spno	$e8,$0d,$001a,$f0	; head 3
;;	spno	-24,$09,$0010,$f0		; head 3
;;	spno	-24,$01,$000e,$08		; head share
	spno	$f8,$09,$0008,$f8	; body 1
	spno	$08,$05,$000e,$f8	; body 4


horsesp05:					; shot 1
	dc.b	$00,$01
	spno	$f8,$01,$002a,$fc
horsesp06:					; shot 2
	dc.b	$00,$01
	spno	$f8,$01,$002c,$fc
horsesp07:					; shot 3
	dc.b	$00,$01
	spno	$f8,$01,$002e,$fc

horsesp08:					; oil slip 
	dc.b	$00,$01
	spno	$f8,$0d,$0030,$f0


 IFNZ 0
;
;	Map table
;
seahorsesp0:
; SH_1             Hsize 032 Vsize 048
	dc.b	$00,$03

	spno	$e8,$0d,$0000,$f0	; head 1
	spno	$f8,$09,$0008,$f8	; body 1
	spno	$08,$05,$000e,$f8	; body 4

seahorsesp1:
; SH_2             Hsize 032 Vsize 048
	dc.b	$00,$03

	spno	$e8,$0d,$0012,$f0	; head 2
	spno	$f8,$09,$0008,$f8
	spno	$08,$05,$000e,$f8

seahorsesp2:
; SH_3             Hsize 032 Vsize 048
	dc.b	$00,$03

	spno	$e8,$0d,$001a,$f0	; head 3
	spno	$f8,$09,$0008,$f8
	spno	$08,$05,$000e,$f8

seahorsesp3:
; WING1            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0022,$f8

seahorsesp4:
; WING2            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0026,$f8

seahorsesp5:
; E1               Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$002a,$fc

seahorsesp6:
; E2               Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$002c,$fc

seahorsesp7:
; E3               Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$002e,$fc

seahorsesp8:
; EX1              Hsize 032 Vsize 016
	dc.b	$00,$01

	spno	$f8,$0d,$0030,$f0

 ENDIF









	ifnz	0
	subq.w	#1,floatcounter(a0)
	bne.s	?end
	move.w	floatcounter_m(a0),floatcounter(a0)
	addq.b	#word,r_no1(a0)	
	move.w	#-$40,d0
	tst.b	floatflag(a0)
	beq.s	?vel
	neg.w	d0
?vel	move.w	d0,yspeed(a0)

?end	
	rts
	endif

********************************************************************************



	ifnz	0
	move.w	yposi(a0),d0
	tst.b	floatflag(a0)
	bne.s	?down
	cmp.w	waterposi,d0
	bgt.s	?end
	subq.b	#word,r_no1(a0)
	st	floatflag(a0)
	clr.w	yspeed(a0)
?end	
	rts

?down	cmp.w	yposi_m(a0),d0
	blt.s	?end
	subq.b	#word,r_no1(a0)
	sf	floatflag(a0)
	clr.w	yspeed(a0)
	rts

**********************************************************************************

	
********************************************************************************
********************************************************************************
********************************************************************************
*
*    These routines are shared by the seahorse and the skyhorse
*


shotdrops:
	bsr	speedset
	bsr	hitground
	lea	horsechg,a1
	jsr	patchg	;@@@	bsr.w	patchg
	jmp	frameoutchk	;@@@	bra	frameoutchk

hitground:
	jsr	emycol_d
	tst.w	d1
	bpl.s	?end
	add.w	d1,yposi(a0)
	move.w	yspeed(a0),d0
	asr.w	#1,d0
	neg.w	d0
	move.w	d0,yspeed(a0)
?end
	sub.b	#1,colicnt(a0)
	beq	frameout_	;@@@	beq	frameout
	rts

********************************************************************************

tmr		equ 	$2a
bcounter2	equ	$2c

oilslip:
	bsr	landedyet
;	bra	updateoil

updatoil:
	tst.b	r_no1(a0)
	beq.s	?end
	sub.w	#1,bcounter2(a0)
	beq	frameout_	;@@@	beq	frameout
	move.w	playerwk+xposi,xposi(a0)
	move.w	playerwk+yposi,yposi(a0)
	add.w	#12,yposi(a0)
	sub.b	#1,tmr(a0)
	bne.s	?done
	move.b	#3,tmr(a0)
	bchg	#cd_left,cddat(a0)
	bchg	#af_lrrev,actflg(a0)
?end
	rts

?done	
	lea	horsechg,a1
	jsr	patchg	;@@@	bsr.w	patchg
	jmp	actionsub	;@@@	bra	actionsub

********************************************************************************

landedyet
	tst.b	r_no1(a0)
	bne.s	?end
	move.b	playerwk+r_no0,d0
	cmp.b	#2,d0
	bne.s	?end
	move.w	playerwk+xposi,xposi(a0)
	move.w	playerwk+yposi,yposi(a0)
	ori.b	#af_scra,actflg(a0)		; in scroll a ????
	move.b	#1,sprpri(a0)			; our priority
	move.b	#5,mstno(a0)
	st	r_no1(a0)
	move.w	#300,bcounter2(a0)
	move.b	#3,tmr(a0)

?end		
	rts

********************************************************************************

chkflip:
	subq.w	#1,movecounter(a0)		; dec. the movement counter
	bpl.b	?jump				    ; if it's positive, don't turn around
	move.w	movecounter_m(a0),movecounter(a0)   ; otherwise, turn around - reset move counter
	neg.w	xspeed(a0)			; set the swim speed
	bchg.b	#cd_right,cddat(a0)		; change the direction
	move.b	#1,mstno+1(a0)			; ????? BUT NEED IT!!!!
?jump:	
	rts


**********************************************************************************

chkhit:
	tst.b	colicnt(a0)
	beq	?end
	moveq	#3-1,d3
?loop
	jsr	actwkchk	;@@@	bsr	actwkchk
	bne.s	?worknai
	move.b	actno(a0),actno(a1)
	move.b	#word*4,r_no0(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.l	patbase(a0),patbase(a1)		; our pattern base 
	move.w	#$2500,sproffset(a1)		; what palette/where in the vdp we are
	ori.b	#af_scra,actflg(a1)		; in scroll a ????
	move.b	#3,sprpri(a1)			; our priority
	move.w	#-$100,yspeed(a1)
	move.b	#4,mstno(a1)
	move.b	#120,colicnt(a1)		; stay for 2 secs.
	cmp.w	#1,d3
	beq.s	?r1
	blt.s	?left
	move.w	#$c0,xspeed(a1)
	add.w	#-$c0,yspeed(a1)
	bra.s	?worknai
?left
	move.w	#-$100,xspeed(a1)
	add.w	#-$40,yspeed(a1)
	bra.s	?worknai
?r1
	move.w	#$40,xspeed(a1)

?worknai
	dbra	d3,?loop

	jsr	actwkchk	;@@@	bsr	actwkchk
	bne.s	?out
	move.b	actno(a0),actno(a1)
	move.b	#word*5,r_no0(a1)
	move.l	patbase(a0),patbase(a1)		; our pattern 
	move.w	#$2500,sproffset(a1)		; what palette/where in the vdp we are
?out
	jmp	frameout	;@@@	bra	frameout
?end
	rts
	endif


	ifnz	0
	tst.b	floatflag(a0)			; can only attack while floating
	beq.s	?end				; at top
	move.w	playerwk+xposi,d0		; see if sonic is in range
	move.w	playerwk+yposi,d1
	sub.w	yposi(a0),d1			; in the y?
	bpl.s	?end
	cmp.w	#-64,d1
	blt.s	?end
	sub.w	xposi(a0),d0			; in the x?
	cmp.w	#88,d0
	bgt.s	?end
	cmp.w	#-88,d0
	blt.s	?end
	tst.w	d0
	bpl.s	?toright
?toleft	
	cmp.w	#-40,d0
	bgt.s	?end
	btst	#cd_left,cddat(a0)
	bne.s	?end
	bra.s	?edge
?toright
	cmp.w	#40,d0
	blt.s	?end
	btst	#cd_right,cddat(a0)
	beq.s	?end
?edge
	moveq	#32,d0
	cmp.w	movecounter(a0),d0
	bgt.s	?end
	move.b	#word*2,r_no1(a0)
	move.b	#1,mstno(a0)
	move.w	#-$400,yspeed(a0)
?end	
	rts
	endif

********************************************************************************



	ifnz	0
seahorseattack:
	bsr	speedset
	bsr	chkflip	
	bsr	chkshot
	bsr	chkatkdone
	rts

********************************************************************************
********************************************************************************

new:
	move.w	lastwaterposi(a0),d0
	sub.w	waterposi,d0
	sub.w	d0,yposi(a0)
	move.w	waterposi,lastwaterposi(a0)
	rts
chkshot:
	tst.b	shotflag(a0)
	bne.s	?end		
	tst.w	yspeed(a0)
	bpl.s	?makeshot
?end	rts

?makeshot
	st	shotflag(a0)

	jsr	actwkchk	;@@@	bsr.w	actwkchk
	bne.b	?worknai			;z=0:ok	z=1:no
	move.b	#seahorse_act,actno(a1)
	move.b	#word*3,r_no0(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.l	#horsepat,patbase(a1)		; our pattern base 
	move.w	#$2500,sproffset(a1)		; what palette/where in the vdp we are
	ori.b	#af_scra,actflg(a1)		; in scroll a ????
	move.b	#3,sprpri(a1)			; our priority
	move.b	#$e5,colino(a1)
	move.b	#2,mstno(a1)
	move.w	#12,d0		
	move.w	#16,d1		
	move.w	#-$300,d2
	btst	#cd_left,cddat(a0)
	beq.s	?ok
	neg.w	d1
	neg.w	d2
?ok	sub.w	d0,yposi(a1)
	sub.w	d1,xposi(a1)
	move.w	d2,xspeed(a1)
?worknai
	rts

********************************************************************************

chkatkdone:
	move.w	yposi(a0),d0
	cmp.w	waterposi,d0
	blt.s	?end
	move.b	#word*1,r_no1(a0)		; float down
	move.b	#0,mstno(a0)
	move.w	floatcounter_m(a0),floatcounter(a0)
	move.w	#$40,yspeed(a0)
	sf	shotflag(a0)
?end
	rts


********************************************************************************
	endif


 IFNZ 0
skyhorsesp00:					; flames 1
	dc.b	$00,$04
	spno	-24,$0d,$0000,$f0		; head 1
	spno	$f8,$05,$001c,$f8		; body same
	spno	$f8,$01,$0020,$08		; body 2
	spno	$08,$05,$0024,$f8		; body 4

skyhorsesp01:					; flames 2
	dc.b	$00,$04	
	spno	-24,$0d,$0000,$f0		; head 1
	spno	$f8,$05,$001c,$f8		; body same
	spno	$f8,$01,$0022,$08		; body 3
	spno	$08,$05,$0024,$f8		; body 4

skyhorsesp02:					; attack 1
	dc.b	$00,$05
	spno	-24,$09,$0008,$f0		; head 2
	spno	-24,$01,$000e,$08		; head share
	spno	$f8,$05,$001c,$f8		; body same
	spno	$f8,$01,$0020,$08		; body 2
	spno	$08,$05,$0024,$f8		; body 4
 
skyhorsesp03:					; attack 2
	dc.b	$00,$05	
	spno	-24,$09,$0010,$f0		; head 3
	spno	-24,$01,$000e,$08		; head share
	spno	$f8,$05,$001c,$f8		; body same
	spno	$f8,$01,$0022,$08		; body 3
	spno	$08,$05,$0024,$f8		; body 4

********************************************************************************
********************************************************************************
********************************************************************************
********************************************************************************
*
*    These routines are for the skyhorse only!
*

behindflag	equ	$2c
yposi_max	equ	$2e
shottimer	equ	$30
aboveflag	equ	$36

********************************************************************************

skyhorse:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	skyhorse_move_tbl(pc,d0.w),d1
		jmp	skyhorse_move_tbl(pc,d1.w)
skyhorse_move_tbl:
		dc.w	skyhorseinit-skyhorse_move_tbl
		dc.w	skyhorsemove-skyhorse_move_tbl
		dc.w	skyhorseshot-skyhorse_move_tbl
		dc.w	0
		dc.w	shotdrops-skyhorse_move_tbl
		dc.w	oilslip-skyhorse_move_tbl

********************************************************************************

skyhorseinit:

    ; This is for the head
	addq.b	#word,r_no0(a0)			; so we do skyhorsemove next
	move.l	#horsepat,patbase(a0)		; our pattern base 
	move.w	#$2500,sproffset(a0)		; what palette/where in the vdp we are
	ori.b	#af_scra,actflg(a0)		; in scroll a ????
	move.b	#10,colino(a0)			; change ?	********
	move.b	#4,sprpri(a0)			; our priority
	move.b	#$20/2,sprhsize(a0)		; change	********

	move.b	#6,mstno(a0)
	move.b	userflag(a0),d0			; low nibble is how far to swim
	and.w	#$f,d0				; mask off high nibble
	move.w	d0,d1
	lsl.w	#5,d1
	subq	#1,d1
	move.w	d1,movecounter(a0)
	move.w	d1,movecounter_m(a0)
	move.w	yposi(a0),yposi_m(a0)		; the master y position
	move.w	yposi(a0),yposi_max(a0)
	add.w	#96,yposi_max(a0)
	move.w	#-$100,xspeed(a0)

********************************************************************************

skyhorsemove:
	lea	horsechg,a1			; see if we need to update the pattern
	jsr	patchg	;@@@	bsr.w	patchg
	move.w	#$39c,waterposi			; ********** TAKE OUT ************
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	skyhorsemove_tbl(pc,d0.w),d1
	jsr	skyhorsemove_tbl(pc,d1.w)

	jmp	frameoutchk	;@@@	bra	frameoutchk			; or equals -1, continue.

skyhorsemove_tbl:
	dc.w	skyhorsefly-skyhorsemove_tbl
	dc.w	skyhorseattack-skyhorsemove_tbl

********************************************************************************

skyhorseshot:
	bsr	chkhit
	jsr	speedset2	;@@@	bsr	speedset2
	lea	horsechg,a1
	jsr	patchg	;@@@	bsr.w	patchg
	jmp	frameoutchk	;@@@	bra	frameoutchk

********************************************************************************

skyhorsefly:
	jsr	speedset2	;@@@	bsr	speedset2
 	bsr	chkflip
	bsr	getposition
	bsr	seeksonic
	bsr	chkshoot
	rts

********************************************************************************

skyhorseattack:
	jsr	speedset2	;@@@	bsr	speedset2
	bsr	chkflip
	bsr	getposition
	bsr	seeksonic
	bsr	shotstatus
	rts

********************************************************************************

shotstatus:
	subq.w	#1,shottimer(a0)
	beq.s	?done
	move.w	shottimer(a0),d0
	cmp.w	#18,d0
	beq	makeshot
	rts
?done	subq.b	#word,r_no1(a0)
	move.b	#6,mstno(a0)
	move.w	#180,shottimer(a0)
	rts
	
********************************************************************************

getposition:
	sf	shotflag(a0)
	sf	behindflag(a0)
	sf	aboveflag(a0)
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	bpl.s	?toleft
	btst	#cd_right,cddat(a0)
	bne.s	?setbehind
	bra.s	?next
?toleft
	btst	#cd_left,cddat(a0)
	bne.s	?next
?setbehind
	st	behindflag(a0)
?next	
	move.w	playerwk+yposi,d0
	sub.w	yposi(a0),d0
	cmp.w	#-4,d0
	blt.s	?out
	cmp.w	#4,d0
	bgt.s	?above
	st	shotflag(a0)
	move.w	#0,yspeed(a0)
	rts
?above
	st	aboveflag(a0)
?out
	rts

********************************************************************************

chkshoot:
	tst.b	behindflag(a0)
	bne.s	?end			; if 1 sonic is behind me so don't shoot

	subq.w	#1,shottimer(a0)
	bgt.s	?end
	tst.b	shotflag(a0)
	beq.s	?end
	move.b	#7,mstno(a0)
	move.w	#36,shottimer(a0)	; the number of frames of the attack anim.
	add.b	#word,r_no1(a0)
?end
	rts

********************************************************************************

makeshot
	jsr	actwkchk	;@@@	bsr.w	actwkchk
	bne.b	?worknai			;z=0:ok	z=1:no
	move.b	#skyhorse_act,actno(a1)
	move.b	#word*2,r_no0(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.l	#horsepat,patbase(a1)		; our pattern base 
	move.w	#$2500,sproffset(a1)		; what palette/where in the vdp we are
	ori.b	#af_scra,actflg(a1)		; in scroll a ????
	move.b	#3,sprpri(a1)			; our priority
	move.b	#2,mstno(a1)	
	move.b	#$e5,colino(a1)
	move.w	#12,d0		
	move.w	#16,d1		
	move.w	#-$300,d2
	btst	#cd_left,cddat(a0)
	beq.s	?ok
	neg.w	d1
	neg.w	d2
?ok	sub.w	d0,yposi(a1)
	sub.w	d1,xposi(a1)
	move.w	d2,xspeed(a1)
?worknai
	rts

********************************************************************************

seeksonic:
	tst.b	shotflag(a0)
	bne.s	?out
	tst.b	aboveflag(a0)
	beq.s	?below

?above
	move.w	yposi_max(a0),d0
	cmp.w	yposi(a0),d0
	ble.s	?end
	tst.b	behindflag(a0)
	beq.s	?speed				; if 1, sonic is behind me so don't seek
	move.w	yposi_m(a0),d0
	cmp.w	yposi(a0),d0
	bge.s	?end
	rts
?speed
	move.w	#$180,yspeed(a0)
	rts
?below
	move.w	yposi_m(a0),d0
	cmp.w	yposi(a0),d0
	bge.s	?end
	tst.b	behindflag(a0)
	beq.s	?negspeed			; if 1, sonic is behind me so don't seek
	move.w	yposi_max(a0),d0
	cmp.w	yposi(a0),d0
	ble.s	?end	
	rts
?negspeed
	move.w	#-$180,yspeed(a0)
	rts

?end	move.w	d0,yposi(a0)
	move.w	#0,yspeed(a0)
?out	rts
 ENDIF

frameout_:			;@@@
	jmp	frameout	;@@@
