;	addsym
	nolist
	include	"equ.lib"
	include	"macro.lib"
	list

	section	code

	xref	colorset,sync,bitdev,boxwrt,fadein,fadeout,soundset,soundinit
	xref	colorset2,endasccg2,ascii,bitdevr,scr_set,scroll
	xref	scrinit,aclchg,shtod,sqr,mapdevr,action,patset,clchgctr,unlze
	xref	mapset,mapwrt2,divdevwkclr,divdevcnt,divdevset2,clchgadva
	xref	staffcg,mapinittbl,divdevset,alldevset,patchg,actionsub
	xref	edchaospat,sinset,pause,dualmodesub,dualmodesub2
	xdef	enddemo,endboss,edchaos2
	xdef	end0demo,end1demo,end2demo,end3demo
	xdef	end4demo,end5demo,end6demo,end7demo

;-------------------------------------------------------
;	end demo
;-------------------------------------------------------

enddemo:
*	move.b	#$e4,d0			; sound clr set
*	bsr.w	soundset		; sound set
	bsr.w	divdevwkclr
	bsr.w	fadeout			; fade out
*	di
	lea	vdp_cmd,a6
	move.w	#$80*256+%00000100,(a6)	;h_int off
	move.w	#$82*256+%00110000,(a6)	;scroll_a base address = 0c000h
	move.w	#$84*256+%00000111,(a6)	;scroll_b base address = 0e000h
	move.w	#$90*256+%00000001,(a6)	;a,b_scroll (v_32,h_64)
	move.w	#$92*256+%00000000,(a6)	;window clear
	move.w	#$8b*256+%00000011,(a6)	;h_scroll a laster & v_scroll is all
	move.w	#$87*256+$20,(a6)	;back drop color = palet 2,0
	clr.b	waterflag

*	tv_off
	bsr.w	scrinit			; screen initiarize
	memclr	actwk00,$2000/4-1

	svram	$5a0*$20		; $0060
	lea	staffcg,a0		; staff cg set
	bsr.w	bitdev
*	ei
	memclr	colorwk2,$80/4-1
	moveq	#03,d0			; game color set
	bsr.w	colorset

	move.b	#staff_act,actwk02
	jsr	action
	jsr	patset

	bsr.w	.sub
	moveq	#0,d0
	move.b	stageno,d0
	lsl.w	#4,d0
	lea	mapinittbl,a2
	lea	0(a2,d0.w),a2
	moveq	#0,d0
	move.b	(a2),d0
	beq.s	.jump2
	bsr.w	divdevset
.jump2:
	moveq	#1,d0
	bsr.w	divdevset

	move.w	#2*60,waittimer		; 2.00 sec
	bsr.w	fadein			; fade in
.loop:
	move.b	#advaint_fl,int_flg
	bsr.w	sync
	bsr.w	divdevcnt
	tst.w	waittimer
	bne.s	.loop
	tst.l	divdevwk+0
	bne.s	.loop
	cmpi.w	#09,enddemono
	beq.w	enddemo2

	rts

.sub:
	move.w	enddemono,d0
	andi.w	#15,d0
	add.w	d0,d0
	move.w	enddemotbl(pc,d0.w),d0
	move.w	d0,stageno

	addq.w	#1,enddemono
	cmpi.w	#9,enddemono
	bcc.s	.jump
	move.w	#$8001,demoflag
	move.b	#demomd,gmmode
	move.b	#3,pl_suu
	moveq	#0,d0
	move.w	d0,plring
	move.l	d0,pltime
	move.l	d0,plscore
	move.b	d0,plflag
	cmpi.w	#4,enddemono
	bne.s	.jump
	lea	enddemotbl2,a1
	lea	plflag,a2
	move.w	#$24/4-1,d0
.loop2:
	move.l	(a1)+,(a2)+
	dbra	d0,.loop2
.jump:
	rts
enddemotbl:
	dc.w	$0000,$0201,$0402,$0102,$0302,$0500,$0501,$0000
enddemotbl2:
	dc.w	$0101,$0A00,$062C,$000D,$0000,$0000,$0000,$0800
	dc.w	$0957,$05CC,$04AB,$03A6,$0000,$028C,$0000,$0000
	dc.w	$0308,$0101
*------------------------------------------------------------------------------
enddemo2:
	bsr.w	divdevwkclr
	bsr.w	fadeout			; fade out
