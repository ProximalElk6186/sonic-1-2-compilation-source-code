;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	spring,springpat,spball,spballpat
	xref	frameout,frameout2,speedset2,dualmodesub,atariridesub_s
	xref	actionsub,patchg,soundset,atariridesub,atariridesub3
	xref	frameoutchk

speed_m		equ	$30
rideon_time	equ	$32
xposi_m		equ	$34
springflag	equ	$36

direccnt	equ	$2c		;1: direction counter
direcspd	equ	$2d		;1: direction speed
falltimer	equ	$2e		;2: fall timer
;------------------------------------------------------------------------------
;userflag	nnnnabjs
;------------------------------------------------------------------------------
spring:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	spring_move_tbl(pc,d0.w),d1
	jsr	spring_move_tbl(pc,d1.w)
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
spring_move_tbl:
	dc.w	springinit-spring_move_tbl
	dc.w	springmove-spring_move_tbl
	dc.w	springhmove-spring_move_tbl
springinit:
	addq.b	#word,r_no0(a0)
	move.l	#springpat,patbase(a0)
	move.w	#$43c5,sproffset(a0)
	ori.b	#af_scra,actflg(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#4,sprpri(a0)

	move.b	userflag(a0),d0
	lsr.w	#3,d0
	andi.w	#7*2,d0
	move.w	springinit_tbl(pc,d0.w),d0
	jmp	springinit_tbl(pc,d0.w)
springinit_tbl:
	dc.w	spring_init-springinit_tbl	;$00:
	dc.w	springh_init-springinit_tbl	;$10:
springh_init:
	move.b	#word*2,r_no0(a0)
	move.b	#1,mstno(a0)
	move.b	#10,patno(a0)
	move.w	#$43c5,sproffset(a0)
	move.b	#$28/2,sprhsize(a0)
	move.w	xposi(a0),xposi_m(a0)
*	bra.b	springinit_end

