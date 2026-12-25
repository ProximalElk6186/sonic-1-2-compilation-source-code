;;;	addsym
;;;	nolist
	include	equ.lib
	include	macro.lib
;;;	list

	xdef	zone,gameover,stclear,spclear
	xdef	animaltable			; shimada Sep 14th
	xref	actionsub,frameout,soundset
	xref	bitdev,bitdevr,divdevset,divdevset2,scoreup,bgmset
	xref	dualmodesub,dualmodesub2
	xref	scroll,hblockwrt2,vramadrset,vramadrset2

hposi_m		equ	$30
hposi_mm	equ	$32

ham_count	equ	$34
ham_adr0	equ	$36
ham_adr1	equ	$38
ham_cnt		equ	$3a
ham_flag	equ	$3e
_ham_cell	equ	38

continue_score	equ	1000			; 10000pts.

zone:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	zone_move_tbl(pc,d0.w),d1
	jmp	zone_move_tbl(pc,d1.w)
zone_move_tbl:
	dc.w	zone_init-zone_move_tbl			;  0
	dc.w	zone_blue-zone_move_tbl			;  1
	dc.w	zone_yellow-zone_move_tbl		;  2
	dc.w	zone_red-zone_move_tbl			;  3
	dc.w	zone_title-zone_move_tbl		;  4
	dc.w	zone_zone-zone_move_tbl			;  5
	dc.w	zone_number-zone_move_tbl		;  6
	dc.w	zone_red_c-zone_move_tbl		;  7
	dc.w	zone_yellow_c-zone_move_tbl		;  8
	dc.w	zone_blue_c-zone_move_tbl		;  9
	dc.w	zone_blue_c2-zone_move_tbl		; 10
	dc.w	zone_out-zone_move_tbl			; 11
;-------------------------------------------------------
zone_init:
	lea	(a0),a1
	lea	zone_tbl(pc),a2
	moveq	#6-1,d1
?loop:
	move.b	#zone_act,actno(a1)
	move.b	(a2)+,r_no0(a1)
	move.l	#zonepat,patbase(a1)
	move.b	(a2)+,patno(a1)
	move.b	(a2)+,sprhsize(a1)
	move.b	(a2)+,pattim(a1)
	move.w	(a2),hposi(a1)
	move.w	(a2)+,hposi_mm(a1)
	move.w	(a2)+,hposi_m(a1)
	move.w	(a2)+,vposi(a1)
	move.b	#af_nomal,actflg(a1)
	lea	actwide(a1),a1
	dbra	d1,?loop
	move.w	#_ham_cell,actwk06+ham_count

	clr.w	vscroll
	move.w	#-$e0,vscroll3
	lea	hscrollbuff,a1
	moveq	#0,d0
	move.w	#$400/4-1,d1
?loop1:
	move.l	d0,(a1)+
	dbra	d1,?loop1
	rts
zone_tbl:	;   r_no0   pat hsize ti hpos hpom vpos
	dc.w	4*word*$100+$00,$8000+27,$240,$120,$0b8	; GREEN HILL
	dc.w	5*word*$100+$11,$4000+28,$028,$148,$0d0	; ZONE
	dc.w	6*word*$100+$12,$1800+28,$068,$188,$0d0	; 1
	dc.w	1*word*$100+$00,$0000+00,$000,$000,$000	; board blue
	dc.w	2*word*$100+$15,$4800+08,$2a8,$168,$120	; board yellow
	dc.w	3*word*$100+$16,$0800+21,$080,$0f0,$0f0	; board red
;-------------------------------------------------------
ham_chk_time:
	subq.b	#1,pattim(a0)
	bne.s	?jump
	move.b	#1,pattim(a0)
	rts
?jump:
	addq.w	#4,a7
	rts
;-------------------------------------------------------
zone_blue:
	moveq	#16,d0
	moveq	#8,d1
	tst.w	dualmode
	sne	d6
	beq.s	?jump
	moveq	#32,d0
	moveq	#7,d1
?jump:
	move.w	ham_count(a0),d2
	cmp.w	d0,d2
	beq.s	?jump3
	lsl.w	d1,d2
	move.w	#scrabase,d0
	add.w	d2,d0
	move.w	d0,ham_adr0(a0)
	tst.b	d6
	beq.s	?jump2
	addi.w	#windbase,d2
	move.w	d2,ham_adr1(a0)
?jump2:
	addq.w	#1,ham_count(a0)
?jump3:
	rts
;-------------------------------------------------------
zone_yellow:
	jsr	ham_chk_time(pc)
	move.w	ham_count(a0),d0
	bmi.w	adj_posi
	add.w	d0,d0
	move.w	#$500,d1
	tst.w	dualmode
	sne	d6
	bne.s	?jump
	add.w	d1,d1
?jump:
	move.w	#scrabase,d2
	add.w	d0,d2
	add.w	d1,d2
	move.w	d2,ham_adr0(a0)
	tst.b	d6
	beq.s	?jump2
	addi.w	#windbase,d1
	add.w	d0,d1
	move.w	d1,ham_adr1(a0)
?jump2:
	subq.w	#2,ham_count(a0)
	move.w	ham_count(a0),ham_cnt(a0)
	cmpi.w	#6,ham_count(a0)
	seq	ham_count(a0)
	bra.w	adj_posi
;-------------------------------------------------------
zone_red:
	jsr	ham_chk_time(pc)
	tst.w	ham_count(a0)
	bmi.w	adj_posi
	move.w	#scrabase,ham_adr0(a0)
	tst.w	dualmode
	beq.s	?jump
	move.w	#windbase,ham_adr1(a0)
?jump:
	addq.w	#2,ham_count(a0)
	move.w	ham_count(a0),ham_cnt(a0)
	cmpi.w	#14,ham_count(a0)
	seq	ham_count(a0)
	bra.w	adj_posi
;-------------------------------------------------------
zone_title:
	jsr	ham_chk_time(pc)
	move.b	stageno,patno(a0)
	bra.s	adj_posi
zone_zone:
	jsr	ham_chk_time(pc)
	bra.s	adj_posi
zone_number:
	jsr	ham_chk_time(pc)
	move.b	stageno,d0
	cmpi.b	#$10,d0					; SKY CHASE
	beq.s	act_clear
	cmpi.b	#$06,d0					; WING FORTRESS
	beq.s	act_clear
	cmpi.b	#$0e,d0					; DEATH EGG
	beq.s	act_clear

	move.b	stageno+1,d1
	addi.b	#$12,d1
	cmpi.b	#$05,d0					; METROPOLIS
	bne.s	?jump
	moveq	#$14,d1
?jump:
	move.b	d1,patno(a0)
adj_posi:
	moveq	#$10,d0
	move.w	hposi(a0),d1
	cmp.w	hposi_m(a0),d1
	beq.s	?jump2
	bhi.s	?jump
	neg.w	d0
?jump:
	sub.w	d0,hposi(a0)
	cmpi.w	#$200,hposi(a0)
	bhi.s	?jump3
?jump2:
	bra.w	actionsub
?jump3:
	rts
act_clear:
	bra.w	frameout
;-------------------------------------------------------
zone_red_c:
	move.w	ham_count(a0),d0
	bpl.s	?jump

	move.b	#word*8,-actwide+r_no0(a0)
	clr.w	-actwide+ham_count(a0)
	bra.s	act_clear
?jump:
	add.w	d0,d0
	move.w	#scrabase,ham_adr0(a0)
	add.w	d0,ham_adr0(a0)
	tst.w	dualmode
	beq.s	?jump2
	move.w	#windbase,ham_adr1(a0)
	add.w	d0,ham_adr1(a0)
?jump2:
	subq.w	#4,ham_count(a0)
	cmpi.w	#-2,ham_count(a0)
	bne.s	?jump3
	clr.w	ham_count(a0)
?jump3:
	bra.w	zone_out2
;-------------------------------------------------------
zone_yellow_c:
	move.w	ham_count(a0),d0
	cmpi.w	#40,d0
	bne.s	?jump

	move.b	#word*9,-actwide+r_no0(a0)
	bra.s	act_clear
?jump:
	add.w	d0,d0
	move.w	#$500,d1
	tst.w	dualmode
	sne	d6
	bne.s	?jump2
	add.w	d1,d1
?jump2:
	move.w	#scrabase,d2
	add.w	d0,d2
	add.w	d1,d2
	move.w	d2,ham_adr0(a0)
	tst.b	d6
	beq.s	?jump3
	addi.w	#windbase,d1
	add.w	d0,d1
	move.w	d1,ham_adr1(a0)
?jump3:
	addq.w	#4,ham_count(a0)
zone_out2:
	moveq	#$20,d0
	move.w	hposi(a0),d1
	cmp.w	hposi_mm(a0),d1
	beq.s	?jump3
	bhi.s	?jump
	neg.w	d0