*	di
	lea	vdp_cmd,a6
	move.w	#$80*256+%00000100,(a6)	;h_int off
	move.w	#$82*256+%00110000,(a6)	;scroll_a base address = 0c000h
	move.w	#$84*256+%00000111,(a6)	;scroll_b base address = 0e000h
	move.w	#$90*256+%00000001,(a6)	;a,b_scroll (v_32,h_64)
	move.w	#$92*256+%00000000,(a6)	;window clear
	move.w	#$8b*256+%00000011,(a6)	;h_scroll a laster & v_scroll is all
	move.w	#$87*256+$20,(a6)	;back drop color = palet 2,0
	clr.b	waterflag

*	tv_off
	bsr.w	scrinit			; screen initiarize
	memclr	actwk00,$2000/4-1

	moveq	#29,d0
	bsr.w	alldevset
*	ei
	memclr	colorwk2,$80/4-1
	moveq	#19,d0			; game color set
	bsr.w	colorset
	clr.w	colorwk2+$20*2

	move.b	#endboss_act,actwk02

	jsr	action
	jsr	patset

	move.w	#30*60,waittimer	; 30.00 sec
	bsr.w	fadein			; fade in
.loop:
	bsr.w	pause
	move.b	#advaint_fl,int_flg
	bsr.w	sync
	jsr	action
	jsr	patset
	andi.b	#%10000000,swdata1+1	; player1 switch data
	bne.s	.end
	tst.w	waittimer
	beq.s	.end
	cmpi.b	#enddemomd,gmmode
	beq.s	.loop
.end:
	move.b	#logomd,gmmode
	rts

*------------------------------------------------------------------------------
endboss_timer	equ	$30
*------------------------------------------------------------------------------
endboss:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	endboss_move_tbl(pc,d0.w),d1
	jsr	endboss_move_tbl(pc,d1.w)
	jmp	actionsub
endboss_move_tbl:
	dc.w	endboss_init-endboss_move_tbl
	dc.w	endboss_move-endboss_move_tbl
	dc.w	endboss_move2-endboss_move_tbl
	dc.w	endboss_wait-endboss_move_tbl
endboss_init:
	addq.b	#word,r_no0(a0)
	move.w	#$0120,hposi(a0)
	move.w	#$00f4,vposi(a0)
	move.l	#endbosspat,patbase(a0)
	move.w	#$03e1,sproffset(a0)
	bsr.w	dualmodesub
	move.b	#af_nomal,actflg(a0)
	move.b	#2,sprpri(a0)
	move.b	#2,mstno(a0)
	cmpi.b	#6,chaoscnt
	beq.s	.jump
	move.b	#staff_act,actwk03
	move.w	#9,enddemono
	move.b	#edchaos2_act,actwk20
	move.b	#0,mstno(a0)
.jump:
endboss_move:
	lea	endbosschg,a1
	jmp	patchg
endboss_move2:
	addq.b	#word,r_no0(a0)
	moveq	#2,d0
	btst.b	#0,mstno(a0)
	beq.s	.jump
	neg.w	d0
.jump:
	lea	actwk20,a1
	moveq	#6-1,d1
.loop:
	move.b	d0,dirspeed(a1)
	move.w	d0,d2
	asl.w	#3,d2
	add.b	d2,direc(a1)
	lea	actwide(a1),a1
	dbra	d1,.loop
	addq.b	#1,patno(a0)
	move.w	#$70,endboss_timer(a0)
endboss_wait:
	subq.w	#1,endboss_timer(a0)
	bpl.s	.end
	bchg.b	#0,mstno(a0)
	move.b	#word,r_no0(a0)
.end:
	rts
*------------------------------------------------------------------------------
endbosschg:
	dc.w	endbosschg0-endbosschg
	dc.w	endbosschg1-endbosschg
	dc.w	endbosschg2-endbosschg
endbosschg0:
	dc.b	06-1	;timer
	dc.b	00,-4,01
endbosschg1:
	dc.b	06-1	;timer
	dc.b	02,-4,03
endbosschg2:
	dc.b	08-1	;timer
	dc.b	04,05,06,05,04,05,06,05,04,05,06,05,07,05,06,05,-1

