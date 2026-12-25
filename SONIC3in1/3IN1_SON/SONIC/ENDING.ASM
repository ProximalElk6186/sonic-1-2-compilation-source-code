	list	off
	include	equ.lib
	include	macro.lib
	list	on

	.extern	colorset,sync,bitdev,boxwrt,alldevset
	.extern	fadein,fadeout,soundset,fadeout1,bgmset,fadein1,colorset3
	.extern	colorset2,scrinit,bitdevr,pause,random,scorewrt,scdcnv,mapdevr
	.extern	action,patset,pcol,scol,scr_set,scroll,mapinit,mapwrt,colorset4
	.extern	rot,rotinit,actsetchk,sprscr,sprmapset,sinset,mapwrt2
	.extern	clchgctr,scoreinit,divdevwkclr,mapinittbl,actionsub
	.extern	divdevset,divdevset2,divdevcnt,unlze,flashout1,flashin
	.extern	zone1scd,zonecg,endhanacg
	.extern	sysdirinit,sysdircnt,syspatchg	*,changeblockset
	.extern	playpat
	.extern	playwrt,patchgmain,patchg,actwkchk

	.public	ending,endpl,edchaos,rogo,edchaospat
*	globals	on
;-------------------------------------------------------
;	ending
;-------------------------------------------------------
ending:
	move.b	#$e4,d0			; sound clr set
	bsr.w	soundset		; sound set
*	move.b	#$e0,d0			; fade out set
*	bsr.w	soundset		; sound set
	bsr.w	fadeout			; fade out
	memclr	actwk00,$2000/4-1
	memclr	ramf6+$28,($80-$28)/4-1
	memclr	ramf7,$100/4-1
	memclr	ramfe+$60,($0a0+$80)/4-1
	di
	tv_off
	bsr.w	scrinit			; screen initiarize
	lea	vdp_cmd,a6
	move.w	#$8b*256+%00000011,(a6)	;h_scroll a laster & v_scroll is all
	move.w	#$82*256+%00110000,(a6)	;scroll_a base address = 0c000h
	move.w	#$84*256+%00000111,(a6)	;scroll_b base address = 0e000h
	move.w	#$85*256+%01111100,(a6)	;sprite atri. base address = 0f800h
	move.w	#$90*256+%00000001,(a6)	;a,b_scroll (v_32,h_64)
	move.w	#$80*256+%00000100,(a6)	;h_int off
*	move.w	#$92*256+$02,(a6)	;window set
	move.w	#$87*256+$20,(a6)	;back drop color = palet 2,0
	move.w	#$8a*256+$e0-1,hintposi	;h_int
	move.w	hintposi,(a6)
	move.w	#30,pl_air
	move.w	#$600,stageno
	cmpi.b	#6,chaoscnt
	beq.b	?jump
	move.w	#$601,stageno
?jump:
	moveq	#28,d0
	bsr.w	alldevset

	jsr	scoreinit
	bsr.w	scr_set
	bsr.w	scroll
	bset.b	#2,scrflaga		; scroll write flag set
	bsr.w	mapinit
*	bsr.w	changeblockset
	bsr.w	mapwrt
	move.l	#zone1scd,scdadr
	ei
	lea	endhanacg,a0
	lea	ram90+$400,a1
	bsr.w	unlze

	moveq	#03,d0			; game color set
	bsr.w	colorset

	move.w	#$8b,d0			; ending bgm set
	bsr.w	bgmset

	btst.b	#6,swdata1
	beq.b	?jump1
	move.b	#1,debugflag
?jump1:
	move.b	#play00_act,playerwk
	bset.b	#cd_left,playerwk+cddat
	move.b	#1,plautoflag
	move.w	#$0400,swdata
	move.w	#-$0800,playerwk+mspeed
	move.b	#score_act,actwk01

	jsr	actsetchk
	jsr	action
	jsr	patset

	moveq	#0,d0
	move.w	d0,plring
	move.l	d0,pltime
	move.b	d0,plring_f2
	move.b	d0,plpower_b
	move.b	d0,plpower_m
	move.b	d0,plpower_s
	move.b	d0,plpower_a

	move.w	d0,editmode
	move.w	d0,gameflag
	move.w	d0,gametimer
	bsr.w	sysdirinit
	move.b	#1,plscore_f
	move.b	#1,plring_f
	move.b	#0,pltime_f

	move.w	#30*60,waittimer	; 30 sec

	move.b	#endingint_fl,int_flg
	bsr.w	sync
	tv_on
	move.w	#00*2*256+64-1,startcolor	; start color no & counter
