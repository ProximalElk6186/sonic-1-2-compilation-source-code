;;;	addsym
;;;	nolist
	include	equ.lib
	include	y_equ.lib
	include	macro.lib
;;;	list

	xref	colorset,sync,bitdev,boxwrt,alldevset
	xref	fadein,fadeout,soundset,fadeout1,bgmset,fadein1,colorset3
	xref	colorset2,scrinit,bitdevr,pause,random,scorewrt,scdcnv,mapdevr
	xref	action,patset,pcol,scol,scr_set,scroll,mapinit,mapwrt,colorset4
	xref	rot,rotinit,actsetchk,sprscr,sprmapset,sinset,mapwrt2
	xref	clchgctr,scoreinit,divdevwkclr,mapinittbl,actionsub
	xref	divdevset,divdevset2,divdevcnt,unlze,flashout1,flashin
	xref	zone1scd,zonecg
	xref	sysdirinit,sysdircnt,syspatchg	*,changeblockset
	xref	playpat,dualmodesub,dualmodesub2
	xref	playwrt,patchgmain,patchg,actwkchk

	xref	end_cg,air3_cg,rogo_cg	; fix
	xref	air2_cg,endnsonic_cg,endssonic_cg,endmiles_cg	; sprite

	xref	end_map00,end_map01,end_map02,end_map03
	xref	air3_map00,air_s_map00

	xref	sorakumo_cg
	xref	airplan_cg
	xref	f_flickycg
	xref	f_washicg
	xref	f_niwatoricg
	xref	y_emy_init3
	xref	y_sorakumo_init_tbl
	xref	y_airplan_init_tbl
	xref	frameout
	xref	frameout2
	xref	set_actwk2
	xref	speedset2
	xref	atariridesub
	xref	zone0escrset
	xref	fox_pt_chg
	xref	airplan_pg
	xref	f_flickypat

	xdef	ending
	xdef	y_end
	xdef	y_endkumo
	xdef	y_endplan
	xdef	y_endflky
	xdef	y_endsonic
	xdef	y_endprop
	xdef	pict_cor_tbl
	xdef	end_cor_tbl
	xdef	ssonic_cor_tbl
	xdef	scrb_cor_tbl
	xdef	miles_cor_tbl


flashwk		set	actwk03
endactwk	set	actwk04


play_kind	set	rotdir

playerflag	equ	$2a	;1: playerflag
actwkadr	equ	$3e

oya_adr_wk	set	$2c	;2:
map_cnt		set	$2e	;2:
set_timer	set	$30	;2:
total_cnt	set	$32	;2:
ride_flg	set	$34	;1:
flicky_cnt	set	$35	;1:
fox_patno	set	$36	;1:
fox_pattim	set	$37	;1:
timer_wk	set	$3c	;2:
endkumo_wk	set	$3e	;2:

;-------------------------------------------------------
;	ending
;-------------------------------------------------------
ending:
;	move.b	#$fd,d0			; sound clr set
;	bsr.w	soundset		; sound set
	memclr	actwk00,$2000/4-1
	memclr	ramf7,$100/4-1
	memclr	rame0+$e00,$100/4-1
	di
	tv_off

	move.w	#$100,z80busreq		; z80 bus request set
?loop:
	btst.b	#0,z80busreq
	bne.b	?loop
	filldma	$c000,$1000,$0000,1
;	filldma	$a000,$1000,$0000,1
	clr.l	vscroll
	clr.l	hscroll
	move.w	#$000,z80busreq		; z80 bus request reset

;	bsr.w	scrinit			; screen initiarize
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

*** CHECK SUPER SONIC ***
;	move.b	#$07,chaoscnt+1
;	move.w	#$02,playermode

	clr.b	ssonicflag
	cmpi.b	#$07,chaoscnt+1
	bne.b	?100
	cmpi.w	#$02,playermode
	beq.b	?100
	st.b	ssonicflag
	move.b	#-1,clchgflagss
	move.b	#15,clchgtimss		; color change timer
	move.w	#6*8,clchgcntss		; color change counter
?100:

	moveq	#$00,d0
	cmpi.w	#$02,playermode
	beq.b	?set_04
	tst.b	ssonicflag
	bne.b	?set_02
	bra	?set_00
?set_04:
	addq.w	#$02,d0
?set_02:
	addq.w	#$02,d0
?set_00:
	move.w	d0,play_kind

*** SET CHARACTOR ***
	bsr	set_playcg
	bsr	set_friendcg

	svram	$0156*$20		; $007f
	lea	air3_cg,a0		; plan ( fix )
	jsr	bitdev	;@@@	bsr.w	bitdev

	svram	$0328*$20		; $016b
	lea	end_cg,a0		; picture ( fix )
	jsr	bitdev	;@@@	bsr.w	bitdev

	svram	$0493*$20		; $006d
	lea	air2_cg,a0		; plan ( sprite )
	jsr	bitdev	;@@@	bsr.w	bitdev

	svram	airplan_vram*$20	; $004f
	lea	airplan_cg,a0		; ending cg set
	jsr	bitdev	;@@@	bsr.w	bitdev

	svram	sorakumo_vram*$20	; $0012
	lea	sorakumo_cg,a0		; ending cg set
	jsr	bitdev	;@@@	bsr.w	bitdev

	move.w	#$0e00,stageno

	ei

*** SET SOUND ***
	moveq	#$95-$100,d0		; ending bgm set
	jsr	bgmset	;@@@	bsr	bgmset

*** SET COLOR ***
	move.l	#$0eee0eee,d1
	lea	colorwk,a1
	moveq	#16*2*4/4-1,d0
?loop00:
	move.l	d1,(a1)+
	dbra	d0,?loop00

	lea	end_cor_tbl,a1
	lea	colorwk2,a2
	moveq	#16*2*4/4-1,d0
?loop0:
	move.l	(a1)+,(a2)+
	dbra	d0,?loop0

*** CLEAR ETC DATA ***
	clr.b	scrollshake
	moveq	#0,d0
	move.w	d0,editmode
	move.w	d0,gameflag
	move.w	d0,gametimer
	move.w	d0,scra_h_posit
	move.w	d0,scra_v_posit
	move.w	d0,scra_h_posi_crt
	move.w	d0,scra_v_posi_crt
	move.w	d0,scrb_h_posit
	move.w	#$0c8,scrb_v_posit
	move.l	d0,vscroll
	move.b	d0,scrb_h_count
	move.b	d0,scrb_v_count
	move.w	d0,logocnt
	move.w	d0,logotimer

	memclr	hscrollbuff,$400/4

	move.w	#$7fff,clchgtim		; color change timer

*** SET ACTION ***
	lea	endactwk,a1
	move.b	#y_end_act,(a1)
	move.b	#$06,r_no0(a1)
	move.w	#$60,timer_wk(a1)
	move.w	#$01,set_timer(a1)
	cmpi.w	#$04,play_kind
	bne.b	?200
	move.w	#$04*4,map_cnt(a1)
	move.w	#$100,timer_wk(a1)
?200:
	move.b	#endingint_fl,int_flg
	bsr.w	sync
	tv_on

*********************************************************
*							*
*	LOOP						*
*							*
*********************************************************
endingloop:
	move.b	#endingint_fl,int_flg
	bsr.w	sync
	addq.w	#1,gametimer

;	jsr	pause

	jsr	random
	jsr	action
	jsr	patset
	tst.b	logotimer+1
	beq.b	?100
	jsr	clchgctr	;@@@	bsr	clchgctr
?100:
	bsr	table

	tst.w	gameflag
	beq.w	endingloop
	rts