*------------------------------------------------------------------------------
hposi_m		equ	$38
vposi_m		equ	$3a
length		equ	$3c
dirspeed	equ	$3e
*------------------------------------------------------------------------------
edchaos2:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	edchaos2_move_tbl(pc,d0.w),d1
	jsr	edchaos2_move_tbl(pc,d1.w)
	jmp	actionsub
edchaos2_move_tbl:
	dc.w	edchaos2init-edchaos2_move_tbl
	dc.w	edchaos2move-edchaos2_move_tbl
edchaos2init:
	movea.l	a0,a1
	moveq	#0,d2
	moveq	#0,d3
	moveq	#6-1,d1
	sub.b	chaoscnt,d1
.loop:
	move.b	#edchaos2_act,(a1)	*actno
	addq.b	#word,r_no0(a1)
	move.l	#edchaospat,patbase(a1)
	move.w	#$03c5,sproffset(a1)
	bsr.w	dualmodesub2
	move.b	#af_nomal,actflg(a1)
	move.b	#1,sprpri(a1)
	move.w	#$120-$1c,hposi(a1)
	move.w	#$120,hposi_m(a1)
	move.w	#$00ec,vposi(a1)
	move.w	vposi(a1),vposi_m(a1)
	move.b	#$1c,length(a1)
	lea	chaosflag,a3
.loop1:
	moveq	#0,d0
	move.b	chaoscnt,d0		*0~6
	subq.w	#1,d0
	bcs.s	.jump3
.loop2:
	cmp.b	(a3,d0.w),d2
	bne.s	.jump2
	addq.b	#1,d2
	bra.s	.loop1
.jump2:
	dbra	d0,.loop2
.jump3:
	move.b	d2,patno(a1)
	addq.b	#1,patno(a1)
	addq.b	#1,d2
	move.b	#$80,direc(a1)
	move.b	d3,pattim(a1)
	move.b	d3,pattimm(a1)
	addi.w	#10,d3
	lea	actwide(a1),a1
	dbra	d1,.loop
edchaos2move:
	tst.w	dirspeed(a0)
	beq.s	.end
	tst.b	pattim(a0)
	beq.s	.jump
	subq.b	#1,pattim(a0)
	bne.s	.jump1
.jump:
	move.w	dirspeed(a0),d0
	add.w	d0,direc(a0)
.jump1:
	move.b	direc(a0),d0
	beq.s	.jump2
	cmpi.b	#$80,d0
	bne.s	.jump3
.jump2:
	clr.w	dirspeed(a0)
	move.b	pattimm(a0),pattim(a0)
.jump3:
	jsr	sinset
	moveq	#0,d4
	move.b	length(a0),d4
	muls	d4,d1
	asr.l	#8,d1
	muls	d4,d0
	asr.l	#8,d0
	add.w	hposi_m(a0),d1
	add.w	vposi_m(a0),d0
	move.w	d1,hposi(a0)
	move.w	d0,vposi(a0)
.end:
	rts

*------------------------------------------------------------------------------
*------------------------------------------------------------------------------
endbosspat:
	dc.w	endbosssp00-endbosspat
	dc.w	endbosssp01-endbosspat
	dc.w	endbosssp02-endbosspat
	dc.w	endbosssp03-endbosspat
	dc.w	endbosssp04-endbosspat
	dc.w	endbosssp05-endbosspat
	dc.w	endbosssp06-endbosspat
	dc.w	endbosssp07-endbosspat
endbosssp00:
; BS01             Ｈサイズ 064 Ｖサイズ 024
	dc.b	00,$04+$02+$02

	spno	$e8+1,$05,$0000,$f0
	spno	$f8+1,$0c,$0004,$e0
	spno	$e8+1,$04,$0008,$00
	spno	$f0+1,$0d,$000a,$00
; B05              Ｈサイズ 032 Ｖサイズ 024
	spno	$00+1,$06,$0023,$f0
	spno	$00+1,$06,$0823,$00
; B06              Ｈサイズ 040 Ｖサイズ 008
	spno	$18,$04,$0029,$ec
	spno	$18,$04,$0829,$04

endbosssp01:
; BS02             Ｈサイズ 064 Ｖサイズ 024
	dc.b	00,$04+$02+$02

	spno	$e8,$0d,$0012,$e0
	spno	$f8,$08,$001a,$e8
	spno	$e8,$05,$0800,$00
	spno	$f8,$0c,$0804,$00