?jump:
	sub.w	d0,hposi(a0)
	cmpi.w	#$200,hposi(a0)
	bhi.s	?jump3
?jump2:
	bra.w	actionsub
?jump3:
	rts
;-------------------------------------------------------
zone_blue_c:
	move.l	a0,-(sp)
	move.l	d7,-(sp)
	bsr.w	scroll
	move.l	(sp)+,d7
	move.l	(sp)+,a0
	addi.b	#word,r_no0(a0)
	move.w	#$f0,ham_count(a0)
;-------------------------------------------------------
zone_blue_c2:
	move.w	ham_count(a0),d0
	subi.w	#$20,d0
	cmpi.w	#$ffd0,d0
	beq.w	act_clear
	move.w	d0,ham_count(a0)
	move.w	d0,ham_adr0(a0)
	rts
;-------------------------------------------------------
zone_out:
	tst.w	pattim(a0)
	beq.s	?jump
	subq.w	#1,pattim(a0)
	bra.s	?jump3
?jump:
	moveq	#$20,d0
	move.w	hposi(a0),d1
	cmp.w	hposi_mm(a0),d1
	beq.s	?jump4
	bhi.s	?jump2
	neg.w	d0
?jump2:
	sub.w	d0,hposi(a0)
	cmpi.w	#$200,hposi(a0)
	bhi.s	?jump4
?jump3:
	bra.w	actionsub
?jump4:
	cmpa.w	#actwk02.and.$ffff,a0	;@@@	cmpa.w	#actwk02,a0
	bne.s	?jump5

	moveq	#2,d0
	jsr	divdevset	;@@@	bsr.w	divdevset
	moveq	#0,d0
	move.b	stageno,d0
	move.b	?tbl(pc,d0.w),d0
	jsr	divdevset	;@@@	bsr.w	divdevset
?jump5:
	bra.w	frameout
?tbl:
animaltable:				; shimada Sep 14th
	dc.b	50,50,50,50,52,52,52,52
	dc.b	54,54,55,51,57,58,53,59
	dc.b	56,56

;------------------------------------------------------------------------------
	xref	wincntadrset
gameover:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	gameover_move_tbl(pc,d0.w),d1
	jmp	gameover_move_tbl(pc,d1.w)
gameover_move_tbl:
	dc.w	gameover_init-gameover_move_tbl
	dc.w	gameover_move-gameover_move_tbl
	dc.w	gameover_die-gameover_move_tbl
gameover_init:
	tst.l	divdevwk+0
	beq.b	?jump
	rts
?jump:
	addq.b	#word,r_no0(a0)
	move.w	#$0050,hposi(a0)
	btst.b	#0,patno(a0)
	beq.b	?jump2
	move.w	#$01f0,hposi(a0)
?jump2:
	move.w	#$00f0,vposi(a0)
	move.l	#gameoverpat,patbase(a0)
	move.w	#$84de,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_nomal,actflg(a0)
	move.b	#0,sprpri(a0)
gameover_move:
	moveq	#$10,d1
	cmpi.w	#$120,hposi(a0)
	beq.b	?jump2
	bcs.b	?jump
	neg.w	d1
?jump:
	add.w	d1,hposi(a0)
	bra.w	actionsub
?jump2:
	move.w	#12*60,pattim(a0)
	addq.b	#word,r_no0(a0)
	rts
gameover_die:
	btst.b	#0,patno(a0)
	bne.w	?end
	move.b	swdata1+1,d0
	or.b	swdata2+1,d0
	andi.b	#$70,d0			; abc button check
	bne.b	?jump
	tst.w	pattim(a0)
	beq.b	?jump
	subq.w	#1,pattim(a0)
	bra.w	actionsub
?jump:
	tst.b	pltimeover_f
	bne.b	?jump2
	tst.b	pl2timeover_f
	bne.b	?jump2
	move.b	#continuemd,gmmode
	tst.b	continue_suu
	bne.b	?jump3
*	bra.b	?jump3
	move.b	#logomd,gmmode
	bra.b	?jump3
?jump2:
	clr.l	pltime_s
	move.w	#1,gameflag
?jump3:
	tst.w	dualmode		; dual mode check
	beq.b	?jumpd
	move.w	#0,gameflag
	move.b	#resultmd,gmmode
	move.w	#0,resultno
	tst.b	pltimeover_f
	bne.b	?jumpd
	tst.b	pl2timeover_f
	bne.b	?jumpd
*game over
	move.w	#1,gameoverflag
	move.w	#1,resultno
	jsr	wincntadrset	;@@@	bsr.w	wincntadrset
	move.w	#$ffff,(a4)
	tst.b	$3f(a0)
	beq.b	?jumpd0
	addq.w	#1,a4
?jumpd0:
	move.b	#$fe,(a4)
?jumpd:
?end:
	bra.w	actionsub

;------------------------------------------------------------------------------
stclear:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	stclear_move_tbl(pc,d0.w),d1
	jmp	stclear_move_tbl(pc,d1.w)
stclear_move_tbl:
	dc.w	stclear_init-stclear_move_tbl		;  0
	dc.w	stclear_01-stclear_move_tbl		;  1
	dc.w	stclear_02-stclear_move_tbl		;  2
	dc.w	stclear_03-stclear_move_tbl		;  3
	dc.w	stclear_04-stclear_move_tbl		;  4
	dc.w	stclear_wait-stclear_move_tbl		;  5
	dc.w	stclear_add-stclear_move_tbl		;  6
	dc.w	stclear_wait-stclear_move_tbl		;  7
	dc.w	stclear_end-stclear_move_tbl		;  8
	dc.w	stclear_sonic0-stclear_move_tbl		;  9
	dc.w	stclear_sonic1-stclear_move_tbl		; 10
	dc.w	stclear_11-stclear_move_tbl		; 11
stclear_init:
	tst.l	divdevwk+0
	beq.b	?jump
	rts
?jump:
	movea.l	a0,a1
	lea	stclear_tbl(pc),a2
	moveq	#8-1,d1
?loop:
	move.b	actno(a1),d0
	beq.s	?jump2
	cmpi.b	#stclear_act,d0
	beq.s	?jump2
	lea	actwide(a1),a1
	bra.s	?loop
?jump2:
	move.b	#stclear_act,actno(a1)
	move.w	(a2)+,hposi(a1)
	move.w	(a2)+,hposi_m(a1)
	move.w	(a2)+,vposi(a1)
	move.b	(a2)+,r_no0(a1)
	move.b	(a2)+,patno(a1)
	move.l	#stclearpat,patbase(a1)
	bsr.w	dualmodesub2
	move.b	#af_nomal,actflg(a1)
	lea	actwide(a1),a1
	dbra	d1,?loop
stclear_01:
	moveq	#0,d0
	cmpi.w	#2,playermode
	bne.s	?jmp
	addq.w	#1,d0
	btst	#7,mdstatus
	beq.s	?jmp
	addq.w	#1,d0
?jmp:
	move.b	d0,patno(a0)
	bsr.w	adj_posi
	move.w	hposi(a0),d0
	cmp.w	hposi_m(a0),d0
	bne.w	?jump
	move.b	#word*5,r_no0(a0)
	move.w	#3*60,pattim(a0)
?jump:
	rts
stclear_11:
	tst.w	ringsuu
	bne.w	frameout
stclear_02:
	bra.w	adj_posi
stclear_03:
	move.b	stageno,d0
	cmpi.b	#$10,d0				; SKY CHASE
	beq.s	?jump
	cmpi.b	#$06,d0				; WING FORTRESS
	beq.s	?jump
	cmpi.b	#$0e,d0				; DEATH EGG
	bne.w	adj_posi
?jump:
	move.b	#5,patno(a0)			; ZONE
	bra.w	adj_posi
stclear_04:
	move.b	stageno,d0
	cmpi.b	#$10,d0				; SKY CHASE
	beq.w	act_clear
	cmpi.b	#$06,d0				; WING FORTRESS
	beq.w	act_clear
	cmpi.b	#$0e,d0				; DEATH EGG
	beq.w	act_clear
	cmpi.b	#$05,d0
	bne.s	?jump
	moveq	#8,d0
	bra.s	?jump2
?jump:
	move.b	stageno+1,d0
	addq.b	#6,d0
?jump2:
	move.b	d0,patno(a0)			; ACT. 1, 2, 3
	bra.w	adj_posi
stclear_wait:
	subq.w	#1,pattim(a0)
	bne.b	?jump
	addq.b	#word,r_no0(a0)
?jump:
	bra.w	actionsub
stclear_add:
	bsr.w	actionsub
	move.b	#1,bonus_f
	moveq	#0,d0
	tst.w	timebonus
	beq.b	?jump
	addi.w	#10,d0
	subi.w	#10,timebonus