*	clr.w	fintimer
	bsr.w	fadein			; fade in
endingloop:
	bsr.w	pause
	move.b	#endingint_fl,int_flg
	bsr.w	sync
	addq.w	#1,gametimer

	bsr.w	edplaychk
	jsr	action
	bsr.w	scroll
	jsr	patset
	jsr	actsetchk
	bsr.w	clchgctr
	bsr.w	sysdircnt
	bsr.w	syspatchg
	cmpi.b	#endingmd,gmmode
	beq.b	?jump
	move.b	#enddemomd,gmmode
	move.b	#$91,d0			; staff BGM set
	bsr.w	soundset		; sound set
	move.w	#0,enddemono
	rts
?jump:
	tst.w	gameflag
	beq.w	endingloop
	clr.w	gameflag
	move.w	#00*2*256+64-1,startcolor	; start color no & counter
	clr.w	fouttimer
endingloop2:
	bsr.w	pause
	move.b	#endingint_fl,int_flg
	bsr.w	sync
	addq.w	#1,gametimer

	bsr.w	edplaychk
	jsr	action
	bsr.w	scroll
	jsr	patset
	jsr	actsetchk
	bsr.w	sysdircnt
	bsr.w	syspatchg

	subq.w	#1,fouttimer
	bpl.b	?jump
	move.w	#2,fouttimer
	bsr.w	flashout1
?jump:
	tst.w	gameflag
	beq.w	endingloop2
	clr.w	gameflag
	move.w	#$2e2f,mapwka+01*128+00
*	di
	lea	vdp_cmd,a5
	lea	vdp_data,a6
	lea	scra_h_posit,a3
	lea	mapwka,a4
	move.w	#$4000,d2		; scroll a vram address set
	bsr.w	mapwrt2
*	ei
	moveq	#19,d0			; ending color set
	bsr.w	colorset
	bsr.w	flashin
	bra.w	endingloop
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
edplaychk:
	move.b	edplayflag,d0
	bne.b	?jump2
	cmpi.w	#$90,playerwk+xposi
	bcc.b	?end
	addq.b	#word,edplayflag
	move.b	#1,plautoflag
	move.w	#$0800,swdata
	rts
?jump2:
	subq.b	#word,d0
	bne.b	?jump3
	cmpi.w	#$a0,playerwk+xposi
	bcs.b	?end
	addq.b	#word,edplayflag
	moveq	#0,d0
	move.b	d0,plautoflag
	move.w	d0,swdata
	move.w	d0,playerwk+mspeed
	move.b	#$81,playerflag
	move.b	#3,playerwk+patno
	move.w	#$0505,playerwk+mstno
	move.b	#3,playerwk+pattim
	rts
?jump3:
	subq.b	#word,d0
	bne.b	?jump4
	addq.b	#word,edplayflag
	move.w	#$a0,playerwk+xposi
	move.b	#endpl_act,playerwk+actno
	clr.w	playerwk+r_no0
*	clr.b	playerwk+r_no1
?jump4:

?end:
	rts
*------------------------------------------------------------------------------
endpl_timer	equ	$30
endpl:
	moveq	#0,d0
	move.b	r_no1(a0),d0
	move.w	endpl_move_tbl(pc,d0.w),d1
	jsr	endpl_move_tbl(pc,d1.w)
	jmp	actionsub
endpl_move_tbl:
	dc.w	endplinit-endpl_move_tbl
	dc.w	endplwait-endpl_move_tbl
	dc.w	endplmove-endpl_move_tbl
	dc.w	endplwait2-endpl_move_tbl
	dc.w	endplwait3-endpl_move_tbl
	dc.w	endplmove-endpl_move_tbl
	dc.w	endplwait4-endpl_move_tbl
	dc.w	endplmove-endpl_move_tbl

	dc.w	endplwait5-endpl_move_tbl
	dc.w	endplmove-endpl_move_tbl
endplinit:
	cmpi.b	#6,chaoscnt
	beq.b	?jump
	addi.b	#word*8,r_no1(a0)
	move.w	#216,endpl_timer(a0)
	rts