; B04              Ｈサイズ 032 Ｖサイズ 024
	spno	$00,$06,$001d,$f0
	spno	$00,$06,$081d,$00
; B06              Ｈサイズ 040 Ｖサイズ 008
	spno	$18,$04,$0029,$ec
	spno	$18,$04,$0829,$04

endbosssp02:
; BS03             Ｈサイズ 064 Ｖサイズ 024
	dc.b	00,$04+$02+$02

	spno	$e8+1,$04,$0808,$f0
	spno	$f0+1,$0d,$080a,$e0
	spno	$e8+1,$05,$0800,$00
	spno	$f8+1,$0c,$0804,$00
; B05              Ｈサイズ 032 Ｖサイズ 024
	spno	$00+1,$06,$0023,$f0
	spno	$00+1,$06,$0823,$00
; B06              Ｈサイズ 040 Ｖサイズ 008
	spno	$18,$04,$0029,$ec
	spno	$18,$04,$0829,$04

endbosssp03:
; BS04             Ｈサイズ 064 Ｖサイズ 024
	dc.b	00,$04+$02+$02

	spno	$e8,$05,$0000,$f0
	spno	$f8,$0c,$0004,$e0
	spno	$e8,$0d,$0812,$00
	spno	$f8,$08,$081a,$00
; B04              Ｈサイズ 032 Ｖサイズ 024
	spno	$00,$06,$001d,$f0
	spno	$00,$06,$081d,$00
; B06              Ｈサイズ 040 Ｖサイズ 008
	spno	$18,$04,$0029,$ec
	spno	$18,$04,$0829,$04

endbosssp04:
; B07              Ｈサイズ 064 Ｖサイズ 040
	dc.b	00,$08+$02+$02

	spno	$ec+1,$0a,$002b,$e8
	spno	$f4+1,$00,$0034,$e0
	spno	$04+1,$04,$0035,$f0
	spno	$0c+1,$08,$0037,$e8
	spno	$ec+1,$0a,$082b,$00
	spno	$f4+1,$00,$0834,$18
	spno	$04+1,$04,$0835,$00
	spno	$0c+1,$08,$0837,$00
; E02              Ｈサイズ 064 Ｖサイズ 016
	spno	$10,$0d,$0073,$e0
	spno	$10,$0d,$007b,$00
; B10              Ｈサイズ 064 Ｖサイズ 008
	spno	$1c,$0c,$005b,$e0
	spno	$1c,$0c,$085b,$00

endbosssp05:
; B08              Ｈサイズ 048 Ｖサイズ 064
	dc.b	00,$06+$02+$02

	spno	$e0-$e,$07,$003a,$f0
	spno	$e8-$e,$00,$0042,$e8
	spno	$00-$e+$100,$07,$0043,$f0
	spno	$e0-$e,$07,$083a,$00
	spno	$e8-$e,$00,$0842,$10
	spno	$00-$e+$100,$07,$0843,$00
; E01              Ｈサイズ 048 Ｖサイズ 016
	spno	$10,$0d,$0067,$e8
	spno	$10,$05,$006f,$08
; B11              Ｈサイズ 064 Ｖサイズ 008
	spno	$1c,$0c,$005f,$e0
	spno	$1c,$0c,$085f,$00

endbosssp06:
; B09              Ｈサイズ 048 Ｖサイズ 048
	dc.b	00,$06+$02+$02

	spno	$e8-$24,$0b,$004b,$e8
	spno	$08-$24+$100,$08,$0057,$e8
	spno	$10-$24+$100,$00,$005a,$f0
	spno	$e8-$24,$0b,$084b,$00
	spno	$08-$24+$100,$08,$0857,$00
	spno	$10-$24+$100,$00,$085a,$08
; E01              Ｈサイズ 048 Ｖサイズ 016
	spno	$10,$0d,$0067,$e8
	spno	$10,$05,$006f,$08
; B12              Ｈサイズ 064 Ｖサイズ 008
	spno	$1c,$0c,$0063,$e0
	spno	$1c,$0c,$0863,$00

endbosssp07:
; B07              Ｈサイズ 064 Ｖサイズ 040
	dc.b	00,$08+$02+$02

	spno	$ec+8,$0a,$002b,$e8
	spno	$f4+8,$00,$0034,$e0
	spno	$04+8,$04,$0035,$f0
	spno	$0c+8,$08,$0037,$e8
	spno	$ec+8,$0a,$082b,$00
	spno	$f4+8,$00,$0834,$18
	spno	$04+8,$04,$0835,$00
	spno	$0c+8,$08,$0837,$00