?jump:
	tst.w	ringbonus
	beq.b	?jump2
	addi.w	#10,d0
	subi.w	#10,ringbonus
?jump2:
	tst.w	p_bonus
	beq.s	?jmp
	addi.w	#10,d0
	subi.w	#10,p_bonus
?jmp:
	add.w	d0,h_tscore
	tst.w	d0
	bne.b	?jump5

	move.w	#$c5,d0
	jsr	soundset
	addq.b	#word,r_no0(a0)
	move.w	#03*60,pattim(a0)
	cmpi.w	#continue_score,h_tscore
	bcs.s	?end
	move.w	#04*60+60,pattim(a0)
	lea	actwide(a0),a1
?loop:
	tst.b	actno(a1)
	beq.s	?loope
	lea	actwide(a1),a1
	bra.s	?loop
?loope:
	move.b	#stclear_act,actno(a1)
	move.b	#word*9,r_no0(a1)
	move.w	#$188,hposi(a1)
	move.w	#$118,vposi(a1)
	move.l	#stclearpat,patbase(a1)
	bsr.w	dualmodesub2
	move.b	#af_nomal,actflg(a1)		; continue sonic
	move.w	#60,pattim(a1)
	addq.b	#1,continue_suu
?end:
	rts
?jump5:
	jsr	scoreup
	move.b	systemtimer+3,d0
	andi.b	#$3,d0
	bne.b	?end
	move.w	#$cd,d0
	jmp	soundset
stclear_end:
	moveq	#0,d0
	move.b	stageno,d0
	add.w	d0,d0
	add.b	stageno+1,d0
	add.w	d0,d0
	lea	stcleartbl(pc),a1
	tst.w	dualmode		; dual mode check
	beq.b	?jumpd
	lea	stcleartbld(pc),a1
?jumpd:
	move.w	(a1,d0.w),d0
	tst.w	d0
	bpl.b	?jump1
	move.b	#logomd,gmmode
	rts
?jump1:
	move.w	d0,stageno
	clr.b	plflag
	clr.b	pl2flag
	move.w	#1,gameflag
	rts
stclear_sonic0:
	tst.w	pattim(a0)
	beq.s	?jump
	subq.w	#1,pattim(a0)
	rts
?jump:
	add.b	#word,r_no0(a0)
	move.w	#$bf,d0
	jsr	soundset
stclear_sonic1:
	subq.w	#1,pattim(a0)
	bpl.s	?jump
	move.w	#19,pattim(a0)
	addq.b	#1,patcnt(a0)
	andi.b	#1,patcnt(a0)
?jump:
	moveq	#12,d0
	add.b	patcnt(a0),d0
	move.b	d0,patno(a0)

	btst	#4,gametimer+1
	bne.w	actionsub
	rts

stcleartbl:
* 1 3 5 2 4 6
	dc.w	$0001,$0d00	;00
	dc.w	$0000,$0000	;01
	dc.w	$0201,$0400	;02
	dc.w	$0000,$0000	;03
	dc.w	$0401,$0500	;04
	dc.w	$1000,$0000	;05
	dc.w	$0e00,$0000	;06
	dc.w	$0701,$0b00	;07
	dc.w	$0801,$0a00	;08
	dc.w	$0000,$0000	;09
	dc.w	$0a01,$0400	;0a
	dc.w	$0b01,$0a00	;0b
	dc.w	$0c01,$0700	;0c
	dc.w	$0d01,$0f00	;0d
	dc.w	$ffff,$0000	;0e
	dc.w	$0f01,$0c00	;0f
	dc.w	$0600,$0000	;10
stcleartbld:
* 1 3 5 2 4 6
	dc.w	$0001,$0c00	;00
	dc.w	$0000,$0000	;01
	dc.w	$0201,$0400	;02
	dc.w	$0000,$0000	;03
	dc.w	$0401,$0500	;04
	dc.w	$1000,$0000	;05
	dc.w	$0e00,$0000	;06
	dc.w	$0701,$0b00	;07
	dc.w	$0801,$0a00	;08
	dc.w	$0000,$0000	;09
	dc.w	$0a01,$0400	;0a
	dc.w	$0b01,$ffff	;0b
	dc.w	$0c01,$0b00	;0c
	dc.w	$0d01,$0f00	;0d
	dc.w	$ffff,$0000	;0e
	dc.w	$0f01,$0c00	;0f
	dc.w	$0600,$0000	;10
;------------------------------------------------------------------------------
stclear_tbl:	;hpos hposm vpos
	dc.w	$0020,$0120,$0b8,word*01*$100+00		; SONIC GOT
	dc.w	$0200,$0100,$0ca,word*02*$100+03		; THROUGH
	dc.w	$0240,$0140,$0ca,word*03*$100+04		; ACT. (ZONE)
	dc.w	$0278,$0178,$0be,word*04*$100+06		; 1
	dc.w	$0350,$0120,$120,word*02*$100+09		; TOTAL
	dc.w	$0320,$0120,$0f0,word*02*$100+10		; TIME
	dc.w	$0330,$0120,$100,word*02*$100+11		; RING
	dc.w	$0340,$0120,$110,word*11*$100+14		; PERFECT

;------------------------------------------------------------------------------
spclear:
	moveq	#0,d0
	moveq	#0,d6
	move.b	r_no0(a0),d0
	move.w	spclear_move_tbl(pc,d0.w),d1
	jmp	spclear_move_tbl(pc,d1.w)
spclear_move_tbl:
	dc.w	spclear_init-spclear_move_tbl		;  0
	dc.w	spclear_01-spclear_move_tbl		;  1 SPECIAL STAGE
	dc.w	spclear_02-spclear_move_tbl		;  2 SONIC GOT A
	dc.w	spclear_03-spclear_move_tbl		;  3  BLUE
	dc.w	spclear_04-spclear_move_tbl		;  4  PURPLE
	dc.w	spclear_05-spclear_move_tbl		;  5  RED
	dc.w	spclear_06-spclear_move_tbl		;  6  PINK
	dc.w	spclear_07-spclear_move_tbl		;  7  YELLOW
	dc.w	spclear_08-spclear_move_tbl		;  8  GREEN
	dc.w	spclear_09-spclear_move_tbl		;  9  GREY
	dc.w	spclear_10-spclear_move_tbl		; 10 SCORE
	dc.w	spclear_11-spclear_move_tbl		; 11 SONIC
	dc.w	spclear_12-spclear_move_tbl		; 12 MILES
	dc.w	spclear_13-spclear_move_tbl		; 13 GEMS
	dc.w	spclear_wait-spclear_move_tbl		; 14
	dc.w	spclear_add-spclear_move_tbl		; 15
	dc.w	spclear_wait-spclear_move_tbl		; 16
	dc.w	spclear_end-spclear_move_tbl		; 17

	dc.w	spclear_wait-spclear_move_tbl		; 18
	dc.w	spclear_wait-spclear_move_tbl		; 19
	dc.w	spclear_20-spclear_move_tbl		; 20
	dc.w	spclear_21-spclear_move_tbl		; 21
	dc.w	spclear_wait-spclear_move_tbl		; 22
	dc.w	spclear_end-spclear_move_tbl		; 23

	dc.w	spclear_24-spclear_move_tbl		; 24
	dc.w	spclear_25-spclear_move_tbl		; 25
	dc.w	spclear_26-spclear_move_tbl		; 26
spclear_init:
	tst.l	divdevwk+0
	beq.b	?jump
	rts
?jump:
	movea.l	a0,a1
	lea	spclear_tbl(pc),a2
	moveq	#13-1,d1
?loop:
	move.b	actno(a0),actno(a1)
	move.w	(a2),hposi(a1)
	move.w	(a2)+,hposi_mm(a1)
	move.w	(a2)+,hposi_m(a1)
	move.w	(a2)+,vposi(a1)
	move.b	(a2)+,r_no0(a1)
	move.b	(a2)+,patno(a1)
	move.l	#spclearpat,patbase(a1)
	move.b	#$78,sprhsize(a1)
	move.b	#af_nomal,actflg(a1)
	lea	actwide(a1),a1
	dbra	d1,?loop
spclear_01:
	tst.b	chaoscnt
	beq.s	?jmp
	move.b	#4,patno(a0)
?jmp:
	cmpi.b	#7,chaoscnt+1
	bne.s	?jmp2
	move.b	#25,patno(a0)
?jmp2:
	move.w	hposi_m(a0),d0
	cmp.w	hposi(a0),d0
	bne.s	?jump2

	move.b	#word*14,r_no0(a0)
	move.w	#60*3,pattim(a0)
?jump2:
	bra.w	adj_posi