?jump:
	addq.b	#word,r_no1(a0)
	move.l	#endplpat,patbase(a0)
	move.w	#$03e1,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	clr.b	cddat(a0)
	move.b	#2,sprpri(a0)
	move.b	#0,patno(a0)
	move.w	#80,endpl_timer(a0)
endplwait:
	subq.w	#1,endpl_timer(a0)
	bne.b	?jump
	addq.b	#word,r_no1(a0)
	move.w	#$0001,mstno(a0)
	move.b	#edchaos_act,actwk10+actno
?jump:
	rts
endplwait2:
*カオスエメラルドが開ききったらフラッシュアウトする
	cmpi.w	#$2000,actwk10+length
	bne.b	?jump2
	move.w	#1,gameflag
	move.w	#30*3,endpl_timer(a0)
	addq.b	#word,r_no1(a0)
?jump2:
	rts
endplwait3:
*フラッシュアウトが終わったら画面を書き換える
	subq.w	#1,endpl_timer(a0)
	bne.b	?jump
	lea	actwk10,a1
	move.w	#$400/4-1,d1
?loop:
	clr.l	(a1)+
	dbra	d1,?loop
	move.w	#1,gameflag
	addq.b	#word,r_no1(a0)
	move.b	#01,mstno(a0)
	move.w	#1*60,endpl_timer(a0)
?jump:
	rts
endplwait4:
	subq.w	#1,endpl_timer(a0)
	bne.b	?jump
	addq.b	#word,r_no1(a0)
	move.w	#3*60,endpl_timer(a0)
	move.b	#2,mstno(a0)
	move.b	#rogo_act,actwk10+actno
?jump:
	rts
endplmove:
	lea	endplchg,a1
	jmp	patchg

*カオスエメラルドを６個持っていないとき
endplwait5:
	subq.w	#1,endpl_timer(a0)
	bne.b	?jump
	addq.b	#word,r_no1(a0)
	move.l	#endplpat,patbase(a0)
	move.w	#$03e1,sproffset(a0)
	move.b	#af_scra,actflg(a0)
	clr.b	cddat(a0)
	move.b	#2,sprpri(a0)
	move.b	#5,patno(a0)
	move.b	#2,mstno(a0)
	move.b	#rogo_act,actwk10+actno
	bra.b	endplmove
?jump:
	rts
*------------------------------------------------------------------------------
endplchg:
	dc.w	endplchg0-endplchg
	dc.w	endplchg1-endplchg
	dc.w	endplchg2-endplchg
endplchg0:
	dc.b	04-1	;timer
	dc.b	01,00,01,00,01,00,01,00,01,00,01,02,-6
endplchg1:
	dc.b	06-1	;timer
	dc.b	03,04,03,04,03,04,03,-6
endplchg2:
	dc.b	04-1	;timer
	dc.b	05,05,05,06,07,-2,01
*------------------------------------------------------------------------------
xposi_m		equ	$38
yposi_m		equ	$3a
length		equ	$3c
dirspeed	equ	$3e
*------------------------------------------------------------------------------
edchaos:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	edchaos_move_tbl(pc,d0.w),d1
	jsr	edchaos_move_tbl(pc,d1.w)
	jmp	actionsub
edchaos_move_tbl:
	dc.w	edchaosinit-edchaos_move_tbl
	dc.w	edchaosmove-edchaos_move_tbl
edchaosinit:
	cmpi.b	#02,playerwk+patno
	beq.b	?jump
	addq.l	#4,sp
	rts
?jump:
	move.w	playerwk+xposi,xposi(a0)
	move.w	playerwk+yposi,yposi(a0)
	movea.l	a0,a1
	moveq	#0,d3
	moveq	#1,d2
	moveq	#6-1,d1
?loop:
	move.b	#edchaos_act,(a1)	*actno
	addq.b	#word,r_no0(a1)
	move.l	#edchaospat,patbase(a1)
	move.w	#$03c5,sproffset(a1)
	move.b	#af_scra,actflg(a1)
	move.b	#1,sprpri(a1)
	move.w	xposi(a0),xposi_m(a1)
	move.w	yposi(a0),yposi_m(a1)
	move.b	d2,mstno(a1)
	move.b	d2,patno(a1)
	addq.b	#1,d2
	move.b	d3,direc(a1)
	addi.b	#256/6,d3
	lea	actwide(a1),a1
	dbra	d1,?loop