*********************************************************
*							*
*	STAFF ROLL					*
*							*
*********************************************************
table:
		tst.b	logotimer
		beq.w	?ret

		bsr.w	fadeout			; fade out
		lea	vdp_cmd,a6
		move.w	#$80*256+%00000100,(a6)	;h_int off
		move.w	#$82*256+%00110000,(a6)	;scroll_a base address = 0c000h
		move.w	#$84*256+%00000111,(a6)	;scroll_b base address = 0e000h
		move.w	#$90*256+%00000001,(a6)	;a,b_scroll (v_32,h_64)
		move.w	#$92*256+%00000000,(a6)	;window clear
		move.w	#$8b*256+%00000011,(a6)	;h_scroll a laster & v_scroll is all
		move.w	#$87*256+$00,(a6)	;back drop color = palet 2,0
		clr.b	waterflag

		move.w	#$8c*256+%10000001,(a6)	;none interres

		jsr	scrinit		;@@@		bsr.w	scrinit			; screen initiarize
		memclr	pbuffer,$400/4-1
		memclr	actwk00,$2000/4-1
		memclr	ramf7,$100/4-1
		memclr	rame0+$e00,$100/4-1


	*** CLEAR ETC DATA ***
		clr.b	scrollshake
		moveq	#0,d0
		move.w	d0,gameflag
		move.w	d0,gametimer
		move.w	d0,scra_h_posit
		move.w	d0,scra_v_posit
		move.w	d0,scra_h_posi_crt
		move.w	d0,scra_v_posi_crt
		move.w	d0,scrb_h_posit
		move.w	d0,scrb_v_posit
		move.l	d0,vscroll
		move.b	d0,scrb_h_count
		move.b	d0,scrb_v_count
		move.w	d0,logocnt
		move.w	d0,logotimer	

		memclr	hscrollbuff,$400/4

		moveq	#$9e-$100,d0
		jsr	soundset	;		bsr	soundset

		clr.w	colorwk2
		move.w	#$0eee,colorwk2+6*2
		move.w	#$00ee,colorwk2+16*2+6*2

		svram	$0001*$20		; $016b
		lea	cg_credit,a0		; ending cg set
		jsr	bitdev	;@@@		bsr.w	bitdev
		clr.w	slot_sts
	?loop1:
		jsr	scrinit		;@@@		bsr.w	scrinit			; screen initiarize
		bsr	disp_credit

		bsr	fadein

		move.w	#$18e,d0
		btst	#6,mdstatus
		beq.b	?loop0
		move.w	#$144,d0
	?loop0:
		move.b	#endingint_fl,int_flg
		bsr	sync
		dbra	d0,?loop0

		bsr	fadeout

		lea	credit_tbl,a1
		addq.w	#1,slot_sts
		move.w	slot_sts,d0
		lsl.w	#2,d0
		move.l	(a1,d0.w),d0
		bpl.s	?loop1

		bsr	fadeout

		jsr	scrinit		;@@@		bsr.w	scrinit			; screen initiarize

		svram	$0000*$20		; $016b
		lea	rogo_cg,a0		; ending cg set
		jsr	bitdev	;@@@		bsr.w	bitdev

		lea	rogo_map00,a0
		lea	workram,a1
		move.w	#$0000,d0
		jsr	mapdevr	;@@@		bsr.w	mapdevr

		boxset	workram,scrabase+11*64*2+12*2,16,06

		clr.w	slot_sts

		bsr	?set_color

		move.w	#60*1-1,d0
	?loop2:
		move.b	#endingint_fl,int_flg
		bsr	sync
		dbra	d0,?loop2

		move.w	#60*10-1,d6
	?loop3:
		move.b	#endingint_fl,int_flg
		bsr	sync

		addq.w	#$01,slot_sts
		bsr	?set_color

		cmpi.w	#17*2+60,slot_sts
		bcs.b	?loop3

		move.b	swdata1+1,d1
		andi.b	#$f0,d1
		bne.b	?to_logo
		dbra	d6,?loop3
	?to_logo:
		st.b	gameflag
		move.b	#logomd,gmmode
	?ret:
		rts



	?set_color:
		lea	colorwk+$02,a2
		move.w	slot_sts,d0
		cmpi.w	#18*2,d0
		bcc.b	?ret
		btst	#0,d0
		bne.b	?ret
		lsr.w	#1,d0
		move.b	?chg_tbl(pc,d0.w),d0
		mulu	#$0c*2,d0
		lea	?color_tbl(pc,d0.w),a1
		moveq	#$0c*2/4-1,d0
	?loop4:
		move.l	(a1)+,(a2)+
		dbra	d0,?loop4
		rts

	?chg_tbl:
		dc.b	0,1,2,3,4,3,2,1,0,5,6,7,8,7,6,5,0	; 17
	;;;	even
	?color_tbl:
		dc.w	$000,$026,$04e,$000,$000,$eee,$000,$ec8,$ea6,$e40,$000,$000
		dc.w	$000,$026,$04e,$000,$000,$eee,$000,$ec8,$ea6,$e60,$600,$000
		dc.w	$000,$026,$04e,$000,$000,$eee,$000,$ec8,$ea6,$e80,$a00,$400
		dc.w	$000,$026,$04e,$000,$000,$eee,$000,$ec8,$ea6,$ea0,$e00,$800
		dc.w	$000,$026,$04e,$000,$000,$eee,$000,$ec8,$ea6,$ec0,$e60,$e00
		dc.w	$000,$026,$06e,$000,$000,$eee,$000,$ec8,$ea6,$e40,$000,$000
		dc.w	$000,$026,$08e,$000,$000,$eee,$000,$ec8,$ea6,$e40,$000,$000
		dc.w	$000,$046,$0ce,$000,$000,$eee,$000,$ec8,$ea6,$e40,$000,$000
		dc.w	$000,$08e,$6ee,$000,$000,$eee,$000,$ec8,$ea6,$e40,$000,$000



*********************************************************
*							*
*	ENDING CONTROL ACTION				*
*							*
*********************************************************
y_end:
		addq.w	#$01,total_cnt(a0)
		cmpi.w	#$04,play_kind
		beq.b	?100
	*** CHECK SUPER SONIC ***
		cmpi.w	#$02,play_kind
		bne.b	?100
		st.b	ssonicflag
		move.w	#$100,plring
		move.b	#-1,clchgflagss