spclear_02:
	cmpi.b	#7,chaoscnt+1
	bne.s	?jmp
	moveq	#22,d0
	bra.s	?jmp2
?jmp:
	tst.b	chaoscnt
	beq.w	frameout
	moveq	#1,d0
?jmp2:
	cmpi.w	#2,playermode
	bne.s	?jmp3
	addq.w	#1,d0
	btst	#7,mdstatus
	beq.s	?jmp3
	addq.w	#1,d0
?jmp3:
	move.b	d0,patno(a0)
	bra.w	adj_posi
spclear_09:	addq.w	#1,d6
spclear_08:	addq.w	#1,d6
spclear_07:	addq.w	#1,d6
spclear_06:	addq.w	#1,d6
spclear_05:	addq.w	#1,d6
spclear_04:	addq.w	#1,d6
spclear_03:
	lea	chaosflag,a1
	tst.b	(a1,d6)
	beq.w	frameout
	btst	#0,systemtimer+3
	beq.s	?jump
	bsr.w	actionsub
?jump:
	rts
spclear_12:
	tst.w	playermode
	bne.w	frameout

	cmpi.b	#word*19,actwk20+r_no0
	beq.w	frameout
	moveq	#14,d0
	btst	#7,mdstatus
	beq.s	?jump
	addq.w	#1,d0
?jump:
	lea	ringbonus,a1
	bra.s	spclear_110
spclear_11:
	cmpi.b	#word*19,actwk20+r_no0
	bne.s	?jump

	move.w	#5000,timebonus
	move.b	#word*21,r_no0(a0)
	move.w	#$120,vposi(a0)
	st	bonus_f
	move.w	#$cf,d0
	jsr	soundset
	move.w	#90,actwk20+pattim
	bra.w	spclear_21
?jump:
	move.w	playermode,d0
	beq.s	?jmp
	move.w	#$120,vposi(a0)
	subq.w	#1,d0
	beq.s	?jmp

	moveq	#14,d0
	btst	#7,mdstatus
	beq.s	?jmp2
	addq.w	#1,d0
?jmp2:
	lea	ringbonus,a1
	bra.s	spclear_110
?jmp:
	moveq	#13,d0
	lea	timebonus,a1
spclear_110:
	tst.w	(a1)
	bne.s	?jump
	addq.w	#5,d0
?jump:
	move.b	d0,patno(a0)
spclear_10:
	bra.w	adj_posi
spclear_13:
	tst.b	chaoscnt
	beq.w	frameout
	bra.s	spclear_10
spclear_wait:
	subq.w	#1,pattim(a0)
	bne.b	?jump
	addq.b	#word,r_no0(a0)
?jump:
	bra.w	actionsub
spclear_add:
	bsr.w	actionsub
	move.b	#1,bonus_f
	moveq	#0,d0
	tst.w	timebonus
	beq.b	?jump
	addi.w	#10,d0
	subq.w	#1,timebonus
?jump:
	tst.w	ringbonus
	beq.b	?jump2
	addi.w	#10,d0
	subq.w	#1,ringbonus
?jump2:
	tst.w	h_tscore
	beq.s	?jump3
	addi.w	#10,d0
	subi.w	#10,h_tscore
?jump3:
	tst.w	d0
	bne.b	?jump5

	move.w	#$c5,d0
	jsr	soundset
	addq.b	#word,r_no0(a0)
	move.w	#120,pattim(a0)
	tst.w	ringperfect
	bne.s	?jmp

	cmpi.w	#2,playermode
	beq.s	?end

	tst.b	chaoscnt
	beq.s	?end
	cmpi.b	#7,chaoscnt+1
	bne.s	?end
	move.b	#word*24,r_no0(a0)
	rts
?jmp:
	move.b	#word*18,r_no0(a0)
	move.w	#90,pattim(a0)
?end:
	rts
?jump5:
	jsr	scoreup
	move.b	systemtimer+3,d0
	andi.b	#$3,d0
	bne.b	?end
	move.w	#$cd,d0
	jmp	soundset
spclear_end:
	move.w	#1,gameflag
	bra.w	actionsub
spclear_20:
	bsr.w	actionsub
	move.b	#1,bonus_f
	moveq	#0,d0
	tst.w	timebonus
	beq.b	?jump
	addi.w	#20,d0
	subi.w	#20,timebonus
?jump:
	tst.w	d0
	beq.b	?jump5

	jsr	scoreup
	move.b	systemtimer+3,d0
	andi.b	#$3,d0
	bne.b	?end
	move.w	#$cd,d0
	jmp	soundset
?jump5:
	move.w	#$c5,d0
	jsr	soundset
	addq.b	#word*2,r_no0(a0)
	move.w	#120,pattim(a0)

	cmpi.w	#2,playermode
	beq.s	?end

	tst.b	chaoscnt
	beq.s	?end
	cmpi.b	#7,chaoscnt+1
	bne.s	?end
	move.b	#word*24,r_no0(a0)
?end:
	rts
spclear_21:
	moveq	#17,d0
	btst	#3,systemtimer+3
	beq.s	?jump
	moveq	#21,d0
?jump:
	move.b	d0,patno(a0)
	bra.w	actionsub
spclear_24:
	move.b	#word*25,actwide+r_no0(a0)
	move.w	hposi(a0),d0
	cmp.w	hposi_mm(a0),d0
	bne.s	spclear_25

	move.b	#word*10,actwide+r_no0(a0)
	subq.w	#8,actwide+vposi(a0)
	move.b	#26,actwide+patno(a0)

	move.b	#word*26,r_no0(a0)
	subq.w	#8,vposi(a0)
	move.b	#27,patno(a0)

	lea	actwk2d,a1
	move.b	actno(a0),actno(a1)
	clr.w	hposi(a1)
	move.w	#$120,hposi_m(a1)
	move.w	#$0b4,vposi(a1)
	move.b	#word*10,r_no0(a1)
	move.b	#28,patno(a1)
	move.l	#spclearpat,patbase(a1)
	move.b	#$78,sprhsize(a1)
	move.b	#af_nomal,actflg(a1)
	bra.w	actionsub
spclear_25:
	moveq	#$20,d0
	move.w	hposi(a0),d1
	cmp.w	hposi_mm(a0),d1
	beq.s	?jump2
	bhi.s	?jump
	neg.w	d0
?jump:
	sub.w	d0,hposi(a0)
	cmpi.w	#$200,hposi(a0)
	bhi.s	?jump3
?jump2:
	bra.w	actionsub
?jump3:
	rts
spclear_26:
	move.w	hposi(a0),d0
	cmp.w	hposi_m(a0),d0
	bne.w	adj_posi

	move.w	#60*3,pattim(a0)
	move.b	#word*16,r_no0(a0)
	bra.w	actionsub

;------------------------------------------------------------------------------
spclear_tbl:	;hpos hposm vpos 
	dc.w	$0240,$0120,$0aa,word*01*$100+00	; SPECIAL STAGE
	dc.w	$0000,$0120,$098,word*02*$100+01	; SONIC GOT A
	dc.w	$0118,$0000,$0c4,word*03*$100+05	;  BLUE
	dc.w	$0130,$0000,$0d0,word*04*$100+06	;  PURPLE
	dc.w	$0130,$0000,$0e8,word*05*$100+07	;  RED
	dc.w	$0118,$0000,$0f4,word*06*$100+08	;  PINK
	dc.w	$0100,$0000,$0e8,word*07*$100+09	;  YELLOW
	dc.w	$0100,$0000,$0d0,word*08*$100+10	;  GREEN
	dc.w	$0118,$0000,$0dc,word*09*$100+11	;  GREY
	dc.w	$0330,$0120,$108,word*10*$100+12	; SCORE
	dc.w	$0340,$0120,$118,word*11*$100+13	; SONIC RINGS
	dc.w	$0350,$0120,$128,word*12*$100+14	; MILES RINGS
	dc.w	$0360,$0120,$138,word*13*$100+16	; GEMS BONUS

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------

