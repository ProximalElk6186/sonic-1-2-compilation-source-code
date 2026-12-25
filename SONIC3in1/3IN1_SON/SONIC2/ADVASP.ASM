
;;;	addsym
;;;	nolist
	include	equ.lib
	include macro.lib
;;;	list

	xdef	advasp0,advasp1
	xdef	y_fade
	xref	actionsub,frameout,frameout2,patchg,dualmodesub
	xref	fadein2,flashin2
	xref	boxwrt,bgmset,soundset
	xref	pict_cor_tbl
	xref	end_cor_tbl
	xref	ssonic_cor_tbl
	xref	scrb_cor_tbl
	xref	miles_cor_tbl

;------------------------------------------------------------------------------

sonicwk		set	actwk01
mileswk		set	actwk02
flashwk		set	actwk03
fadeinwk	set	actwk04
maskwk		set	actwk05
spkillwk	set	actwk06
handwk		set	actwk07
mhandwk		set	actwk08
flashinwk	set	actwk09
advasp1wk	set	actwk10
starwk		set	actwk11

move_timer	set	$2a	;2:
move_cnt	set	$2c	;2:
stop_flg	set	$2e	;1:
skip_flg	set	$2f	;1:
sdset_flg	set	$30	;1:

total_cnt	set	$34

r_sonic		set	$02
r_miles		set	$04
r_mask		set	$06
r_flash		set	$08
r_hand		set	$0a
r_star		set	$0c
r_spkill	set	$0e
r_mhand		set	$10


advasp0:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	advasp00_move_tbl(pc,d0.w),d1
	jmp	advasp00_move_tbl(pc,d1.w)
advasp00_move_tbl:
	dc.w	advasp00init-advasp00_move_tbl
	dc.w	sonic-advasp00_move_tbl
	dc.w	miles-advasp00_move_tbl
	dc.w	mask-advasp00_move_tbl
	dc.w	flash-advasp00_move_tbl
	dc.w	sonic_hand-advasp00_move_tbl
	dc.w	star-advasp00_move_tbl
	dc.w	spkill-advasp00_move_tbl
	dc.w	miles_hand-advasp00_move_tbl


*********************************************************
*							*
*	INITIAL						*
*							*
*********************************************************
advasp00init:
		addq.b	#word,r_no0(a0)
		move.l	#advasp0pat,patbase(a0)
		move.w	#$0150,sproffset(a0)
		move.b	#4,sprpri(a0)
		move.b	userflag(a0),r_no0(a0)
		bra	advasp0


*********************************************************
*							*
*	SONIC						*
*							*
*********************************************************
sonic:
		addq.w	#$01,total_cnt(a0)
		cmpi.w	#$120,total_cnt(a0)
		bcc.b	?100
		bsr	chk_skip
	?100:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
?act_tbl:
		dc.w	sonic_init-?act_tbl
		dc.w	sonic_wait0-?act_tbl
		dc.w	sonic_wait1-?act_tbl
		dc.w	sonic_move0-?act_tbl
		dc.w	adva_pchg-?act_tbl
		dc.w	sonic_handini-?act_tbl
		dc.w	sonic_milesset-?act_tbl
		dc.w	sonic_flashset-?act_tbl
		dc.w	sonic_starset-?act_tbl
		dc.w	sonic_cchg-?act_tbl

	*************************************************
	*						*
	*	INITIAL					*
	*						*
	*************************************************
	sonic_init:
		addq.b	#word,r_no1(a0)
		move.b	#05,patno(a0)
		move.w	#$80+144,hposi(a0)
		move.w	#$80+96,vposi(a0)
		lea	flashwk,a1
		move.b	#advasp0_act,(a1)
		move.b	#r_flash,userflag(a1)
		lea	maskwk,a1
		move.b	#advasp0_act,(a1)
		move.b	#r_mask,userflag(a1)
	; SET SOUND
		moveq	#$a7-$100,d0
		jmp	soundset	;@@@		bra	soundset

	*************************************************
	*						*
	*	WAITING FOR FADE IN OF EMBLE 		*
	*						*
	*************************************************
	sonic_wait0:
		cmpi.w	#$38,total_cnt(a0)
		bcc.b	?to_wait1
		rts
	?to_wait1:
		addq.b	#word,r_no1(a0)

	*** SET FADE IN ***
		lea	fadeinwk,a1
		move.b	#y_fade_act,(a1)
		move.b	#$00,userflag(a1)
	*** SET BGM ***
		st.b	sdset_flg(a0)
		moveq	#$99-$100,d0
		jmp	bgmset	;@@@		bra	bgmset

	*************************************************
	*						*
	*	WAITING FOR MOVEMENT OF SONIC		*
	*						*
	*************************************************
	sonic_wait1:
		cmpi.w	#$80,total_cnt(a0)
		bcc.b	?to_move0
		rts
	?to_move0:
		addq.b	#word,r_no1(a0)

	*** SET SONIC COLOR ***
		lea	sonic_cor_tbl,a1
		lea	colorwk+$00,a2
		moveq	#16-1,d6
	?loop0:
		move.w	(a1)+,(a2)+
		dbra	d6,?loop0

	*** SET MASK ACTION ***
	set_mask_act:
;		lea	maskwk,a1
;		move.b	#advasp0_act,(a1)
;		move.b	#r_mask,userflag(a1)

		lea	spkillwk,a1
		move.b	#advasp0_act,(a1)
		move.b	#r_spkill,userflag(a1)
		rts

	*************************************************
	*						*
	*	COMES UP				*
	*						*
	*************************************************
	sonic_move0:
		moveq	#$04*9,d2
		lea	sonic_move_tbl,a1
	sonic_move00:
		move.w	move_timer(a0),d0
		addq.w	#$01,d0
		move.w	d0,move_timer(a0)
		andi.w	#$0003,d0
		bne.b	?100
		move.w	move_cnt(a0),d1
		addq.w	#$04,d1
		cmp.w	d2,d1
		bcc.w	r1_add
		move.w	d1,move_cnt(a0)
		move.l	-4(a1,d1.w),d0
		move.w	d0,vposi(a0)
		swap	d0
		move.w	d0,hposi(a0)
	?100:
		bra	actionsub

	*************************************************
	*						*
	*	PATTERN CHANGE				*
	*						*
	*************************************************
	adva_pchg:
		lea	adva_pg,a1
		bsr	patchg
		bra	actionsub

	*************************************************
	*						*
	*	INITIAL OF SONIC HAND			*
	*						*
	*************************************************
	sonic_handini:
		addq.b	#word,r_no1(a0)
		move.b	#18,patno(a0)
	*** SET HAND ***
		lea	handwk,a1
		move.b	#advasp0_act,(a1)
		move.b	#r_hand,userflag(a1)
		bra	actionsub

	*************************************************
	*						*
	*	SET MILES				*
	*						*
	*************************************************
	sonic_milesset:
		cmpi.w	#$0c0,total_cnt(a0)
		bcs.b	?100
		addq.b	#word,r_no1(a0)
	*** SET MILES ***
		lea	mileswk,a1
		move.b	#advasp0_act,(a1)
		move.b	#r_miles,userflag(a1)
	?100:
		bra	actionsub

	*************************************************
	*						*
	*	SET FLASH IN				*
	*						*
	*************************************************
	sonic_flashset:
		cmpi.w	#$120,total_cnt(a0)
		bcs.b	?100
		addq.b	#word,r_no1(a0)
		clr.w	move_cnt(a0)
		st.b	skip_flg(a0)

	*** SET WHITE ***
		lea	colorwk+$40,a1
		move.w	#$eee,d0
		moveq	#16-1,d6
	?loop0:
		move.w	d0,(a1)+
		dbra	d6,?loop0

	*** SET FADE IN ***
		lea	flashinwk,a1
		move.b	#y_fade_act,(a1)	; FADE IN
		move.b	#$02,userflag(a1)

	*** SELECT SPRITE ***
		move.b	#advasp1_act,actwk10
	?100:
		bra	actionsub

	*************************************************
	*						*
	*	SET STAR				*
	*						*
	*************************************************
	sonic_starset:
		btst	#6,mdstatus
		beq.b	?100
		cmpi.w	#$190,total_cnt(a0)
		beq.b	?set_star
		bra	actionsub
	?100:
		cmpi.w	#$1d0,total_cnt(a0)
		beq.b	?set_star
		bra	actionsub
	?set_star:
	*** SET STAR ***
		lea	starwk,a1
		move.b	#advasp0_act,(a1)
		move.b	#r_star,userflag(a1)
		addq.b	#word,r_no1(a0)
		lea	spkillwk,a1
		bsr	frameout2
		bra	actionsub

	*************************************************
	*						*
	*	COLOR CHANGE				*
	*						*
	*************************************************
	sonic_cchg:
		move.b	systemtimer+3,d0
		andi.b	#$07,d0
		bne.b	?300
		move.w	move_cnt(a0),d0
		addq.w	#word,d0
		cmpi.w	#6*word,d0
		bcs.b	?200
		moveq	#$00,d0
	?200:
		move.w	d0,move_cnt(a0)
		move.w	?color_tbl(pc,d0.w),colorwk+32*word+5*word
	?300:
		bra	actionsub

	?color_tbl:
		dc.w	$e64,$e86,$e64,$ea8,$e64,$eca

	sonic_move_tbl:
		dc.w	$80+136,$80+080
		dc.w	$80+128,$80+064
		dc.w	$80+120,$80+048
		dc.w	$80+118,$80+038
		dc.w	$80+122,$80+030
		dc.w	$80+128,$80+026
		dc.w	$80+132,$80+025
		dc.w	$80+136,$80+024


