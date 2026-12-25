	list off
	include	equ.lib
	include macro.lib
	list on

	.XREF	frameout,patchg,speedset2,random,bossbomb
	.XREF	actionsub,atariridesub,actwkchk2,actwkchk,soundset

	.PUBLIC	piston,pistonpat,lamp,lamppat,lamp_fire
	.PUBLIC	onibi,onibipat,onibichg


move_speed	equ	 $00008000	;slide speed.
move_speed2	equ	 $00030000	;slide speed.
move_speed3	equ	 $00020000	;slide speed.
slow_speed	equ	 $00010000	;slide speed.
offset_max	equ	$00a0		;maximum of offset.
start_scroll	equ	$24e0		;action start switch.
erase_scroll	equ	$259c		;action stop switch.

;BOSS7 assign
b7flag0		equ	$30		;2:”Ä—pƒtƒ‰ƒO‚P(Žå‚ÉOUT)
b7flag1		equ	$32		;2:”Ä—pƒtƒ‰ƒO‚Q(Žå‚É IN)
subr		equ	$34		;1:r_no1‚Ì‘ã‚í‚èB
bywork		equ	$35		;4:”Ä—pƒ[ƒN
lampadr		equ	$36		;2:ƒ‰ƒ“ƒv‚ÌƒAƒhƒŒƒXB‰ºˆÊ
pisadr0		equ	$38		;2:ƒsƒXƒgƒ“‚ÌƒAƒhƒŒƒXB‰ºˆÊ
pisadr1		equ	$3a		;2:
pisadr2		equ	$3c		;2:
pisadr3		equ	$3e		;2:

;Piston & Lamp Status.
boss_ride	equ	$30		;2:ƒ{ƒX‚ªæ‚Á‚Ä‚¢‚é‚©‚Ç‚¤‚©B
xposi_m		equ	$30		;4:
yposi_m		equ	$38		;4:
actwkadr	equ	$34		;4:
y_offset	equ	$3c		;4:ƒsƒXƒgƒ“—pˆÚ“®—ÊB

index		equ	$30		;2:ƒ‰ƒ“ƒvê—p
childcnt	equ	$32		;2:‹S‰Î‚Ì”B
childcnt2	equ	$38		;2:‹S‰Î‚Ì”BƒoƒbƒNƒAƒbƒv


;------------------------------------------------------------------------------
;	†®†¢†¢†¢†¢†²
;	†¤‚d‚w‚h‚s†¤
;	†¶†¢†¢†¢†¢†º
	erase_status:
		jmp	frameout
;------------------------------------------------------------------------------
;	†®†¢†¢†¢†¢†¢†¢†¢†¢†²
;	†¤‚d‚m‚s‚q‚`‚m‚b‚d†¤
;	†¶†¢†¢†¢†¢†¢†¢†¢†¢†º
;	ƒsƒXƒgƒ“‚ÌƒAƒNƒVƒ‡ƒ“B
;

piston:
		moveq	#00,d0		
		move.b	r_no0(a0),d0	
		move.w	?jt(pc,d0.w),d0	
		jmp	?jt(pc,d0.w)	
	?jt:
		dc.w	piston_init-?jt		;0: make pistons.
		dc.w	piston_sleep-?jt	;1: 
		dc.w	piston_active-?jt	;2: 


;----------------------------------------------
;
;	ƒsƒXƒgƒ“‚ÌƒCƒjƒVƒAƒ‹B
;

	init_table:	;xposi yposi	Šî–{ˆÊ’uB
		dc.w	$24d0,$05c0+$60	;¶‰º
		dc.w	$2550,$05c0+$60	;‰E‰º
		dc.w	$2490,$0520-$60	;¶ã
		dc.w	$2510,$0520-$60	;‰Eã
	piston_init:
		lea	init_table(pc),a1	;ƒf[ƒ^ƒe[ƒuƒ‹
		moveq	#00,d0
		move.b	userflag(a0),d0		;0 2 4 6
		add.w	d0,d0			;0,4,8,12
		adda.w	d0,a1
		move.b	#af_scra,actflg(a0)	;actflg
		bset.b	#af_screen,actflg(a0)	;actflg
		bset.b	#af_sprvsize,actflg(a0)	;actflg
		move.w	#$0300,sproffset(a0)	;sproffset. palet + CG#
		move.l	#pistonpat,patbase(a0)	;patbase

		move.w	(a1)+,xposi(a0)		;xposi
;		move.w	(a1)+,xposi_m(a0)	;xposi_m
		move.w	(a1),yposi(a0)		;yposi
		move.w	(a1)+,yposi_m(a0)	;yposi_m

		move.b	#$40/2,sprvs(a0)	;sprvs
		move.b	#$c0/2,sprhs(a0)	;sprhs
		move.b	#$40/2,sprhsize(a0)	;sprhsize
		move.b	#$c0/2,sprvsize(a0)	;sprvsize
		move.b	#03,sprpri(a0)		;sprpri
		addq.b	#word,r_no0(a0)		;ƒ‚[ƒh‚ði‚ß‚éB

;---------------------------------------
;
;	ƒAƒNƒVƒ‡ƒ“‚ð‘Ò‚ÂB
;
	piston_sleep:
		cmpi.b	#word*1,userflag(a0)
		ble.s	?pass
		bset.b	#af_udrev,actflg(a0)
	?pass:
		clr.l	y_offset(a0)		;ˆÚ“®–³‚µB
		tst.b	userflag+1(a0)		;ƒ{ƒX‚©‚ç‚Ìƒtƒ‰ƒO‚ðŒ©‚éB
		beq.s	piston_common
	?next_mode:
		addq.b	#word,r_no0(a0)		;ƒ‚[ƒh‚ði‚ß‚éB
;		bra.s	?piston_common
;---------------------------------------
;
;	ƒsƒXƒgƒ“‚Ì‹¤’Ê•”•ªB
;	‡@ ˆÚ“®
;	‡A ƒ{ƒX‚ÌˆÚ“®
;	‡B ƒRƒŠƒWƒ‡ƒ“
;	‡C •\Ž¦–‡”Ý’è

	piston_common:
		move.l	y_offset(a0),d0	;V‚µ‚¢cˆÊ’u‚ð
		move.l	yposi_m(a0),d1	;ŒvŽZ‚·‚éB
		add.l	d0,d1		;
		swap	d1		;
		move.w	d1,yposi(a0)	;

		cmpi.b	#word*2,r_no0(a0)	;ã‰º‚É“®‚¢‚Ä‚¢‚é‚Ì‚©H
		bne.s	?no_ope			;“®‚¢‚Ä‚¢‚È‚¢B

		tst.w	boss_ride(a0)	;
		bpl.s	?no_ope		;‚¦‚Á‚®‚Ü‚ñ‚Íæ‚Á‚Ä‚¢‚È‚¢B

		moveq	#-10,d0		;°‘¤‚ÌƒsƒXƒgƒ“
		cmpi.b	#word*1,userflag(a0)
		ble.s	?pass0
		moveq	#14,d0		;“Vˆä‘¤‚ÌƒsƒXƒgƒ“
	?pass0:
		add.w	d0,d1
		movea.l	actwkadr(a0),a1
		move.w	d1,yposi(a1)	;ƒ{ƒX‚ÌˆÊ’u‚ð‘€ì‚·‚éB
		move.w	xposi(a0),xposi(a1)

	?no_ope:
		move.w	#($40+22)/2,d1	;ƒRƒŠƒWƒ‡ƒ“‚ð‚Æ‚éB
		move.w	#$c0/2,d2	;
		move.w	#$c2/2,d3	;
		move.w	xposi(a0),d4	;
		jsr	atariridesub	;
	;?patno_make:
		moveq	#00,d0		;ƒpƒ^[ƒ“ƒiƒ“ƒo[B
		move.w	y_offset(a0),d1	;
		bpl.s	?roof
	;?floor:
		neg.w	d1
		subi.w	#08,d1		;
		bcs.s	?pass1		;‚Ü‚¾‘åä•vB
		addq.b	#01,d0
		asr.w	#04,d1
		add.w	d1,d0
		bra.s	?pass1
		
	?roof:
		subi.w	#40-1,d1		;
		bcs.s	?pass1		;‚Ü‚¾‘åä•vB
		addq.b	#01,d0
		asr.w	#04,d1
		add.w	d1,d0
	?pass1:
		move.b	d0,patno(a0)	;‚±‚±‚ÅƒZƒbƒgB

		move.w	xposi+actwk00,d0
		sub.w	xposi(a0),d0
		bmi.s	?exit
		subi.w	#8*40,d0
		bmi.s	?exit
		tst.b	actflg(a0)
		bpl.w	erase_status
	?exit:
		jmp	actionsub

;---------------------------------------
;
;	ƒsƒXƒgƒ“‚ÌˆÚ“®B
;
	piston_active:
		moveq	#00,d0		;ˆÚ“®—Ê‚ð‹‚ß‚éB
		move.b	userflag(a0),d0	;
		move.w	?jt(pc,d0.w),d0	;
		jsr	?jt(pc,d0.w)	;
		bra.w	piston_common	;
	?jt:
		dc.w	piston_floor-?jt	;word * 00
		dc.w	piston_floor-?jt	;word * 01
		dc.w	piston_roof-?jt		;word * 02
		dc.w	piston_roof-?jt		;word * 03

;---------------------------------------
;
;	°‚ÌƒsƒXƒgƒ“B
;
	piston_floor:
		tst.b	userflag+1(a0)	; $00 == go_back, $ff == come_out
		bne.s	?come_out	;o‚Ä‚­‚éB
	?go_back:			;ˆø‚Áž‚Þ
		movea.l	actwkadr(a0),a1	;ƒ{ƒX–{‘Ì
		tst.b	colicnt(a1)
		bne.s	?live0
		bsr	bossbomb
		subi.l	#slow_speed,y_offset(a0)
	?live0:
		addi.l	#move_speed3,y_offset(a0)
		bcc.s	?exit
		clr.l	y_offset(a0)
		movea.l	actwkadr(a0),a1	;ƒ{ƒX–{‘Ì
		subq.w	#01,b7flag1(a1)	;I—¹ƒR[ƒh
		clr.w	boss_ride(a1)
		subq.b	#word,r_no0(a0)		;ƒ‚[ƒh‚ði‚ß‚éB
		rts
	?come_out:			;o‚Ä‚­‚é
		cmpi.w	#-$10,y_offset(a0)
		bge.s	?pass
		subi.l	#move_speed2-move_speed,y_offset(a0)
	?pass:
		subi.l	#move_speed,y_offset(a0)
		cmpi.w	#-offset_max,y_offset(a0)
		bgt.s	?exit
		clr.w	y_offset+2(a0)
		move.w	#-offset_max,y_offset(a0)
		clr.b	userflag+1(a0)	;¡“x‚Íˆø‚Áž‚Þ‚æB
	?exit:
		rts

;---------------------------------------
;
;	“Vˆä‚ÌƒsƒXƒgƒ“B
;
	piston_roof:
		bset.b	#af_udrev,actflg(a0)
		tst.b	userflag+1(a0)	; $00 == go_back, $ff == come_out
		bne.s	?come_out	;o‚Ä‚­‚éB
	?go_back:			;ˆø‚Áž‚Þ
		movea.l	actwkadr(a0),a1	;ƒ{ƒX–{‘Ì
		tst.b	colicnt(a1)
		bne.s	?live0
		bsr	bossbomb
		addi.l	#slow_speed,y_offset(a0)
	?live0:
		subi.l	#move_speed3,y_offset(a0)
		bcc.s	?exit
		clr.l	y_offset(a0)
		movea.l	actwkadr(a0),a1	;ƒ{ƒX–{‘Ì
		subq.w	#01,b7flag1(a1)	;I—¹ƒR[ƒh
		clr.w	boss_ride(a1)
		subq.b	#word,r_no0(a0)		;ƒ‚[ƒh‚ði‚ß‚éB
		rts
	?come_out:			;o‚Ä‚­‚é
		cmpi.w	#$10,y_offset(a0)
		blt.s	?pass
		addi.l	#move_speed2-move_speed,y_offset(a0)
	?pass:
		addi.l	#move_speed,y_offset(a0)
		cmpi.w	#offset_max,y_offset(a0)
		blt.s	?exit
		clr.w	y_offset+2(a0)
		move.w	#offset_max,y_offset(a0)
		clr.b	userflag+1(a0)	;¡“x‚Íˆø‚Áž‚Þ‚æB
	?exit:
		rts

;------------------------------------------------------------------------------
;
;	ƒ}ƒbƒv@ƒe[ƒuƒ‹
;
;-------------------------------
;	ƒsƒXƒgƒ“
;

pistonpat:
	dc.w	piston_smp00-pistonpat	;0
	dc.w	piston_smp01-pistonpat	;1
	dc.w	piston_smp02-pistonpat	;2
	dc.w	piston_smp03-pistonpat	;3
	dc.w	piston_smp04-pistonpat	;4
	dc.w	piston_smp05-pistonpat	;5
	dc.w	piston_smp05-pistonpat	;6
	dc.w	piston_smp05-pistonpat	;7
	dc.w	piston_smp05-pistonpat	;8
	dc.w	piston_smp05-pistonpat	;9
	dc.w	piston_smp05-pistonpat	;10

	dc.w	console_smp-pistonpat	;11
;-------------------------------
piston_smp00	equ	$	; B01              ‚gƒTƒCƒY 064 ‚uƒTƒCƒY 088
	dc.b	$06		;ƒsƒXƒgƒ“
	dc.b	-$60,$0d,$40,$00,-$20
	dc.b	-$60,$0d,$48,$00,$00
	dc.b	-$50,$0c,$20,$08,-$20
	dc.b	-$50,$0c,$20,$0c,$00
	dc.b	-$48,$0f,$40,$10,-$20
	dc.b	-$48,$0f,$48,$10,$00

piston_smp01	equ	$	; B01              ‚gƒTƒCƒY 064 ‚uƒTƒCƒY 088
	dc.b	$08		;ƒsƒXƒgƒ“
	dc.b	-$60,$0d,$40,$00,-$20
	dc.b	-$60,$0d,$48,$00,$00
	dc.b	-$50,$0c,$20,$08,-$20
	dc.b	-$50,$0c,$20,$0c,$00
	dc.b	-$48,$0f,$40,$10,-$20
	dc.b	-$48,$0f,$48,$10,$00
	dc.b	-$28,$0f,$40,$20,-$20
	dc.b	-$28,$0f,$48,$20,$00

piston_smp02	equ	$	; B01              ‚gƒTƒCƒY 064 ‚uƒTƒCƒY 088
	dc.b	$08+$02		;ƒsƒXƒgƒ“
	dc.b	-$60,$0d,$40,$00,-$20
	dc.b	-$60,$0d,$48,$00,$00
	dc.b	-$50,$0c,$20,$08,-$20
	dc.b	-$50,$0c,$20,$0c,$00
	dc.b	-$48,$0f,$40,$10,-$20
	dc.b	-$48,$0f,$48,$10,$00
	dc.b	-$28,$0f,$40,$20,-$20
	dc.b	-$28,$0f,$48,$20,$00

	dc.b	-$8,$0f,$40,$30,-$20
	dc.b	-$8,$0f,$48,$30,$00

piston_smp03	equ	$	; B01              ‚gƒTƒCƒY 064 ‚uƒTƒCƒY 088
	dc.b	$08+$04		;ƒsƒXƒgƒ“
	dc.b	-$60,$0d,$40,$00,-$20
	dc.b	-$60,$0d,$48,$00,$00
	dc.b	-$50,$0c,$20,$08,-$20
	dc.b	-$50,$0c,$20,$0c,$00
	dc.b	-$48,$0f,$40,$10,-$20
	dc.b	-$48,$0f,$48,$10,$00
	dc.b	-$28,$0f,$40,$20,-$20
	dc.b	-$28,$0f,$48,$20,$00

	dc.b	-$8,$0f,$40,$30,-$20
	dc.b	-$8,$0f,$48,$30,$00
	dc.b	$18,$0f,$40,$40,-$20
	dc.b	$18,$0f,$48,$40,$00

piston_smp04	equ	$	; B01              ‚gƒTƒCƒY 064 ‚uƒTƒCƒY 088
	dc.b	$08+$05		;ƒsƒXƒgƒ“
	dc.b	-$60,$0d,$40,$00,-$20
	dc.b	-$60,$0d,$48,$00,$00
	dc.b	-$50,$0c,$20,$08,-$20
	dc.b	-$50,$0c,$20,$0c,$00
	dc.b	-$48,$0f,$40,$10,-$20
	dc.b	-$48,$0f,$48,$10,$00
	dc.b	-$28,$0f,$40,$20,-$20
	dc.b	-$28,$0f,$48,$20,$00

	dc.b	-$8,$0f,$40,$30,-$20
	dc.b	-$8,$0f,$48,$30,$00
	dc.b	$18,$0f,$40,$40,-$20
	dc.b	$18,$0f,$48,$40,$00
	dc.b	$38,$0f,$40,$50,-$10

piston_smp05	equ	$	; B01              ‚gƒTƒCƒY 064 ‚uƒTƒCƒY 088
	dc.b	$08+$06		;ƒsƒXƒgƒ“
	dc.b	-$60,$0d,$40,$00,-$20
	dc.b	-$60,$0d,$48,$00,$00
	dc.b	-$50,$0c,$20,$08,-$20
	dc.b	-$50,$0c,$20,$0c,$00
	dc.b	-$48,$0f,$40,$10,-$20
	dc.b	-$48,$0f,$48,$10,$00
	dc.b	-$28,$0f,$40,$20,-$20
	dc.b	-$28,$0f,$48,$20,$00

	dc.b	-$8,$0f,$40,$30,-$20
	dc.b	-$8,$0f,$48,$30,$00
	dc.b	$18,$0f,$40,$40,-$20
	dc.b	$18,$0f,$48,$40,$00
	dc.b	$38,$0f,$40,$50,-$10
	dc.b	$58,$0f,$40,$50,-$10


console_smp	equ	$	; B04              ‚gƒTƒCƒY 032 ‚uƒTƒCƒY 016
	dc.b	$02		;ƒRƒ“ƒ\[ƒ‹
	dc.b	$f8,$04,$00,$68,$f0
	dc.b	$00,$0c,$00,$6a,$f0



;------------------------------------------------------------------------------
;
;	ƒ‰ƒ“ƒv‚ÌƒAƒNƒVƒ‡ƒ“			
;
lamp:
		moveq	#00,d0
		move.b	r_no0(a0),d0
		move.w	?jt(pc,d0.w),d0
		jmp	?jt(pc,d0.w)
	?jt:
		dc.w	lamp_init-?jt	;0	;ƒ‰ƒ“ƒv”­¶
		dc.w	lamp_sleep-?jt	;1	;ƒtƒ‰ƒO‘Ò‚¿
		dc.w	lamp_fire-?jt	;2	;‹S‰Î”­¶
		dc.w	lamp_attack-?jt	;3	;UŒ‚I—¹‘Ò‚¿B
		dc.w	onibi-?jt	;4
;---------------------------------------
	lamp_init:
		move.w	#$2588,xposi(a0)
		move.w	#$053c,yposi(a0)
		move.w	#$300,sproffset(a0)
		move.l	#lamppat,patbase(a0)
		move.b	#00,mstno(a0)
		move.b	#03,sprpri(a0)
		move.b	#$10/2,sprhs(a0)
		move.b	#$10/2,sprvs(a0)
;		move.b	#$80+11,colino(a0)
		move.b	#af_scra,actflg(a0)
		bset.b	#af_screen,actflg(a0)
		addq.b	#word,r_no0(a0)
;---------------------------------------
	lamp_sleep:
		movea.l	actwkadr(a0),a1
		cmpi.b	#word*3,subr(a1)
		bne.s	?pass
		move.b	#yarare2_act,(a0)
		move.b	#0,r_no0(a0)		;
		jmp	actionsub
	?pass:
		move.b	#00,mstno(a0)
		tst.b	userflag+1(a0)		;’T‚éB
		beq.s	lamp_common
	?next_mode:
		addq.b	#word,r_no0(a0)		;ƒ‚[ƒh‚ði‚ß‚éB
		move.b	#01,mstno(a0)		;UŒ‚—p
		move.b	#62,userflag(a0)	;ƒpƒ^[ƒ“ƒ`ƒFƒ“ƒW—p
;		bra.s	lamp_common
;---------------------------------------
	lamp_common:
		move.w	#($10+22)/2,d1		;ƒRƒŠƒWƒ‡ƒ“‚ð‚Æ‚éB
		move.w	#$10/2,d2		;
		move.w	#$10+1,d3		;
		move.w	xposi(a0),d4		;
		jsr	atariridesub		;
		
		move.w	xposi+actwk00,d0
		sub.w	xposi(a0),d0
		bmi.s	?exit
		subi.w	#8*40,d0
		bmi.s	?exit
		tst.b	actflg(a0)
		bpl.w	erase_status
	?exit:
		lea	lampchg(pc),a1
		jsr	patchg
		jmp	actionsub

;---------------------------------------
	lamp_fire:
		tst.b	userflag+1(a0)		;’T‚éB
		beq.w	?reguler
	;?init:
		clr.b	userflag+1(a0)	
		add.w	index(a0),d0	;
		andi.w	#$1e,d0		;‚S”ò‚Ñ
		
;		lea	?positbl(pc),a2
		adda.w	d0,a2
		addq.w	#04,index(a0)
		clr.w	childcnt(a0)		;‹S‰Î‚Ì”B
		moveq	#04-1,d2
	?lp:
		jsr	actwkchk2
		bne.w	?no_work_left
		move.b	#lamp_act,(a1)
		move.w	xposi(a0),xposi(a1)	;‘S‚Ä‚É‹¤’ÊB
		move.w	#$053c,yposi(a1)	;‘S‚Ä‚É‹¤’ÊB
		move.b	#word*4,r_no0(a1)
		move.w	#$2300,sproffset(a1)	;sproffset.+ CG#
		move.l	#onibipat,patbase(a1)
		move.b	#$18/2,sprvs(a1)	;sprvs
		move.b	#$18/2,sprhs(a1)	;sprhs
		move.b	#00,colino(a1)	;‰‚ß‚ÍƒRƒŠƒWƒ‡ƒ“–³‚µB
		move.b	#03,sprpri(a1)		;sprpri
		move.w	#62,userflag(a1)	;‰‚ß‚Ì“_–Å‚ÌŽžŠÔB
		move.b	#af_scra,actflg(a1)
		bset.b	#af_screen,actflg(a1)
		move.l	a0,actwkadr(a1)

		jsr	random
		move.w	childcnt(a0),d1
		muls	#-79,d1
;		lsl.w	#06,d1		;*$40
;		neg.w	d1		;
		addi.w	#$2578,d1	;¶’[
		andi.w	#$1f,d0		;00 to 1f
		subi.w	#$10,d0		;-10 to f
		add.w	d1,d0
		move.w	d0,xposi_m(a1)
		addq.w	#01,childcnt(a0)	;‹S‰Î‚ª‘‚¦‚½B
		move.w	childcnt(a0),childcnt2(a0)	;ƒoƒbƒNƒAƒbƒvB
		dbra	d2,?lp
	?no_work_left:
	?reguler:
		tst.w	childcnt(a0)
		bne.s	?exit
		addq.b	#word,r_no0(a0)
	?exit:
		bra.w	lamp_common
;	?positbl:	;12 ‰ÓŠ
		;	0     1     2     3
;		dc.w	$2490,$24d0,$2510,$2550	;A type	00
;		dc.w	$24c8,$2508,$2548,$2586	;B	08
;		dc.w	$24ac,$24ec,$252c,$256c	;C	10
;		dc.w	$2550,$2586,$256c,$253c	;D	18
;---------------------------------------
lamp_attack:
		move.b	#02,mstno(a0)
		tst.w	childcnt2(a0)
		bne.s	?exit
		move.b	#word,r_no0(a0)
		movea.l	actwkadr(a0),a1
		move.w	#-1,b7flag1(a1)	;I—¹B
	?exit:
		bra.w	lamp_common

;---------------------------------------
	onibi:
		moveq	#00,d0
		move.b	r_no1(a0),d0
		move.w	?jt(pc,d0.w),d0
		jsr	?jt(pc,d0.w)
		lea	onibichg(pc),a1
		jsr	patchg
		jmp	actionsub
	?jt:
		dc.w	onibi_birth-?jt		;0
		dc.w	onibi_move-?jt		;1
		dc.w	onibi_attack-?jt	;2

;---------------------------------------
	onibi_birth:
		move.w	xposi_m(a0),d0	;
		sub.w	xposi(a0),d0	;ˆÚ“®æ‚Ü‚Å‚Ì‹——£‚ªo‚éB
		asl.w	#04,d0		;1/16
		move.w	d0,xspeed(a0)	;ˆÚ“®ƒXƒs[ƒh‚ðÝ’èB
		move.w	#60*3,userflag(a0)
		addq.b	#word,r_no1(a0)
	?exit:
		rts

;---------------------------------------
	onibi_move:
		tst.w	xspeed(a0)
		beq.s	?pass
		jsr	speedset2	;‰Á‘¬“x‚ÉˆË‚ç‚È‚¢ˆÚ“®B
		move.w	xposi(a0),d0	;Œ»ÝˆÊ’uB
		sub.w	xposi_m(a0),d0	;ˆÚ“®æB
		bcc.s	?pass
		clr.w	xspeed(a0)
		add.w	d0,xposi(a0)
		movea.l	actwkadr(a0),a1
		subq.w	#01,childcnt(a1)
	?pass:
		move.b	#00,mstno(a0)
		subq.w	#01,userflag(a0)
		bne.s	?exit
		addq.b	#word,r_no1(a0)
		move.b	#01,mstno(a0)
		move.b	#26+$80,colino(a0)
		move.w	#60*3,userflag(a0)

		moveq	#00,d0
		move.w	xposi+actwk00,d0
		sub.w	xposi(a0),d0
		move.w	d0,xspeed(a0)
		move.w	#$0140,yspeed(a0)
	?exit:
		rts

;---------------------------------------
	onibi_attack:
		jsr	speedset2	;‰Á‘¬“x‚ÉˆË‚ç‚È‚¢ˆÚ“®B
		cmpi.w	#$05e0,yposi(a0)
		bcc.s	?end
		subq.w	#01,userflag(a0)
		beq.s	?end
	?exit:
		rts
	?end:
		movea.l	actwkadr(a0),a1
		subq.w	#01,childcnt2(a1)
		bra.w	erase_status

;------------------------------------------------------------------------------
lampchg:
	dc.w	?reguler-lampchg
	dc.w	?attack-lampchg
	dc.w	?attack2-lampchg
?reguler:
	dc.b	127-1
	dc.b	00,-1
?attack:
	dc.b	02-1
	dc.b	00,02,00,03,-1
?attack2:
	dc.b	02-1
	dc.b	01,02,01,03,-1
;-------------------------------
lamppat:
	dc.w	lamp_smp00-lamppat	;Ô
	dc.w	lamp_smp01-lamppat	;”’
	dc.w	lamp_smp02-lamppat	;ˆîÈ
	dc.w	lamp_smp03-lamppat	;‹t‚³ˆîÈ

;-------------------------------
lamp_smp00	equ	$	; B02              ‚gƒTƒCƒY 016 ‚uƒTƒCƒY 016
	dc.b	$01		;Ôƒ‰ƒ“ƒv
	dc.b	$f8,$05,$00,$6e,$f8

lamp_smp01	equ	$	; B03              ‚gƒTƒCƒY 016 ‚uƒTƒCƒY 016
	dc.b	$01		;”’ƒ‰ƒ“ƒv
	dc.b	$f8,$05,$00,$76,$f8

lamp_smp02	equ	$	; B06              ‚gƒTƒCƒY 016 ‚uƒTƒCƒY 016
	dc.b	$01		;‹P‚­ƒ‰ƒ“ƒv‡@
	dc.b	$f8,$05,$00,$72,$f8

lamp_smp03	equ	$	; B06              ‚gƒTƒCƒY 016 ‚uƒTƒCƒY 016
	dc.b	$01		;‹P‚­ƒ‰ƒ“ƒv‡A
	dc.b	$f8,$05,$10,$72,$f8

;------------------------------------------------------------------------------
;	ƒ}ƒbƒv@ƒe[ƒuƒ‹
;	‹S‰Î
onibichg:
	dc.w	?reguler-onibichg
	dc.w	?attack-onibichg
?reguler:
	dc.b	02-1
	dc.b	00,10,08,10,01,10,09,10,06,10,07,10
	dc.b	00,10,08,10,01,10,09,10,06,10,07,10
	dc.b	02,10,03,10,04,10,05,-1
?attack:
	dc.b	01-1
	dc.b	06,05,01,05,07,05,01,05,-1
onibipat:
	dc.w	onibi_smp00-onibipat
	dc.w	onibi_smp01-onibipat
	dc.w	onibi_smp02-onibipat
	dc.w	onibi_smp03-onibipat
	dc.w	onibi_smp04-onibipat
	dc.w	onibi_smp05-onibipat
	dc.w	onibi_smp06-onibipat
	dc.w	onibi_smp07-onibipat
	dc.w	onibi_smp08-onibipat	;00‚Ì¶‰E”½“]
	dc.w	onibi_smp09-onibipat	;01‚Ì¶‰E”½“]
	dc.w	onibi_smp10-onibipat	;•\Ž¦‚¹‚¸B

onibi_smp00	equ	$	; BB04             ‚gƒTƒCƒY 032 ‚uƒTƒCƒY 032
	dc.b	$02
	dc.b	$f0,$0d,$00,$7a,$f0
	dc.b	$00,$0d,$18,$7a,$f0

onibi_smp01	equ	$	; BB05             ‚gƒTƒCƒY 032 ‚uƒTƒCƒY 032
	dc.b	$02
	dc.b	$f4,$06,$00,$82,$f4
	dc.b	$f4,$02,$18,$82,$04

onibi_smp02	equ	$	; BB06             ‚gƒTƒCƒY 016 ‚uƒTƒCƒY 016
	dc.b	$02
	dc.b	$f8,$04,$00,$88,$f8
	dc.b	$00,$04,$10,$88,$f8

onibi_smp03	equ	$	; BB07             ‚gƒTƒCƒY 016 ‚uƒTƒCƒY 016
	dc.b	$02
	dc.b	$f8,$04,$00,$8a,$f8
	dc.b	$00,$04,$10,$8a,$f8

onibi_smp04	equ	$	; BB08             ‚gƒTƒCƒY 016 ‚uƒTƒCƒY 016
	dc.b	$02
	dc.b	$f8,$04,$00,$8c,$f8
	dc.b	$00,$04,$10,$8c,$f8

onibi_smp05	equ	$	; BB09             ‚gƒTƒCƒY 024 ‚uƒTƒCƒY 024
	dc.b	$02
	dc.b	$f4,$06,$00,$8e,$f4
	dc.b	$f4,$02,$18,$8e,$04

onibi_smp06	equ	$	; BB10             ‚gƒTƒCƒY 016 ‚uƒTƒCƒY 016
	dc.b	$01
	dc.b	$f8,$05,$00,$94,$f8

onibi_smp07	equ	$	; BB11             ‚gƒTƒCƒY 016 ‚uƒTƒCƒY 016
	dc.b	$01
	dc.b	$f8,$05,$00,$98,$f8

onibi_smp08	equ	$	; BB04             ‚gƒTƒCƒY 032 ‚uƒTƒCƒY 032
	dc.b	$02
	dc.b	$f0,$0d,$08,$7a,$f0
	dc.b	$00,$0d,$10,$7a,$f0

onibi_smp09	equ	$	; BB05             ‚gƒTƒCƒY 032 ‚uƒTƒCƒY 032
	dc.b	$02
	dc.b	$f4,$06,$10,$82,$f4
	dc.b	$f4,$02,$08,$82,$04

onibi_smp10	equ	$	; BB11             ‚gƒTƒCƒY 016 ‚uƒTƒCƒY 016
	dc.b	$00