;------------------------------------------------------------------------------
zonepat:
	dc.w	zonesp00-zonepat			; 00   EMERALD HILL
	dc.w	zonesp00-zonepat			; 01 *
	dc.w	zonesp00-zonepat			; 02 *
	dc.w	zonesp00-zonepat			; 03 *
	dc.w	zonesp01-zonepat			; 04   METROPOLIS
	dc.w	zonesp01-zonepat			; 05   METROPOLIS
	dc.w	zonesp0a-zonepat			; 06   WING FORTRESS
	dc.w	zonesp02-zonepat			; 07   HILL TOP
	dc.w	zonesp03-zonepat			; 08   HIDDEN PALACE
	dc.w	zonesp00-zonepat			; 09 *
	dc.w	zonesp04-zonepat			; 0a   OIL OCEAN
	dc.w	zonesp05-zonepat			; 0b   MYSTIC CAVE
	dc.w	zonesp06-zonepat			; 0c   CASINO NIGHT
	dc.w	zonesp07-zonepat			; 0d   CHEMICAL PLANT
	dc.w	zonesp0b-zonepat			; 0e   DEATH EGG
	dc.w	zonesp08-zonepat			; 0f   AQUATIC RUIN
	dc.w	zonesp09-zonepat			; 10   SKY CHASE
	dc.w	zonesp0c-zonepat			; 11   ZONE
	dc.w	zonesp0d-zonepat			; 12   1
	dc.w	zonesp0e-zonepat			; 13   2
	dc.w	zonesp0f-zonepat			; 14   3
	dc.w	zonesp10-zonepat			; 15   SONIC THE HEDGEHOG
	dc.w	zonesp11-zonepat			; 16   GIZA GIZA
zonesp00:
	dc.b	00,11
	spno	$00,$05,ham_zone_chr+$8000,$c3		; E
	spno	$00,$09,ham_zone_chr1+$8000,$d0		; M
	spno	$00,$05,ham_zone_chr+$8000,$e8		; E
	spno	$00,$05,ham_zone_chr1+$8006,$f8		; R
	spno	$00,$05,ham_zone_chr1+$800a,$08		; A
	spno	$00,$05,ham_zone_chr1+$800e,$18		; L
	spno	$00,$05,ham_zone_chr1+$8012,$28		; D
	spno	$00,$05,ham_zone_chr1+$8016,$48		; H
	spno	$00,$01,ham_zone_chr1+$801a,$58		; I
	spno	$00,$05,ham_zone_chr1+$800e,$60		; L
	spno	$00,$05,ham_zone_chr1+$800e,$70		; L
zonesp01:
	dc.b	00,10
	spno	$00,$09,ham_zone_chr1+$8000,$e0		; M
	spno	$00,$05,ham_zone_chr+$8000,$f8		; E
	spno	$00,$05,ham_zone_chr1+$8006,$08		; T
	spno	$00,$05,ham_zone_chr1+$800a,$18		; R
	spno	$00,$05,ham_zone_chr+$8008,$28		; O
	spno	$00,$05,ham_zone_chr1+$800e,$38		; P
	spno	$00,$05,ham_zone_chr+$8008,$48		; O
	spno	$00,$05,ham_zone_chr1+$8012,$58		; L
	spno	$00,$01,ham_zone_chr1+$8016,$68		; I
	spno	$00,$05,ham_zone_chr1+$8018,$70		; S
zonesp02:
	dc.b	00,7
	spno	$00,$05,ham_zone_chr1+$8000,$08		; H
	spno	$00,$01,ham_zone_chr1+$8004,$18		; I
	spno	$00,$05,ham_zone_chr1+$8006,$20		; L
	spno	$00,$05,ham_zone_chr1+$8006,$30		; L
	spno	$00,$05,ham_zone_chr1+$800a,$51		; T
	spno	$00,$05,ham_zone_chr+$8008,$60		; O
	spno	$00,$05,ham_zone_chr1+$800e,$70		; P
zonesp03:
	dc.b	00,12
	spno	$00,$05,ham_zone_chr1+$8000,$b8		; H
	spno	$00,$01,ham_zone_chr1+$8004,$c8		; I
	spno	$00,$05,ham_zone_chr1+$8006,$d0		; D
	spno	$00,$05,ham_zone_chr1+$8006,$e0		; D
	spno	$00,$05,ham_zone_chr+$8000,$f0		; E
	spno	$00,$05,ham_zone_chr+$8004,$00		; N
	spno	$00,$05,ham_zone_chr1+$800a,$20		; P
	spno	$00,$05,ham_zone_chr1+$800e,$30		; A
	spno	$00,$05,ham_zone_chr1+$8012,$40		; L
	spno	$00,$05,ham_zone_chr1+$800e,$50		; A
	spno	$00,$05,ham_zone_chr1+$8016,$60		; C
	spno	$00,$05,ham_zone_chr+$8000,$70		; E
zonesp04:
	dc.b	00,8
	spno	$00,$05,ham_zone_chr+$8008,$f8+3	; O
	spno	$00,$01,ham_zone_chr1+$8000,$08+3	; I
	spno	$00,$05,ham_zone_chr1+$8002,$10+3	; L
	spno	$00,$05,ham_zone_chr+$8008,$30+3	; O
	spno	$00,$05,ham_zone_chr1+$8006,$40+3	; C
	spno	$00,$05,ham_zone_chr+$8000,$50+3	; E
	spno	$00,$05,ham_zone_chr1+$800a,$60		; A
	spno	$00,$05,ham_zone_chr+$8004,$70		; N
zonesp05:
	dc.b	00,10
	spno	$00,$09,ham_zone_chr1+$8000,$d0		; M
	spno	$00,$05,ham_zone_chr1+$8006,$e8		; Y
	spno	$00,$05,ham_zone_chr1+$800a,$f8		; S
	spno	$00,$05,ham_zone_chr1+$800e,$08		; T
	spno	$00,$01,ham_zone_chr1+$8012,$18		; I
	spno	$00,$05,ham_zone_chr1+$8014,$20		; C
	spno	$00,$05,ham_zone_chr1+$8014,$41		; C
	spno	$00,$05,ham_zone_chr1+$8018,$50		; A
	spno	$00,$05,ham_zone_chr1+$801c,$60		; V
	spno	$00,$05,ham_zone_chr+$8000,$70		; E
zonesp06:
	dc.b	00,11
	spno	$00,$05,ham_zone_chr1+$8000,$d1		; C
	spno	$00,$05,ham_zone_chr1+$8004,$e0		; A
	spno	$00,$05,ham_zone_chr1+$8008,$f0		; S
	spno	$00,$01,ham_zone_chr1+$800c,$00		; I
	spno	$00,$05,ham_zone_chr+$8004,$08		; N
	spno	$00,$05,ham_zone_chr+$8008,$18		; O
	spno	$00,$05,ham_zone_chr+$8004,$38		; N
	spno	$00,$01,ham_zone_chr1+$800c,$48		; I
	spno	$00,$05,ham_zone_chr1+$800e,$50		; G
	spno	$00,$05,ham_zone_chr1+$8012,$60		; H
	spno	$00,$05,ham_zone_chr1+$8016,$70		; T
zonesp07:
	dc.b	00,13
	spno	$00,$05,ham_zone_chr1+$8000,$a0+4	; C
	spno	$00,$05,ham_zone_chr1+$8004,$b0+4	; H
	spno	$00,$05,ham_zone_chr+$8000,$c0+4	; E
	spno	$00,$09,ham_zone_chr1+$8008,$d0+1	; M
	spno	$00,$01,ham_zone_chr1+$800e,$e8+1	; I
	spno	$00,$05,ham_zone_chr1+$8000,$f0+1	; C
	spno	$00,$05,ham_zone_chr1+$8010,$00		; A
	spno	$00,$05,ham_zone_chr1+$8014,$10		; L
	spno	$00,$05,ham_zone_chr1+$8018,$31		; P
	spno	$00,$05,ham_zone_chr1+$8014,$41		; L
	spno	$00,$05,ham_zone_chr1+$8010,$50		; A
	spno	$00,$05,ham_zone_chr+$8004,$60		; N
	spno	$00,$05,ham_zone_chr1+$801c,$70		; T
zonesp08:
	dc.b	00,11
	spno	$00,$05,ham_zone_chr1+$8000,$d2		; A
	spno	$00,$05,ham_zone_chr1+$8004,$e2		; Q
	spno	$00,$05,ham_zone_chr1+$8008,$f2		; U
	spno	$00,$05,ham_zone_chr1+$8000,$00		; A
	spno	$00,$05,ham_zone_chr1+$800c,$10		; T
	spno	$00,$01,ham_zone_chr1+$8010,$20		; I
	spno	$00,$05,ham_zone_chr1+$8012,$28		; C
	spno	$00,$05,ham_zone_chr1+$8016,$48		; R
	spno	$00,$05,ham_zone_chr1+$8008,$58		; U
	spno	$00,$01,ham_zone_chr1+$8010,$68		; I
	spno	$00,$05,ham_zone_chr+$8004,$70		; N
zonesp09:
	dc.b	00,8
	spno	$00,$05,ham_zone_chr1+$8000,$f0		; S
	spno	$00,$05,ham_zone_chr1+$8004,$00		; K
	spno	$00,$05,ham_zone_chr1+$8008,$10		; Y
	spno	$00,$05,ham_zone_chr1+$800c,$30		; C
	spno	$00,$05,ham_zone_chr1+$8010,$40		; H
	spno	$00,$05,ham_zone_chr1+$8014,$50		; A
	spno	$00,$05,ham_zone_chr1+$8000,$60		; S
	spno	$00,$05,ham_zone_chr+$8000,$70		; E