;		move.b	#15,clchgtimss		; color change timer
	?100:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_end_flashin-?act_tbl
		dc.w	y_end_wait-?act_tbl
		dc.w	y_end_flashout-?act_tbl
		dc.w	y_end_wait-?act_tbl
		dc.w	y_end_setpict-?act_tbl
		dc.w	y_end_float0-?act_tbl
		dc.w	y_end_float1-?act_tbl
		dc.w	y_end_kumoset-?act_tbl

	*************************************************
	*						*
	*	FLASH IN				*
	*						*
	*************************************************
	y_end_flashin:
		moveq	#$04,d0
		move.w	#$180,d1
		btst	#6,mdstatus
		beq.b	y_end_fade_set
		move.w	#$100,d1
	y_end_fade_set:
		lea	flashwk,a1
		move.b	#y_fade_act,(a1)
		move.b	d0,userflag(a1)
		addq.b	#word,r_no0(a0)
		move.w	d1,timer_wk(a0)
		rts

	*************************************************
	*						*
	*	WAIT					*
	*						*
	*************************************************
	y_end_wait:
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_next
		rts
	?to_next:
		addq.b	#word,r_no0(a0)
		rts

	*************************************************
	*						*
	*	FLASH OUT				*
	*						*
	*************************************************
	y_end_flashout:
		moveq	#$06,d0
		move.w	#$80,d1
		bra	y_end_fade_set

	*************************************************
	*						*
	*	SET PICTURE				*
	*						*
	*************************************************
	y_end_setpict:
		move.w	map_cnt(a0),d0
		cmpi.w	#$04*4,d0
		bcc.b	?to_sonicin
		addq.w	#$04,map_cnt(a0)
		clr.b	r_no0(a0)
		move.l	a0,-(sp)
		move.l	?map_tbl(pc,d0.w),a0
		lea	workram,a1
		move.w	#$0328,d0
		jsr	mapdevr	;@@@		bsr.w	mapdevr
		di
		boxset	workram,scrabase+08*64*2+14*2,12,09
		ei
		move.l	(sp)+,a0
		rts
	?map_tbl:
		dc.l	end_map00,end_map01,end_map02,end_map03

	?to_sonicin:
		move.w	#$02,logocnt	 ;for interrapt
		st.b	plautoflag
		st.b	logotimer+1

		lea	playerwk,a1
		move.w	play_kind,d0
		move.w	?jmp_tbl(pc,d0.w),d0
		jsr	?jmp_tbl(pc,d0.w)
		move.w	#$80,d1
		bsr	y_end_fade_set
		move.w	#$40,timer_wk(a0)
		rts


	?jmp_tbl:
		dc.w	?jmp_sonic-?jmp_tbl
		dc.w	?jmp_ssonic-?jmp_tbl
		dc.w	?jmp_miles-?jmp_tbl
	?jmp_sonic:
		moveq	#$08,d0
	?jmp_sonic0:
		move.b	#play00_act,(a1)
		move.b	#$81,playerflag(a1)
		rts
	?jmp_ssonic:
		moveq	#$0c,d0
		bra	?jmp_sonic0
	?jmp_miles:
		moveq	#$0e,d0
		move.b	#play20_act,(a1)
		move.b	#$81,playerflag(a1)
		move.b	#tail_act,actwk02
		move.w	a1,actwk02+actwkadr
		rts


	*************************************************
	*						*
	*	FLOAT					*
	*						*
	*************************************************
	y_end_float0:
		subq.w	#$01,timer_wk(a0)
		bpl.b	set_pl_float
		moveq	#$0a,d0
		move.w	#$80,d1
		bsr	y_end_fade_set
		move.w	#$c0,timer_wk(a0)
	set_pl_float:
		lea	playerwk,a1
		move.b	#15,mstno(a1)
		move.w	#$a0,xposi(a1)
		move.w	#$50,yposi(a1)
		cmpi.w	#$02,play_kind
		bne.b	?ret
	; SUPER SONIC
		move.b	#0,mstno(a1)
		move.w	#$1000,mspeed(a1)
	?ret:
		rts

	*************************************************
	*						*
	*	FLOAT					*
	*						*
	*************************************************
	y_end_float1:
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_kumoset
		moveq	#0,d4
		moveq	#0,d5
		move.w	#$0000,scra_hz
		move.w	#$0100,scra_vz
		bra	zone0escrset
	?to_kumoset:
		addq.b	#word,r_no0(a0)
		move.w	#$0100,timer_wk(a0)
		cmpi.w	#$04,play_kind
		bne.b	return
		move.w	#$0880,timer_wk(a0)
		btst	#6,mdstatus
		beq.b	return
		move.w	#$0660,timer_wk(a0)
	return:
		rts

	*************************************************
	*						*
	*	KUMO SET				*
	*						*
	*************************************************
	y_end_kumoset:
		btst	#6,mdstatus
		beq.b	?100
		cmpi.w	#$e40,total_cnt(a0)
		beq.b	?to_logo
		bra	?200
	?100:
		cmpi.w	#$1140,total_cnt(a0)
		beq.b	?to_logo
	?200:
		subq.w	#$01,timer_wk(a0)
		bne.b	?300
		lea	endplan_set_tbl,a2
		jsr	set_actwk2	;@@@		bsr	set_actwk2
	?300:
		bra	set_endkumo

	?to_logo:
		addq.b	#word,r_no0(a0)
		st.b	logotimer
		rts


*********************************************************
*							*
*	ENDPLAN						*
*							*
*********************************************************
cd_stop		set	3
pt_tim		set	$31	;1:
pt_cnt		set	$32	;2:
flicky_cnt	set	$35	;1:
fox_patno	set	$36	;1:
fox_pattim	set	$37	;1:
a3_xspeed	set	$38	;2:
a3_yspeed	set	$3a	;2:
timer_wk	set	$3c	;2:
endkumo_wk	set	$3e	;2:
y_endplan:
		jsr	fox_pt_chg	;@@@		bsr	fox_pt_chg
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_endplan_init-?act_tbl
		dc.w	y_endplan_move-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_endplan_init:
		lea	y_airplan_init_tbl,a1
		jsr	y_emy_init3	;@@@		bsr	y_emy_init3
		cmpi.w	#$02,playermode
		bne.b	?100
		move.b	#04,patno(a0)
		move.b	#01,mstno(a0)
	?100:

		move.w	#-$10,xposi(a0)
		move.w	#$c0,yposi(a0)
		move.w	#$0100,xspeed(a0)
		move.w	#-$0080,yspeed(a0)
		move.b	#20,flicky_cnt(a0)
		move.b	#$03,sprpri(a0)

		move.w	#$04,logocnt
		move.l	a0,-(sp)
		lea	air3_map00,a0
		cmpi.w	#$04,play_kind
		bne.b	?200
		lea	air_s_map00,a0
	?200:
		lea	workram,a1
		move.w	#$8156,d0
		jsr	mapdevr	;@@@		bsr.w	mapdevr
		move.l	(sp)+,a0
		move.w	#$c00,colorwk+$40

		jmp	actionsub	;@@@		bra	actionsub

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_endplan_move:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		jmp	actionsub	;@@@		bra	actionsub
	?act_tbl:
		dc.w	y_endplan_move0-?act_tbl
		dc.w	y_endplan_stop-?act_tbl
		dc.w	y_endplan_move1-?act_tbl
		dc.w	y_endplan_move2-?act_tbl
		dc.w	y_endplan_move3-?act_tbl
		dc.w	y_endplan_move4-?act_tbl

	y_endplan_move0:
		cmpi.w	#$a0,xposi(a0)
		beq.b	endplan_stop
		jsr	speedset2	;@@@		bsr	speedset2
	endplan_pchg:
		lea	airplan_pg,a1
		jmp	patchg	;@@@		bra	patchg

	endplan_stop:
		addq.b	#word,r_no1(a0)
		move.w	#$480,timer_wk(a0)
		btst	#6,mdstatus
		beq.b	?100
		move.w	#$3d0,timer_wk(a0)
	?100:
		move.w	#$40,pt_cnt(a0)
		st.b	endactwk+ride_flg
		clr.w	xspeed(a0)
		clr.w	yspeed(a0)
		bra	endplan_pchg

	*************************************************
	*						*
	*	STOP					*
	*						*
	*************************************************
	y_endplan_stop:
		bsr	set_endflky
		bsr	set_pl_posi
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_pchg
		bra	endplan_pchg
	?to_pchg:
		addq.b	#word,r_no1(a0)
		move.w	#$02,timer_wk(a0)
		clr.w	pt_cnt(a0)
		clr.b	patno(a0)
		cmpi.w	#$02,play_kind
		beq.b	?100
		move.b	#07,patno(a0)
		cmpi.w	#$04,play_kind
		bne.b	?100
		move.b	#24,patno(a0)
	?100:
		clr.b	mstno(a0)
		clr.b	patcnt(a0)
		clr.b	pattim(a0)
		move.l	#endplan_pt,patbase(a0)
		move.w	#$0000,sproffset(a0)
		jsr	dualmodesub
		subi.w	#$0014,xposi(a0)
		addi.w	#$0014,yposi(a0)
		bra	set_pl_posi2

	set_pl_posi:
		lea	playerwk,a1
		move.w	play_kind,d0
		move.w	?jmp_tbl(pc,d0.w),d0
		jmp	?jmp_tbl(pc,d0.w)

	?jmp_tbl:
		dc.w	?jmp_sonic-?jmp_tbl
		dc.w	?jmp_ssonic-?jmp_tbl
		dc.w	?jmp_miles-?jmp_tbl
	?jmp_sonic:
		move.w	yposi(a0),d0
		subi.w	#$1c,d0
	?jmp_sonic0:
		move.w	d0,yposi(a1)
		move.w	xposi(a0),xposi(a1)
		move.l	#$01000505,patno(a1)
		move.w	#$0100,pattim(a1)
		rts
	?jmp_ssonic:
		tst.w	pt_cnt(a0)
		beq.b	?100
		subq.w	#$01,pt_cnt(a0)
		addi.l	#$8000,xposi(a1)
		addq.w	#$01,yposi(a1)
		rts
	?100:
		move.w	#$c0,xposi(a1)
		move.w	#$90,yposi(a1)
		rts
	?jmp_miles:
		move.w	yposi(a0),d0
		subi.w	#$18,d0
		bra	?jmp_sonic0

	set_pl_posi2:
		tst.b	ssonicflag
		bne.w	return
	set_pl_posi20:
		lea	playerwk,a1
		move.w	#$200,xposi(a1)
		move.w	#$000,yposi(a1)
	?ret:
		rts


	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_endplan_move1:
		bsr	set_pl_posi2
		subq.w	#$01,timer_wk(a0)
		bpl.b	?200
		move.w	#$02,timer_wk(a0)
		move.w	pt_cnt(a0),d0
		cmpi.w	#28,d0
		bcc.b	?to_wait
		addq.w	#$01,pt_cnt(a0)

		move.w	play_kind,d1
		move.w	?pt_tbl(pc,d1.w),d1
		lea	?pt_tbl(pc,d1.w),a1
		move.b	(a1,d0.w),patno(a0)

