;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xdef	snail,snailpat
	
	xref	actwkchk,frameoutchkd,patchg,speedset2,frameoutchkn
	xref	frameout,speedset,emycol_d,frameout2
	xref	waspchg,wasppat,actwkchk2,dualmodesub,dualmodesub2


parent		equ 	$2a
timer		equ	$30
turnflag	equ	$34
chargeflag	equ	$35

snail:
*	bra.w	frameout
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	snail_move_tbl(pc,d0.w),d1
		jmp	snail_move_tbl(pc,d1.w)
snail_move_tbl:
		dc.w	snailinit-snail_move_tbl
		dc.w	snailmove-snail_move_tbl
		dc.w	snailturn-snail_move_tbl
		dc.w	updateparts-snail_move_tbl
		dc.w	afbupdate-snail_move_tbl
		

snailinit:
;    The Shell/wheel
	move.l	#snailpat,patbase(a0)		; our pattern base 
	move.w	#$0402,sproffset(a0)		; what palette/where in the vdp we are
	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)		; in scroll a ????
	move.b	#10,colino(a0)			; change ?	********
	move.b	#4,sprpri(a0)			; our priority
	move.b	#$20/2,sprhsize(a0)		; change	********
	move.b	#16,sprvs(a0)
	move.b	#14,sprhs(a0)
**	move.b	#0,mstno(a0)