zonesp0a:
	dc.b	00,12
	spno	$00,$09,ham_zone_chr1+$8000,$b0+1	; W
	spno	$00,$01,ham_zone_chr1+$8006,$c8		; I
	spno	$00,$05,ham_zone_chr+$8004,$d0		; N
	spno	$00,$05,ham_zone_chr1+$8008,$e0		; G
	spno	$00,$05,ham_zone_chr1+$800c,$00+1	; F
	spno	$00,$05,ham_zone_chr+$8008,$10		; O
	spno	$00,$05,ham_zone_chr1+$8010,$20		; R
	spno	$00,$05,ham_zone_chr1+$8014,$30		; T
	spno	$00,$05,ham_zone_chr1+$8010,$40		; R
	spno	$00,$05,ham_zone_chr+$8000,$50		; E
	spno	$00,$05,ham_zone_chr1+$8018,$60-1	; S
	spno	$00,$05,ham_zone_chr1+$8018,$70-1	; S
zonesp0b:
	dc.b	00,8
	spno	$00,$05,ham_zone_chr1+$8000,$f2		; D
	spno	$00,$05,ham_zone_chr+$8000,$02		; E
	spno	$00,$05,ham_zone_chr1+$8004,$10		; A
	spno	$00,$05,ham_zone_chr1+$8008,$20		; T
	spno	$00,$05,ham_zone_chr1+$800c,$30		; H
	spno	$00,$05,ham_zone_chr+$8000,$51		; E
	spno	$00,$05,ham_zone_chr1+$8010,$60		; G
	spno	$00,$05,ham_zone_chr1+$8010,$70		; G
zonesp0c:
	dc.b	00,4
	spno	$00,$05,ham_zone_chr+$800c,$01		; Z
	spno	$00,$05,ham_zone_chr+$8008,$10		; O
	spno	$00,$05,ham_zone_chr+$8004,$20		; N
	spno	$00,$05,ham_zone_chr+$8000,$30		; E
zonesp0d:
	dc.b	00,1
	spno	$00,$07,ham_zone_chr+$a010,$00		; 1
zonesp0e:
	dc.b	00,1
	spno	$00,$0b,ham_zone_chr+$a018,$00		; 2
zonesp0f:
	dc.b	00,1
	spno	$00,$0b,ham_zone_chr+$a024,$00		; 3
zonesp10:
	dc.b	00,5
	spno	$00,$0d,ham_zone_chr+$8030,$b8		; SONIC THE HEDGEHOG
	spno	$00,$0d,ham_zone_chr+$8038,$d8
	spno	$00,$0d,ham_zone_chr+$8040,$f8
	spno	$00,$0d,ham_zone_chr+$8048,$18
	spno	$00,$05,ham_zone_chr+$8050,$38
zonesp11:
	dc.b	00,7
	spno	$90,$03,ham_zone_chr+$8054,$00		; GIZA GIZA
	spno	$b0,$03,ham_zone_chr+$8054,$00
	spno	$d0,$03,ham_zone_chr+$8054,$00
	spno	$f0,$03,ham_zone_chr+$8054,$00
	spno	$10,$03,ham_zone_chr+$8054,$00
	spno	$30,$03,ham_zone_chr+$8054,$00
	spno	$50,$03,ham_zone_chr+$8054,$00

;------------------------------------------------------------------------------
gameoverpat:
	dc.w	gameoversp0-gameoverpat
	dc.w	gameoversp1-gameoverpat
	dc.w	gameoversp2-gameoverpat
	dc.w	gameoversp3-gameoverpat
gameoversp0:
; GAME             Ｈサイズ 064 Ｖサイズ 016
	dc.b	00,$02

	spno	$f8,$0d,$0000,$b8
	spno	$f8,$0d,$0008,$d8

gameoversp1:
; OVER             Ｈサイズ 064 Ｖサイズ 016
	dc.b	00,$02

	spno	$f8,$0d,$0014,$08
	spno	$f8,$0d,$000c,$28

gameoversp2:
; TIME             Ｈサイズ 056 Ｖサイズ 016
	dc.b	00,$02

	spno	$f8,$09,$001c,$c0+4
	spno	$f8,$0d,$0008,$d8+4

gameoversp3:
; OVER             Ｈサイズ 064 Ｖサイズ 016
	dc.b	00,$02

	spno	$f8,$0d,$0014,$08+4
	spno	$f8,$0d,$000c,$28+4
;;;	even
;------------------------------------------------------------------------------
stclearpat:
	dc.w	stclearsp00-stclearpat			;  0 SONIC
	dc.w	stclearsp01-stclearpat			;  1 MILES
	dc.w	stclearsp02-stclearpat			;  2 TAILS
	dc.w	stclearsp1-stclearpat			;  3 THROUGH
	dc.w	stclearsp2-stclearpat			;  4 ACT.
	dc.w	zonesp0c-stclearpat			;  5 ZONE
	dc.w	zonesp0d-stclearpat			;  6 1
	dc.w	zonesp0e-stclearpat			;  7 2
	dc.w	zonesp0f-stclearpat			;  8 3
	dc.w	stclearsp3-stclearpat			;  9 TOTAL
	dc.w	stclearsp4-stclearpat			; 10 TIME
	dc.w	stclearsp5-stclearpat			; 11 RING
	dc.w	stclearsp8-stclearpat			; 12 SONIC 0
	dc.w	stclearsp9-stclearpat			; 13 SONIC 1
	dc.w	stclearspa-stclearpat			; 14 PERFECT
stclearsp00:
	dc.b	00,8
	spno	$00,$05,ham_zone_chr0+$8020,$c0		; S
	spno	$00,$05,ham_zone_chr+$8008,$d0		; O
	spno	$00,$05,ham_zone_chr+$8004,$e0		; N
	spno	$00,$01,ham_zone_chr0+$8010,$f0		; I
	spno	$00,$05,ham_zone_chr0+$8004,$f8		; C
	spno	$00,$05,ham_zone_chr0+$8008,$10		; G
	spno	$00,$05,ham_zone_chr+$8008,$20		; O
	spno	$00,$05,ham_zone_chr0+$8024,$30-1	; T
stclearsp01:
	dc.b	00,8
	spno	$00,$09,ham_zone_chr0+$8016,$b8+4	; M
	spno	$00,$01,ham_zone_chr0+$8010,$d0+4	; I
	spno	$00,$05,ham_zone_chr0+$8012,$d8+4	; L
	spno	$00,$05,ham_zone_chr+$8000,$e8+4	; E
	spno	$00,$05,ham_zone_chr0+$8020,$f8+4	; S
	spno	$00,$05,ham_zone_chr0+$8008,$10+4	; G
	spno	$00,$05,ham_zone_chr+$8008,$20+4	; O
	spno	$00,$05,ham_zone_chr0+$8024,$30-1+4	; T
stclearsp02:
	dc.b	00,8
	spno	$00,$05,ham_zone_chr0+$8024,$c3		; T
	spno	$00,$05,ham_zone_chr0+$8000,$d0		; A
	spno	$00,$01,ham_zone_chr0+$8010,$e0		; I
	spno	$00,$05,ham_zone_chr0+$8012,$e8		; L
	spno	$00,$05,ham_zone_chr0+$8020,$f8		; S
	spno	$00,$05,ham_zone_chr0+$8008,$10		; G
	spno	$00,$05,ham_zone_chr+$8008,$20		; O
	spno	$00,$05,ham_zone_chr0+$8024,$30-1	; T
stclearsp1:
	dc.b	00,7
	spno	$00,$05,ham_zone_chr0+$8024,$c8		; T
	spno	$00,$05,ham_zone_chr0+$800c,$d8		; H
	spno	$00,$05,ham_zone_chr0+$801c,$e8		; R
	spno	$00,$05,ham_zone_chr+$8008,$f8		; O
	spno	$00,$05,ham_zone_chr0+$8028,$08		; U
	spno	$00,$05,ham_zone_chr0+$8008,$18		; G
	spno	$00,$05,ham_zone_chr0+$800c,$28		; H
stclearsp2:
	dc.b	00,3
	spno	$00,$05,ham_zone_chr0+$8000,$00		; A
	spno	$00,$05,ham_zone_chr0+$8004,$10		; C
	spno	$00,$05,ham_zone_chr0+$8024,$20-1	; T
stclearsp3:
	dc.b	00,5
	spno	$00,$09,ham_zone_chr0+$a036,$b8		; TOT
	spno	$00,$05,ham_zone_chr0+$a03c,$d0		; AL
	spno	$00,$05,ham_zone_chr0+$8040,$d4
	spno	$00,$0d,$8520,$38			; 0000
	spno	$00,$01,$86f0,$58			;    0