; E03              Ｈサイズ 064 Ｖサイズ 008
	spno	$18,$0c,$0083,$e0
	spno	$18,$0c,$0087,$00
; B10              Ｈサイズ 064 Ｖサイズ 008
	spno	$1c,$0c,$005b,$e0
	spno	$1c,$0c,$085b,$00

	ifne	0
	comment				@
endbosssp08:
; E01              Ｈサイズ 048 Ｖサイズ 016
	dc.b	00,$02

	spno	$18,$0d,$0067,$e8
	spno	$18,$05,$006f,$08

endbosssp09:
; E02              Ｈサイズ 064 Ｖサイズ 016
	dc.b	00,$02

	spno	$18,$0d,$0073,$e0
	spno	$18,$0d,$007b,$00

endbosssp10:
; E03              Ｈサイズ 064 Ｖサイズ 008
	dc.b	00,$02

	spno	$20,$0c,$0083,$e0
	spno	$20,$0c,$0087,$00
					@
	endc
*------------------------------------------------------------------------------
*{^Idc.b^I^G^G^G^G^G^G^G^G^G^G$^>^>,$^>^>,$^>^>,$^>^>,$^>^>,$^>^>,$^>^>,$^>^>,$^>^>,$^>^>,$^>^>,$^>^>,$^>^>,$^>^>,$^>^>,$^>^>^G^G^B^;}
end0demo:
	dc.b	$08,$64,$28,$09,$08,$4F,$28,$28,$08,$13,$28,$09,$08,$83
	dc.b	$28,$10,$08,$43,$28,$16,$08,$13,$28,$15,$08,$19,$28,$06,$08,$32
	dc.b	$28,$1B,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00

end1demo:
	dc.b	$00,$08,$04,$1F,$00,$0A,$08,$15,$28,$1F,$29,$02,$28,$04,$20,$01
	dc.b	$00,$04,$04,$22,$00,$14,$04,$19,$00,$08,$04,$00,$24,$07,$04,$03
	dc.b	$00,$1D,$04,$53,$00,$07,$08,$07,$00,$68,$04,$07,$00,$7C,$04,$08
	dc.b	$24,$0E,$04,$0A,$00,$1C,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00

end2demo:
	dc.b	$00,$17,$08,$2F,$00,$1A,$08,$1C,$0A,$02,$02,$09,$00,$07,$04,$1B
	dc.b	$00,$29,$02,$4B,$00,$62,$02,$4A,$00,$4A,$20,$08,$28,$07,$29,$22
	dc.b	$28,$02,$20,$01,$00,$37,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00

end3demo:
	dc.b	$00,$04,$08,$83,$00,$92,$02,$09,$00,$05,$02,$08,$00,$04,$02,$02
	dc.b	$00,$0F,$20,$06,$00,$5E,$20,$06,$00,$25,$02,$0A,$00,$06,$02,$08
	dc.b	$00,$07,$02,$05,$00,$10,$20,$06,$00,$6F,$00,$00,$00,$00,$00,$00

end4demo:
	dc.b	$00,$08,$08,$ED,$00,$0C,$02,$21,$00,$A4,$04,$26,$24,$06,$04,$42
	dc.b	$24,$01,$04,$52,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00

end5demo:
	dc.b	$00,$25,$04,$52,$00,$25,$04,$23,$00,$E7,$04,$68,$00,$0D,$08,$6E
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00

end6demo:
	dc.b	$00,$06,$08,$10,$00,$74,$08,$2F,$28,$1B,$08,$54,$0A,$06,$02,$20
	dc.b	$00,$60,$20,$1D,$28,$14,$08,$11,$00,$09,$08,$1F,$00,$03,$08,$06
	dc.b	$0A,$07,$02,$26,$00,$30,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00

end7demo:
	dc.b	$00,$07,$08,$FF,$08,$47,$00,$C2,$04,$3E,$00,$12,$08,$1A,$09,$00
	dc.b	$08,$0E,$00,$01,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00
	dc.b	$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00,$00

*------------------------------------------------------------------------------
	align
;------------------------------------------------------------------------------