;    The Head
	bsr	actwkchk2
	bne.s	.out1
	move.b	#snail_act,actno(a1)
	move.b	#word*3,r_no0(a1)
	move.l	#snailpat,patbase(a1)		; our pattern base 
	move.w	#$2402,sproffset(a1)		; what palette/where in the vdp we are
	bsr.w	dualmodesub2
	move.b	#3,sprpri(a1)			; our priority
	move.b	#$20/2,sprhsize(a1)		; change	********
	move.b	cddat(a0),cddat(a1)
	move.b	actflg(a0),actflg(a1)
	move.l	a0,parent(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	#2,patno(a1)
.out1
	addq.b	#word,r_no0(a0)
	move.w	#-$80,d0
	btst	#cd_left,cddat(a0)
	beq.s	.cnt
	neg.w	d0
.cnt
	move.w	d0,xspeed(a0)
	rts

snailmove:
	bsr	chkcharge
	bsr	speedset2
	jsr	emycol_d
	cmpi.w	#-8,d1
	blt.s	.jump
	cmpi.w	#12,d1
	bge.s	.jump
	add.w	d1,yposi(a0)
	lea	snailchg,a1
	bsr	patchg
	bra	frameoutchkd
.jump
	addq.b	#word,r_no0(a0)
	move.w	#20,timer(a0)
	st	turnflag(a0)
	lea	snailchg,a1
	bsr	patchg
	bra	frameoutchkd

chkcharge:
	tst.b	chargeflag(a0)
	bne.s	.done
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	cmp.w	#100,d0
	bgt.s	.done
	cmp.w	#-100,d0
	blt.s	.done
	tst.w	d0
	bmi.s	.toright
.toleft
	btst	#cd_left,cddat(a0)
	beq.s	.done
	bra.s	.doit
.toright
	btst	#cd_left,cddat(a0)
	bne.s	.done
.doit
	move.w	xspeed(a0),d0
	asl.w	#2,d0
	move.w	d0,xspeed(a0)
	st	chargeflag(a0)
	bsr	makeafb
.done
	rts

makeafb:
	bsr	actwkchk2
	bne.s	.out
	move.b	#snail_act,actno(a1)
	move.b	#word*4,r_no0(a1)

	move.l	#wasppat,patbase(a1)		; our pattern base 
	move.w	#$03e6,sproffset(a1)		; what palette/where in the vdp we are
	bsr.w	dualmodesub2

	move.b	#4,sprpri(a1)			; our priority
	move.b	#$20/2,sprhsize(a1)		; change	********
	move.b	cddat(a0),cddat(a1)
	move.b	actflg(a0),actflg(a1)
	move.l	a0,parent(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	addq.w	#7,yposi(a1)
	add.w	#13,xposi(a1)
	move.b	#1,mstno(a1)
.out
	rts

afbupdate:
	move.l	parent(a0),a1
	cmp.b	#snail_act,(a1)
	bne.w	frameout
	tst.b	turnflag(a1)
	bne.w	frameout
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	addq.w	#7,yposi(a0)
	moveq.w	#13,d0
	btst	#cd_left,cddat(a0)
	beq.s	.cnt
	neg.w	d0
.cnt
	add.w	d0,xposi(a0)
	lea	waspchg,a1			
	bsr	patchg
	bra	frameoutchkd

snailturn:
	sub.w	#1,timer(a0)
	bpl	frameoutchkd
	neg.w	xspeed(a0)
	bsr	speedset
	move.w	xspeed(a0),d0
	asr.w	#2,d0
	move.w	d0,xspeed(a0)
	bchg	#cd_left,cddat(a0)
	bchg	#af_lrrev,actflg(a0)
	subq.b	#word,r_no0(a0)
	sf	turnflag(a0)
	sf	chargeflag(a0)
	bra	frameoutchkd


updateparts:
	move.l	parent(a0),a1
	cmp.b	#snail_act,(a1)
	bne.w	frameout
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	move.b	cddat(a1),cddat(a0)
	move.b	actflg(a1),actflg(a0)
	bra	frameoutchkd



snailchg:
	dc.w	snailchg0-snailchg
	dc.w	snailchg1-snailchg

snailchg0:
	dc.b	6-1
	dc.b	0,1,-1
snailchg1:
	dc.b	2-1
	dc.b	0,1,-1

snailpat:
	dc.w	snailsp0-snailpat
	dc.w	snailsp1-snailpat
	dc.w	snailsp2-snailpat

snailsp0:
	dc.b	$00,$02
	spno	$f0,$0f,$0000,$f0		; shell
	spno	$01,$09,$0014,$f4		; wheel
snailsp1:
	dc.b	$00,$02
	spno	$f0,$0f,$0000,$f0		; shell
	spno	$01,$09,$1014,$f4		; wheel
snailsp2:
	dc.b	$00,$01				; head
	spno	$fa,$05,$0010,$e9

 IFNE 0
;
;	Map table
;
newsnailsp0:
; SHELL            Hsize 032 Vsize 032
	dc.b	$00,$01

	spno	$f0,$0f,$0000,$f0

newsnailsp1:
; HEAD             Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0010,$f8

newsnailsp2:
; WHEEL            Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8,$09,$0014,$f4















parent		equ 	$2a
upcounter	equ	$2c
upcounter_m	equ	$2e
timer		equ	$30
vertflag	equ	$32
bc		equ	$33		;bounce counter
turnflag	equ	$34

* user flag contains the number of pixels high the snail is to go up
* while crawling

snail:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	snail_move_tbl(pc,d0.w),d1
		jmp	snail_move_tbl(pc,d1.w)
snail_move_tbl:
		dc.w	snailinit-snail_move_tbl
		dc.w	snailmove-snail_move_tbl
		dc.w	bodyupdate-snail_move_tbl
		dc.w	afbupdate-snail_move_tbl
snailinit:
;    The Head
	move.dl	#snailpat,patbase(a0)		; our pattern base 
	move.w	#$2402,sproffset(a0)		; what palette/where in the vdp we are
	bsr.w	dualmodesub
	ori.b	#af_scra,actflg(a0)		; in scroll a ????
	move.b	#10,colino(a0)			; change ?	********
	move.b	#4,sprpri(a0)			; our priority
	move.b	#$20/2,sprhsize(a0)		; change	********
	move.b	#16,sprvs(a0)
	move.b	#8,sprhs(a0)

;    The shell
	bsr	actwkchk
	bne.s	.done
	move.b	#snail_act,actno(a1)
	move.b	#word*2,r_no0(a1)
	move.l	#snailpat,patbase(a1)		; our pattern base 
	move.w	#$0402,sproffset(a1)		; what palette/where in the vdp we are
	bsr.w	dualmodesub2
	move.b	#4,sprpri(a1)			; our priority
	move.b	#$20/2,sprhsize(a1)		; change	********
	move.b	cddat(a0),cddat(a1)
	move.b	actflg(a0),actflg(a1)
	move.l	a0,parent(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	#2,patno(a1)
.done
	move.w	#-$10,yspeed(a0)
	moveq	#0,d0
	move.b	userflag(a0),d0
	lsl.w	#4,d0
	move.w	d0,upcounter(a0)
;;	move.w	d0,upcounter_m(a0)
	addq.b	#word,r_no0(a0)
	rts

snailmove:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	snailmove_tbl(pc,d0.w),d1
	jmp	snailmove_tbl(pc,d1.w)
snailmove_tbl:
	dc.w	snailcrawl-snailmove_tbl
	dc.w	snailretract-snailmove_tbl
	dc.w	snailjump-snailmove_tbl
	dc.w	snailfall-snailmove_tbl
	dc.w	snailbounce-snailmove_tbl
	dc.w	snailrun-snailmove_tbl
	dc.w	snailturn-snailmove_tbl

snailcrawl:
	bsr	jumpchk
	sub.w	#1,upcounter(a0)
	bmi.s	.jump
	bsr	speedset2
	lea	snailchg,a1
	bsr	patchg
	bra	frameoutchkd
.jump
	addq.b	#word,r_no1(a0)
	move.w	#10,timer(a0)
	bra	frameoutchkd

jumpchk:
	move.w	xposi(a0),d0
	sub.w	playerwk+xposi,d0
	cmp.w	#64,d0
	bgt.s	.out
	cmp.w	#-64,d0
	blt.s	.out
	move.w	#0,upcounter(a0)
.out
	rts

snailretract:
	sub.w	#1,timer(a0)
	bmi.s	.done
	move.b	#3,patno(a0)
	bra	frameoutchkd
.done
	addq.b	#word,r_no1(a0)
	move.b	#5,sprpri(a0)
;;;	move.b	#4,patno(a0)
	move.w	#-$180,xspeed(a0)
	btst	#cd_left,cddat(a0)
	beq.s	.cnt
	move.w	#$180,xspeed(a0)
.cnt
	move.w	#10,timer(a0)
	bra	frameoutchkd
	
snailjump:
	sub.w	#1,timer(a0)
	bmi.s	.fall
	bsr	speedset
	bra	frameoutchkd
.fall
	move.b	#3,bc(a0)
	addq.b	#word,r_no1(a0)
;;;	move.b	#6,patno(a0)			; the horz. wheel	
	st	vertflag(a0)
	bsr	speedset
	bra	frameoutchkd

snailfall:
	move.b	#8,sprvs(a0)
	move.b	#8,sprhs(a0)
	bsr	speedset
	bsr	emycol_d
	tst.w	d1
;;;	bpl.s	frameoutchkd
	bpl	frameoutchkn
	add.w	d1,yposi(a0)
	addq.b	#word,r_no1(a0)
;;;	bra	frameoutchkd
	bra	frameoutchkn

snailbounce:
	sub.b	#1,bc(a0)
	ble.s	.out
	move.w	#$80,d0
	btst	#cd_left,cddat(a0)
	beq.s	.cnt
	move.w	#-$80,d0
.cnt
	add.w	d0,xspeed(a0)
	move.w	yspeed(a0),d0
	asr.w	#1,d0
	neg.w	d0
	move.w	d0,yspeed(a0)
	sub.b	#word,r_no1(a0)
	bsr	speedset
;;;	bra	frameoutchkd
	bra	frameoutchkn
.out
	bsr	makeafb
	addq.b	#word,r_no1(a0)
	move.w	#$180,xspeed(a0)
	btst	#cd_left,cddat(a0)
	beq	frameoutchkn
;;;	beq.w	frameoutchkd
	move.w	#-$180,xspeed(a0)
;;;	bra	frameoutchkd
	bra	frameoutchkn

makeafb:	; ******************** NEED TO CHANGE *********************
	bsr	actwkchk
	bne.s	.out
	move.b	#snail_act,actno(a1)
	move.b	#word*3,r_no0(a1)

	move.l	#wasppat,patbase(a1)		; our pattern base 
	move.w	#$03e6,sproffset(a1)		; what palette/where in the vdp we are
	bsr.w	dualmodesub2

;;	move.l	#snailpat,patbase(a1)		; our pattern base 
;;	move.w	#$0402,sproffset(a1)		; what palette/where in the vdp we are
	move.b	#4,sprpri(a1)			; our priority
	move.b	#$20/2,sprhsize(a1)		; change	********
	move.b	cddat(a0),cddat(a1)
	move.b	actflg(a0),actflg(a1)
	move.l	a0,parent(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	move.b	#1,mstno(a1)
.out
	rts

snailrun:
	bsr.w	speedset2
	jsr	emycol_d
	cmpi.w	#-8,d1
	blt.s	.jump
	cmpi.w	#12,d1
	bge.s	.jump
	add.w	d1,yposi(a0)
;;;	bra	frameoutchkd	
	bra	frameoutchkn
.jump
	addq.b	#word,r_no1(a0)
	move.w	#20,timer(a0)
	st	turnflag(a0)
;;;	bra	frameoutchkd
	bra	frameoutchkn

snailturn:
	sub.w	#1,timer(a0)
	bpl	frameoutchkd
	neg.w	xspeed(a0)
	bchg	#cd_left,cddat(a0)
	bchg	#af_lrrev,actflg(a0)
	subq.b	#word,r_no1(a0)
	sf	turnflag(a0)
;;;	bra	frameoutchkd
	bra	frameoutchkn
	nop
 ; TOTALLY TEMP. ***************************************
	ifne	0
bframeoutchk:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	sub.w	scrahposit,d0
	cmpi.w	#$280,d0
	bhi.w	.frameout
;;;;	bra.w	actionsub
	rts
.frameout:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.s	.frameout2
	bclr.b	#7,2(a2,d0.w)
.frameout2:
	bra.w	frameout
	endc
; END TEMP *******************************************

bodyupdate:
	move.l	parent(a0),a1
	cmp.b	#snail_act,(a1)
	bne.w	frameout
	tst.b	vertflag(a1)
	bne.s	.chg
.join
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	move.b	cddat(a1),cddat(a0)
	move.b	actflg(a1),actflg(a0)
	bra	frameoutchkd
.chg
	move.b	#5,patno(a0)
	bra.s	.join

afbupdate:
	move.l	parent(a0),a1
	cmp.b	#snail_act,(a1)
	bne.w	frameout
	tst.b	turnflag(a1)
	beq.s	.cnt
	rts
.cnt
	move.w	xposi(a1),xposi(a0)
	move.w	yposi(a1),yposi(a0)
	move.b	cddat(a1),cddat(a0)
	move.b	actflg(a1),actflg(a0)
	btst	#cd_left,cddat(a1)
	beq.s	.left
	bclr	#cd_left,cddat(a0)		; TEMP
	bclr	#af_lrrev,actflg(a0)		; TEMP
	bra.s	.here				; TEMP
.left						; TEMP
	bset	#cd_right,cddat(a0)		; TEMP
	bset	#af_lrrev,actflg(a0)		; TEMP
.here						; TEMP
	add.w	#9,yposi(a0)			; TEMP
	move.w	#-8,d0				; TEMP
	btst	#cd_left,cddat(a0)
	bne.s	.cnt2
	neg.w	d0
.cnt2
	add.w	d0,xposi(a0)
;;;	lea	snailchg,a1
	lea	waspchg,a1			
	bsr	patchg
	bra	frameoutchkd

snailchg:
	dc.w	snailchg0-snailchg
	dc.w	snailchg1-snailchg
	dc.w	snailchg2-snailchg

snailchg0:
	dc.b	50-1
	dc.b	00,00,00,01,01,-1

snailchg1:
	dc.b	10-1
	dc.b	03,-1

snailchg2:
	dc.b	4-1
	dc.b	07,08,-1
	even

snailpat:
	dc.w	snailsp0-snailpat
	dc.w	snailsp1-snailpat
	dc.w	snailsp2-snailpat
	dc.w	snailsp3-snailpat
	dc.w	snailsp4-snailpat
	dc.w	snailsp5-snailpat
	dc.w	snailsp6-snailpat
	dc.w	snailsp7-snailpat
	dc.w	snailsp8-snailpat

snailsp0:
	dc.b	$00,$02
	spno	$f0,$03,$0000,$03		; body1
	spno	$e8,$01,$0004,$fe		; eye 1

snailsp1:
	dc.b	$00,$02
	spno	$f0,$03,$0000,$03		; body 1
	spno	$e8,$01,$0006,$fe		; eye 2

snailsp2:
	dc.b	$00,$01				; v. shell
	spno	$f0,$07,$0008,$f8

snailsp3:
	dc.b	$00,$01
;;;	spno	$f0,$03,$0004,$03		; body2
	spno	$ec,$01,$0006,$01		; eye 2

; taken out
snailsp4			
	dc.b	$00,$01			
	spno	$fb,$09,$001a,$f5		; wheel 0 v
; end

snailsp5:
	dc.b	$00,$01				; h. shell
	spno	$f8,$09,$0010,$f4

; taken out
snailsp6:
	dc.b	$00,$01
	spno	$fd,$09,$001a,$f4		; wheel 1 h
; end

snailsp7:
	dc.b	$00,$01				; rocket 1
	spno	$f9,$01,$0020,$ec

snailsp8:
	dc.b	$00,$01				; rocket 2
	spno	$f9,$01,$0022,$ec


 ENDC
 IFNE 0

;
;	Map table
;
snailsp0:
; BODY.1           Hsize 008 Vsize 032
	dc.b	$00,$01

	spno	$f0,$03,$0000,$fc

snailsp1:
; EYES.1           Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$0004,$fc

snailsp2:
; EYES.2           Hsize 008 Vsize 016
	dc.b	$00,$01

	spno	$f8,$01,$0006,$fc

snailsp3:
; V.SHELL          Hsize 016 Vsize 032
	dc.b	$00,$01

	spno	$f0,$07,$0008,$f8

snailsp4:
; H.SHELL          Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8,$09,$0010,$f4



 ENDC