;		move.b	?pt_tbl0(pc,d0.w),patno(a0)
;		tst.b	ssonicflag
;		beq.b	?100
;		move.b	?pt_tbl1(pc,d0.w),patno(a0)
;	?100:

		add.w	d0,d0
		add.w	d0,d0
		move.l	?move_tbl(pc,d0.w),d1
		move.w	d1,yposi(a0)
		swap	d1
		move.w	d1,xposi(a0)
	?200:
		rts
	?to_wait:
		addq.b	#word,r_no1(a0)
		move.w	#$60,timer_wk(a0)
		clr.b	pt_tim(a0)
		clr.w	pt_cnt(a0)
		rts

	?pt_tbl:
		dc.w	?pt_tbl0-?pt_tbl
		dc.w	?pt_tbl1-?pt_tbl
		dc.w	?pt_tbl2-?pt_tbl

	?pt_tbl0:
		dc.b	7,7,7,7
		dc.b	8,8,8,8,8,8,8
		dc.b	9,9,9
		dc.b	10,10,10
		dc.b	11,11,11,11,11,11,11,11,11,11,11
	;;;	even

	?pt_tbl1:
		dc.b	0,0,0,0
		dc.b	1,1,1,1,1,1,1
		dc.b	2,2,2
		dc.b	3,3,3
		dc.b	4,4,4,4,4,4,4,4,4,4,4
	;;;	even

	?pt_tbl2:
		dc.b	24,24,24,24
		dc.b	25,25,25,25,25,25,25
		dc.b	9,9,9
		dc.b	10,10,10
		dc.b	11,11,11,11,11,11,11,11,11,11,11
	;;;	even

	?move_tbl:
		dc.w	160,112
		dc.w	176,112
		dc.w	182,113
		dc.w	188,114
		dc.w	196,116
		dc.w	200,117
		dc.w	202,118
		dc.w	204,119
		dc.w	206,120
		dc.w	208,121
		dc.w	210,122
		dc.w	212,123
		dc.w	214,124
		dc.w	217,126
		dc.w	220,129
		dc.w	222,132
		dc.w	225,135
		dc.w	228,139
		dc.w	231,143
		dc.w	236,148
		dc.w	240,153
		dc.w	245,157
		dc.w	249,164
		dc.w	256,172
		dc.w	264,184
		dc.w	274,196
		dc.w	287,211
		dc.w	300,250


	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_endplan_move2:
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_next
		tst.b	ssonicflag
		beq.b	?ret
		subq.b	#$01,pt_tim(a0)
		bpl.b	?ret
		addq.b	#$03,pt_tim(a0)
		move.w	pt_cnt(a0),d0
		addq.w	#$04,pt_cnt(a0)
		cmpi.w	#30*4,d0
		bcc.b	?ret
		cmpi.w	#$03*4,d0
		bcs.b	?pl_ctr
	?spl_ctr:
		bsr	set_pl_posi20
		move.l	?move_tbl(pc,d0.w),d1
		move.w	d1,yposi(a0)
		swap	d1
		move.w	d1,xposi(a0)
		lsr.w	#2,d0
		move.b	?pt_tbl(pc,d0.w),patno(a0)
	?ret:
		rts
	?pl_ctr:
		move.l	?move_tbl(pc,d0.w),d0
		lea	playerwk,a1
		move.w	d0,yposi(a1)
		swap	d0
		move.w	d0,xposi(a1)
		rts

	?to_next:
		addq.b	#word,r_no1(a0)
		clr.w	timer_wk(a0)
		clr.w	pt_cnt(a0)
		lea	endprop_set_tbl,a2
		jsr	set_actwk2	;@@@		bsr	set_actwk2
		tst.b	ssonicflag
		bne.w	return
		lea	endsonic_set_tbl,a2
		jmp	set_actwk2	;@@@		bra	set_actwk2

	?pt_tbl:
		dc.b	18,18,18
		dc.b	18,18,18,18
		dc.b	19,19,19,19,19,19
		dc.b	20,20,20,20
		dc.b	21,21,21
		dc.b	22,22,22,22,22,22,22,22,22
	;;;	even

	?move_tbl:
		dc.w	192,144
		dc.w	176,145
		dc.w	168,146

		dc.w	155,150
		dc.w	153,152
		dc.w	152,153
		dc.w	153,154

		dc.w	155,156
		dc.w	159,158
		dc.w	164,160
		dc.w	172,162
		dc.w	183,165
		dc.w	196,168

		dc.w	211,171
		dc.w	222,174
		dc.w	232,176
		dc.w	239,178

		dc.w	244,181
		dc.w	249,184
		dc.w	252,187

		dc.w	254,190
		dc.w	255,192
		dc.w	256,194
		dc.w	257,197
		dc.w	258,200
		dc.w	258,204
		dc.w	257,209
		dc.w	253,215
		dc.w	249,222
		dc.w	249,280

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_endplan_move3:
		bsr	set_pl_posi20
		subq.w	#$01,timer_wk(a0)
		bpl.b	?100
		move.w	#$02,timer_wk(a0)
		move.w	pt_cnt(a0),d0
		cmpi.w	#$1c,d0
		bcc.b	?to_move4
		addq.w	#$04,pt_cnt(a0)
		lea	?add_tbl(pc,d0.w),a1
		move.w	(a1)+,d0
		add.w	d0,hscrollbuff

		move.w	(a1)+,d0
		add.w	d0,vscroll
	?100:
		rts
	?to_move4:
		addq.b	#word,r_no1(a0)
		bset	#cd_stop,cddat(a0)
		clr.b	pt_tim(a0)
		clr.w	pt_cnt(a0)
		rts

	?add_tbl:
		dc.w	-058,136
		dc.w	-012,034
		dc.w	-008,016
		dc.w	-004,008
		dc.w	-002,004
		dc.w	-001,002
		dc.w	-001,002



	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_endplan_move4:
		tst.b	ssonicflag
		beq.w	return
		move.b	#23,patno(a0)
		subq.b	#$01,pt_tim(a0)
		bpl.b	?ret
		addq.b	#$03,pt_tim(a0)
		move.w	pt_cnt(a0),d0
		cmpi.w	#8*4,d0
		bcc.b	?ret
		addq.w	#$04,pt_cnt(a0)
		move.l	?move_tbl(pc,d0.w),d1
		move.w	d1,yposi(a0)
		swap	d1
		move.w	d1,xposi(a0)
	?ret:
		rts

	?move_tbl:
		dc.w	152-$38,184-$30
		dc.w	136-$38,152-$30
		dc.w	124-$38,118-$30
		dc.w	116-$38,102-$30
		dc.w	110-$38,090-$30
		dc.w	107-$38,084-$30
		dc.w	105-$38,080-$30
		dc.w	104-$38,078-$30