?worknai:
edchaosmove:
	move.w	dirspeed(a0),d0
	add.w	d0,direc(a0)
	move.b	direc(a0),d0
	jsr	sinset
	moveq	#0,d4
	move.b	length(a0),d4
	muls	d4,d1
	asr.l	#8,d1
	muls	d4,d0
	asr.l	#8,d0
	add.w	xposi_m(a0),d1
	add.w	yposi_m(a0),d0
	move.w	d1,xposi(a0)
	move.w	d0,yposi(a0)
	cmpi.w	#$2000,length(a0)
	beq.b	?jump2
	addi.w	#$20,length(a0)
?jump2:
	cmpi.w	#$2000,dirspeed(a0)
	beq.b	?jump3
	addi.w	#$20,dirspeed(a0)
?jump3:
	cmpi.w	#$140,yposi_m(a0)
	beq.b	?jump4
	subi.w	#$1,yposi_m(a0)
?jump4:
*	subq.b	#1,pattim(a0)
*	bpl.b	?jump5
*	move.b	#6-1,pattim(a0)
*	move.b	patno(a0),d0
*	move.b	#0,patno(a0)
*	tst.b	d0
*	bne.b	?jump5
*	move.b	mstno(a0),patno(a0)
*?jump5:
?end:
	rts

*------------------------------------------------------------------------------
rogotimer	equ	$30
rogo:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	rogo_move_tbl(pc,d0.w),d1
	jmp	rogo_move_tbl(pc,d1.w)
rogo_move_tbl:
	dc.w	rogo_init-rogo_move_tbl
	dc.w	rogo_move-rogo_move_tbl
	dc.w	rogo_die-rogo_move_tbl
rogo_init:
	addq.b	#word,r_no0(a0)
	move.w	#$ffe0,hposi(a0)
	move.w	#$00d8,vposi(a0)
	move.l	#rogopat,patbase(a0)
	move.w	#$05c5,sproffset(a0)
	move.b	#af_nomal,actflg(a0)
	move.b	#0,sprpri(a0)
rogo_move:
	cmpi.w	#$0c0,hposi(a0)
	beq.b	?jump2
	add.w	#$10,hposi(a0)
	bra.w	actionsub
?jump2:
	addq.b	#word,r_no0(a0)
	move.w	#2*60,rogotimer(a0)
rogo_die:
	subq.w	#1,rogotimer(a0)
	bpl.b	?jump
*	move.b	swdata1+1,d0
*	andi.b	#$70,d0			; abc button check
*	beq.b	?jump
	move.b	#enddemomd,gmmode
?jump:
	bra.w	actionsub

*------------------------------------------------------------------------------
*------------------------------------------------------------------------------
endplpat:
	dc.w	endplsp0-endplpat
	dc.w	endplsp1-endplpat
	dc.w	endplsp2-endplpat
	dc.w	endplsp3-endplpat
	dc.w	endplsp4-endplpat
	dc.w	endplsp5-endplpat
	dc.w	endplsp6-endplpat
	dc.w	endplsp7-endplpat
endplsp0	equ	$
; E01              Ｈサイズ 032 Ｖサイズ 040
	dc.b	$02

	dc.b	$ec,$0b,$00,$00,$f8
	dc.b	$0c,$0c,$00,$0c,$f0

endplsp1	equ	$
; E02              Ｈサイズ 032 Ｖサイズ 016
	dc.b	$01+2

	dc.b	$fc,$0d,$00,$10,$f0
; E01              Ｈサイズ 032 Ｖサイズ 040
	dc.b	$ec,$0b,$00,$00,$f8
	dc.b	$0c,$0c,$00,$0c,$f0

endplsp2	equ	$
; E03              Ｈサイズ 032 Ｖサイズ 040
	dc.b	$02

	dc.b	$ec,$09,$00,$18,$f8
	dc.b	$fc,$0e,$00,$1e,$f0

endplsp3	equ	$
; E04              Ｈサイズ 032 Ｖサイズ 040
	dc.b	$02

	dc.b	$ec,$09,$00,$2a,$f8
	dc.b	$fc,$0e,$00,$30,$f0

endplsp4	equ	$
; E05              Ｈサイズ 032 Ｖサイズ 040
	dc.b	$02

	dc.b	$ec,$09,$08,$2a,$f0
	dc.b	$fc,$0e,$08,$30,$f0