*********************************************************
*							*
*	MILES						*
*							*
*********************************************************
miles:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
?act_tbl:
		dc.w	miles_init-?act_tbl
		dc.w	miles_move0-?act_tbl
		dc.w	adva_pchg-?act_tbl
		dc.w	miles_hand_set-?act_tbl
		dc.w	miles_ret-?act_tbl

	miles_init:
		addq.b	#word,r_no1(a0)
		move.w	#$80+88,hposi(a0)
		move.w	#$80+88,vposi(a0)
		move.b	#01,mstno(a0)
		rts

	miles_move0:
		moveq	#$04*8,d2
		lea	miles_move_tbl,a1
		bra	sonic_move00

	miles_hand_set:
		addq.b	#word,r_no1(a0)
	*** SET HAND ***
		lea	mhandwk,a1
		move.b	#advasp0_act,(a1)
		move.b	#r_mhand,userflag(a1)
	miles_ret:
		bra	actionsub

	miles_move_tbl:
		dc.w	$80+087,$80+072
		dc.w	$80+083,$80+056
		dc.w	$80+078,$80+044
		dc.w	$80+076,$80+038
		dc.w	$80+074,$80+034
		dc.w	$80+073,$80+033
		dc.w	$80+072,$80+032

*********************************************************
*							*
*	MASK						*
*							*
*********************************************************
mask:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
?act_tbl:
		dc.w	mask_init-?act_tbl
		dc.w	mask_wait-?act_tbl

	mask_init:
		move.b	#11,patno(a0)
		tst.b	mdstatus		; mega drive status (Japan or Us)
		bmi.b	?100
		move.b	#10,patno(a0)
	?100:
		move.b	#2,sprpri(a0)
		move.w	#$80+080+$50,hposi(a0)
		move.w	#$80+104,vposi(a0)
	r1_add:
		addq.b	#word,r_no1(a0)
	mask_wait:
		bra	actionsub


*********************************************************
*							*
*	SPRITE KILL					*
*							*
*********************************************************
spkill:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
?act_tbl:
		dc.w	spkill_init-?act_tbl
		dc.w	spkill_wait-?act_tbl

	spkill_init:
		addq.b	#word,r_no1(a0)
		move.w	#0,sproffset(a0)
		move.b	#17,patno(a0)
		move.b	#2,sprpri(a0)
		move.w	#$100,hposi(a0)
		move.w	#$0f0,vposi(a0)
	spkill_wait:
		bra	actionsub

*********************************************************
*							*
*	FLASH						*
*							*
*********************************************************
init	set	0
pchg	set	2
wait	set	4
pini	set	6
fadein	set	8
flash:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
?act_tbl:
		dc.w	flash_init-?act_tbl
		dc.w	adva_pchg-?act_tbl
		dc.w	flash_wait-?act_tbl
		dc.w	flash_pini-?act_tbl

	flash_init:
		addq.b	#word,r_no1(a0)
		move.b	#12,patno(a0)
		ori.w	#$8000,sproffset(a0)
		move.b	#2,mstno(a0)
		move.b	#1,sprpri(a0)
		move.w	#$80+128,hposi(a0)
		move.w	#$80+040,vposi(a0)
		move.w	#04,move_timer(a0)
		rts

	flash_wait:
		subq.w	#$01,move_timer(a0)
		bmi.b	?to_pini
		rts
	?to_pini:
		addq.b	#word,r_no1(a0)
		rts

	flash_pini:
		move.b	#pchg,r_no1(a0)
		move.b	#0,patcnt(a0)
		move.b	#0,pattim(a0)
		move.w	#06,move_timer(a0)

		move.w	move_cnt(a0),d0
		addq.w	#$04,d0
		cmpi.w	#$04*10,d0
		bcc.w	frameout
		move.w	d0,move_cnt(a0)
		move.l	?move_tbl-4(pc,d0.w),d0
		move.w	d0,vposi(a0)
		swap	d0
		move.w	d0,hposi(a0)
	; SET SOUND
		moveq	#$a7-$100,d0
		jmp	soundset	;@@@		bra	soundset

	?move_tbl:
		dc.w	$80+090,$80+114
		dc.w	$80+240,$80+120
		dc.w	$80+178,$80+177
		dc.w	$80+286,$80+034
		dc.w	$80+064,$80+099
		dc.w	$80+256,$80+096
		dc.w	$80+141,$80+187
		dc.w	$80+064,$80+043
		dc.w	$80+229,$80+135


*********************************************************
*							*
*	SONIC HAND					*
*							*
*********************************************************
sonic_hand:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
?act_tbl:
		dc.w	sonic_hand_init-?act_tbl
		dc.w	sonic_hand_move0-?act_tbl
		dc.w	sonic_hand_move1-?act_tbl

	sonic_hand_init:
		addq.b	#word,r_no1(a0)
		move.b	#09,patno(a0)
		move.b	#3,sprpri(a0)
		move.w	#$80+197,hposi(a0)
		move.w	#$80+063,vposi(a0)
	sonic_hand_move1:
		bra	actionsub

	sonic_hand_move0:
		moveq	#$04*4,d2
		lea	sonic_hand_move_tbl,a1
		bra	sonic_move00

	sonic_hand_move_tbl:
		dc.w	$80+195,$80+065
		dc.w	$80+192,$80+066
		dc.w	$80+193,$80+065

*********************************************************
*							*
*	MILES HAND					*
*							*
*********************************************************
miles_hand:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
?act_tbl:
		dc.w	miles_hand_init-?act_tbl
		dc.w	miles_hand_move0-?act_tbl
		dc.w	miles_hand_move1-?act_tbl

	miles_hand_init:
		addq.b	#word,r_no1(a0)
		move.b	#19,patno(a0)
		move.b	#3,sprpri(a0)
		move.w	#$80+143,hposi(a0)
		move.w	#$80+085,vposi(a0)
	miles_hand_move1:
		bra	actionsub

	miles_hand_move0:
		moveq	#$03*4,d2
		lea	miles_hand_move_tbl,a1
		bra	sonic_move00

	miles_hand_move_tbl:
		dc.w	$80+140,$80+080
		dc.w	$80+141,$80+081


*********************************************************
*							*
*	STAR						*
*							*
*********************************************************
star:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
?act_tbl:
		dc.w	star_init-?act_tbl
		dc.w	star_move0-?act_tbl

	star_init:
		addq.b	#word,r_no1(a0)
		move.b	#12,patno(a0)
		move.b	#5,sprpri(a0)
		move.w	#$80+240,hposi(a0)
		move.w	#$80+000,vposi(a0)
		move.b	#$03,mstno(a0)
		move.w	#140,move_timer(a0)
		bra	actionsub

	star_move0:
		subq.w	#$01,move_timer(a0)
		bmi.w	frameout
		subq.w	#$02,hposi(a0)
		addq.w	#$01,vposi(a0)
		lea	adva_pg,a1
		bsr	patchg
		bra	actionsub