*********************************************************
*							*
*	SONIC						*
*							*
*********************************************************
save_xposi	set	$30
save_yposi	set	$32
pt_cnt		set	$34
y_endsonic:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_endsonic_init-?act_tbl
		dc.w	y_endsonic_move-?act_tbl
		dc.w	y_endsonic_zoom-?act_tbl
		dc.w	y_endsonic_stay-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_endsonic_init:
		lea	y_sorakumo_init_tbl,a1
		jsr	y_emy_init3	;@@@		bsr	y_emy_init3
		move.l	#endplan_pt,patbase(a0)
		move.w	#$8000,sproffset(a0)
		move.b	#$01,sprpri(a0)
		jsr	dualmodesub
		move.b	#12,patno(a0)
		cmpi.w	#$04,play_kind
		bne.b	?100
		move.b	#15,patno(a0)
		move.w	#$a000,sproffset(a0)
	?100:
		move.w	#$00e8,d0
		move.w	d0,xposi(a0)
		move.w	d0,save_xposi(a0)
		move.w	#$0118,d0
		move.w	d0,yposi(a0)
		move.w	d0,save_yposi(a0)
		rts

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_endsonic_move:
		movea.w	oya_adr_wk(a0),a1
		btst	#cd_stop,cddat(a1)
		bne.b	ec_zoom_init
	y_endsonic_move0:
		move.w	save_xposi(a0),d0
		add.w	hscrollbuff,d0
		move.w	d0,xposi(a0)
		move.w	save_yposi(a0),d0
		sub.w	vscroll,d0
		move.w	d0,yposi(a0)
	y_endsonic_stay:
		jmp	actionsub	;@@@		bra	actionsub

	ec_zoom_init:
		addq.b	#word,r_no0(a0)
		clr.w	timer_wk(a0)
		jmp	actionsub	;@@@		bra	actionsub

	*************************************************
	*						*
	*	ZOOM					*
	*						*
	*************************************************
	y_endsonic_zoom:
		subq.w	#$01,timer_wk(a0)
		bpl.b	?100
		move.w	#$04,timer_wk(a0)
		move.w	pt_cnt(a0),d0
		cmpi.w	#$04,d0
		bcc.b	?to_stay
		addq.w	#$02,pt_cnt(a0)
		lea	?move_tbl(pc,d0.w),a1
		cmpi.w	#$02,play_kind
		bne.b	?50
		lea	?move_tbl1(pc,d0.w),a1
	?50:
		move.b	(a1)+,d0
		ext.w	d0
		add.w	d0,xposi(a0)
		move.b	(a1)+,d0
		ext.w	d0
		add.w	d0,yposi(a0)
		addq.b	#$01,patno(a0)
	?100:
		jmp	actionsub	;@@@		bra	actionsub
	?to_stay:
		addq.b	#word,r_no0(a0)
		jmp	actionsub	;@@@		bra	actionsub

	?move_tbl:
		dc.b	-$08,$00
		dc.b	-$44,-$38

	?move_tbl1:
		dc.b	-$08,$00
		dc.b	-$44-$0c,-$38-$08


*********************************************************
*							*
*	PROPERA						*
*							*
*********************************************************
y_endprop:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_endprop_init-?act_tbl
		dc.w	y_endprop_move-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_endprop_init:
		lea	y_sorakumo_init_tbl,a1
		jsr	y_emy_init3	;@@@		bsr	y_emy_init3
		move.l	#endplan_pt,patbase(a0)
		move.w	#$8000,sproffset(a0)
		move.b	#$03,sprpri(a0)
		jsr	dualmodesub
		move.b	#05,patno(a0)
		move.b	#$02,mstno(a0)
		move.w	#$010f,d0
		move.w	d0,xposi(a0)
		move.w	d0,save_xposi(a0)
		move.w	#$015e,d0
		move.w	d0,yposi(a0)
		move.w	d0,save_yposi(a0)
		rts

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_endprop_move:
		lea	endplan_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		bra	y_endsonic_move0





*********************************************************
*							*
*	KUMO						*
*							*
*********************************************************
y_endkumo:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_endkumo_init-?act_tbl
		dc.w	y_endkumo_move0-?act_tbl
		dc.w	y_endkumo_move1-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_endkumo_init:
		lea	y_sorakumo_init_tbl,a1
		jsr	y_emy_init3	;@@@		bsr	y_emy_init3
		move.w	sproffset(a0),d0
		andi.w	#$1fff,d0
		ori.w	#$6000,d0
		move.w	d0,sproffset(a0)
		move.b	#$60/2,sprhsize(a0)
		move.l	ranum,d0
		ror.l	#1,d0
		move.l	d0,ranum
		move.w	d0,d1
		andi.w	#$0003,d0
		move.b	?pt_tbl(pc,d0.w),patno(a0)
		add.w	d0,d0
		move.w	?spd_tbl(pc,d0.w),yspeed(a0)
		tst.b	endactwk+ride_flg
		beq.b	?100
		andi.w	#$00ff,d1
		move.w	d1,yposi(a0)
		move.w	#$150,xposi(a0)
		rts
	?100:
		andi.w	#$01ff,d1
		move.w	d1,xposi(a0)
		move.w	#$100,yposi(a0)
		rts
	?pt_tbl:
		dc.b	$00,$01,$02,$00
	?spd_tbl:
		dc.w	-$0300,-$0200,-$0100,-$0300

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_endkumo_move0:
		tst.b	endactwk+ride_flg
		beq.b	y_endkumo_move1
		addq.b	#word,r_no0(a0)
		move.w	yspeed(a0),xspeed(a0)
		clr.w	yspeed(a0)
	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_endkumo_move1:
		jsr	speedset2	;@@@		bsr	speedset2
		tst.b	endactwk+ride_flg
		beq.b	?100
		cmpi.w	#-$20,xposi(a0)
		blt.w	frameout_	;@@@		blt.w	frameout
		jmp	actionsub	;@@@		bra	actionsub
	?100:
		tst.w	yposi(a0)
		bmi.w	frameout_	;@@@		bmi.w	frameout
		jmp	actionsub	;@@@		bra	actionsub



*********************************************************
*							*
*	FLICKY						*
*							*
*********************************************************
add_spd		set	$2e
save_yposi	set	$32
y_endflky:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
	?act_tbl:
		dc.w	y_endflky_init-?act_tbl
		dc.w	y_endflky_move-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	y_endflky_init:
		lea	y_endflky_init_tbl,a1
		jsr	y_emy_init3	;@@@		bsr	y_emy_init3

		move.l	ranum,d0
		ror.l	#3,d0
		move.l	d0,ranum
		move.l	d0,d1

		andi.w	#$007f,d0
		move.w	#-$a0,d2
		add.w	d0,d2
		move.w	d2,xposi(a0)

		ror.l	#3,d1
		andi.w	#$00ff,d1
		moveq	#$08,d2
		add.w	d1,d2
		move.w	d2,yposi(a0)

		move.w	#$0100,xspeed(a0)
		moveq	#$0020,d0
		cmpi.w	#$20,d1
		bcs.b	?100
		neg.w	d0
	?100:
		move.w	d0,yspeed(a0)
		move.w	#$c0,timer_wk(a0)
		rts

	*************************************************
	*						*
	*	MOVE					*
	*						*
	*************************************************
	y_endflky_move:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jsr	?act_tbl(pc,d1.w)
		jsr	speedset2	;@@@		bsr	speedset2
		lea	endflky_pg,a1
		jsr	patchg	;@@@		bsr	patchg
		jmp	actionsub	;@@@		bra	actionsub

	?act_tbl:
		dc.w	y_endflky_move0-?act_tbl
		dc.w	y_endflky_stop-?act_tbl
		dc.w	y_endflky_move1-?act_tbl


	y_endflky_move0:
		subq.w	#$01,timer_wk(a0)
		bpl.b	?100
		addq.b	#word,r_no1(a0)
		move.w	yspeed(a0),add_spd(a0)
		clr.w	xspeed(a0)
		move.w	yposi(a0),save_yposi(a0)
		move.w	#$0080,yspeed(a0)
		move.w	#$180,timer_wk(a0)
	?100:
		rts

	y_endflky_stop:
		subq.w	#$01,timer_wk(a0)
		bmi.b	?to_move1
		move.w	yposi(a0),d0
		moveq	#-$04,d1
		cmp.w	save_yposi(a0),d0
		bcc.b	?100
		neg.w	d1
	?100:
		add.w	d1,yspeed(a0)
		rts
	?to_move1:
		addq.b	#word,r_no1(a0)
		move.w	#-$0100,xspeed(a0)
		move.w	add_spd(a0),yspeed(a0)
		move.w	#$c0,timer_wk(a0)
		rts

	y_endflky_move1:
		subq.w	#$01,timer_wk(a0)
		bmi.b	?frameout
		rts
	?frameout:
		addq.w	#$04,a7
frameout_:				;@@@
		jmp	frameout	;@@@		bra	frameout



