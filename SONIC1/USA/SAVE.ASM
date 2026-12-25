	list off
	include	equ.lib
	include macro.lib
	list on

	.public	save,savepat,playsave,playload
	.extern	frameout,patchg,divdevset,divdevset2,actwkchk
	.extern	actionsub,soundset,sinset,frameoutchk

*	globals	on

xposi_m		equ	$30
yposi_m		equ	$32
save_flag	equ	$34
save_timer	equ	$36

;------------------------------------------------------------------------------
save:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	save_move_tbl(pc,d0.w),d1
	jsr	save_move_tbl(pc,d1.w)
	jmp	frameoutchk
	comment				@
savefoutchk:
	move.w	xposi(a0),d0
	andi.w	#$ff80,d0
	move.w	scra_h_posit,d1
	subi.w	#$0080,d1
	andi.w	#$ff80,d1
	sub.w	d1,d0
	cmpi.w	#$280,d0
	bhi.b	?frameout
	jmp	actionsub
?frameout:
	jmp	frameout
					@
save_move_tbl:
	dc.w	saveinit-save_move_tbl
	dc.w	savemove-save_move_tbl
	dc.w	savemove2-save_move_tbl
	dc.w	savemove3-save_move_tbl
saveinit:
	addq.b	#word,r_no0(a0)
	move.l	#savepat,patbase(a0)
	move.w	#$07a0,sproffset(a0)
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
	move.b	#word*2,r_no0(a0)
	move.b	#3,patno(a0)
	rts
?jump2:
savemove:
	tst.w	editmode
	bne.w	?end
	tst.b	playerflag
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
	move.b	#word*2,r_no0(a0)
	move.b	#3,patno(a0)
	bra.w	?end
?jump:
	move.w	playerwk+xposi,d0
	sub.w	xposi(a0),d0
	addi.w	#$08,d0
	cmpi.w	#$10,d0
	bcc.w	?end
	move.w	playerwk+yposi,d0
	sub.w	yposi(a0),d0
	addi.w	#$2c+$14,d0
	cmpi.w	#$40+$28,d0
	bcc.b	?end
	move.w	#$a1,d0
	jsr	soundset
	addq.b	#word,r_no0(a0)
	jsr	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#save_act,actno(a1)
	move.b	#word*3,r_no0(a1)
	move.w	xposi(a0),xposi_m(a1)
	move.w	yposi(a0),yposi_m(a1)
	subi.w	#$14+4,yposi_m(a1)
	move.l	#savepat,patbase(a1)
	move.w	#$07a0,sproffset(a1)
	move.b	#af_scra,actflg(a1)
	move.b	#$10/2,sprhsize(a1)
	move.b	#4,sprpri(a1)
	move.b	#2,patno(a1)
	move.w	#16*2,save_timer(a1)
?worknai:
	move.b	#1,patno(a0)
	bsr.w	playsave
	lea	flagworkcnt,a2
	moveq	#0,d0
	move.b	cdsts(a0),d0
	bset.b	#0,2(a2,d0.w)
?end:
	rts
savemove2:
	rts
savemove3:
	subq.w	#1,save_timer(a0)
	bpl.b	?jump
	move.b	#word*2,r_no0(a0)
?jump:
	move.b	direc(a0),d0
*	bne.b	?jump2
*	bset.b	#0,save_flag(a0)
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

playsave:
	move.b	userflag(a0),plflag
*	addq.b	#1,plflag
	move.b	plflag,plflag_s
	move.w	xposi(a0),plxposi_s
	move.w	yposi(a0),plyposi_s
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
	cmpi.b	#2-1,stageno
	bne.b	?jump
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
savepat:
	dc.w	savesp0-savepat
	dc.w	savesp1-savepat
	dc.w	savesp2-savepat
	dc.w	savesp3-savepat
savesp0	equ	$
; SAVE             Ｈサイズ 016 Ｖサイズ 048
	dc.b	$06

	dc.b	$e8-4,$01,$00,$00,$f8
	dc.b	$e8-4,$01,$08,$00,$00
	dc.b	$f8-4,$03,$20,$02,$f8
	dc.b	$f8-4,$03,$28,$02,$00
; B_TAMA           Ｈサイズ 016 Ｖサイズ 016
	dc.b	$d8-4,$01,$00,$06,$f8
	dc.b	$d8-4,$01,$08,$06,$00

savesp1	equ	$
; SAVE             Ｈサイズ 016 Ｖサイズ 048
	dc.b	$04

	dc.b	$e8-4,$01,$00,$00,$f8
	dc.b	$e8-4,$01,$08,$00,$00
	dc.b	$f8-4,$03,$20,$02,$f8
	dc.b	$f8-4,$03,$28,$02,$00

savesp2	equ	$
; R_TAMA           Ｈサイズ 016 Ｖサイズ 016
	dc.b	$02

	dc.b	$f8,$01,$00,$08,$f8
	dc.b	$f8,$01,$08,$08,$00

savesp3	equ	$
; SAVE             Ｈサイズ 016 Ｖサイズ 048
	dc.b	$06

	dc.b	$e8-4,$01,$00,$00,$f8
	dc.b	$e8-4,$01,$08,$00,$00
	dc.b	$f8-4,$03,$20,$02,$f8
	dc.b	$f8-4,$03,$28,$02,$00
; R_TAMA           Ｈサイズ 016 Ｖサイズ 016
	dc.b	$d8-4,$01,$00,$08,$f8
	dc.b	$d8-4,$01,$08,$08,$00

;------------------------------------------------------------------------------
	end