stclearsp4:
	dc.b	00,6
	spno	$00,$0d,$a6da,$a4			; TIME
	spno	$00,$0d,ham_zone_chr0+$a02e,$cc		; BONU
	spno	$00,$01,$a6ca,$ec			; S
	spno	$00,$05,ham_zone_chr0+$8040,$e8
	spno	$00,$0d,$8528,$38			; 0000
	spno	$00,$01,$86f0,$58			;    0
stclearsp5:
	dc.b	00,6
	spno	$00,$0d,$a6d2,$a4			; RING
	spno	$00,$0d,ham_zone_chr0+$a02e,$cc		; BONU
	spno	$00,$01,$a6ca,$ec			; S
	spno	$00,$05,ham_zone_chr0+$8040,$e8
	spno	$00,$0d,$8530,$38			; 0000
	spno	$00,$01,$86f0,$58			;    0
stclearsp8:
	dc.b	00,1
	spno	$00,$06,$85f4,$00			; sd sonic 0
stclearsp9:
	dc.b	00,1
	spno	$00,$06,$85fa,$00			; sd sonic 1
stclearspa:
	dc.b	00,7
	spno	$00,$0d,$a540,$8c+$c			; PERF
	spno	$00,$09,$a548,$ac+$c			; ECT
	spno	$00,$0d,ham_zone_chr0+$a02e,$cc+$c	; BONU
	spno	$00,$01,$a6ca,$ec+$c			; S
	spno	$00,$05,ham_zone_chr0+$8040,$e8+$c
	spno	$00,$0d,$8538,$38			; 0000
	spno	$00,$01,$86f0,$58			;    0

;------------------------------------------------------------------------------
spclearpat:
	dc.w	spclearsp00-spclearpat			;  0 SPECIAL STAGE
	dc.w	spclearsp01-spclearpat			;  1 SONIC GOT A
	dc.w	spclearsp02-spclearpat			;  2 MILES
	dc.w	spclearsp03-spclearpat			;  3 TAILS
	dc.w	spclearsp04-spclearpat			;  4 CHAOS EMERALD
	dc.w	spclearsp05-spclearpat			;  5  BLUE
	dc.w	spclearsp06-spclearpat			;  6  PURPLE
	dc.w	spclearsp07-spclearpat			;  7  RED
	dc.w	spclearsp08-spclearpat			;  8  PINK
	dc.w	spclearsp09-spclearpat			;  9  YELLOW
	dc.w	spclearsp10-spclearpat			; 10  GREEN
	dc.w	spclearsp11-spclearpat			; 11  GREY
	dc.w	spclearsp12-spclearpat			; 12 SCORE
	dc.w	spclearsp13-spclearpat			; 13 SONIC RINGS
	dc.w	spclearsp14-spclearpat			; 14 MILES RINGS
	dc.w	spclearsp15-spclearpat			; 15 TAILS RINGS
	dc.w	spclearsp16-spclearpat			; 16 GEMS BONUS
	dc.w	spclearsp17-spclearpat			; 17 PERFECT
	dc.w	spclearsp130-spclearpat			; 18 SONIC RINGS
	dc.w	spclearsp140-spclearpat			; 19 MILES RINGS
	dc.w	spclearsp150-spclearpat			; 20 TAILS RINGS
	dc.w	spclearsp21-spclearpat			; 21 PERFECT
	dc.w	spclearsp22-spclearpat			; 22 SONIC HAS ALL THE
	dc.w	spclearsp220-spclearpat			; 23 MILES
	dc.w	spclearsp221-spclearpat			; 24 TAILS
	dc.w	spclearsp23-spclearpat			; 25 CHAOS EMERALDS
	dc.w	spclearsp24-spclearpat			; 26 NOW SONIC CAN
	dc.w	spclearsp25-spclearpat			; 27 CHANGE INTO 
	dc.w	spclearsp26-spclearpat			; 28 SUPER SONIC
spclearsp00:
	dc.b	00,12
	spno	$00,$05,$802a,$a0			; S
	spno	$00,$05,$8022,$b0			; P
	spno	$00,$05,ham_zone_chr+$8000,$c0		; E
	spno	$00,$05,$8006,$d0			; C
	spno	$00,$01,$8016,$e0			; I
	spno	$00,$05,$8002,$e8			; A
	spno	$00,$05,$8018,$f8			; L
	spno	$00,$05,$802a,$10			; S
	spno	$00,$05,$802e,$20			; T
	spno	$00,$05,$8002,$2d-1			; A
	spno	$00,$05,$800e,$3d-1			; G
	spno	$00,$05,ham_zone_chr+$8000,$4d-1	; E
spclearsp01:
	dc.b	00,9
	spno	$00,$05,$802a,$b8			; S
	spno	$00,$05,ham_zone_chr+$8008,$c8		; O
	spno	$00,$05,ham_zone_chr+$8004,$d8		; N
	spno	$00,$01,$8016,$e8			; I
	spno	$00,$05,$8006,$f0			; C
	spno	$00,$05,$800e,$08			; G
	spno	$00,$05,ham_zone_chr+$8008,$18		; O
	spno	$00,$05,$802e,$28			; T
	spno	$00,$05,$8002,$40			; A
spclearsp02:
	dc.b	00,9
	spno	$00,$09,$801c,$b0+4			; M
	spno	$00,$01,$8016,$c8+4			; I
	spno	$00,$05,$8018,$d0+4			; L
	spno	$00,$05,ham_zone_chr+$8000,$e0+4	; E
	spno	$00,$05,$802a,$f0+4			; S
	spno	$00,$05,$800e,$08+4			; G
	spno	$00,$05,ham_zone_chr+$8008,$18+4	; O
	spno	$00,$05,$802e,$28+4			; T
	spno	$00,$05,$8002,$40+4			; A
spclearsp03:
	dc.b	00,9
	spno	$00,$05,$802e,$b8+3			; T
	spno	$00,$05,$8002,$c8			; A
	spno	$00,$01,$8016,$d8			; I
	spno	$00,$05,$8018,$e0			; L
	spno	$00,$05,$802a,$f0			; S
	spno	$00,$05,$800e,$08			; G
	spno	$00,$05,ham_zone_chr+$8008,$18		; O
	spno	$00,$05,$802e,$28			; T
	spno	$00,$05,$8002,$40			; A
spclearsp04:
	dc.b	00,12
	spno	$00,$05,$8006,$98			; C
	spno	$00,$05,$8012,$a8			; H
	spno	$00,$05,$8002,$b8			; A
	spno	$00,$05,ham_zone_chr+$8008,$c8		; O
	spno	$00,$05,$802a,$d8			; S
	spno	$00,$05,ham_zone_chr+$8000,$f0+3	; E
	spno	$00,$09,$801c,$00			; M
	spno	$00,$05,ham_zone_chr+$8000,$18		; E
	spno	$00,$05,$8026,$28			; R
	spno	$00,$05,$8002,$38			; A
	spno	$00,$05,$8018,$48			; L
	spno	$00,$05,$800a,$58			; D
spclearsp05:
	dc.b	00,1
	spno	$00,$05,ham_zone_chr+$c024,$00		; blue
spclearsp06:
	dc.b	00,1
	spno	$00,$05,ham_zone_chr+$e024,$00		; purple
spclearsp07:
	dc.b	00,1
	spno	$00,$05,ham_zone_chr+$c02c,$00		; red
spclearsp08:
	dc.b	00,1
	spno	$00,$05,ham_zone_chr+$e02c,$00		; pink
spclearsp09:
	dc.b	00,1
	spno	$00,$05,ham_zone_chr+$e028,$00		; yellow
spclearsp10:
	dc.b	00,1
	spno	$00,$05,ham_zone_chr+$c028,$00		; green
spclearsp11:
	dc.b	00,1
	spno	$00,$05,ham_zone_chr+$a028,$00		; grey
spclearsp12:
	dc.b	00,5
	spno	$00,$0d,$a6ca,$a0			; SCOR
	spno	$00,$01,$a6e0,$c0			; E
	spno	$00,$05,ham_zone_chr+$8020,$bc
	spno	$00,$09,$86e4,$28			;  000
	spno	$00,$0d,$86ea,$40			; 0000
spclearsp13:
	dc.b	00,6
	spno	$00,$01,$a6ca,$a0			; S
	spno	$00,$0d,ham_zone_chr+$a030,$a8		; ONIC
	spno	$00,$0d,$a6d2,$d0			; RING
	spno	$00,$01,$a6ca,$f0			; S
	spno	$00,$05,ham_zone_chr+$8020,$ec
	spno	$00,$0d,$8528,$40			; 0000