spring_init:
springinit_end:
	move.b	userflag(a0),d0
	andi.w	#$02,d0
	move.w	springtbl(pc,d0.w),speed_m(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	rts
springtbl:
	dc.w	-$1000	;0:
	dc.w	-$0a00	;2:
;------------------------------------------------------------------------------
springmove:
	move.b	cddat(a0),d0
	and.b	#$18,d0
	bne.b	?rideon
	tst.b	rideon_time(a0)
	beq.b	?jump
	subq.b	#1,rideon_time(a0)
	bra.b	?jump
?rideon:
	cmpi.b	#$09,rideon_time(a0)
	beq.b	?sub
	addq.b	#1,rideon_time(a0)
?jump:
	moveq	#0,d3
	move.b	rideon_time(a0),d3
	move.b	d3,patno(a0)
	add.w	d3,d3
	move.w	#($20+22)/2,d1
	move.w	#$28/2,d2
	move.w	xposi(a0),d4
	jsr	atariridesub_s	;@@@	bsr.w	atariridesub_s
	rts
?sub:
	lea	playerwk,a1
	moveq	#cd_rideon,d6
	bsr.b	?sub2
	lea	playerwk2,a1
	moveq	#cd_rideon2,d6
?sub2:
	bclr.b	d6,cddat(a0)
	beq.w	?end
	move.w	speed_m(a0),yspeed(a1)
	bset.b	#cd_jump,cddat(a1)
	bclr.b	#cd_rideon,cddat(a1)
	move.b	#16,mstno(a1)
	move.b	#word,r_no0(a1)
	move.b	userflag(a0),d0
	bpl.b	?jump3
	move.w	#0,xspeed(a1)
?jump3:
	btst	#0,d0	;@@@	btst.b	#0,d0
	beq.b	?jump33
	move.w	#1,mspeed(a1)
	move.b	#1,direc+1(a1)
	move.b	#0,mstno(a1)
	move.b	#1-1,direccnt(a1)
	move.b	#4,direcspd(a1)
	btst	#1,d0	;@@@	btst.b	#1,d0
	bne.b	?jump30
	move.b	#2-1,direccnt(a1)
?jump30:
	btst.b	#cd_right,cddat(a1)
	beq.b	?jump33
	neg.b	direc+1(a1)
	neg.w	mspeed(a1)
?jump33:
	andi.b	#$0c,d0
	cmpi.b	#$04,d0
	bne.b	?jump4
*a coli
	move.b	#rideonflag,rideonwk(a1)
	move.b	#hitcolflag,hitcolwk(a1)
?jump4:
	cmpi.b	#$08,d0
	bne.b	?jump5
*b coli
	move.b	#rideonflagb,rideonwk(a1)
	move.b	#hitcolflagb,hitcolwk(a1)
?jump5:
	move.w	#$cc,d0
	jmp	soundset
?end:
	rts
;------------------------------------------------------------------------------
springhmove:
	move.b	#0,springflag(a0)

	move.w	#($28+22)/2,d1
	move.w	#$18/2,d2
	move.w	#$0d,d3
	move.w	xposi(a0),d4

	lea	playerwk,a1
	moveq	#cd_rideon,d6
	movem.l	d1-d4,-(sp)
	jsr	atariridesub3	;@@@	bsr.w	atariridesub3
	cmpi.w	#1,d4
	bne.b	?jump2
	move.b	cddat(a0),d1
	move.w	xposi(a0),d2
	sub.w	xposi(a1),d2
	bcs.b	?jump
	eor.b	#1,d1
?jump:
	andi.b	#1,d1
	bne.b	?jump2
	bsr.w	springhsub
?jump2:
	movem.l	(sp)+,d1-d4

	lea	playerwk2,a1
	moveq	#cd_rideon2,d6
	jsr	atariridesub3	;@@@	bsr.w	atariridesub3
	cmpi.w	#1,d4
	bne.b	?jump4
	move.b	cddat(a0),d1
	move.w	xposi(a0),d2
	sub.w	xposi(a1),d2
	bcs.b	?jump3
	eor.b	#1,d1
?jump3:
	andi.b	#1,d1
	bne.b	?jump4
	bsr.b	springhsub
?jump4:
	tst.b	springflag(a0)
	bne.b	?end
	move.w	xposi_m(a0),d0
	cmp.w	xposi(a0),d0
	beq.b	?end
	bcc.b	?jump5
	subq.b	#4,patno(a0)
	subq.w	#4,xposi(a0)
	cmp.w	xposi(a0),d0
	bcs.b	?jump6
	move.b	#10,patno(a0)
	move.w	xposi_m(a0),xposi(a0)
	bra.b	?jump6
?jump5:
	subq.b	#4,patno(a0)
	addq.w	#4,xposi(a0)
	cmp.w	xposi(a0),d0
	bcc.b	?jump6
	move.b	#10,patno(a0)
	move.w	xposi_m(a0),xposi(a0)
*	bra.b	?jump6
?jump6:
	bsr.w	springhsub2
?end
	rts
springhsub:
*	tst.w	d0
*	beq.w	?end
*	bmi.b	?jump3
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump3

	btst.b	#cd_right,cddat(a1)
	bne.w	?end
	tst.w	d0
	bne.w	?jump2
	tst.w	mspeed(a1)
	beq.b	?end
	bpl.b	?jump5
	bra.b	?end
?jump2:
	move.w	xposi_m(a0),d0
	addi.w	#18,d0
	cmp.w	xposi(a0),d0
	beq.b	?jump5
	addq.w	#1,xposi(a0)
	moveq	#1,d0
	move.w	#$40,d1
	bra.b	?jump4
?jump3:
	btst.b	#cd_left,cddat(a1)
	beq.b	?end
	tst.w	d0
	bne.w	?jump33
	tst.w	mspeed(a1)
	bmi.b	?jump5
	bra.b	?end
?jump33:
	move.w	xposi_m(a0),d0
	subi.w	#18,d0
	cmp.w	xposi(a0),d0
	beq.b	?jump5
	subq.w	#1,xposi(a0)
	moveq	#-1,d0
	move.w	#-$40,d1
?jump4:
	add.w	d0,xposi(a1)
	move.w	d1,mspeed(a1)
	move.w	#0,xspeed(a1)

	move.w	xposi_m(a0),d0
	sub.w	xposi(a0),d0
	bcc.b	?jump6
	neg.w	d0
?jump6:
	addi.w	#10,d0
	move.b	d0,patno(a0)
?jump5:
	move.b	#1,springflag(a0)
?end:
	rts

springhsub2:
	move.b	cddat(a0),d0
	andi.b	#$60,d0
	beq.w	?end

	lea	playerwk,a1
	moveq	#cd_push,d6
	bsr.b	?sub2
	lea	playerwk2,a1
	moveq	#cd_push2,d6
?sub2:
	bclr.b	d6,cddat(a0)
	beq.w	?end

	move.w	xposi_m(a0),d0
	sub.w	xposi(a0),d0
	bcc.b	?jump1
	neg.w	d0
?jump1:
	addi.w	#5*2,d0
	lsl.w	#7,d0
	neg.w	d0
	move.w	d0,xspeed(a1)

	subq.w	#4,xposi(a1)
	bset.b	#cd_right,cddat(a1)
	btst.b	#cd_right,cddat(a0)
	bne.b	?jump2
	bclr.b	#cd_right,cddat(a1)
	addi.w	#4*2,xposi(a1)
	neg.w	xspeed(a1)
?jump2:
	move.w	#1*15,falltimer(a1)
	move.w	xspeed(a1),mspeed(a1)

	btst.b	#cd_ball,cddat(a1)
	bne.b	?jump3
	move.b	#0,mstno(a1)
?jump3:
	move.b	userflag(a0),d0
	bpl.b	?jump4
	move.w	#0,yspeed(a1)
?jump4:
	btst	#0,d0	;@@@	btst.b	#0,d0
	beq.b	?jump33
	move.w	#1,mspeed(a1)
	move.b	#1,direc+1(a1)
	move.b	#0,mstno(a1)
	move.b	#2-1,direccnt(a1)
	move.b	#8,direcspd(a1)
	btst	#1,d0	;@@@	btst.b	#1,d0
	bne.b	?jump30
	move.b	#4-1,direccnt(a1)
?jump30:
	btst.b	#cd_right,cddat(a1)
	beq.b	?jump33
	neg.b	direc+1(a1)
	neg.w	mspeed(a1)
?jump33:
	andi.b	#$0c,d0
	cmpi.b	#$04,d0
	bne.b	?jump5
*a coli
	move.b	#rideonflag,rideonwk(a1)
	move.b	#hitcolflag,hitcolwk(a1)
?jump5:
	cmpi.b	#$08,d0
	bne.b	?jump6
*b coli
	move.b	#rideonflagb,rideonwk(a1)
	move.b	#hitcolflagb,hitcolwk(a1)
?jump6:
*	bset.b	#cd_jump,cddat(a1)
*	bclr.b	#cd_push,cddat(a0)
*	bclr.b	#cd_push2,cddat(a0)
	bclr.b	#cd_push,cddat(a1)
	move.b	#1,mstno+1(a1)
	move.w	#$cc,d0
	jmp	soundset
?end:
	rts

;------------------------------------------------------------------------------
springchg:
	dc.w	springchg0-springchg,springchg1-springchg
springchg0:
	dc.b	01-1	;timer
	dc.b	00,01,02,03,04,05,06,07,08,09,09,09,09,09,09,09
	dc.b	09,08,07,06,05,04,03,02,01,00,00,00,00,00,00,00,-1
springchg1:
	dc.b	01-1	;timer
	dc.b	10,11,12,13,14,15,16,17,18,19,19,19,19,19,19,19
	dc.b	19,18,17,16,15,14,13,12,11,10,10,10,10,10,10,10,-1
;;;	even
;------------------------------------------------------------------------------
springpat:
	dc.w	springsp00-springpat
	dc.w	springsp01-springpat
	dc.w	springsp02-springpat
	dc.w	springsp03-springpat
	dc.w	springsp04-springpat
	dc.w	springsp05-springpat
	dc.w	springsp06-springpat
	dc.w	springsp07-springpat
	dc.w	springsp08-springpat
	dc.w	springsp09-springpat
	dc.w	springsp10-springpat
	dc.w	springsp11-springpat
	dc.w	springsp12-springpat
	dc.w	springsp13-springpat
	dc.w	springsp14-springpat
	dc.w	springsp15-springpat
	dc.w	springsp16-springpat
	dc.w	springsp17-springpat
	dc.w	springsp18-springpat
	dc.w	springsp19-springpat
	dc.w	springsp20-springpat
	dc.w	springsp21-springpat
	dc.w	springsp22-springpat
	dc.w	springsp23-springpat
	dc.w	springsp24-springpat
	dc.w	springsp25-springpat
	dc.w	springsp26-springpat
	dc.w	springsp27-springpat
	dc.w	springsp28-springpat

springsp00:
	dc.b	$00,$05

	spno	$ec+00,$0c,$3000,$f0	; V_HEAD           Hsize 032 Vsize 008
	spno	$0c+00,$08,$3004,$f4	; V1               Hsize 024 Vsize 008
	spno	$04+00,$08,$1007,$f4	; V2               Hsize 024 Vsize 008
	spno	$fc+00,$08,$300a,$f4	; V3               Hsize 024 Vsize 008
	spno	$f4+00,$04,$100d,$f8	; V4               Hsize 016 Vsize 008

springsp01:
	dc.b	$00,$05

	spno	$ec+02,$0c,$3000,$f0	; V_HEAD           Hsize 032 Vsize 008
	spno	$0c+00,$08,$3004,$f4	; V1               Hsize 024 Vsize 008
	spno	$04+00,$08,$1007,$f4	; V2               Hsize 024 Vsize 008
	spno	$fc+00,$08,$300a,$f4	; V3               Hsize 024 Vsize 008
	spno	$f4+02,$04,$100d,$f8	; V4               Hsize 016 Vsize 008

springsp02:
	dc.b	$00,$05

	spno	$ec+04,$0c,$3000,$f0	; V_HEAD           Hsize 032 Vsize 008
	spno	$0c+00,$08,$3004,$f4	; V1               Hsize 024 Vsize 008
	spno	$04+00,$08,$1007,$f4	; V2               Hsize 024 Vsize 008
	spno	$fc+02,$08,$300a,$f4	; V3               Hsize 024 Vsize 008
	spno	$f4+04,$04,$100d,$f8	; V4               Hsize 016 Vsize 008

springsp03:
	dc.b	$00,$05

	spno	$ec+06,$0c,$3000,$f0	; V_HEAD           Hsize 032 Vsize 008
	spno	$0c+00,$08,$3004,$f4	; V1               Hsize 024 Vsize 008
	spno	$04+02,$08,$1007,$f4	; V2               Hsize 024 Vsize 008
	spno	$fc+04,$08,$300a,$f4	; V3               Hsize 024 Vsize 008
	spno	$f4+06,$04,$100d,$f8	; V4               Hsize 016 Vsize 008

springsp04:
	dc.b	$00,$05

	spno	$ec+08,$0c,$3000,$f0	; V_HEAD           Hsize 032 Vsize 008
	spno	$0c+00,$08,$3004,$f4	; V1               Hsize 024 Vsize 008
	spno	$04+02,$08,$1007,$f4	; V2               Hsize 024 Vsize 008
	spno	$fc+04,$08,$300a,$f4	; V3               Hsize 024 Vsize 008
	spno	$f4+08,$04,$100d,$f8	; V4               Hsize 016 Vsize 008

springsp05:
	dc.b	$00,$05

	spno	$ec+10,$0c,$3000,$f0	; V_HEAD           Hsize 032 Vsize 008
	spno	$0c+00,$08,$3004,$f4	; V1               Hsize 024 Vsize 008
	spno	$04+02,$08,$1007,$f4	; V2               Hsize 024 Vsize 008
	spno	$fc+06,$08,$300a,$f4	; V3               Hsize 024 Vsize 008
	spno	$f4+10,$04,$100d,$f8	; V4               Hsize 016 Vsize 008

springsp06:
	dc.b	$00,$05

	spno	$ec+12,$0c,$3000,$f0	; V_HEAD           Hsize 032 Vsize 008
	spno	$0c+00,$08,$3004,$f4	; V1               Hsize 024 Vsize 008
	spno	$04+04,$08,$1007,$f4	; V2               Hsize 024 Vsize 008
	spno	$fc+08,$08,$300a,$f4	; V3               Hsize 024 Vsize 008
	spno	$f4+12,$04,$100d,$f8	; V4               Hsize 016 Vsize 008

springsp07:
	dc.b	$00,$05

	spno	$ec+14,$0c,$3000,$f0	; V_HEAD           Hsize 032 Vsize 008
	spno	$0c+00,$08,$3004,$f4	; V1               Hsize 024 Vsize 008
	spno	$04+04,$08,$1007,$f4	; V2               Hsize 024 Vsize 008
	spno	$fc+08,$08,$300a,$f4	; V3               Hsize 024 Vsize 008
	spno	$f4+14,$04,$100d,$f8	; V4               Hsize 016 Vsize 008

springsp08:
	dc.b	$00,$05

	spno	$ec+16,$0c,$3000,$f0	; V_HEAD           Hsize 032 Vsize 008
	spno	$0c+00,$08,$3004,$f4	; V1               Hsize 024 Vsize 008
	spno	$04+04,$08,$1007,$f4	; V2               Hsize 024 Vsize 008
	spno	$fc+10,$08,$300a,$f4	; V3               Hsize 024 Vsize 008
	spno	$f4+16,$04,$100d,$f8	; V4               Hsize 016 Vsize 008

springsp09:
	dc.b	$00,$05

	spno	$ec+18,$0c,$3000,$f0	; V_HEAD           Hsize 032 Vsize 008
	spno	$0c+00,$08,$3004,$f4	; V1               Hsize 024 Vsize 008
	spno	$04+06,$08,$1007,$f4	; V2               Hsize 024 Vsize 008
	spno	$fc+12,$08,$300a,$f4	; V3               Hsize 024 Vsize 008
	spno	$f4+18,$04,$100d,$f8	; V4               Hsize 016 Vsize 008

springsp10:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+00	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+00	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+00	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp11:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+01	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+01	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+01	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp12:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+02	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+02	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+02	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp13:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+03	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+03	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+03	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp14:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+04	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+04	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+02	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp15:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+05	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+05	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+03	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp16:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+06	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+04	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+02	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp17:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+07	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+05	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+03	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp18:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+08	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+06	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+04	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp19:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+09	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+07	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+05	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp20:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+10	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+08	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+04	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp21:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+11	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+09	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+05	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp22:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+12	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+08	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+04	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp23:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+13	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+09	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+05	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp24:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+14	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+10	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+06	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp25:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+15	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+11	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+07	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp26:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+16	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+12	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+06	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp27:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+17	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+13	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+07	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp28:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+18	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+12	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+06	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016


	ifnz	0
springsp10:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+00	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+00	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+00	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp11:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+02	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+02	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+02	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp12:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+04	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+04	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+02	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp13:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+06	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+04	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+02	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp14:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+08	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+06	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+04	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp15:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+10	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+08	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+04	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp16:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+12	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+08	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+04	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp17:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+14	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+10	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+06	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp18:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+16	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+12	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+06	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

springsp19:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c+00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec+18	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4+12	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc+06	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04+00	; H4               Hsize 008 Vsize 016

	endif

	ifnz	0
springsp10:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c-00	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec-00	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4-00	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc-00	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04-00	; H4               Hsize 008 Vsize 016

springsp11:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c-02	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec-00	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4-00	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc-00	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04-02	; H4               Hsize 008 Vsize 016

springsp12:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c-04	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec-00	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4-00	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc-02	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04-04	; H4               Hsize 008 Vsize 016

springsp13:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c-06	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec-00	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4-02	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc-04	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04-06	; H4               Hsize 008 Vsize 016

springsp14:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c-08	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec-00	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4-02	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc-04	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04-08	; H4               Hsize 008 Vsize 016

springsp15:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c-10	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec-00	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4-02	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc-06	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04-10	; H4               Hsize 008 Vsize 016

springsp16:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c-12	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec-00	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4-04	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc-08	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04-12	; H4               Hsize 008 Vsize 016

springsp17:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c-14	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec-00	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4-04	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc-08	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04-14	; H4               Hsize 008 Vsize 016

springsp18:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c-16	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec-00	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4-04	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc-10	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04-16	; H4               Hsize 008 Vsize 016

springsp19:
	dc.b	$00,$05

	spno	$f0,$03,$200f,$0c-18	; H_HEAD           Hsize 008 Vsize 032
	spno	$f4,$02,$2013,$ec-00	; H1               Hsize 008 Vsize 024
	spno	$f4,$02,$0016,$f4-06	; H2               Hsize 008 Vsize 024
	spno	$f4,$02,$2019,$fc-12	; H3               Hsize 008 Vsize 024
	spno	$f8,$01,$001c,$04-18	; H4               Hsize 008 Vsize 016

	endif
;------------------------------------------------------------------------------

	xdef	spball,spballpat
*	xref	actionsub,frameout,patchg,speedset2,soundset,dualmodesub
*	xref	emycol_d,emycol_d2,emycol_r,emycol_l,rideplayset2
*	xref	speedset,actwkchk,rideonset,ridechk,atariridechk,scronchk2
	xref	actwkchk,emycol_d

*xspeed_m	equ	$30
spballflag	equ	$30
*xposi_m		equ	$34
yposi_m		equ	$36
actwkadr	equ	$3c
;------------------------------------------------------------------------------
spball:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	spball_move_tbl(pc,d0.w),d1
	jmp	spball_move_tbl(pc,d1.w)
spball_move_tbl:
	dc.w	spballinit-spball_move_tbl
	dc.w	spballwait-spball_move_tbl
	dc.w	spballmove-spball_move_tbl
	dc.w	spballdai-spball_move_tbl
spballinit:
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?jump
	bclr.b	#7,2(a2,d0.w)
	bset.b	#0,2(a2,d0.w)
	bne.w	frameout_	;@@@	bne.w	frameout
?jump:
	addq.b	#word,r_no0(a0)
	move.b	#15,sprvs(a0)
	move.b	#15,sprhs(a0)
	move.l	#spballpat,patbase(a0)
	move.w	#$6354,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#3,sprpri(a0)
	move.w	xposi(a0),xposi_m(a0)
	move.w	yposi(a0),yposi_m(a0)
	move.b	#$20/2,sprhsize(a0)
	move.b	#0,patno(a0)
	move.w	#0,mspeed(a0)
	move.b	#1,pattimm(a0)

	jsr	actwkchk	;@@@	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#spball_act,actno(a1)
	addq.b	#word*3,r_no0(a1)
	move.w	xposi(a0),xposi(a1)
	move.w	yposi(a0),yposi(a1)
	addi.w	#$12,yposi(a1)
	move.l	#springpat,patbase(a1)
	move.w	#$43c5,sproffset(a1)
	ori.b	#af_scra,actflg(a1)
	move.b	#$20/2,sprhsize(a1)
	move.b	#4,sprpri(a1)
	move.b	#9,patno(a1)
	move.l	a0,actwkadr(a1)
?worknai:
	move.l	a1,actwkadr(a0)
spballwait:
	btst.b	#6,swdata2+1
	bne.b	?jump0

	lea	switchflag,a2
	moveq	#0,d0
	move.b	userflag(a0),d0
	lsr.w	#4,d0
	tst.b	(a2,d0.w)
	beq.b	?jump
?jump0:
	addq.b	#word,r_no0(a0)
	bset.b	#cd_jump,cddat(a0)
	move.w	#-$300,yspeed(a0)
	move.w	#$100,mspeed(a0)
	movea.l	actwkadr(a0),a1
	move.b	#1,spballflag(a1)
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump
	neg.w	mspeed(a0)
?jump:
	bsr.w	spballpatchg
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
spballmove:
	move.w	xposi(a0),-(sp)
	jsr	speedset2	;@@@	bsr.w	speedset2
	btst.b	#cd_jump,cddat(a0)
	beq.b	?move
	addi.w	#$0018,yspeed(a0)
	bmi.b	?jump1
	move.w	scralim_down,d0
	addi.w	#$00e0,d0
	cmp.w	yposi(a0),d0
	bcs.b	?frameout
	jsr	emycol_d
	tst.w	d1
	bpl.w	?jump1
	add.w	d1,yposi(a0)
	clr.w	yspeed(a0)
	bclr.b	#cd_jump,cddat(a0)
	move.w	#$100,xspeed(a0)
	btst.b	#cd_right,cddat(a0)
	beq.b	?jump1
	neg.w	xspeed(a0)
?jump1:
	bra.b	?jump3
?move:
	jsr	emycol_d
	cmpi.w	#8,d1
	blt.b	?jump2
	bset.b	#cd_jump,cddat(a0)
	bra.b	?jump3
?jump2:
	add.w	d1,yposi(a0)
?jump3:
	moveq	#0,d1
	move.b	sprhsize(a0),d1
	addi.w	#22/2,d1
	move.w	#$20/2,d2
	move.w	#$11,d3
	move.w	(sp)+,d4
	jsr	atariridesub	;@@@	bsr.w	atariridesub
	bsr.w	spballpatchg
	jmp	frameoutchk	;@@@	bra.w	frameoutchk

?frameout
	move.w	(sp)+,d4

	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	beq.b	?frameout2
	bclr.b	#7,2(a2,d0.w)
?frameout2:
frameout_:			;@@@
	jmp	frameout	;@@@	bra.w	frameout

spballdai:
	tst.b	spballflag(a0)
	beq.b	?jump
*	subq.b	#1,pattim(a0)
*	bpl.b	?jump
*	move.b	#1-1,pattim(a0)
	subq.b	#1,patno(a0)
	bne.b	?jump
	clr.b	spballflag(a0)
?jump:
	jmp	frameoutchk	;@@@	bra.w	frameoutchk
;------------------------------------------------------------------------------
spballpatchg:
	tst.b	patno(a0)
	beq.b	?jump
	move.b	#0,patno(a0)
	rts
?jump:
	move.b	mspeed(a0),d0
	beq.b	?jump4
	bmi.b	?jump5
	subq.b	#1,pattim(a0)
	bpl.b	?jump4
	neg.b	d0
	addq.b	#8,d0
	bcs.b	?jump2
	moveq	#0,d0
?jump2:
*	add.b	d0,d0
	move.b	d0,pattim(a0)
	move.b	pattimm(a0),d0
	addq.b	#1,d0
	cmpi.b	#4,d0
	bne.b	?jump3
	moveq	#1,d0
?jump3:
	move.b	d0,pattimm(a0)
?jump4:
	move.b	pattimm(a0),patno(a0)
	rts
?jump5:
	subq.b	#1,pattim(a0)
	bpl.b	?jump4
	addq.b	#8,d0
	bcs.b	?jump6
	moveq	#0,d0
?jump6:
*	add.b	d0,d0
	move.b	d0,pattim(a0)
	move.b	pattimm(a0),d0
	subq.b	#1,d0
	bne.b	?jump7
	moveq	#3,d0
?jump7:
	move.b	d0,pattimm(a0)
	bra.b	?jump4

;------------------------------------------------------------------------------
spballpat:
	dc.w	spballsp00-spballpat
	dc.w	spballsp01-spballpat
	dc.w	spballsp02-spballpat
	dc.w	spballsp03-spballpat
spballsp00:
; 1                Hsize 016 Vsize 016
	dc.b	$00,$04

	spno	$f0,$05,$0000,$f0
	spno	$f0,$05,$0004,$00
	spno	$00,$05,$1804,$f0
	spno	$00,$05,$1004,$00

spballsp01:
; 3                Hsize 016 Vsize 016
	dc.b	$00,$04

	spno	$f0,$05,$0008,$f0
	spno	$f0,$05,$0808,$00
	spno	$00,$05,$1008,$f0
	spno	$00,$05,$1808,$00

spballsp02:
; 4                Hsize 032 Vsize 016
	dc.b	$00,$02

	spno	$f0,$0d,$000c,$f0
	spno	$00,$0d,$180c,$f0

spballsp03:
; 4                Hsize 032 Vsize 016
	dc.b	$00,$02

	spno	$f0,$0d,$080c,$f0
	spno	$00,$0d,$100c,$f0


;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