*********************************************************
*							*
*	SET ENDKUMO					*
*							*
*********************************************************
set_endkumo:
		subq.w	#$01,set_timer(a0)
		bpl.b	?ret
		move.l	ranum,d0
		andi.w	#$001f,d0
		move.w	d0,set_timer(a0)
		lea	endkumo_set_tbl,a2
		jsr	set_actwk2	;@@@		bsr	set_actwk2
	?ret:
		rts

*********************************************************
*							*
*	SET FLICKY					*
*							*
*********************************************************
set_endflky:
		subq.w	#$01,set_timer(a0)
		bpl.b	?ret
		tst.b	flicky_cnt(a0)
		beq.b	?ret
		subq.b	#$01,flicky_cnt(a0)
		move.l	ranum,d0
		andi.w	#$000f,d0
		move.w	d0,set_timer(a0)
		lea	endflky_set_tbl,a2
		jsr	set_actwk2	;@@@		bsr	set_actwk2
	?ret:
		rts

*********************************************************
*							*
*	SET PLAYER CG					*
*							*
*********************************************************
set_playcg:
		move.w	play_kind,d0
		move.w	?set_tbl(pc,d0.w),d0
		jmp	?set_tbl(pc,d0.w)
	?set_tbl:
		dc.w	?sonic_set-?set_tbl
		dc.w	?ssonic_set-?set_tbl
		dc.w	?miles_set-?set_tbl
	?sonic_set:
		svram	$0019*$20		; $0087
		lea	endnsonic_cg,a0		; sonic ( sprite )
		jmp	bitdev	;@@@		bra.w	bitdev
	?ssonic_set:
		svram	$0019*$20		; $0085
		lea	endssonic_cg,a0		; super sonic ( sprite )
		jmp	bitdev	;@@@		bra.w	bitdev
	?miles_set:
		svram	$0019*$20		; $00b2
		lea	endmiles_cg,a0		; miles ( sprite )
		jmp	bitdev	;@@@		bra.w	bitdev

set_friendcg:
		move.w	play_kind,d0
		move.w	?set_tbl(pc,d0.w),d0
		jmp	?set_tbl(pc,d0.w)
	?set_tbl:
		dc.w	?sonic_set-?set_tbl
		dc.w	?ssonic_set-?set_tbl
		dc.w	?miles_set-?set_tbl
	?sonic_set:
		svram	$0594*$20		; $0010
		lea	f_flickycg,a0		; ending cg set
		jmp	bitdev	;@@@		bra.w	bitdev
	?ssonic_set:
		svram	$0594*$20		; $0010
		lea	f_washicg,a0		; ending cg set
		jmp	bitdev	;@@@		bra.w	bitdev
	?miles_set:
		svram	$0594*$20		; $0010
		lea	f_niwatoricg,a0		; ending cg set
		jmp	bitdev	;@@@		bra.w	bitdev

*********************************************************
*							*
*	COLOR TABLE					*
*							*
*********************************************************
end_cor_tbl:
	; SONIC COLOR
	dc.w	$0eee,$0000,$0a22,$0c42,$0e44,$0e66,$0eee,$0aaa
	dc.w	$0888,$0444,$08ae,$046a,$000e,$0008,$00ae,$008e
miles_cor_tbl:
	; SONIC COLOR
	dc.w	$0eee,$0000,$0a22,$0c42,$0e44,$0e66,$0eee,$0aaa
	dc.w	$0888,$0444,$08ae,$046a,$000e,$0008,$00ae,$008e
	; MILES COLOR
	dc.w	$0aee,$0000,$006c,$008e,$00ae,$08ce,$0eee,$0eca
	dc.w	$0ea8,$0a66,$046a,$0eec,$000e,$0006,$0000,$0000

scrb_cor_tbl:
	; SCROLL B COLOR
	dc.w	$0000,$0000,$0002,$0024,$0046,$0068,$008a,$00ce
	dc.w	$0eca,$0ea6,$0e80,$0e64,$0e40,$0c00,$0eee,$000e
kumo_cor_tbl:
	dc.w	$0e44,$0000,$0e64,$0e86,$0ea8,$0eca,$0eee,$04ee
	dc.w	$02ae,$006e,$002c,$0444,$0888,$0aaa,$00e0,$0ec0
pict_cor_tbl:
	; PICTURE COLOR
	dc.w	$0eee,$0000,$0222,$0444,$0666,$0888,$0aaa,$0ccc
	dc.w	$0eee,$0000,$0000,$0000,$0000,$0000,$0000,$0000
ssonic_cor_tbl:
	; PLAYER COLOR
	dc.w	$0eee,$0000,$04cc,$0aec,$0eee,$0eee,$0eee,$0aaa
	dc.w	$0888,$0444,$08ae,$046a,$000e,$0008,$00ae,$008e

*********************************************************
*							*
*	SET TABLE					*
*							*
*********************************************************
endkumo_set_tbl:
		dc.w	endkumo_wk
		dc.b	y_endkumo_act,0
endplan_set_tbl:
		dc.w	endkumo_wk
		dc.b	y_endplan_act,0
endflky_set_tbl:
		dc.w	endkumo_wk
		dc.b	y_endflky_act,0
endsonic_set_tbl:
		dc.w	endkumo_wk
		dc.b	y_endsonic_act,0
endprop_set_tbl:
		dc.w	endkumo_wk
		dc.b	y_endprop_act,0

*********************************************************
*							*
*	INITIAL TABLE					*
*							*
*********************************************************
y_endflky_init_tbl:
	dc.l	f_flickypat	; PATTERN DATA ADDRESS
	dc.w	$0594		; VRAM ADDRESS
	dc.b	af_scra		; SCROLL SYNCHRONIZE
	dc.b	2		; PRIORITY LEVEL
	dc.b	$10/2		; SPRITE H SIZE
	dc.b	0		; COLLISION DATA

*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
endflky_pg:
	dc.w	endflky_pg00-endflky_pg
endflky_pg00:
	dc.b	6-1	;timer
	dc.b	0,1,-1
;;;	even

endplan_pg:
	dc.w	endplan_pg00-endplan_pg
	dc.w	endplan_pg01-endplan_pg
	dc.w	endplan_pg02-endplan_pg
endplan_pg00:
	dc.b	4-1	;timer
	dc.b	0,0,1,-6
;;;	even
endplan_pg01:
	dc.b	4-1	;timer
	dc.b	1,1,1,1,1
	dc.b	2,2,2,2,2
	dc.b	3,3
	dc.b	4,-6
;;;	even
endplan_pg02:
	dc.b	2-1	;timer
	dc.b	5,6,-1
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
endplan_pt:
	dc.w	endplan_pt00-endplan_pt
	dc.w	endplan_pt01-endplan_pt
	dc.w	endplan_pt02-endplan_pt
	dc.w	endplan_pt03-endplan_pt
	dc.w	endplan_pt04-endplan_pt
	dc.w	endplan_pt05-endplan_pt
	dc.w	endplan_pt06-endplan_pt

	dc.w	endplans_pt00-endplan_pt	; with sonic
	dc.w	endplans_pt01-endplan_pt	; with sonic
	dc.w	endplans_pt02-endplan_pt	; with sonic
	dc.w	endplans_pt03-endplan_pt	; with sonic
	dc.w	endplans_pt04-endplan_pt	; with sonic

	dc.w	endnsonic_pt00-endplan_pt
	dc.w	endnsonic_pt01-endplan_pt
	dc.w	endnsonic_pt02-endplan_pt

	dc.w	endmiles_pt00-endplan_pt
	dc.w	endmiles_pt01-endplan_pt
	dc.w	endmiles_pt02-endplan_pt

	dc.w	endssonic_pt00-endplan_pt
	dc.w	endssonic_pt01-endplan_pt
	dc.w	endssonic_pt02-endplan_pt
	dc.w	endssonic_pt03-endplan_pt
	dc.w	endssonic_pt04-endplan_pt
	dc.w	endssonic_pt05-endplan_pt

	dc.w	endplanm_pt00-endplan_pt
	dc.w	endplanm_pt01-endplan_pt

