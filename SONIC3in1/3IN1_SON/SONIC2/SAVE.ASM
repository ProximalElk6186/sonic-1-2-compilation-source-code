;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	save,savepat,playsave,playload
	xref	frameout,patchg,divdevset,divdevset2,actwkchk
	xref	actionsub,soundset,sinset,frameoutchk,dualmodesub

*	globals	on

xposi_m		equ	$30
yposi_m		equ	$32
save_flag	equ	$34
save_timer	equ	$36
actwkadr	equ	$3e

playerflag	equ	$2a		;1: playerflag
;------------------------------------------------------------------------------
save:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	save_move_tbl(pc,d0.w),d1
	jmp	save_move_tbl(pc,d1.w)
save_move_tbl:
	dc.w	saveinit-save_move_tbl
	dc.w	savemove-save_move_tbl
	dc.w	savemove2-save_move_tbl
	dc.w	savemove3-save_move_tbl
	dc.w	o_star-save_move_tbl
saveinit:
	addq.b	#word,r_no0(a0)
	move.l	#savepat,patbase(a0)
	move.w	#$047c,sproffset(a0)
	jsr	dualmodesub	;@@@	bsr.w	dualmodesub
	move.b	#af_scra,actflg(a0)
	move.b	#$10/2,sprhsize(a0)
	move.b	#5,sprpri(a0)
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	bclr.b	#7,2(a2,d0.w)
	btst.b	#0,2(a2,d0.w)
	bne.b	?jump
	move.b	plflag,d1
	andi.b	#$7f,d1
	move.b	userflag(a0),d2
	andi.b	#$7f,d2
	cmp.b	d2,d1
	bcs.b	?jump2
?jump:
	bset.b	#0,2(a2,d0.w)
	move.b	#2,mstno(a0)
?jump2:
savemove:
	tst.w	editmode
	bne.w	savemove2

	lea	playerwk,a3
	move.b	plflag,d1
	bsr.b	?sub
	tst.w	dualmode		; dual mode check
	beq.w	savemove2
	lea	playerwk2,a3
	move.b	pl2flag,d1
	bsr.b	?sub
	bra.w	savemove2
?sub:
	andi.b	#$7f,d1
	move.b	userflag(a0),d2
	andi.b	#$7f,d2
	cmp.b	d2,d1
	bcc.w	?end2

	move.w	xposi(a3),d0
	sub.w	xposi(a0),d0
	addi.w	#$08,d0
	cmpi.w	#$10,d0
	bcc.w	?end
	move.w	yposi(a3),d0
	sub.w	yposi(a0),d0
	addi.w	#$2c+$14,d0
	cmpi.w	#$40+$28,d0
	bcc.w	?end

	move.w	#$a1,d0
	jsr	soundset

	jsr	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#save_act,actno(a1)
	move.b	#word*3,r_no0(a1)
	move.w	xposi(a0),xposi_m(a1)
	move.w	yposi(a0),yposi_m(a1)
	subi.w	#$14,yposi_m(a1)
	move.l	patbase(a0),patbase(a1)
	move.w	sproffset(a0),sproffset(a1)
	move.b	#af_scra,actflg(a1)
	move.b	#$10/2,sprhsize(a1)
	move.b	#4,sprpri(a1)
	move.b	#2,patno(a1)
	move.w	#16*2,save_timer(a1)
	move.w	a0,actwkadr(a1)
	tst.w	dualmode		; dual mode check
	bne.b	?worknai
	cmpi.b	#7,chaoscnt+1
	beq.b	?worknai
	cmpi.w	#50,plring
	bcs.b	?worknai
	bsr	o_starinit
?worknai:
	move.b	#1,mstno(a0)
	bsr.w	playsaves
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	bset.b	#0,2(a2,d0.w)
?end:
	rts
?end2:
	tst.b	mstno(a0)
	bne.b	?end3
	move.b	#2,mstno(a0)
?end3:
	rts
savemove2:
	lea	savechg,a1
	jsr	patchg	;@@@	bsr.w	patchg
	jmp	frameoutchk