*********************************************************
*							*
*	FADEIN						*
*							*
*********************************************************
fadetimer	set	$30	;1: HOW MANY TIMES
fadetimerb	set	$31	;1: HOW MANY TIMES
fadecnter	set	$32	;1: TOTAL COUNTER
coloradr	set	$34	;2: COLORWK ADDRESS OFFSET
colornum	set	$36	;2: HOW MANY COLORS
subadr		set	$3a	;4: SUBRUTIN ADDRESS
y_fade:
		moveq	#0,d0
		move.b	r_no0(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
?act_tbl:
		dc.w	fadein_act_init-?act_tbl
		dc.w	fadein_act_fade-?act_tbl

	fadein_act_init:
	; COLORWK ADDRESS OFFSET , COLOR NUMBER , TOTAL COUNTER , COLOR CHANGE TIMER
		addq.b	#word,r_no0(a0)
		moveq	#$00,d0
		move.b	userflag(a0),d0
		lea	fade_init_tbl,a1
		adda.w	(a1,d0.w),a1
		move.l	(a1)+,subadr(a0)	; SUBRUTIN ADDRESS
		move.l	(a1)+,a2		; COLOR DATA ADDRESS
		move.b	(a1)+,d0		; COLORWK ADDRESS OFFSET
		move.w	d0,coloradr(a0)
		lea	colorwk2,a3
		adda.w	d0,a3
		move.b	(a1)+,d0		; NUMBER OF COLOR
		move.w	d0,colornum(a0)
	?loop0:
		move.w	(a2)+,(a3)+
		dbra	d0,?loop0
		move.b	(a1)+,d0
		move.b	d0,fadetimer(a0)
		move.b	d0,fadetimerb(a0)
		move.b	(a1)+,fadecnter(a0)
		rts

	fadein_act_fade:
		subq.b	#$01,fadetimer(a0)
		bpl.b	?ret
		move.b	fadetimerb(a0),fadetimer(a0)
		subq.b	#$01,fadecnter(a0)
		bmi.w	frameout

		move.l	subadr(a0),a2	; READ SUBRUTIN

		movea.l	a0,a3		; a0 PUSH

		move.w	colornum(a0),d0
		move.w	coloradr(a0),d1
		lea	colorwk,a0
		adda.w	d1,a0
		lea	colorwk2,a1
		adda.w	d1,a1
	?loop0:
		jsr	(a2)
		dbra	d0,?loop0

		movea.l	a3,a0		; a0 POP
	?ret:
		rts


*********************************************************
*							*
*	COLOR TABLE					*
*							*
*********************************************************
fade_init_tbl:
	dc.w	emb_fade_tbl-fade_init_tbl
	dc.w	bg_flash_tbl-fade_init_tbl
	dc.w	pict_flashin_tbl-fade_init_tbl
	dc.w	pict_flashout_tbl-fade_init_tbl
	dc.w	sonic_flashin_tbl-fade_init_tbl
	dc.w	scrb_flashin_tbl-fade_init_tbl
	dc.w	ssonic_flashin_tbl-fade_init_tbl
	dc.w	miles_flashin_tbl-fade_init_tbl

	; COLORWK ADDRESS OFFSET , COLOR NUMBER , COLOR CHANGE TIMER , TOTAL COUNTER
emb_fade_tbl:
	dc.l	fadein2
	dc.l	emb_cor_tbl
	dc.b	16*2*3,16-1,2,7*3-1+1

bg_flash_tbl:
	dc.l	flashin3
	dc.l	bg_cor_tbl
	; COLORWK ADDRESS OFFSET , COLOR NUMBER , COLOR CHANGE TIMER , TOTAL COUNTER
	dc.b	16*2*2,16-1,4,8-1

pict_flashin_tbl:
	dc.l	flashin3
	dc.l	pict_cor_tbl
	; COLORWK ADDRESS OFFSET , COLOR NUMBER , COLOR CHANGE TIMER , TOTAL COUNTER
	dc.b	16*2*0,16-1,8,8-1

pict_flashout_tbl:
	dc.l	flashout3
	dc.l	pict_cor_tbl
	; COLORWK ADDRESS OFFSET , COLOR NUMBER , COLOR CHANGE TIMER , TOTAL COUNTER
	dc.b	16*2*0,16-1,8,8-1

sonic_flashin_tbl:
	dc.l	flashin3
	dc.l	end_cor_tbl
	; COLORWK ADDRESS OFFSET , COLOR NUMBER , COLOR CHANGE TIMER , TOTAL COUNTER
	dc.b	16*2*0,32-1,4,8-1

scrb_flashin_tbl:
	dc.l	flashin3
	dc.l	scrb_cor_tbl
	; COLORWK ADDRESS OFFSET , COLOR NUMBER , COLOR CHANGE TIMER , TOTAL COUNTER
	dc.b	16*2*2,32-1,4,8-1

ssonic_flashin_tbl:
	dc.l	flashin3
	dc.l	ssonic_cor_tbl
	; COLORWK ADDRESS OFFSET , COLOR NUMBER , COLOR CHANGE TIMER , TOTAL COUNTER
	dc.b	16*2*0,16-1,4,8-1

miles_flashin_tbl:
	dc.l	flashin3
	dc.l	miles_cor_tbl
	; COLORWK ADDRESS OFFSET , COLOR NUMBER , COLOR CHANGE TIMER , TOTAL COUNTER
	dc.b	16*2*0,32-1,4,8-1

sonic_cor_tbl:
	dc.w	$0e20,$0c00,$0e22,$0e44,$0e66,$0e88,$0eee,$0aaa
	dc.w	$0888,$0666,$0024,$0248,$08ae,$068c,$0000,$0000

bg_cor_tbl:
	dc.w	$0e20,$0e42,$0e64,$0ea6,$0eca,$0e64,$0eee,$00ea
	dc.w	$00c6,$00a2,$0280,$08ce,$06ae,$008c,$0468,$0000

emb_cor_tbl:
	dc.w	$0c00,$0000,$0c00,$0e44,$0e66,$0e88,$00ee,$00ae
	dc.w	$006a,$0026,$0eee,$0eaa,$000c,$0006,$0002,$00e8



*********************************************************
*							*
*	FLASH IN					*
*							*
*********************************************************
flashin3:
		move.b	(a1)+,d2
		andi.b	#$0e,d2
		move.b	(a0),d3
		cmp.b	d2,d3
		bls.b	?next_color
		subq.b	#$02,d3
		move.b	d3,(a0)
	?next_color:
		addq.w	#$01,a0
		move.b	(a1)+,d2
		move.b	d2,d3
		andi.b	#$e0,d2
		andi.b	#$0e,d3

		move.b	(a0),d4
		move.b	d4,d5
		andi.b	#$e0,d4
		andi.b	#$0e,d5

		cmp.b	d2,d4
		bls.b	?100
		subi.b	#$20,d4
	?100:

		cmp.b	d3,d5
		bls.b	?200
		subq.b	#$02,d5
	?200:
		or.b	d4,d5
		move.b	d5,(a0)+
		rts

*********************************************************
*							*
*	FLASH OUT					*
*							*
*********************************************************
flashout3:
		moveq	#$0e,d2
		move.b	(a0),d3
		and.b	d2,d3
		cmp.b	d2,d3
		bcc.b	?next_color
		addq.b	#$02,d3
		move.b	d3,(a0)
	?next_color:
		addq.w	#$01,a0

		move.b	(a0),d3
		move.b	d3,d4
		andi.b	#$e0,d3
		andi.b	#$0e,d4

		cmpi.b	#$e0,d3
		bcc.b	?100
		addi.b	#$20,d3
	?100:
		cmp.b	d2,d4
		bcc.b	?200
		addq.b	#$02,d4
	?200:
		or.b	d3,d4
		move.b	d4,(a0)+
		rts


*********************************************************
*							*
*	SET SKIP DATA					*
*							*
*********************************************************
chk_skip:
		tst.b	skip_flg(a0)
		bne.w	?ret
		move.b	swdata1+1,d0
		or.b	swdata2+1,d0
		andi.b	#$7f,swdata1+1
		andi.b	#$7f,swdata2+1
		andi.b	#$80,d0
*		bclr	#7,swdata1+1	; player1 switch data
		beq.w	?ret
		st.b	skip_flg(a0)
		move.b	#$10,r_no1(a0)
		move.b	#18,patno(a0)
		move.w	#$80+136,hposi(a0)
		move.w	#$80+024,vposi(a0)
	*** SET HAND ***
		lea	handwk,a1
		bsr	?set_init
		move.b	#advasp0_act,(a1)
		move.b	#r_hand,r_no0(a1)
		move.b	#2,sprpri(a1)
		move.b	#09,patno(a1)
		move.b	#$04,r_no1(a1)
		move.w	#$80+193,hposi(a1)
		move.w	#$80+065,vposi(a1)
	*** SET MILES ***
		lea	mileswk,a1
		bsr	?set_init
		move.b	#advasp0_act,(a1)
		move.b	#r_miles,r_no0(a1)
		move.b	#04,patno(a1)
		move.b	#$06,r_no1(a1)
		move.b	#3,sprpri(a1)
		move.w	#$80+72,hposi(a1)
		move.w	#$80+32,vposi(a1)
	*** SET MILES HAND ***
		lea	mhandwk,a1
		bsr	?set_init
		move.b	#advasp0_act,(a1)
		move.b	#r_mhand,r_no0(a1)
		move.b	#2,sprpri(a1)
		move.b	#19,patno(a1)
		move.b	#$04,r_no1(a1)
		move.w	#$80+141,hposi(a1)
		move.w	#$80+081,vposi(a1)
	*** SET MASK ***
		lea	maskwk,a1
		move.b	#advasp0_act,(a1)
		move.b	#r_mask,userflag(a1)
		bsr	set_mask_act
	*** SELECT SPRITE ***
		move.b	#advasp1_act,actwk10
	*** CLEAR FLASH ***
		lea	flashwk,a1
		bsr	frameout2

	*** SET EMBLEM COLOR ***
		lea	emb_cor_tbl,a1
		lea	colorwk+$60,a2
		moveq	#$20/4-1,d6
	?loop0:
		move.l	(a1)+,(a2)+
		dbra	d6,?loop0

	*** SET BACK GROUND COLOR ***
		lea	bg_cor_tbl,a1
		lea	colorwk+$40,a2
		moveq	#$20/4-1,d6
	?loop1:
		move.l	(a1)+,(a2)+
		dbra	d6,?loop1

	*** SET SONIC COLOR ***
		lea	sonic_cor_tbl,a1
		lea	colorwk+$00,a2
		moveq	#$20/4-1,d6
	?loop2:
		move.l	(a1)+,(a2)+
		dbra	d6,?loop2
	*** SET BGM ***
		tst.b	sdset_flg(a0)
		bne.b	?ret
		moveq	#$99-$100,d0
		jsr	bgmset	;@@@		bsr	bgmset
	?ret:
		rts

	?set_init:
		move.l	#advasp0pat,patbase(a1)
		move.w	#$0150,sproffset(a1)
		move.b	#4,sprpri(a1)
		rts


;------------------------------------------------------------------------------
advasp1:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	advasp1_move_tbl(pc,d0.w),d1
	jsr	advasp1_move_tbl(pc,d1.w)
	bra.w	actionsub
advasp1_move_tbl:
	dc.w	advasp1init-advasp1_move_tbl
	dc.w	advasp1move-advasp1_move_tbl
advasp1init:
	addq.b	#word,r_no0(a0)
	move.w	#$128,hposi(a0)
	move.w	#$14c,vposi(a0)
	move.l	#advasppat,patbase(a0)
	move.w	#$0000,sproffset(a0)
	bsr.w	dualmodesub
	andi.b	#1,advaselect
	move.b	advaselect,patno(a0)
advasp1move:
	moveq	#0,d2
	move.b	advaselect,d2
	move.b	swdata1+1,d0
	or.b	swdata2+1,d0
	btst	#0,d0	;@@@	btst.b	#0,d0		;up lever check
	beq.b	?jump
	subq.b	#1,d2
	bcc.b	?jump
	move.b	#2,d2
?jump:
	btst	#1,d0	;@@@	btst.b	#1,d0		;down lever check
	beq.b	?jump2
	addq.b	#1,d2
	cmpi.b	#3,d2
	bcs.b	?jump2
	moveq	#0,d2
?jump2:
	move.b	d2,patno(a0)
	move.b	d2,advaselect
	andi.b	#3,d0
	beq.b	?jump3
; SET SOUND
	moveq	#$cd-$100,d0
	jsr	soundset	;@@@	bsr	soundset
?jump3:
*	moveq	#0,d0
*	move.b	advaselect,d0
*	move.w	d0,vsgameflag
	rts





*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
adva_pg:
	dc.w	sonic_pg00-adva_pg
	dc.w	miles_pg00-adva_pg
	dc.w	flash_pg00-adva_pg
	dc.w	star_pg00-adva_pg
sonic_pg00:
	dc.b	2-1	;timer
	dc.b	05,06,07,08,-6
;;;	even
miles_pg00:
	dc.b	2-1	;timer
	dc.b	00,01,02,03,04,-6
;;;	even
flash_pg00:
	dc.b	2-1	;timer
	dc.b	12,13,14,13,12,-6
;;;	even
star_pg00:
	dc.b	4-1	;timer
	dc.b	12,15,-1
;;;	even

*********************************************************
*							*
*	PATTERN TABLE					*
*							*
*********************************************************
advasp0pat:
	dc.w	miles_pt00-advasp0pat
	dc.w	miles_pt01-advasp0pat
	dc.w	miles_pt02-advasp0pat
	dc.w	miles_pt03-advasp0pat
	dc.w	miles_pt04-advasp0pat
	dc.w	sonic_pt00-advasp0pat
	dc.w	sonic_pt01-advasp0pat
	dc.w	sonic_pt02-advasp0pat
	dc.w	sonic_pt03-advasp0pat
	dc.w	hand_pt00-advasp0pat
	dc.w	sp_pt00-advasp0pat
	dc.w	sp_pt01-advasp0pat	; with TM
	dc.w	flash_pt00-advasp0pat
	dc.w	flash_pt01-advasp0pat
	dc.w	flash_pt02-advasp0pat
	dc.w	flash_pt03-advasp0pat
	dc.w	tm_pt00-advasp0pat
	dc.w	mask_pt00-advasp0pat
	dc.w	hand2_pt00-advasp0pat
	dc.w	m_hand_pt00-advasp0pat

miles_pt00:
; 1                Hsize 080 Vsize 080
	dc.b	$00,$06

	spno	$10,$0c,$a000,$30
	spno	$18,$0f,$a004,$18
	spno	$18,$0b,$a014,$38
	spno	$38,$04,$a020,$20
	spno	$40,$00,$a022,$28
	spno	$38,$0e,$a023,$30

miles_pt01:
; 2                Hsize 096 Vsize 080
	dc.b	$00,$09

	spno	$10,$04,$a02f,$48
	spno	$18,$0f,$a031,$20
	spno	$18,$0b,$a041,$40
	spno	$18,$01,$a04d,$58
	spno	$38,$01,$a04f,$00
	spno	$38,$0e,$a051,$08
	spno	$38,$0a,$a05d,$28
	spno	$38,$05,$a066,$40
	spno	$38,$00,$a06a,$50

miles_pt02:
; 3                Hsize 096 Vsize 080
	dc.b	$00,$08

	spno	$10,$0a,$a06b,$28
	spno	$18,$0d,$a074,$40
	spno	$28,$0f,$a07c,$08
	spno	$28,$0f,$a08c,$28
	spno	$28,$07,$a09c,$48
	spno	$28,$01,$a0a4,$58
	spno	$48,$0c,$a0a6,$10
	spno	$48,$04,$a0aa,$30

miles_pt03:
; 4                Hsize 096 Vsize 080
	dc.b	$00,$0d

	spno	$10,$00,$a0ac,$20
	spno	$10,$0e,$a0ad,$28
	spno	$10,$00,$a0b9,$48
	spno	$18,$09,$a0ba,$48
	spno	$20,$04,$a0c0,$10
	spno	$38,$00,$a0c2,$00
	spno	$28,$0e,$a0c3,$08
	spno	$28,$0e,$a0cf,$28
	spno	$28,$06,$a0db,$48
	spno	$28,$00,$a0e1,$58
	spno	$40,$0d,$a0e2,$10
	spno	$40,$05,$a0ea,$30
	spno	$40,$08,$a0ee,$40

miles_pt04:
; 5                Hsize 096 Vsize 080
	dc.b	$00,$0d

	spno	$08,$04,$a0f1,$40
	spno	$10,$00,$b0ac,$18
	spno	$10,$0e,$a0f3,$20
	spno	$10,$0d,$a0ff,$40
	spno	$20,$00,$a107,$58
	spno	$20,$04,$a108,$40
	spno	$28,$00,$a10a,$08
	spno	$28,$0f,$a10b,$10
	spno	$38,$05,$a11b,$00
	spno	$28,$0f,$a11f,$30
	spno	$28,$01,$a12f,$50
	spno	$48,$0c,$a131,$10
	spno	$48,$04,$a135,$30



sonic_pt00:
; 1                Hsize 096 Vsize 096
	dc.b	$00,$0d

	spno	$08,$0c,$8137,$20
	spno	$10,$00,$813b,$40
	spno	$10,$0f,$813c,$08
	spno	$30,$0d,$814c,$00
	spno	$18,$02,$8154,$00
	spno	$10,$0b,$8157,$28
	spno	$28,$00,$8163,$40
	spno	$30,$00,$8164,$48
	spno	$30,$0d,$8165,$20
	spno	$40,$00,$816d,$08
	spno	$40,$0d,$816e,$10
	spno	$40,$05,$8176,$30
	spno	$30,$02,$817a,$40

sonic_pt01:
; 2                Hsize 096 Vsize 096
	dc.b	$00,$0d

	spno	$08,$0c,$817d,$18
	spno	$08,$07,$8181,$38
	spno	$10,$00,$8189,$48
	spno	$20,$0f,$818a,$00
	spno	$18,$00,$819a,$08
	spno	$10,$05,$819b,$10
	spno	$10,$0a,$819f,$20
	spno	$28,$0f,$81a8,$20
	spno	$28,$07,$81b8,$40
	spno	$40,$08,$81c0,$08
	spno	$50,$01,$81c3,$08
	spno	$48,$0a,$81c5,$10
	spno	$48,$0d,$81ce,$28

sonic_pt02:
; 3                Hsize 096 Vsize 096
	dc.b	$00,$0f

	spno	$08,$0c,$81d6,$28
	spno	$08,$00,$81da,$48
	spno	$18,$03,$81db,$10
	spno	$10,$0f,$81df,$18
	spno	$10,$0f,$81ef,$38
	spno	$10,$00,$81ff,$58
	spno	$28,$00,$8200,$58
	spno	$38,$00,$8201,$10
	spno	$30,$0d,$8202,$18
	spno	$30,$0d,$820a,$38
	spno	$40,$00,$8212,$20
	spno	$40,$01,$8213,$28
	spno	$40,$0e,$8215,$30
	spno	$40,$02,$8221,$50
	spno	$38,$01,$8224,$58

sonic_pt03:
; 4                Hsize 096 Vsize 096
	dc.b	$00,$0d

	spno	$08,$0f,$8226,$28
	spno	$10,$00,$8236,$20
	spno	$18,$07,$8237,$18
	spno	$08,$07,$823f,$48
	spno	$10,$00,$8247,$58
	spno	$38,$04,$8248,$18
	spno	$28,$0f,$824a,$28
	spno	$28,$09,$825a,$48
	spno	$38,$05,$8260,$48
	spno	$40,$01,$8264,$58
	spno	$48,$04,$8266,$28
	spno	$50,$00,$8268,$30
	spno	$48,$0d,$8269,$38

hand_pt00:
; HAND1            Hsize 040 Vsize 048
	dc.b	$00,$03

	spno	$00,$0d,$8271,$08
	spno	$10,$09,$8279,$08
	spno	$20,$05,$827f,$10

sp_pt00:
; SP1              Hsize 056 Vsize 008
	dc.b	$00,$06

	spno	$00,$0c,$e283,$b0
	spno	$00,$08,$e287,$d0

	spno	$00,$08,$e28a,$18
	spno	$00,$0c,$e28d,$30

	spno	$00,$0c,$0010,$e8
	spno	$00,$04,$0010,$08

sp_pt01:
	dc.b	$00,$07

	spno	$00,$0c,$e283,$b0
	spno	$00,$08,$e287,$d0

	spno	$00,$08,$e28a,$18
	spno	$00,$0c,$e28d,$30

	spno	$00,$0c,$0010,$e8
	spno	$00,$04,$0010,$08

	spno	$08,$04,$e2a0,$58	 ;TM


flash_pt00:
; S1               Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$2291,$fc

flash_pt01:
; S2               Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$2292,$f8

flash_pt02:
; S3               Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$2296,$f4

flash_pt03:
; S4               Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$229f,$fc

tm_pt00:
; TM               Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$fc,$04,$82a0,$f8

mask_pt00:
	dc.b	$00,$04

	spno	$00,$03,$0000,$08
	spno	$00,$03,$0000,$00
	spno	$20,$03,$0000,$08
	spno	$20,$03,$0000,$00

hand2_pt00:
; HAND2.           Hsize 016 Vsize 008
	dc.b	$00,$0e

	spno	$08,$0f,$8226,$28
	spno	$10,$00,$8236,$20
	spno	$18,$07,$8237,$18
	spno	$08,$07,$823f,$48
	spno	$10,$00,$8247,$58
	spno	$38,$04,$8248,$18
	spno	$28,$0f,$824a,$28
	spno	$28,$09,$825a,$48
	spno	$38,$05,$8260,$48
	spno	$40,$01,$8264,$58
	spno	$48,$04,$8266,$28
	spno	$50,$00,$8268,$30
	spno	$48,$0d,$8269,$38

	spno	$48,$04,$82a2,$20

m_hand_pt00:
; M-HAND           Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$00,$06,$a2a4,$08



_	set	$402
advasppat:
	dc.w	advasp00-advasppat
	dc.w	advasp01-advasppat
	dc.w	advasp02-advasppat
advasp00:
; 1P2P             Hsize 088 Vsize 024
	dc.b	$00,$08

	spno	$f4,$00,$6000+_,$d4
	spno	$f4,$0c,$6001+_,$e4
	spno	$f4,$04,$6005+_,$04
	spno	$04,$00,$0007+_,$d4
	spno	$04,$0c,$0001+_,$e4
	spno	$04,$04,$0005+_,$04
	spno	$04,$04,$0008+_,$1c
_	set	$150
	spno	$f4,$04,$62aa+_,$bc


_	set	$402
advasp01:
; 1P2P             Hsize 088 Vsize 024
	dc.b	$00,$08

	spno	$f4,$00,$0000+_,$d4
	spno	$f4,$0c,$0001+_,$e4
	spno	$f4,$04,$0005+_,$04
	spno	$04,$00,$6007+_,$d4
	spno	$04,$0c,$6001+_,$e4
	spno	$04,$04,$6005+_,$04
	spno	$04,$04,$6008+_,$1c
_	set	$150
	spno	$04,$04,$62aa+_,$bc

_	set	$680-$10
advasp02:
; OPTION           Hsize 088 Vsize 024
	dc.b	$00,$08

	spno	$f8,$00,$602c+_,$e0-4
	spno	$f8,$00,$602d+_,$e8-4
	spno	$f8,$00,$6031+_,$f0-4
	spno	$f8,$00,$6026+_,$f8-4
	spno	$f8,$00,$602c+_,$00-4
	spno	$f8,$00,$602b+_,$08-4
	spno	$f8,$00,$6030+_,$10-4
_	set	$150
	spno	$f8,$04,$62aa+_,$bc

	end






























;;;	addsym
;;;	nolist
	include	equ.lib
	include macro.lib
;;;	list

	xdef	advasp0,advasp1
	xref	actionsub,frameout,patchg,dualmodesub

;------------------------------------------------------------------------------
advasp0:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	advasp00_move_tbl(pc,d0.w),d1
	jmp	advasp00_move_tbl(pc,d1.w)
advasp00_move_tbl:
	dc.w	advasp00init-advasp00_move_tbl
	dc.w	sonic-advasp00_move_tbl
	dc.w	miles-advasp00_move_tbl
	dc.w	mask_l-advasp00_move_tbl
	dc.w	mask_r-advasp00_move_tbl
	dc.w	flash-advasp00_move_tbl
	dc.w	sonic_hand-advasp00_move_tbl
	dc.w	fadein_act-advasp00_move_tbl
	dc.w	star-advasp00_move_tbl


*********************************************************
*							*
*	INITIAL						*
*							*
*********************************************************
advasp00init:
	addq.b	#word,r_no0(a0)
	move.l	#advasppat,patbase(a0)
	move.w	#$0158,sproffset(a0)
	move.b	#4,sprpri(a0)
	move.b	userflag(a0),r_no0(a0)
	bra	advasp0


*********************************************************
*							*
*	SONIC						*
*							*
*********************************************************
sonic:
		addq.w	#$01,total_cnt(a0)
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
?act_tbl:
		dc.w	sonic_init-?act_tbl
		dc.w	sonic_wait-?act_tbl
		dc.w	sonic_move0-?act_tbl
		dc.w	adva_pchg-?act_tbl
		dc.w	sonic_handini-?act_tbl
		dc.w	sonic_flashset-?act_tbl
		dc.w	sonic_cchg-?act_tbl

	sonic_init:
		addq.b	#word,r_no1(a0)
		move.b	#18,patno(a0)
		move.w	#$80+144,hposi(a0)
		move.w	#$80+96,vposi(a0)
		rts

	sonic_wait:
		cmpi.w	#$80,total_cnt(a0)
		bcc.b	?to_move0
		rts
	?to_move0:
		addq.b	#word,r_no1(a0)
		lea	sonic_cor_tbl,a1
		lea	colorwk+$00,a2
		moveq	#16-1,d6
	?loop0:
		move.w	(a1)+,(a2)+
		dbra	d6,?loop0

	sonic_move0:
		moveq	#$04*9,d2
		lea	sonic_move_tbl,a1
		lea	sonic_pat_tbl,a2
	sonic_move00:
		move.w	move_timer(a0),d0
		addq.w	#$01,d0
		move.w	d0,move_timer(a0)
		andi.w	#$0003,d0
		bne.b	?100
		move.w	move_cnt(a0),d1
		addq.w	#$04,d1
		cmp.w	d2,d1
		bcc.w	r1_add
		move.w	d1,move_cnt(a0)
		move.l	-4(a1,d1.w),d0
		lsr.w	#2,d1
		move.b	-1(a2,d1.w),patno(a0)
		move.w	d0,vposi(a0)
		swap	d0
		move.w	d0,hposi(a0)
	?100:
		bra	actionsub

	adva_pchg:
		lea	adva_pg,a1
		bsr	patchg
		bra	actionsub

	sonic_handini:
		addq.b	#word,r_no1(a0)
		move.b	#advasp0_act,actwk06	; MASK LEFT
		move.b	#$0c,actwk06+userflag
		ori.w	#$8000,sproffset(a0)
		bra	actionsub

	sonic_flashset:
		cmpi.w	#$120,total_cnt(a0)
		bne.b	?100
		addq.b	#word,r_no1(a0)
		clr.w	move_cnt(a0)
		lea	colorwk+$40,a1
		move.w	#$eee,d0
		moveq	#16-1,d6
	?loop0:
		move.w	d0,(a1)+
		dbra	d6,?loop0
		lea	actwk08,a1
		move.b	#advasp0_act,(a1)	; FADE IN
		move.w	#$0e*$100+$02,userflag(a1)
		lea	flashin2,a2
		move.l	a2,subadr(a1)
	?100:
		bra	actionsub

	sonic_cchg:
		cmpi.w	#$180,total_cnt(a0)
		bne.b	?100
		move.b	#advasp0_act,actwk09	; MASK LEFT
		move.b	#$10,actwk09+userflag
		bsr	emb_pri_on
	?100:
		move.b	systemtimer+3,d0
		andi.b	#$07,d0
		bne.b	?300
		move.w	move_cnt(a0),d0
		addq.w	#word,d0
		cmpi.w	#6*word,d0
		bcs.b	?200
		moveq	#$00,d0
	?200:
		move.w	d0,move_cnt(a0)
		move.w	?color_tbl(pc,d0.w),colorwk+32*word+5*word
	?300:
		bra	actionsub

	?color_tbl:
		dc.w	$e64,$e86,$e64,$ea8,$e64,$eca

	sonic_pat_tbl:
		dc.b	18,18,05,05,05,05,05,05

	sonic_move_tbl:
		dc.w	$80+136,$80+080
		dc.w	$80+128,$80+064
		dc.w	$80+120,$80+048
		dc.w	$80+118,$80+038
		dc.w	$80+122,$80+030
		dc.w	$80+128,$80+026
		dc.w	$80+132,$80+025
		dc.w	$80+136,$80+024

	emb_pri_on:
		lea	workram,a1
		move.l	#$80008000,d0
		move.w	#40*2*32/4-1,d6
	?loop0:
		move.l	(a1),d1
		or.l	d0,d1
		move.l	d1,(a1)+
		dbra	d6,?loop0
		ei
		boxset	workram,scrabase+00*64*2+00*2,40,28
		di
		rts


*********************************************************
*							*
*	MILES						*
*							*
*********************************************************
miles:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
?act_tbl:
		dc.w	miles_init-?act_tbl
		dc.w	miles_wait-?act_tbl
		dc.w	miles_move0-?act_tbl
		dc.w	adva_pchg-?act_tbl
		dc.w	miles_priset-?act_tbl
		dc.w	miles_ret-?act_tbl

	miles_init:
		addq.b	#word,r_no1(a0)
		move.b	#17,patno(a0)
		move.w	#$80+88,hposi(a0)
		move.w	#$80+88,vposi(a0)
		move.b	#01,mstno(a0)
		rts

	miles_wait:
		tst.b	actwk01+stop_flg
		bne.w	r1_add
		rts
	r1_add:
		addq.b	#word,r_no1(a0)
	miles_ret:
		bra	actionsub

	miles_move0:
		moveq	#$04*8,d2
		lea	miles_move_tbl,a1
		lea	miles_pat_tbl,a2
		bra	sonic_move00

	miles_priset:
		ori.w	#$8000,sproffset(a0)
		bra	r1_add

	miles_move_tbl:
		dc.w	$80+087,$80+072
		dc.w	$80+083,$80+056
		dc.w	$80+078,$80+044
		dc.w	$80+076,$80+038
		dc.w	$80+074,$80+034
		dc.w	$80+073,$80+033
		dc.w	$80+072,$80+032

	miles_pat_tbl:
		dc.b	17,17,17,0,0,0,0,0


*********************************************************
*							*
*	MASK						*
*							*
*********************************************************
mask_l:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
?act_tbl:
		dc.w	mask_l_init-?act_tbl
		dc.w	mask_l_wait-?act_tbl

	mask_l_init:
		addq.b	#word,r_no1(a0)
		move.b	#10,patno(a0)
		move.b	#2,sprpri(a0)
		move.w	#$80+080,hposi(a0)
		move.w	#$80+104,vposi(a0)
	mask_l_wait:
		bra	actionsub


*********************************************************
*							*
*	MASK						*
*							*
*********************************************************
mask_r:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
?act_tbl:
		dc.w	mask_r_init-?act_tbl
		dc.w	mask_l_wait-?act_tbl

	mask_r_init:
		addq.b	#word,r_no1(a0)
		move.b	#11,patno(a0)
		move.b	#2,sprpri(a0)
		move.w	#$80+184,hposi(a0)
		move.w	#$80+104,vposi(a0)
		bra	actionsub


*********************************************************
*							*
*	FLASH						*
*							*
*********************************************************
init	set	0
pchg	set	2
wait	set	4
pini	set	6
fadein	set	8
flash:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
?act_tbl:
		dc.w	flash_init-?act_tbl
		dc.w	adva_pchg-?act_tbl
		dc.w	flash_wait-?act_tbl
		dc.w	flash_pini-?act_tbl

	flash_init:
		addq.b	#word,r_no1(a0)
		move.b	#12,patno(a0)
		ori.w	#$8000,sproffset(a0)
		move.b	#2,mstno(a0)
		move.b	#1,sprpri(a0)
		move.w	#$80+128,hposi(a0)
		move.w	#$80+040,vposi(a0)
		move.w	#04,move_timer(a0)
		rts

	flash_wait:
		subq.w	#$01,move_timer(a0)
		bmi.b	?to_pini
		rts
	?to_pini:
		addq.b	#word,r_no1(a0)
		rts

	flash_pini:
		move.b	#pchg,r_no1(a0)
		move.b	#0,patcnt(a0)
		move.b	#0,pattim(a0)
		move.w	#20,move_timer(a0)

		move.w	move_cnt(a0),d0
		addq.w	#$04,d0
		cmpi.w	#$04*03,d0
		bne.b	?100
		lea	actwk07,a1
		move.b	#advasp0_act,(a1)	; FADE IN
		move.w	#$0e*$100+$00,userflag(a1)
		lea	fadein2,a2
		move.l	a2,subadr(a1)
	?100:
		cmpi.w	#$04*10,d0
		bcc.w	frameout
		move.w	d0,move_cnt(a0)
		move.l	?move_tbl-4(pc,d0.w),d0
		move.w	d0,vposi(a0)
		swap	d0
		move.w	d0,hposi(a0)
		rts

	?move_tbl:
		dc.w	$80+090,$80+114
		dc.w	$80+240,$80+120
		dc.w	$80+178,$80+177
		dc.w	$80+286,$80+034
		dc.w	$80+064,$80+099
		dc.w	$80+256,$80+096
		dc.w	$80+141,$80+187
		dc.w	$80+064,$80+043
		dc.w	$80+229,$80+135

*********************************************************
*							*
*	FADEIN						*
*							*
*********************************************************
fadein_act:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
?act_tbl:
		dc.w	fadein_act_init-?act_tbl
		dc.w	fadein_act_fade-?act_tbl

	fadein_act_init:
		addq.b	#word,r_no1(a0)
		move.w	#7*3-1+1,move_cnt(a0)
		move.w	#$01,move_timer(a0)
		moveq	#$00,d0
		move.b	userflag+1(a0),d0
		lea	fade_init_tbl,a1
		adda.w	(a1,d0.w),a1
		move.l	(a1)+,a2
		move.b	(a1)+,d0
		move.w	d0,fade_adr(a0)
		lea	colorwk2,a3
		adda.w	d0,a3
		move.b	(a1)+,d0
		move.w	d0,fade_cnt(a0)
	?loop0:
		move.w	(a2)+,(a3)+
		dbra	d0,?loop0
		rts

	fadein_act_fade:
		subq.w	#$01,move_timer(a0)
		bpl.b	?ret
		move.w	#$01,move_timer(a0)
		subq.w	#$01,move_cnt(a0)
		bmi.w	frameout
		move.l	subadr(a0),a2
		movea.l	a0,a3

		move.w	fade_cnt(a0),d0
		move.w	fade_adr(a0),d1
		lea	colorwk,a0
		adda.w	d1,a0
		lea	colorwk2,a1
		adda.w	d1,a1
	?loop0:
		jsr	(a2)
		dbra	d0,?loop0

		movea.l	a3,a0
	?ret:
		rts


*********************************************************
*							*
*	SONIC HAND					*
*							*
*********************************************************
sonic_hand:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
?act_tbl:
		dc.w	sonic_hand_init-?act_tbl
		dc.w	sonic_hand_move0-?act_tbl
		dc.w	sonic_hand_move1-?act_tbl

	sonic_hand_init:
		addq.b	#word,r_no1(a0)
		move.b	#09,patno(a0)
		move.b	#3,sprpri(a0)
		move.w	#$80+197,hposi(a0)
		move.w	#$80+063,vposi(a0)
		bra	actionsub

	sonic_hand_move0:
		moveq	#$04*4,d2
		lea	sonic_hand_move_tbl,a1
		lea	sonic_hand_pat_tbl,a2
		bra	sonic_move00

	sonic_hand_move1:
		st.b	actwk01+stop_flg
		ori.w	#$8000,sproffset(a0)
		bra	actionsub


	sonic_hand_move_tbl:
		dc.w	$80+195,$80+065
		dc.w	$80+192,$80+066
		dc.w	$80+193,$80+065

	sonic_hand_pat_tbl:
		dc.b	9,9,9,9,9,9


*********************************************************
*							*
*	STAR						*
*							*
*********************************************************
star:
		moveq	#0,d0
		move.b	r_no1(a0),d0
		move.w	?act_tbl(pc,d0.w),d1
		jmp	?act_tbl(pc,d1.w)
?act_tbl:
		dc.w	star_init-?act_tbl
		dc.w	star_move0-?act_tbl

	star_init:
		addq.b	#word,r_no1(a0)
		move.b	#12,patno(a0)
		move.b	#5,sprpri(a0)
		move.w	#$80+240,hposi(a0)
		move.w	#$80+000,vposi(a0)
		move.b	#$03,mstno(a0)
		move.w	#140,move_timer(a0)
		bra	actionsub

	star_move0:
		subq.w	#$01,move_timer(a0)
		bmi.w	frameout
		subq.w	#$02,hposi(a0)
		addq.w	#$01,vposi(a0)
		lea	adva_pg,a1
		bsr	patchg
		bra	actionsub

;------------------------------------------------------------------------------
advasp1:
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	advasp1_move_tbl(pc,d0.w),d1
	jsr	advasp1_move_tbl(pc,d1.w)
	bra.w	actionsub
advasp1_move_tbl:
	dc.w	advasp1init-advasp1_move_tbl
	dc.w	advasp1move-advasp1_move_tbl
advasp1init:
	addq.b	#word,r_no0(a0)
	move.w	#$128,hposi(a0)
	move.w	#$14c,vposi(a0)
	move.l	#advasppat,patbase(a0)
	move.w	#$02f0,sproffset(a0)
	bsr.w	dualmodesub
	move.b	advaselect,patno(a0)
	andi.b	#1,patno(a0)
advasp1move:
	move.b	swdata1+1,d0
	andi.b	#3,d0
	beq.b	?jump
	bchg.b	#0,patno(a0)
	move.b	patno(a0),advaselect
?jump:
	moveq	#0,d0
	move.b	advaselect,d0
	move.w	d0,vsgameflag
	rts

	lea	advaspchg,a1
	bra.w	patchg


*********************************************************
*							*
*	COLOR TABLE					*
*							*
*********************************************************
fade_init_tbl:
	dc.w	emb_fade_tbl-fade_init_tbl
	dc.w	bg_flash_tbl-fade_init_tbl
emb_fade_tbl:
	dc.l	emb_cor_tbl
	dc.b	16*2*3,16-1
bg_flash_tbl:
	dc.l	bg_cor_tbl
	dc.b	16*2*2,16-1

sonic_cor_tbl:
	dc.w	$0e20,$0c00,$0e22,$0e44,$0e66,$0e88,$0eee,$0aaa
	dc.w	$0888,$0666,$0024,$0248,$08ae,$068c,$0000,$0000

bg_cor_tbl:
	dc.w	$0e20,$0e42,$0e64,$0ea6,$0eca,$0e64,$0eee,$00ea
	dc.w	$00c6,$00a2,$0280,$08ce,$06ae,$008c,$0468,$0000

emb_cor_tbl:
	dc.w	$0c00,$0000,$0c00,$0e44,$0e66,$0e88,$00ee,$00ae
	dc.w	$006a,$0026,$0eee,$0eaa,$000c,$0006,$0002,$00e8


*********************************************************
*							*
*	PATTERN CHANGE TABLE				*
*							*
*********************************************************
adva_pg:
	dc.w	sonic_pg00-adva_pg
	dc.w	miles_pg00-adva_pg
	dc.w	flash_pg00-adva_pg
	dc.w	star_pg00-adva_pg
sonic_pg00:
	dc.b	2-1	;timer
	dc.b	05,06,07,08,-6
;;;	even
miles_pg00:
	dc.b	2-1	;timer
	dc.b	00,01,02,03,04,-6
;;;	even
flash_pg00:
	dc.b	2-1	;timer
	dc.b	12,13,14,13,12,-6
;;;	even
star_pg00:
	dc.b	4-1	;timer
	dc.b	12,15,-1
;;;	even

;------------------------------------------------------------------------------
advasppat:
	dc.w	miles_pt00-advasppat
	dc.w	miles_pt01-advasppat
	dc.w	miles_pt02-advasppat
	dc.w	miles_pt03-advasppat
	dc.w	miles_pt04-advasppat
	dc.w	sonic_pt00-advasppat
	dc.w	sonic_pt01-advasppat
	dc.w	sonic_pt02-advasppat
	dc.w	sonic_pt03-advasppat
	dc.w	hand_pt00-advasppat
	dc.w	sp_pt00-advasppat
	dc.w	sp_pt01-advasppat
	dc.w	flash_pt00-advasppat
	dc.w	flash_pt01-advasppat
	dc.w	flash_pt02-advasppat
	dc.w	flash_pt03-advasppat
	dc.w	tm_pt00-advasppat
	dc.w	miles_pt05-advasppat
	dc.w	sonic_pt04-advasppat

miles_pt00:
; 1                Hsize 080 Vsize 080
	dc.b	$00,$06

	spno	$10,$0c,$2000,$30
	spno	$18,$0f,$2004,$18
	spno	$18,$0b,$2014,$38
	spno	$38,$04,$2020,$20
	spno	$40,$00,$2022,$28
	spno	$38,$0e,$2023,$30

miles_pt01:
; 2                Hsize 096 Vsize 080
	dc.b	$00,$09

	spno	$10,$04,$202f,$48
	spno	$18,$0f,$2031,$20
	spno	$18,$0b,$2041,$40
	spno	$18,$01,$204d,$58
	spno	$38,$01,$204f,$00
	spno	$38,$0e,$2051,$08
	spno	$38,$0a,$205d,$28
	spno	$38,$05,$2066,$40
	spno	$38,$00,$206a,$50

miles_pt02:
; 3                Hsize 096 Vsize 080
	dc.b	$00,$08

	spno	$10,$0a,$206b,$28
	spno	$18,$0d,$2074,$40
	spno	$28,$0f,$207c,$08
	spno	$28,$0f,$208c,$28
	spno	$28,$07,$209c,$48
	spno	$28,$01,$20a4,$58
	spno	$48,$0c,$20a6,$10
	spno	$48,$04,$20aa,$30

miles_pt03:
; 4                Hsize 096 Vsize 080
	dc.b	$00,$0d

	spno	$10,$00,$20ac,$20
	spno	$10,$0e,$20ad,$28
	spno	$10,$00,$20b9,$48
	spno	$18,$09,$20ba,$48
	spno	$20,$04,$20c0,$10
	spno	$38,$00,$20c2,$00
	spno	$28,$0e,$20c3,$08
	spno	$28,$0e,$20cf,$28
	spno	$28,$06,$20db,$48
	spno	$28,$00,$20e1,$58
	spno	$40,$0d,$20e2,$10
	spno	$40,$05,$20ea,$30
	spno	$40,$08,$20ee,$40

miles_pt04:
; 5                Hsize 096 Vsize 080
	dc.b	$00,$0d

	spno	$08,$04,$20f1,$40
	spno	$10,$00,$30ac,$18
	spno	$10,$0e,$20f3,$20
	spno	$10,$0d,$20ff,$40
	spno	$20,$00,$2107,$58
	spno	$20,$04,$2108,$40
	spno	$28,$00,$210a,$08
	spno	$28,$0f,$210b,$10
	spno	$38,$05,$211b,$00
	spno	$28,$0f,$211f,$30
	spno	$28,$01,$212f,$50
	spno	$48,$0c,$2131,$10
	spno	$48,$04,$2135,$30



sonic_pt00:
; 1                Hsize 096 Vsize 096
	dc.b	$00,$0d

	spno	$08,$0c,$0137,$20
	spno	$10,$00,$013b,$40
	spno	$10,$0f,$013c,$08
	spno	$30,$0d,$014c,$00
	spno	$18,$02,$0154,$00
	spno	$10,$0b,$0157,$28
	spno	$28,$00,$0163,$40
	spno	$30,$00,$0164,$48
	spno	$30,$0d,$0165,$20
	spno	$40,$00,$016d,$08
	spno	$40,$0d,$016e,$10
	spno	$40,$05,$0176,$30
	spno	$30,$02,$017a,$40

sonic_pt01:
; 2                Hsize 096 Vsize 096
	dc.b	$00,$0d

	spno	$08,$0c,$017d,$18
	spno	$08,$07,$0181,$38
	spno	$10,$00,$0189,$48
	spno	$20,$0f,$018a,$00
	spno	$18,$00,$019a,$08
	spno	$10,$05,$019b,$10
	spno	$10,$0a,$019f,$20
	spno	$28,$0f,$01a8,$20
	spno	$28,$07,$01b8,$40
	spno	$40,$08,$01c0,$08
	spno	$50,$01,$01c3,$08
	spno	$48,$0a,$01c5,$10
	spno	$48,$0d,$01ce,$28

sonic_pt02:
; 3                Hsize 096 Vsize 096
	dc.b	$00,$0f

	spno	$08,$0c,$01d6,$28
	spno	$08,$00,$01da,$48
	spno	$18,$03,$01db,$10
	spno	$10,$0f,$01df,$18
	spno	$10,$0f,$01ef,$38
	spno	$10,$00,$01ff,$58
	spno	$28,$00,$0200,$58
	spno	$38,$00,$0201,$10
	spno	$30,$0d,$0202,$18
	spno	$30,$0d,$020a,$38
	spno	$40,$00,$0212,$20
	spno	$40,$01,$0213,$28
	spno	$40,$0e,$0215,$30
	spno	$40,$02,$0221,$50
	spno	$38,$01,$0224,$58

sonic_pt03:
; 4                Hsize 096 Vsize 096
	dc.b	$00,$0d

	spno	$08,$0f,$0226,$28
	spno	$10,$00,$0236,$20
	spno	$18,$07,$0237,$18
	spno	$08,$07,$023f,$48
	spno	$10,$00,$0247,$58
	spno	$38,$04,$0248,$18
	spno	$28,$0f,$024a,$28
	spno	$28,$09,$025a,$48
	spno	$38,$05,$0260,$48
	spno	$40,$01,$0264,$58
	spno	$48,$04,$0266,$28
	spno	$50,$00,$0268,$30
	spno	$48,$0d,$0269,$38

hand_pt00:
; HAND1            Hsize 040 Vsize 048
	dc.b	$00,$03

	spno	$00,$0d,$0271,$08
	spno	$10,$09,$0279,$08
	spno	$20,$05,$027f,$10

sp_pt00:
; SP1              Hsize 056 Vsize 008
	dc.b	$00,$02

	spno	$00,$0c,$6283,$00
	spno	$00,$08,$6287,$20

sp_pt01:
; SP2              Hsize 056 Vsize 008
	dc.b	$00,$02

	spno	$00,$08,$628a,$00
	spno	$00,$0c,$628d,$18

flash_pt00:
; S1               Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$2291,$fc

flash_pt01:
; S2               Hsize 016 Vsize 016
	dc.b	$00,$01

	spno	$f8,$05,$2292,$f8

flash_pt02:
; S3               Hsize 024 Vsize 024
	dc.b	$00,$01

	spno	$f4,$0a,$2296,$f4

flash_pt03:
; S4               Hsize 008 Vsize 008
	dc.b	$00,$01

	spno	$fc,$00,$229f,$fc

tm_pt00:
; TM               Hsize 016 Vsize 008
	dc.b	$00,$01

	spno	$fc,$04,$e2a0,$f8

miles_pt05:
; 1                Hsize 080 Vsize 080
	dc.b	$00,$03

	spno	$10,$0c,$2000,$30
	spno	$18,$0f,$2004,$18
	spno	$18,$0b,$2014,$38
;	spno	$38,$04,$2020,$20
;	spno	$40,$00,$2022,$28
;	spno	$38,$0e,$2023,$30

sonic_pt04:
; 1                Hsize 096 Vsize 096
	dc.b	$00,$07

	spno	$08,$0c,$0137,$20
	spno	$10,$00,$013b,$40
	spno	$10,$0f,$013c,$08
	spno	$30,$0d,$014c,$00
	spno	$18,$02,$0154,$00
	spno	$10,$0b,$0157,$28
	spno	$28,$00,$0163,$40


	spno	$08,$0c,$0137,$20
	spno	$10,$00,$013b,$40
	spno	$10,$0f,$013c,$08
	spno	$30,$0d,$014c,$00
	spno	$18,$02,$0154,$00
	spno	$10,$0b,$0157,$28

	spno	$28,$00,$0163,$40
	spno	$30,$00,$0164,$48
	spno	$30,$0d,$0165,$20
	spno	$40,$00,$016d,$08
	spno	$40,$0d,$016e,$10
	spno	$40,$05,$0176,$30
	spno	$30,$02,$017a,$40



advasppat:
	dc.w	advasp00-advasppat
	dc.w	advasp01-advasppat
advasp00:
; 1P2P             Hsize 088 Vsize 024
	dc.b	$00,$07

	spno	$f4,$00,$0000,$d4
	spno	$f4,$0c,$0001,$e4
	spno	$f4,$04,$0005,$04
	spno	$04,$00,$2007,$d4
	spno	$04,$0c,$2001,$e4
	spno	$04,$04,$2005,$04
	spno	$04,$04,$2008,$1c

advasp01:
; 1P2P             Hsize 088 Vsize 024
	dc.b	$00,$07

	spno	$f4,$00,$2000,$d4
	spno	$f4,$0c,$2001,$e4
	spno	$f4,$04,$2005,$04
	spno	$04,$00,$0007,$d4
	spno	$04,$0c,$0001,$e4
	spno	$04,$04,$0005,$04
	spno	$04,$04,$0008,$1c

;------------------------------------------------------------------------------
	ifnz	0
advasppat:
	dc.w	advasp00-advasppat
	dc.w	advasp01-advasppat
	dc.w	advasp02-advasppat
	dc.w	advasp03-advasppat
advasp00:
	dc.b	00,00
advasp01:
; PRESS            Ｈサイズ 144 Ｖサイズ 008
	dc.b	00,$06

	spno	$00,$0c,$00f0,$00
	spno	$00,$00,$00f3,$20
	spno	$00,$00,$00f3,$30
	spno	$00,$0c,$00f4,$38
	spno	$00,$08,$00f8,$60
	spno	$00,$08,$00fb,$78

advasp02:
	dc.b	00,10*3

	spno	$b8,$0f,$0000,$80
	spno	$b8,$0f,$0000,$80
	spno	$b8,$0f,$0000,$80
	spno	$b8,$0f,$0000,$80
	spno	$b8,$0f,$0000,$80
	spno	$b8,$0f,$0000,$80
	spno	$b8,$0f,$0000,$80
	spno	$b8,$0f,$0000,$80
	spno	$b8,$0f,$0000,$80
	spno	$b8,$0f,$0000,$80

	spno	$d8,$0f,$0000,$80
	spno	$d8,$0f,$0000,$80
	spno	$d8,$0f,$0000,$80
	spno	$d8,$0f,$0000,$80
	spno	$d8,$0f,$0000,$80
	spno	$d8,$0f,$0000,$80
	spno	$d8,$0f,$0000,$80
	spno	$d8,$0f,$0000,$80
	spno	$d8,$0f,$0000,$80
	spno	$d8,$0f,$0000,$80

	spno	$f8,$0f,$0000,$80
	spno	$f8,$0f,$0000,$80
	spno	$f8,$0f,$0000,$80
	spno	$f8,$0f,$0000,$80
	spno	$f8,$0f,$0000,$80
	spno	$f8,$0f,$0000,$80
	spno	$f8,$0f,$0000,$80
	spno	$f8,$0f,$0000,$80
	spno	$f8,$0f,$0000,$80
	spno	$f8,$0f,$0000,$80

advasp03:
; TM.DS            Ｈサイズ 016 Ｖサイズ 008
	dc.b	00,$01

	spno	$fc,$04,$0000,$f8
;;;	even
	endif

sonicsppat:
	dc.w	sonicsp00-sonicsppat
	dc.w	milesp00-sonicsppat

sonicsp00:
; SONIC            Hsize 080 Vsize 104
	dc.b	$00,$0b

	spno	$d4,$0d,$0000,$d8
	spno	$cc,$0e,$0008,$f8
	spno	$cc,$07,$0014,$18
	spno	$e4,$0f,$001c,$e0
	spno	$e4,$0b,$002c,$00
	spno	$ec,$07,$0038,$18
	spno	$04,$0f,$0040,$d8
	spno	$04,$0f,$0050,$f8
	spno	$0c,$06,$0060,$18
	spno	$24,$04,$0066,$e8
	spno	$24,$0d,$0068,$f8

milesp00:
; MILE             Hsize 088 Vsize 072
	dc.b	$00,$0a

	spno	$dc,$06,$0070,$ec
	spno	$f4,$0f,$0076,$d4
	spno	$f4,$0f,$0086,$f4
	spno	$e4,$09,$0096,$fc
	spno	$dc,$0b,$009c,$14
	spno	$fc,$08,$00a8,$14
	spno	$04,$05,$00ab,$14
	spno	$14,$04,$00af,$d4
	spno	$14,$0d,$00b1,$e4
	spno	$14,$0d,$00b9,$04

;------------------------------------------------------------------------------
;;;	align
;------------------------------------------------------------------------------
	end




	ifnz	0
	addq.b	#word,r_no0(a0)
	move.w	#$090,hposi(a0)
	move.w	#$090,vposi(a0)
	move.l	#testpat,patbase(a0)
	move.w	#$0680,sproffset(a0)
	bsr.w	dualmodesub
advasp1move:
advasp1move2:
	move.b	swdata1+1,d0
	btst.l	#5,d0
	beq.b	?jump
	addq.b	#1,patno(a0)
	andi.b	#15,patno(a0)
?jump:
	btst.l	#4,d0
	beq.b	?jump3
*	bchg.b	#0,userflag(a0)
	bchg.b	#0,dualmode+1
	endif
	ifnz	0
	tst.w	dualmode
	beq.b	?jump2
	move.w	#$8c81,$c00004
	move.w	#$090/2,vposi(a0)
	move.w	#$0680,sproffset(a0)
	bsr.w	dualmodesub
	move.w	#0,dualmode		; dual mode clear
	bra.b	?jump3
?jump2:
*01101000
	move.w	#$8c87,$c00004
	move.w	#$090,vposi(a0)
	move.w	#$0680/2,sproffset(a0)
	bsr.w	dualmodesub
	move.w	#1,dualmode		; dual mode set
	endif

?jump3:
	rts
testpat:
	dc.w	testsp0-testpat
	dc.w	testsp1-testpat
	dc.w	testsp2-testpat
	dc.w	testsp3-testpat
	dc.w	testsp4-testpat
	dc.w	testsp5-testpat
	dc.w	testsp6-testpat
	dc.w	testsp7-testpat
	dc.w	testsp8-testpat
	dc.w	testsp9-testpat
	dc.w	testspa-testpat
	dc.w	testspb-testpat
	dc.w	testspc-testpat
	dc.w	testspd-testpat
	dc.w	testspe-testpat
	dc.w	testspf-testpat

testsp0:
	dc.b	00,01
	spno	$00,$00,$0000,$00
testsp1:
	dc.b	00,1
	spno	$00,$01,$0000,$00
testsp2:
	dc.b	00,1
	spno	$00,$02,$0000,$00
testsp3:
	dc.b	00,1
	spno	$00,$03,$0000,$00
testsp4:
	dc.b	00,1
	spno	$00,$04,$0000,$00
testsp5:
	dc.b	00,1
	spno	$00,$05,$0000,$00
testsp6:
	dc.b	00,1
	spno	$00,$06,$0000,$00
testsp7:
	dc.b	00,1
	spno	$00,$07,$0000,$00
testsp8:
	dc.b	00,1
	spno	$00,$08,$0000,$00
testsp9:
	dc.b	00,1
	spno	$00,$09,$0000,$00
testspa:
	dc.b	00,1
	spno	$00,$0a,$0000,$00
testspb:
	dc.b	00,1
	spno	$00,$0b,$0000,$00
testspc:
	dc.b	00,1
	spno	$00,$0c,$0000,$00
testspd:
	dc.b	00,1
	spno	$00,$0d,$0000,$00
testspe:
	dc.b	00,1
	spno	$00,$0e,$0000,$00
testspf:
	dc.b	00,1
	spno	$00,$0f,$0000,$00



	ifnz	0
	moveq	#0,d0
	move.b	r_no0(a0),d0
	move.w	advasp00_move_tbl(pc,d0.w),d1
	jmp	advasp00_move_tbl(pc,d1.w)
advasp00_move_tbl:
	dc.w	advasp00init-advasp00_move_tbl
	dc.w	advasp00move-advasp00_move_tbl
	dc.w	advasp00die-advasp00_move_tbl
	dc.w	advasp00erase-advasp00_move_tbl
advasp00init:
	addq.b	#word,r_no0(a0)
	move.w	#$148,hposi(a0)
	move.w	#$0c4,vposi(a0)
	move.l	#sonicsppat,patbase(a0)
	move.w	#$4200,sproffset(a0)
	move.b	#1,sprpri(a0)
	move.b	#30-1,pattimm(a0)
	tst.b	patno(a0)
	beq.b	?jump
	move.w	#$0fc,hposi(a0)
	move.w	#$0cc,vposi(a0)
	move.w	#$2200,sproffset(a0)
?jump:
*	lea	sonicspchg,a1
*	bsr.w	patchg
advasp00move:
	bra.w	actionsub


	subq.b	#1,pattimm(a0)
	bpl.b	?end
	addq.b	#word,r_no0(a0)
	bra.w	actionsub
?end:
	rts
advasp00die:
	subi.w	#$8,vposi(a0)
	cmp.w	#$096,vposi(a0)
	bne.b	?end
*	move.b	#00,pattim(a0)
	addq.b	#word,r_no0(a0)
?end:
	bra.w	actionsub
advasp00erase:
*	lea	sonicspchg,a1
*	bsr.w	patchg
	bra.w	actionsub


;------------------------------------------------------------------------------
sonicspchg:
	dc.w	sonicchg00-sonicspchg
sonicchg00:
	dc.b	07	;timer
	dc.b	00,01,02,03,04,05,06,07,-2,2
;;;	even
;------------------------------------------------------------------------------
advaspchg:
	dc.w	advchg00-advaspchg
advchg00:
	dc.b	32-1	;timer
	dc.b	00,01,-1
;;;	even
;------------------------------------------------------------------------------

	endif