pcg	set	$0019
acg	set	$0493
endplan_pt00:
; A1               Hsize 064 Vsize 032
	dc.b	$00,$07

	spno	$f0,$04,$0000+acg,$e0
	spno	$f8,$09,$0002+acg,$e0
	spno	$f0,$05,$0008+acg,$f8
	spno	$00,$04,$000c+acg,$f8
	spno	$f0,$04,$000e+acg,$08
	spno	$f8,$09,$0010+acg,$08
	spno	$08,$00,$0016+acg,$08

endplan_pt01:
; A2               Hsize 048 Vsize 024
	dc.b	$00,$04

	spno	$f4,$05,$0017+acg,$e8
	spno	$f4,$05,$001b+acg,$f8
	spno	$04,$04,$001f+acg,$f8
	spno	$f4,$06,$0021+acg,$08

endplan_pt02:
; A3               Hsize 040 Vsize 024
	dc.b	$00,$02

	spno	$f4,$0e,$0027+acg,$ec
	spno	$f4,$02,$0033+acg,$0c

endplan_pt03:
; A4               Hsize 040 Vsize 024
	dc.b	$00,$02

	spno	$f4,$0e,$0036+acg,$ec
	spno	$f4,$00,$0042+acg,$0c

endplan_pt04:
; A5               Hsize 040 Vsize 024
	dc.b	$00,$03

	spno	$fc,$05,$0043+acg,$ec
	spno	$f4,$09,$0047+acg,$fc
	spno	$04,$04,$004d+acg,$fc

endplan_pt05:
; P1               Hsize 032 Vsize 032
	dc.b	$00,$06

	spno	$f8,$00,$004f+acg,$f0
	spno	$00,$04,$0050+acg,$f0
	spno	$08,$08,$0052+acg,$f0
	spno	$f0,$08,$0055+acg,$f8
	spno	$f8,$04,$0058+acg,$00
	spno	$00,$00,$005a+acg,$08

endplan_pt06:
; P2               Hsize 032 Vsize 032
	dc.b	$00,$06

	spno	$00,$00,$184f+acg,$08
	spno	$f8,$04,$1850+acg,$00
	spno	$f0,$08,$1852+acg,$f8
	spno	$08,$08,$1855+acg,$f0
	spno	$00,$04,$1858+acg,$f0
	spno	$f8,$00,$185a+acg,$f0

endplans_pt00:
; A1               Hsize 064 Vsize 032
	dc.b	$00,$08

	spno	$e0,$06,$2000+pcg,$06	; NOMAL SONIC 1

	spno	$f0,$04,$0000+acg,$e0
	spno	$f8,$09,$0002+acg,$e0
	spno	$f0,$05,$0008+acg,$f8
	spno	$00,$04,$000c+acg,$f8
	spno	$f0,$04,$000e+acg,$08
	spno	$f8,$09,$0010+acg,$08
	spno	$08,$00,$0016+acg,$08

endplans_pt01:
; A2               Hsize 048 Vsize 024
	dc.b	$00,$05

	spno	$e7,$01,$2006+pcg,$04	; NOMAL SONIC 2

	spno	$f4,$05,$0017+acg,$e8
	spno	$f4,$05,$001b+acg,$f8
	spno	$04,$04,$001f+acg,$f8
	spno	$f4,$06,$0021+acg,$08

endplans_pt02:
; A3               Hsize 040 Vsize 024
	dc.b	$00,$04

	spno	$ed,$01,$2008+pcg,$fb	; NOMAL SONIC 3
	spno	$f5,$00,$200a+pcg,$05	; NOMAL SONIC 3

	spno	$f4,$0e,$0027+acg,$ec
	spno	$f4,$02,$0033+acg,$0c

endplans_pt03:
; A4               Hsize 040 Vsize 024
	dc.b	$00,$04

	spno	$ed,$01,$200b+pcg,$f8	; NOMAL SONIC 4
	spno	$f5,$00,$200d+pcg,$00	; NOMAL SONIC 4

	spno	$f4,$0e,$0036+acg,$ec
	spno	$f4,$00,$0042+acg,$0c

endplans_pt04:
; A5               Hsize 040 Vsize 024
	dc.b	$00,$04

	spno	$f1,$05,$200e+pcg,$f7	; NOMAL SONIC 5

	spno	$fc,$05,$0043+acg,$ec
	spno	$f4,$09,$0047+acg,$fc
	spno	$04,$04,$004d+acg,$fc

endplans_pt05:

endnsonic_pt00:
; S6               Hsize 032 Vsize 040
	dc.b	$00,$03

	spno	$00,$0b,$0012+pcg,$00
	spno	$08,$02,$001e+pcg,$18
	spno	$20,$04,$0021+pcg,$08

endnsonic_pt01:
; S7               Hsize 032 Vsize 048
	dc.b	$00,$04

	spno	$00,$08,$0023+pcg,$00
	spno	$08,$0e,$0026+pcg,$00
	spno	$20,$08,$0032+pcg,$08
	spno	$28,$04,$0035+pcg,$10

endnsonic_pt02:
; S8               Hsize 080 Vsize 104
	dc.b	$00,$0c

	spno	$00,$08,$0037+pcg,$08
	spno	$08,$0f,$003a+pcg,$00
	spno	$08,$0b,$004a+pcg,$20
	spno	$10,$06,$0056+pcg,$38
	spno	$28,$04,$005c+pcg,$00
	spno	$28,$06,$005e+pcg,$10
	spno	$28,$0f,$0064+pcg,$20
	spno	$28,$00,$0074+pcg,$40
	spno	$30,$06,$0075+pcg,$40
	spno	$48,$0c,$007b+pcg,$28
	spno	$50,$09,$007f+pcg,$38
	spno	$60,$04,$0085+pcg,$40

endmiles_pt00:
; M6               Hsize 032 Vsize 040
	dc.b	$00,$04

	spno	$00,$04,$0012+pcg,$08
	spno	$08,$01,$0014+pcg,$00
	spno	$08,$0a,$0016+pcg,$08
	spno	$20,$04,$001f+pcg,$08

endmiles_pt01:
; M7               Hsize 032 Vsize 048
	dc.b	$00,$03

	spno	$08,$08,$0021+pcg,$08
	spno	$10,$0e,$0024+pcg,$00
	spno	$28,$08,$0030+pcg,$08

endmiles_pt02:
; M8               Hsize 112 Vsize 104
	dc.b	$00,$13

	spno	$00,$08,$0033+pcg,$30
	spno	$08,$0f,$0036+pcg,$28
	spno	$18,$08,$0046+pcg,$48
	spno	$20,$0f,$0049+pcg,$48
	spno	$18,$03,$0059+pcg,$68
	spno	$38,$03,$005d+pcg,$68
	spno	$40,$0f,$0061+pcg,$48
	spno	$10,$00,$0071+pcg,$00
	spno	$20,$00,$0072+pcg,$00
	spno	$10,$0e,$0073+pcg,$08
	spno	$28,$00,$007f+pcg,$08
	spno	$38,$02,$0080+pcg,$00
	spno	$28,$0f,$0083+pcg,$28
	spno	$28,$05,$0093+pcg,$18
	spno	$38,$09,$0097+pcg,$10
	spno	$40,$02,$009d+pcg,$08
	spno	$48,$0a,$00a0+pcg,$10
	spno	$48,$05,$00a9+pcg,$28
	spno	$48,$07,$00ad+pcg,$38


endssonic_pt00:
; SS1              Hsize 024 Vsize 016
	dc.b	$00,$02

	spno	$f8,$04,$0000+pcg,$fc
	spno	$00,$08,$0002+pcg,$f4

endssonic_pt01:
; SS2              Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0005+pcg,$f8

endssonic_pt02:
; SS3              Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0009+pcg,$f8

endssonic_pt03:
; SS4              Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$000d+pcg,$f8

endssonic_pt04:
; SS5              Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$0011+pcg,$f8

endssonic_pt05:
; SS6              Hsize 112 Vsize 096
	dc.b	$00,$0f

	spno	$00,$00,$8015+pcg,$28
	spno	$08,$08,$8016+pcg,$20
	spno	$10,$0f,$8019+pcg,$18
	spno	$10,$05,$8029+pcg,$38
	spno	$20,$0b,$802d+pcg,$38
	spno	$28,$0f,$8039+pcg,$50
	spno	$30,$0f,$8049+pcg,$18
	spno	$40,$08,$8059+pcg,$38
	spno	$48,$0a,$805c+pcg,$00
	spno	$50,$04,$8065+pcg,$18
	spno	$58,$00,$8067+pcg,$18
	spno	$48,$0c,$8068+pcg,$38
	spno	$50,$05,$806c+pcg,$30
	spno	$50,$08,$8070+pcg,$40
	spno	$58,$04,$8073+pcg,$48