savemove3:
	subq.w	#1,save_timer(a0)
	bpl.b	?jump
	movea.w	actwkadr(a0),a1
	cmp.b	#save_act,(a1)
	bne.b	?jump0
	move.b	#2,mstno(a1)
	move.b	#0,patno(a1)
?jump0:
	jmp	frameout
?jump:
	move.b	direc(a0),d0
	subi.b	#$10,direc(a0)
	subi.b	#$40,d0
	jsr	sinset
	muls	#$0c00,d1
	swap	d1
	add.w	xposi_m(a0),d1
	move.w	d1,xposi(a0)
	muls	#$0c00,d0
	swap	d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
	jmp	frameoutchk

playsaves:
	cmpa.w	#playerwk.and.$ffff,a3	;@@@	cmpa.w	#playerwk,a3
	bne.w	playsave2
playsave:
	move.b	userflag(a0),plflag
	move.b	plflag,plflag_s
	move.w	xposi(a0),plxposi_s
	move.w	yposi(a0),plyposi_s
	move.w	playerwk+sproffset,plsproffset_s
	move.w	playerwk+rideonwk,plrideonwk_s
	move.w	plring,plring_s
	move.b	plring_f2,plring_f2_s
	move.l	pltime,pltime_s
	move.b	zone_flag,zone_flag_s
	move.w	scralim_down,scralim_down_s
	move.w	scra_h_posit,scra_h_posit_s
	move.w	scra_v_posit,scra_v_posit_s
	move.w	scrb_h_posit,scrb_h_posit_s
	move.w	scrb_v_posit,scrb_v_posit_s
	move.w	scrc_h_posit,scrc_h_posit_s
	move.w	scrc_v_posit,scrc_v_posit_s
	move.w	scrz_h_posit,scrz_h_posit_s
	move.w	scrz_v_posit,scrz_v_posit_s
	move.w	waterposi_m,waterposi_m_s
	move.b	water_flag,water_flag_s
	move.b	waterflag,waterflag_s
	rts
playsave2:
	move.b	userflag(a0),pl2flag
	move.b	pl2flag,pl2flag_s
	move.w	xposi(a0),pl2xposi_s
	move.w	yposi(a0),pl2yposi_s
	move.w	playerwk2+sproffset,pl2sproffset_s
	move.w	playerwk2+rideonwk,pl2rideonwk_s
	move.w	pl2ring,pl2ring_s
	move.b	pl2ring_f2,pl2ring_f2_s
	move.l	pl2time,pl2time_s
	rts
playload:
	move.b	plflag_s,plflag
	move.w	plxposi_s,playerwk+xposi
	move.w	plyposi_s,playerwk+yposi
	move.w	plring_s,plring
	move.b	plring_f2_s,plring_f2
	clr.w	plring
	clr.b	plring_f2
	move.l	pltime_s,pltime
	move.b	#59,pltime+3
	subq.b	#1,pltime+2
	move.w	plsproffset_s,playerwk+sproffset
	move.w	plrideonwk_s,playerwk+rideonwk
	move.b	zone_flag_s,zone_flag
	move.b	water_flag_s,water_flag
	move.w	scralim_down_s,scralim_down
	move.w	scralim_down_s,scralim_n_down
	move.w	scra_h_posit_s,scra_h_posit
	move.w	scra_v_posit_s,scra_v_posit
	move.w	scrb_h_posit_s,scrb_h_posit
	move.w	scrb_v_posit_s,scrb_v_posit
	move.w	scrc_h_posit_s,scrc_h_posit
	move.w	scrc_v_posit_s,scrc_v_posit
	move.w	scrz_h_posit_s,scrz_h_posit
	move.w	scrz_v_posit_s,scrz_v_posit
	tst.b	watermode
	beq.b	?jump
	move.w	waterposi_m_s,waterposi_m
	move.b	water_flag_s,water_flag
	move.b	waterflag_s,waterflag