endplsp5	equ	$
; E06              Ｈサイズ 032 Ｖサイズ 040
	dc.b	$03

	dc.b	$ec,$06,$00,$3c,$f0
	dc.b	$ec,$06,$08,$3c,$00
	dc.b	$04,$0d,$00,$42,$f0

endplsp6	equ	$
; E07              Ｈサイズ 048 Ｖサイズ 072
	dc.b	$07

	dc.b	$dc-42,$0c,$00,$4a,$f0+8
	dc.b	$e4-42,$0f,$00,$4e,$e8+8
	dc.b	$e4-42,$05,$00,$5e,$08+8
	dc.b	$f4-42,$02,$00,$62,$08+8
	dc.b	$04-42+$100,$0c,$00,$65,$e8+8
	dc.b	$0c-42+$100,$08,$00,$69,$f0+8
	dc.b	$14-42+$100,$05,$00,$6c,$f0+8

endplsp7	equ	$
; E08              Ｈサイズ 176 Ｖサイズ 136
	dc.b	$18

	dc.b	$bc-60,$0f,$00,$70,$d8+32
	dc.b	$cc-60,$0b,$00,$80,$c0+32
	dc.b	$cc-60,$0b,$00,$8c,$f8+32-$100
	dc.b	$d4-60,$0b,$00,$98,$10+32
	dc.b	$dc-60,$0f,$00,$a4,$38+32
	dc.b	$c4-60,$00,$00,$b4,$d0+32
	dc.b	$bc-60,$05,$00,$b5,$f8+32-$100
	dc.b	$dc-60,$0f,$00,$b9,$d8+32
	dc.b	$ec-60,$0b,$00,$c9,$c0+32
	dc.b	$f4-60,$0f,$00,$d5,$18+32
	dc.b	$e4-60,$05,$00,$e5,$28+32
	dc.b	$fc-60,$02,$00,$e9,$38+32
	dc.b	$fc-60,$0f,$00,$ec,$d8+32
	dc.b	$f4-60,$0f,$00,$fc,$f8+32-$100
	dc.b	$ec-60,$08,$01,$0c,$f8+32-$100
	dc.b	$14-60+$100,$0d,$01,$0f,$10+32
	dc.b	$14-60+$100,$08,$01,$17,$f8+32-$100
	dc.b	$14-60+$100,$0f,$01,$1a,$b8+32
	dc.b	$1c-60+$100,$0d,$01,$2a,$d8+32
	dc.b	$1c-60+$100,$00,$01,$32,$08+32
	dc.b	$0c-60+$100,$04,$01,$33,$c0+32
	dc.b	$24-60+$100,$05,$01,$35,$a8+32
	dc.b	$34-60+$100,$0c,$01,$39,$a8+32
	dc.b	$2c-60+$100,$06,$01,$3d,$d8+32

*------------------------------------------------------------------------------
edchaospat:
	dc.w	edchaossp0-edchaospat
	dc.w	edchaossp1-edchaospat
	dc.w	edchaossp2-edchaospat
	dc.w	edchaossp3-edchaospat
	dc.w	edchaossp4-edchaospat
	dc.w	edchaossp5-edchaospat
	dc.w	edchaossp6-edchaospat
edchaossp0	equ	$
; FH01             Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$00,$f8

edchaossp1	equ	$
; H01              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$04,$f8

edchaossp2	equ	$
; H04              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$40,$10,$f8

edchaossp3	equ	$
; H06              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$20,$18,$f8

edchaossp4	equ	$
; H05              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$40,$14,$f8

edchaossp5	equ	$
; H02              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$08,$f8

edchaossp6	equ	$
; H03              Ｈサイズ 016 Ｖサイズ 016
	dc.b	$01

	dc.b	$f8,$05,$00,$0c,$f8

*------------------------------------------------------------------------------
rogopat:
	dc.w	rogosp0-rogopat
rogosp0	equ	$
; ROGO             Ｈサイズ 096 Ｖサイズ 032
	dc.b	$03

	dc.b	$f0,$0f,$00,$00,$d0
	dc.b	$f0,$0f,$00,$10,$f0
	dc.b	$f0,$0f,$00,$20,$10

*------------------------------------------------------------------------------
	end