endplanm_pt00:
; A1               Hsize 064 Vsize 032
	dc.b	$00,$08

	spno	$e0,$06,$2000+pcg,$06	; NOMAL SONIC 1

	spno	$f0,$04,$0000+acg,$e0
	spno	$f8,$09,$005b+acg,$e0
	spno	$f0,$05,$0061+acg,$f8
	spno	$00,$04,$000c+acg,$f8
	spno	$f0,$04,$000e+acg,$08
	spno	$f8,$09,$0010+acg,$08
	spno	$08,$00,$0016+acg,$08

endplanm_pt01:
; A2               Hsize 048 Vsize 024
	dc.b	$00,$05

	spno	$e7,$01,$2006+pcg,$04	; NOMAL SONIC 2

	spno	$f4,$05,$0065+acg,$e8
	spno	$f4,$05,$0069+acg,$f8
	spno	$04,$04,$001f+acg,$f8
	spno	$f4,$06,$0021+acg,$08


rogo_map00:
; 1                Hsize 128 Vsize 048
	dc.b	$07,$01
	dc.w	$0001
	dc.w	$0001
	dc.b	$0a,$00,$18,$10,$00,$c1,$80,$06,$0a,$81,$40,$0b,$02,$00,$58,$88
	dc.b	$03,$86,$4c,$a4,$01,$c3,$40,$52,$01,$c0,$14,$21,$13,$c2,$80,$97
	dc.b	$fc
;;;	even












	ifnz	0


endplan_pt00:
; A1               Hsize 064 Vsize 032
	dc.b	$00,$06

	spno	$dc,$06,$0000+pcg,$06	; NOMAL SONIC 1
	spno	$dc,$06,$0000,$f8

	spno	$f0,$06,$0000+acg,$e0
	spno	$f8,$01,$0006+acg,$f0
	spno	$f0,$0e,$0008+acg,$f8
	spno	$f8,$01,$0014+acg,$18
	spno	$08,$00,$0016+acg,$08

endplan_pt01:
; A2               Hsize 048 Vsize 024
	dc.b	$00,$03

	spno	$e7,$01,$0061+pcg,$04	; NOMAL SONIC 2

	spno	$f4,$05,$0017+acg,$e8
	spno	$f4,$0e,$001b+acg,$f8

endplan_pt02:
; A3               Hsize 040 Vsize 024
	dc.b	$00,$04

	spno	$ed,$00,$0063+pcg,$fb	; NOMAL SONIC 3
	spno	$f5,$04,$0064+pcg,$fb	; NOMAL SONIC 3

	spno	$f4,$0e,$0027+acg,$ec
	spno	$f4,$02,$0033+acg,$0c

endplan_pt03:
; A4               Hsize 040 Vsize 024
	dc.b	$00,$04

	spno	$ed,$00,$0066+pcg,$f8	; NOMAL SONIC 4
	spno	$f5,$04,$0067+pcg,$f8	; NOMAL SONIC 4

	spno	$f4,$0e,$0036+acg,$ec
	spno	$f4,$00,$0042+acg,$0c

endplan_pt04:
; A5               Hsize 040 Vsize 024
	dc.b	$00,$04

	spno	$f1,$05,$0069+pcg,$f7	; NOMAL SONIC 5

	spno	$fc,$05,$0043+acg,$ec
	spno	$f4,$09,$0047+acg,$fc
	spno	$04,$04,$004d+acg,$fc

endplan_pt05:
; P1               Hsize 032 Vsize 032
	dc.b	$00,$06

	spno	$f8,$00,$004f+acg,$f0
	spno	$00,$04,$0050+acg,$f0
	spno	$08,$08,$0052+acg,$f0
	spno	$f0,$08,$0055+acg,$f8
	spno	$f8,$04,$0058+acg,$00
	spno	$00,$00,$005a+acg,$08

endplan_pt06:
; P2               Hsize 032 Vsize 032
	dc.b	$00,$06

	spno	$00,$00,$184f+acg,$08
	spno	$f8,$04,$1850+acg,$00
	spno	$f0,$08,$1852+acg,$f8
	spno	$08,$08,$1855+acg,$f0
	spno	$00,$04,$1858+acg,$f0
	spno	$f8,$00,$185a+acg,$f0

nsonic_pt00:
; S6               Hsize 032 Vsize 040
	dc.b	$00,$03

	spno	$00,$0b,$006d,$00
	spno	$08,$02,$0079,$18
	spno	$20,$04,$007c,$08

nsonic_pt01:
; S7               Hsize 032 Vsize 048
	dc.b	$00,$04

	spno	$00,$08,$007e,$00
	spno	$08,$0e,$0081,$00
	spno	$20,$08,$008d,$08
	spno	$28,$04,$0090,$10

nsonic_pt02:
; S8               Hsize 080 Vsize 104
	dc.b	$00,$0c

	spno	$00,$08,$0092,$08
	spno	$08,$0f,$0095,$00
	spno	$08,$0b,$00a5,$20
	spno	$10,$06,$00b1,$38
	spno	$28,$04,$00b7,$00
	spno	$28,$06,$00b9,$10
	spno	$28,$0f,$00bf,$20
	spno	$28,$00,$00cf,$40
	spno	$30,$06,$00d0,$40
	spno	$48,$0c,$00d6,$28
	spno	$50,$09,$00da,$38
	spno	$60,$04,$00e0,$40

ssonic_pt00:
; SS1              Hsize 024 Vsize 016
	dc.b	$00,$01

	spno	$f8,$09,$00e2,$f4

ssonic_pt01:
; SS2              Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$00e8,$f8

ssonic_pt02:
; SS3              Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$00ec,$f8

ssonic_pt03:
; SS4              Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$00f0,$f8

ssonic_pt04:
; SS5              Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$00f4,$f8

ssonic_pt05:
; SS6              Hsize 112 Vsize 096
	dc.b	$00,$0f

	spno	$00,$00,$80f8,$28
	spno	$08,$08,$80f9,$20
	spno	$10,$0f,$80fc,$18
	spno	$10,$05,$810c,$38
	spno	$20,$09,$8110,$38
	spno	$28,$0c,$8116,$50
	spno	$30,$0e,$811a,$18
	spno	$30,$0e,$8126,$38
	spno	$30,$0a,$8132,$58
	spno	$48,$0e,$813b,$00
	spno	$48,$04,$8147,$20
	spno	$50,$00,$8149,$20
	spno	$48,$09,$814a,$30
	spno	$58,$04,$8150,$30
	spno	$48,$06,$8152,$48

endplans_pt00:
; A1               Hsize 064 Vsize 032
	dc.b	$00,$05

	spno	$f0,$06,$0000,$e0
	spno	$f8,$01,$0006,$f0
	spno	$f0,$0e,$0008,$f8
	spno	$f8,$01,$0014,$18
	spno	$08,$00,$0016,$08

endplans_pt01:
; A2               Hsize 048 Vsize 024
	dc.b	$00,$02

	spno	$f4,$05,$0017,$e8
	spno	$f4,$0e,$001b,$f8

endplans_pt02:
; A3               Hsize 040 Vsize 024
	dc.b	$00,$02

	spno	$f4,$0e,$0027,$ec
	spno	$f4,$02,$0033,$0c

endplans_pt03:
; A4               Hsize 040 Vsize 024
	dc.b	$00,$02

	spno	$f4,$0e,$0036,$ec
	spno	$f4,$00,$0042,$0c

endplans_pt04:
; A5               Hsize 040 Vsize 024
	dc.b	$00,$03

	spno	$fc,$05,$0043,$ec
	spno	$f4,$09,$0047,$fc
	spno	$04,$04,$004d,$fc


	endif


	xdef	pre_title
	xdef	disp_creditx
	xdef	cg_credit

	include	table.asm

*------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end