spclearsp130:
	dc.b	00,6
	spno	$00,$01,$a6ca,$a0			; S
	spno	$00,$0d,ham_zone_chr+$a030,$a8		; ONIC
	spno	$00,$0d,$a6d2,$d0			; RING
	spno	$00,$01,$a6ca,$f0			; S
	spno	$00,$05,ham_zone_chr+$8020,$ec
	spno	$00,$01,$86f0,$58			;    0
spclearsp14:
	dc.b	00,6
	spno	$00,$0d,ham_zone_chr+$a038,$a0		; MILE
	spno	$00,$01,$a6ca,$c0			; S
	spno	$00,$0d,$a6d2,$d0			; RING
	spno	$00,$01,$a6ca,$f0			; S
	spno	$00,$05,ham_zone_chr+$8020,$ec
	spno	$00,$0d,$8530,$40			; 0000
spclearsp15:
	dc.b	00,6
	spno	$00,$09,ham_zone_chr+$a04e,$a0		; TAI
	spno	$00,$05,ham_zone_chr+$a054,$b8		; LS
	spno	$00,$0d,$a6d2,$d0			; RING
	spno	$00,$01,$a6ca,$f0			; S
	spno	$00,$05,ham_zone_chr+$8020,$ec
	spno	$00,$0d,$8530,$40			; 0000
spclearsp140:
	dc.b	00,6
	spno	$00,$0d,ham_zone_chr+$a038,$a0		; MILE
	spno	$00,$01,$a6ca,$c0			; S
	spno	$00,$0d,$a6d2,$d0			; RING
	spno	$00,$01,$a6ca,$f0			; S
	spno	$00,$05,ham_zone_chr+$8020,$ec
	spno	$00,$01,$86f0,$58			;    0
spclearsp150:
	dc.b	00,6
	spno	$00,$09,ham_zone_chr+$a04e,$a0		; TAI
	spno	$00,$05,ham_zone_chr+$a054,$b8		; LS
	spno	$00,$0d,$a6d2,$d0			; RING
	spno	$00,$01,$a6ca,$f0			; S
	spno	$00,$05,ham_zone_chr+$8020,$ec
	spno	$00,$01,$86f0,$58			;    0
spclearsp16:
	dc.b	00,6
	spno	$00,$0d,ham_zone_chr+$a018,$a0		; GEMS
	spno	$00,$0d,ham_zone_chr+$a010,$d0		; BONU
	spno	$00,$01,$a6ca,$f0			; S
	spno	$00,$05,ham_zone_chr+$8020,$ec
	spno	$00,$0d,$8520,$38			; 0000
	spno	$00,$01,$86f0,$58			;    0
spclearsp17:
	dc.b	00,7
	spno	$00,$0d,ham_zone_chr+$a040,$90		; PERF
	spno	$00,$09,ham_zone_chr+$a048,$b0		; ECT
	spno	$00,$0d,ham_zone_chr+$a010,$d0		; BONU
	spno	$00,$01,$a6ca,$f0			; S
	spno	$00,$05,ham_zone_chr+$8020,$ec
	spno	$00,$0d,$8528,$38			; 0000
	spno	$00,$01,$86f0,$58			;    0
spclearsp21:
	dc.b	00,2
	spno	$00,$0d,$8528,$38			; 0000
	spno	$00,$01,$86f0,$58			;    0
spclearsp22:
	dc.b	00,14
	spno	$00,$05,$802a,$88			; S
	spno	$00,$05,ham_zone_chr+$8008,$98		; O
	spno	$00,$05,ham_zone_chr+$8004,$a8		; N
	spno	$00,$01,$8016,$b8			; I
	spno	$00,$05,$8006,$c0			; C
	spno	$00,$05,$8012,$d8			; H
	spno	$00,$05,$8002,$e8			; A
	spno	$00,$05,$802a,$f8			; S
	spno	$00,$05,$8002,$10			; A
	spno	$00,$05,$8018,$20			; L
	spno	$00,$05,$8018,$30			; L
	spno	$00,$05,$802e,$48			; T
	spno	$00,$05,$8012,$58			; H
	spno	$00,$05,ham_zone_chr+$8000,$68		; E
spclearsp220:
	dc.b	00,14
	spno	$00,$09,$801c,$80+4			; M
	spno	$00,$01,$8016,$98+4			; I
	spno	$00,$05,$8018,$a0+4			; L
	spno	$00,$05,ham_zone_chr+$8000,$b0+4	; E
	spno	$00,$05,$802a,$c0+4			; S
	spno	$00,$05,$8012,$d8+4			; H
	spno	$00,$05,$8002,$e8+4			; A
	spno	$00,$05,$802a,$f8+4			; S
	spno	$00,$05,$8002,$10+4			; A
	spno	$00,$05,$8018,$20+4			; L
	spno	$00,$05,$8018,$30+4			; L
	spno	$00,$05,$802e,$48+4			; T
	spno	$00,$05,$8012,$58+4			; H
	spno	$00,$05,ham_zone_chr+$8000,$68+4	; E
spclearsp221:
	dc.b	00,14
	spno	$00,$05,$802e,$88+3			; T
	spno	$00,$05,$8002,$98			; A
	spno	$00,$01,$8016,$a8			; I
	spno	$00,$05,$8018,$b0			; L
	spno	$00,$05,$802a,$c0			; S
	spno	$00,$05,$8012,$d8			; H
	spno	$00,$05,$8002,$e8			; A
	spno	$00,$05,$802a,$f8			; S
	spno	$00,$05,$8002,$10			; A
	spno	$00,$05,$8018,$20			; L
	spno	$00,$05,$8018,$30			; L
	spno	$00,$05,$802e,$48			; T
	spno	$00,$05,$8012,$58			; H
	spno	$00,$05,ham_zone_chr+$8000,$68		; E
spclearsp23:
	dc.b	00,13
	spno	$00,$05,$8006,$90			; C
	spno	$00,$05,$8012,$a0			; H
	spno	$00,$05,$8002,$b0			; A
	spno	$00,$05,ham_zone_chr+$8008,$c0		; O
	spno	$00,$05,$802a,$d0			; S
	spno	$00,$05,ham_zone_chr+$8000,$e8+3	; E
	spno	$00,$09,$801c,$f8			; M
	spno	$00,$05,ham_zone_chr+$8000,$10		; E
	spno	$00,$05,$8026,$20			; R
	spno	$00,$05,$8002,$30			; A
	spno	$00,$05,$8018,$40			; L
	spno	$00,$05,$800a,$50			; D
	spno	$00,$05,$802a,$60			; S
spclearsp24:
	dc.b	00,11
	spno	$00,$05,ham_zone_chr+$8004,$a0		; N
	spno	$00,$05,ham_zone_chr+$8008,$b0		; O
	spno	$00,$09,$8036,$c0			; W
	spno	$00,$05,$802a,$e0			; S
	spno	$00,$05,ham_zone_chr+$8008,$f0		; O
	spno	$00,$05,ham_zone_chr+$8004,$00		; N
	spno	$00,$01,$8016,$10			; I
	spno	$00,$05,$8006,$18			; C
	spno	$00,$05,$8006,$30			; C
	spno	$00,$05,$8002,$40			; A
	spno	$00,$05,ham_zone_chr+$8004,$50		; N
spclearsp25:
	dc.b	00,10
	spno	$00,$05,$8006,$b0			; C
	spno	$00,$05,$8012,$c0			; H
	spno	$00,$05,$8002,$d0			; A
	spno	$00,$05,ham_zone_chr+$8004,$e0		; N
	spno	$00,$05,$800e,$f0			; G
	spno	$00,$05,ham_zone_chr+$8000,$00		; E
	spno	$00,$01,$8016,$18			; I
	spno	$00,$05,ham_zone_chr+$8004,$20		; N
	spno	$00,$05,$802e,$30			; T
	spno	$00,$05,ham_zone_chr+$8008,$40		; O
spclearsp26
	dc.b	00,10
	spno	$00,$05,$802a,$b0			; S
	spno	$00,$05,$8032,$c0			; U
	spno	$00,$05,$8022,$d0			; P
	spno	$00,$05,ham_zone_chr+$8000,$e0		; E
	spno	$00,$05,$8026,$f0			; R
	spno	$00,$05,$802a,$08			; S
	spno	$00,$05,ham_zone_chr+$8008,$18		; O
	spno	$00,$05,ham_zone_chr+$8004,$28		; N
	spno	$00,$01,$8016,$38			; I
	spno	$00,$05,$8006,$40			; C

;------------------------------------------------------------------------------
	xdef	ham_disp_zone
	xdef	ham_set_zone_cg
	xdef	ham_ram_cg

	xref	ham_cg_zone_figure,ham_cg_zone_ascii

	include	ham_equ.lib
	include	ham_prog0.lib
;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end