?jump:
	tst.b	plflag
	bpl.b	?jump2
	move.w	plxposi_s,d0
	subi.w	#$a0,d0
	move.w	d0,scralim_left
*	move.w	scra_h_posit,d0
*	subi.w	#$10,d0
*	andi.w	#$fff0,d0
*	move.w	d0,scralim_left
?jump2:
	rts
;------------------------------------------------------------------------------
savechg:
	dc.w	savechg0-savechg
	dc.w	savechg1-savechg
	dc.w	savechg2-savechg
savechg0:
	dc.b	16-1	;timer
	dc.b	00,-1
savechg1:
	dc.b	16-1	;timer
	dc.b	01,-1
savechg2:
	dc.b	04-1	;timer
	dc.b	00,04,-1

;------------------------------------------------------------------------------
savepat:
	dc.w	savesp0-savepat
	dc.w	savesp1-savepat
	dc.w	savesp2-savepat
	dc.w	savesp3-savepat
	dc.w	savesp4-savepat
savesp0:
; 2                Hsize 016 Vsize 048
	dc.b	$00,$04

	spno	$e8,$01,$2004,$fc
	spno	$f8,$03,$2006,$f8
	spno	$f8,$03,$2806,$00
; 1                Hsize 016 Vsize 016
	spno	$d8,$05,$0000,$f8

savesp1:
; 2                Hsize 016 Vsize 048
	dc.b	$00,$03

	spno	$e8,$01,$2004,$fc
	spno	$f8,$03,$2006,$f8
	spno	$f8,$03,$2806,$00

savesp2:
; 1                Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0000,$f8

savesp3:
; 1                Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$2000,$f8

savesp4:
; 2                Hsize 016 Vsize 048
	dc.b	$00,$04

	spno	$e8,$01,$2004,$fc
	spno	$f8,$03,$2006,$f8
	spno	$f8,$03,$2806,$00
; 1                Hsize 016 Vsize 016
	spno	$d8,$05,$2000,$f8


starpat:
	dc.w	starsp00-starpat
	dc.w	starsp01-starpat
	dc.w	starsp02-starpat
starsp00:
; STAR1            Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$000a,$f8

starsp01:
; STAR2            Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$000e,$fc

starsp02:
; STAR3            Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$000f,$fc

	include	star.lib

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end


	ifnz	0
	jsr	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#star_act,actno(a1)
	move.b	#word*3,r_no0(a1)
	move.w	xposi(a0),xposi_m(a1)
	move.w	yposi(a0),yposi_m(a1)
	subi.w	#$14+4,yposi_m(a1)
	move.l	#starpat,patbase(a1)
	move.w	sproffset(a0),sproffset(a1)
	move.b	#af_scra,actflg(a1)
	move.b	#$10/2,sprhsize(a1)
	move.b	#4,sprpri(a1)
	move.b	#2,patno(a1)
	move.w	#16*2,star_timer(a1)
?worknai:
	endif

starmove3:
	subq.w	#1,star_timer(a0)
	bpl.b	?jump
	move.b	#word*2,r_no0(a0)
?jump:
	move.b	direc(a0),d0
*	bne.b	?jump2
*	bset.b	#0,star_flag(a0)
*	beq.b	?jump
*	move.b	#word*2,r_no0(a0)
*?jump2:
	subi.b	#$10,direc(a0)
	subi.b	#$40,d0
	jsr	sinset
	muls	#$0c00,d1
	swap	d1
	add.w	xposi_m(a0),d1
	move.w	d1,xposi(a0)
	muls	#$0c00,d0
	swap	d0
	add.w	yposi_m(a0),d0
	move.w	d0,yposi(a0)
	rts



	tst.b	playerwk+playerflag
	bmi.w	?end
	move.b	plflag,d1
	andi.b	#$7f,d1
	move.b	userflag(a0),d2
	andi.b	#$7f,d2
	cmp.b	d2,d1
	bcs.b	?jump
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	bset.b	#0,2(a2,d0.w)
	move.b	#word*5,r_no0(a0)
	bra.w	?end
?jump:



