;;;	addsym
;;;	nolist
	include	equ.lib
	include	y_equ.lib
	include	macro.lib
;;;	list

	xref	bitdev,bitdevr,colorset,colorset2,soundset,bgmset
	xref	alldevset,divdevset,divdevset2,actwkchk,goleset,slot
	xref	rockcg,crockcg		; bill mod
	xdef	scrchk
	xref	animaltable		; shimada Sep 14th
	xdef	bgmrestart,animalcgset	; shimada Sep 14th

playerflag	equ	$2a		;1: playerflag
;-------------------------------------------------------
;	scroll check
;-------------------------------------------------------
scrchk:
	moveq	#0,d0
	move.b	stageno,d0
	add.w	d0,d0
	move.w	scrchktbl(pc,d0.w),d0
	jsr	scrchktbl(pc,d0.w)
	moveq	#2,d1
	move.w	scralim_n_down,d0
	sub.w	scralim_down,d0
	beq.b	?jump4
	bcc.b	?jump5
	neg.w	d1
	move.w	scra_v_posit,d0
	cmp.w	scralim_n_down,d0
	bls.b	?jump3
	move.w	d0,scralim_down
	andi.w	#$fffe,scralim_down
?jump3:
	add.w	d1,scralim_down
	move.b	#1,limmoveflag
?jump4:
	rts
?jump5:
	move.w	scra_v_posit,d0
	addi.w	#8,d0
	cmp.w	scralim_down,d0
	bcs.b	?jump6
	btst.b	#cd_jump,playerwk+cddat
	beq.b	?jump6
	add.w	d1,d1
	add.w	d1,d1
?jump6:
	add.w	d1,scralim_down
	move.b	#1,limmoveflag
	rts
scrchktbl:
	dc.w	zone00chk-scrchktbl
	dc.w	zone01chk-scrchktbl
	dc.w	zone02chk-scrchktbl
	dc.w	zone03chk-scrchktbl
	dc.w	zone04chk-scrchktbl
	dc.w	zone05chk-scrchktbl
	dc.w	zone06chk-scrchktbl
	dc.w	zone07chk-scrchktbl
	dc.w	zone08chk-scrchktbl
	dc.w	zone09chk-scrchktbl
	dc.w	zone0achk-scrchktbl
	dc.w	zone0bchk-scrchktbl
	dc.w	zone0cchk-scrchktbl
	dc.w	zone0dchk-scrchktbl
	dc.w	zone0echk-scrchktbl
	dc.w	zone0fchk-scrchktbl
	dc.w	zone10chk-scrchktbl
;------------------------------------------------------------------------------
zone00chk:
	tst.b	stageno+1
	bne.b	zone001chk
;------------------------------------------------------
zone000chk:
		rts
zone001chk:
		moveq	#0,d0
		move.b	zone_flag,d0
		move.w	zone002tbl(pc,d0.w),d0
		jmp	zone002tbl(pc,d0.w)
;------------------------------------------------------
zone002tbl:
		dc.w	zone002chk0-zone002tbl
		dc.w	zone002chk1-zone002tbl
		dc.w	zone002chk2-zone002tbl
		dc.w	zone002chk3-zone002tbl

zone002chk0:
		tst.w	dualmode
		bne.s	?dualmodeout
		cmpi.w	#$2780,scra_h_posit		; 9/22 shimada
		bcs.s	?exit
		move.w	scra_h_posit,scralim_left
		move.w	scra_h_posit,scralim2_left      ; shimada Sep 15th
		move.w	#$390,scralim_n_down		; naka
		move.w	#$390,scralim2_down		; shimada Sep 15th
		addq.b	#word,zone_flag		;
	?exit:
		rts
	;	 Green Hill gole
	?dualmodeout:
		move.w	#$2920,scralim_right
		move.w	#$2920,scralim2_right
		rts
;------------------------------------------------------
zone002chk1:
		cmp.w	#$28f0,scra_h_posit		; shimada Sep 14th
		bcs.s	?exit
		move.w	#$28f0,scralim_left
		move.w	#$2940,scralim_right
		move.w	#$28f0,scralim2_left		; shimada Sep 15th
		move.w	#$2940,scralim2_right           ; shimada Sep 15th
		addq.b	#word,zone_flag
		move.w	#$f9,d0			; fade out code
		jsr	bgmset	;@@@		bsr.w	bgmset			; bgm set
                clr.b	scrchkwork		; fade out count clear
		move.b	#2,bossstart		; ?????????????????
		moveq	#41,d0			; bboss8 = 47
		jsr	divdevset	;@@@		bsr.w	divdevset
?exit
		rts
;------------------------------------------------------
zone002chk2:
	; all changed by shimada
		cmpi.w	#$0388,scra_v_posit
		bcs.s	?skip
            	move.w	#$0388,scralim_up		; shimada
            	move.w	#$0388,scralim2_up		; shimada Sep 15th
	?skip:
		addq.b	#1,scrchkwork
        	cmpi.b	#90,scrchkwork
		bcs.s	?return
		jsr	actwkchk	;@@@		bsr.w	actwkchk
		bne.b	?worknai		;z=0:ok	z=1:no
		move.b	#bboss2_act,(a1)        ; boss routine set
		move.b	#$81,userflag(a1)
		move.w	#$29d0,xposi(a1)		; the car
		move.w	#$426,yposi(a1)		; the car
	?worknai:
		addq.b	#word,zone_flag
		move.w	#$93,d0			; boss bgm
		jsr	bgmset	;@@@		bsr.w	bgmset			; bgmset
	?return:
		rts

;------------------------------------------------------
zone002chk3:
	tst.b	bossflag
	beq.b	?end
	move.w	scra_h_posit,scralim_left
	move.w	scralim_right,scralim2_right		; shimada Sep 15th
	move.w	scra_h_posit,scralim2_left		; Shimada Sep 15th
?end:
	rts

;------------------------------------------------------------------------------
zone01chk:
	rts
;------------------------------------------------------------------------------
zone02chk:
	rts
;------------------------------------------------------------------------------
zone03chk:
	rts
;------------------------------------------------------------------------------
zone04chk:
	rts
;------------------------------------------------------------------------------
zone05chk:
* Metropolis stage 3
	moveq	#0,d0
	move.b	zone_flag,d0
	move.w	zone051tbl(pc,d0.w),d0
	jmp	zone051tbl(pc,d0.w)
zone051tbl:
	dc.w	zone051chk_0-zone051tbl
	dc.w	zone051chk_01-zone051tbl
	dc.w	zone051chk_1-zone051tbl
	dc.w	zone051chk_2-zone051tbl
	dc.w	zone051chk_3-zone051tbl

;------------------------------------------------------
zone051chk_0:
		cmpi.w	#$2530,scra_h_posit
		bcs.s	?exit
		move.w	#$500,scralim_down
		move.w	#$450,scralim_n_down
		move.w	#$450,scralim2_down		; shimada Sep 23th
		addq.b	#word,zone_flag		;
?exit:
		rts
;------------------------------------------------------
zone051chk_01:
		cmpi.w	#$2980,scra_h_posit
		bcs.s	?exit
		move.w	scra_h_posit,scralim_left	; shimada
		move.w	scra_h_posit,scralim2_left	; shimada Sep 15th
		move.w	#$400,scralim_n_down
		move.w	#$400,scralim2_down		; shimada Sep 15th
		addq.b	#word,zone_flag		;
?exit:						;
		rts				;

;------------------------------------------------------
zone051chk_1:
		cmp.w	#$2a80,scra_h_posit
		bcs.s	?exit
		move.w	#$2ab0,scralim_left
		move.w	#$2ab0,scralim_right
		move.w	#$2ab0,scralim2_left		; shimada Sep 15th
		move.w	#$2ab0,scralim2_right           ; shimada Sep 15th
		addq.b	#word,zone_flag
		move.w	#$f9,d0			; fade out code
		jsr	bgmset	;@@@		bsr.w	bgmset			; bgm set
                clr.b	scrchkwork		; fade out count clear
		move.b	#7,bossstart		; ?????????????????
		moveq	#46,d0			; bboss8 = 47
		jsr	divdevset	;@@@		bsr.w	divdevset
?exit
		rts

;------------------------------------------------------
zone051chk_2:
	; all changed by shimada
		cmpi.w	#$0400,scra_v_posit
		bcs.s	?skip
            	move.w	#$0400,scralim_up		; shimada
            	move.w	#$0400,scralim2_up		; shimada Sep 15th
	?skip:
		addq.b	#1,scrchkwork
        	cmpi.b	#90,scrchkwork
		bcs.s	?return
		jsr	actwkchk	;@@@		bsr.w	actwkchk
		bne.b	?worknai		;z=0:ok	z=1:no
		move.b	#bboss7_act,(a1)        ; boss routine set
	?worknai:
		addq.b	#word,zone_flag
		move.w	#$93,d0			; boss bgm
		jsr	bgmset	;@@@		bsr.w	bgmset			; bgmset
	?return:
		rts



;------------------------------------------------------
zone051chk_3:
	move.w	scra_h_posit,scralim_left
	move.w	scralim_right,scralim2_right		; shimada Sep 15th
	move.w	scra_h_posit,scralim2_left		; shimada Sep 15th
	rts

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
zone06chk:
zone060chk:
	moveq	#0,d0
	move.b	zone_flag,d0
	move.w	zone060tbl(pc,d0.w),d0

*** yama ************************************************************************
	jsr	zone060tbl(pc,d0.w)
	move.w	logotimer,d0
	move.w	zone061tbl(pc,d0.w),d0
	jmp	zone061tbl(pc,d0.w)

zone061tbl:
	dc.w	zone061chk_0-zone061tbl
	dc.w	zone061chk_1-zone061tbl
	dc.w	zone061chk_2-zone061tbl
*********************************************************************************

zone060tbl:
	dc.w	zone060chk_0-zone060tbl
	dc.w	zone060chk_1-zone060tbl
	dc.w	zone060chk_2-zone060tbl
	dc.w	zone060chk_3-zone060tbl
;--------------------------------------
zone060chk_0:
	move.l	scra_h_posit,scrb_h_posit
	move.l	scra_v_posit,scrb_v_posit
	moveq	#0,d0
	move.w	d0,scrb_hz
	move.w	d0,scrb_vz
	move.w	d0,scrb_h_offset
	move.w	d0,scrb_v_offset
	addq.b	#word,zone_flag
	rts

*** yama ************************************************************************
;--------------------------------------
zone060chk_1:
;	tst.b	swdata2
;	bpl.b	?jump
;	addq.b	#word,zone_flag
;?jump:
	cmpi.w	#$2bc0,scra_h_posit
	bcs.b	?100
	cmpi.w	#$0580,scra_v_posit
	bcs.b	?100
	addq.b	#word,zone_flag
	move.w	#0,logocnt
?100:
	move.w	scra_hz,scrb_hz
	move.w	scra_vz,scrb_vz
	move.w	scra_h_posit,d0
	move.w	scra_v_posit,d1
	bra.w	zone07sub

;--------------------------------------
zone060chk_2:
;	cmpi.w	#$0380,scra_v_posit
;	bhi.b	?jump
;	addq.b	#word,zone_flag
;	bra.b	zone060chk_3
;?jump:
	cmpi.w	#$800,scrb_h_offset
	beq.b	?jump2
	addq.w	#2,scrb_h_offset
?jump2:
	cmpi.w	#$600,scrb_h_offset
	blt.b	?jump4
	move.w	logocnt,d0
	moveq	#$04,d1
	cmpi.w	#$0840,d0
	bcc.b	?jump3
	add.w	d1,d0
	move.w	d0,logocnt
?jump3:
	lsr.w	#8,d0
	add.w	d0,scrb_v_offset
?jump4:
	move.w	scra_hz,scrb_hz
	move.w	scra_vz,scrb_vz
	move.w	scra_h_posit,d0
	move.w	scra_v_posit,d1
	bra.w	zone07sub

	ifnz	0
Bcc (?b/.w)  <label>

cmp x,y      (y-x)

x<y	hi	gt
x<=y	cc	ge
x=y	eq	eq
x<>	ne	ne
x>y	cs	lt
x=>y	ls	le
	endif
;--------------------------------------
zone060chk_3:
	cmpi.w	#$fd40,scrb_h_offset
	beq.b	?jump2
	subi.w	#2,scrb_h_offset

	cmpi.w	#$1b81,scrb_v_offset
	beq.b	?jump2

	move.w	logocnt,d0
	beq.b	?jump
	moveq	#$04,d1
	neg.w	d1
	add.w	d1,d0
	move.w	d0,logocnt
	lsr.w	#8,d0
?jump:
	addq.w	#1,d0
	add.w	d0,scrb_v_offset
?jump2:
	move.w	scra_hz,scrb_hz
	move.w	scra_vz,scrb_vz
	move.w	scra_h_posit,d0
	move.w	scra_v_posit,d1
	bra.w	zone07sub

zone061chk_0:
		cmpi.w	#$2880,scra_h_posit
		bcs.b	?ret
		cmpi.w	#$0400,scra_v_posit
		bcs.b	?ret
		addq.w	#word,logotimer
		moveq	#62,d0			; zone 06 boss ( kyodai senkan )
		jsr	divdevset	;@@@		bsr	divdevset
		move.w	#$2880,scralim_left
	?ret:
		rts
zone061chk_1:
		cmpi.w	#$0500,scra_v_posit
		bcs.b	?ret
		addq.w	#word,logotimer
		st.b	plautoflag
		moveq	#63,d0			; zone 06 boss ( kyodai senkan )
		jsr	divdevset	;@@@		bsr	divdevset
	?ret:
		rts

zone061chk_2:
		rts

*********************************************************************************

;--------------------------------------
;------------------------------------------------------------------------------
zone07chk:
	tst.b	stageno+1
	bne.w	zone071chk
;--------------------------------------
zone070chk:
	moveq	#0,d0
	move.b	zone_flag,d0
	move.w	zone070tbl(pc,d0.w),d0
	jmp	zone070tbl(pc,d0.w)
zone070tbl:
	dc.w	zone070chk_0-zone070tbl
	dc.w	zone070chk_1-zone070tbl
	dc.w	zone070chk_2-zone070tbl
;--------------------------------------
zone070chk_0:
	cmpi.w	#$0400,scra_v_posit
	bcs.b	?jump
	cmpi.w	#$1800,scra_h_posit
	bcs.b	?jump
	move.b	#1,scrollmode
	move.l	scra_h_posit,scrb_h_posit
	move.l	scra_v_posit,scrb_v_posit
	moveq	#0,d0
	move.w	d0,scrb_hz
	move.w	d0,scrb_vz
	move.w	d0,scrb_h_offset
	move.w	#$0140,scrb_v_offset
	subi.w	#$100,scrb_v_posit
	move.w	#0,movescrtimer
	addq.b	#word,zone_flag
?end:
	rts
?jump:
	tst.b	scrollmode
	beq.b	?end
	move.w	#$0200,d0
	moveq	#0,d1
	move.w	d1,scrb_hz
	move.w	d1,scrb_vz
	bsr.w	zone07sub
	or.w	d0,d1
	bne.b	?end
	move.b	#0,scrollmode
	rts
;--------------------------------------
zone070chk_1:
	cmpi.w	#$1978,scra_h_posit
	bcs.w	?jump3
	cmpi.w	#$1e00,scra_h_posit
	bcs.b	?jump1
	move.b	#0,scrollshake
	bra.b	?jump3
?jump1:
	tst.b	movescrmode
	bne.b	?jump2
	cmpi.w	#$140,scrb_v_offset
	beq.b	?timer
	move.w	gametimer,d0
	move.w	d0,d1
	andi.w	#3,d0
	bne.b	?jump3
	addq.w	#1,scrb_v_offset
	andi.w	#63,d1
	bne.b	?jump3
	move.w	#$e1,d0			*ground up down se
	jsr	soundset
	bra.b	?jump3
?jump2:
	cmpi.w	#$0e0,scrb_v_offset
	beq.b	?timer
	move.w	gametimer,d0
	move.w	d0,d1
	andi.w	#3,d0
	bne.b	?jump3
	subq.w	#1,scrb_v_offset
	andi.w	#63,d1
	bne.b	?jump3
	move.w	#$e1,d0			*ground up down se
	jsr	soundset
	bra.b	?jump3
?timer:
	move.b	#0,scrollshake
	subq.w	#1,movescrtimer
	bpl.b	?jump3
	move.w	#2*60,movescrtimer
	eori.b	#1,movescrmode
	move.b	#1,scrollshake
?jump3:

*	bsr.w	zone07lever

	cmpi.w	#$1800,scra_h_posit
	bcs.b	?back
	cmpi.w	#$1f00,scra_h_posit
	bcc.b	?next
	move.w	scra_hz,scrb_hz
	move.w	scra_vz,scrb_vz
	move.w	scra_h_posit,d0
	move.w	scra_v_posit,d1
	bra.w	zone07sub
?back:
	move.l	#$04000000,scrb_h_posit
	moveq	#0,d0
	move.l	d0,scrb_v_posit
	move.l	d0,scrb_h_offset	;scrb_h_offset&scrb_v_offset
	move.b	d0,movescrmode
	subq.b	#word,zone_flag
	move.w	#$f8,d0			*se cut
	jsr	soundset
	rts
?next:
	move.l	#$04000000,scrb_h_posit
	moveq	#0,d0
	move.l	d0,scrb_v_posit
	move.l	d0,scrb_h_offset	;scrb_h_offset&scrb_v_offset
	move.b	d0,movescrmode
	addq.b	#word,zone_flag
	move.w	#$f8,d0			*se cut
	jsr	soundset
	rts
;--------------------------------------
zone070chk_2:
	cmpi.w	#$1f00,scra_h_posit
	bcc.b	?jump
	move.b	#1,scrollmode
	move.l	scra_h_posit,scrb_h_posit
	move.l	scra_v_posit,scrb_v_posit
	moveq	#0,d0
	move.w	d0,scrb_hz
	move.w	d0,scrb_vz
	move.w	d0,scrb_h_offset
	move.w	#$0140,scrb_v_offset
	subi.w	#$100,scrb_v_posit
	move.w	#0,movescrtimer
	subq.b	#word,zone_flag
?end:
	rts
?jump:
	tst.b	scrollmode
	beq.b	?end
	move.w	#$0200,d0
	moveq	#0,d1
	move.w	d1,scrb_hz
	move.w	d1,scrb_vz
	bsr.w	zone07sub
	or.w	d0,d1
	bne.b	?end
	move.b	#0,scrollmode
	rts
;--------------------------------------
zone07sub:
	sub.w	scrb_h_posit,d0
	sub.w	scrb_h_offset,d0
	bpl.b	?right
?left:
	cmpi.w	#-$10,d0
	bgt.b	?left2
	move.w	#-$10,d0
?left2:
	bra.b	?jump
?right:
	cmpi.w	#$10,d0
	bcs.b	?right2
	move.w	#$10,d0
?right2:
?jump:
	move.b	d0,scrb_hz

	sub.w	scrb_v_posit,d1
	sub.w	scrb_v_offset,d1
	bpl.b	?down
?up:
	cmpi.w	#-$10,d1
	bgt.b	?up2
	move.w	#-$10,d1
?up2:
	bra.b	?jump2
?down:
	cmpi.w	#$10,d1
	bcs.b	?down2
	move.w	#$10,d1
?down2:
?jump2:
	move.b	d1,scrb_vz
?end:
	rts
;--------------------------------------
zone07lever:
	btst.b	#0,swdata2+0
	beq.b	?jump4
	tst.w	scrb_v_offset
	beq.b	?jump4
	subq.w	#1,scrb_v_offset
?jump4:
	btst.b	#1,swdata2+0
	beq.b	?jump5
	cmpi.w	#$700,scrb_v_offset
	beq.b	?jump5
	addq.w	#1,scrb_v_offset
?jump5:
	rts
;--------------------------------------
;--------------------------------------
zone071chk:
	bsr	billcheck
	moveq	#0,d0
	move.b	zone_flag,d0
	move.w	zone071tbl(pc,d0.w),d0
	jmp	zone071tbl(pc,d0.w)
zone071tbl:
	dc.w	zone071chk_0-zone071tbl
	dc.w	zone071chk_1-zone071tbl
	dc.w	zone071chk_2-zone071tbl
	dc.w	zone071chk_3-zone071tbl
	dc.w	zone071chk_4-zone071tbl
	dc.w	zone071chk_5-zone071tbl
	dc.w	zone071chk_6-zone071tbl
	dc.w	zone071chk_7-zone071tbl
	dc.w	zone071chk_8-zone071tbl
;--------------------------------------
zone071chk_0:
	cmpi.w	#$14c0,scra_h_posit
	bcs.b	?jump
	move.b	#1,scrollmode
	move.l	scra_h_posit,scrb_h_posit
	move.l	scra_v_posit,scrb_v_posit
	moveq	#0,d0
	move.w	d0,scrb_hz
	move.w	d0,scrb_vz
	move.w	d0,scrb_h_offset
	move.w	#$02c0,scrb_v_offset
	subi.w	#$100,scrb_v_posit
	move.w	#0,movescrtimer
	addq.b	#word,zone_flag
	cmpi.w	#$0380,scra_v_posit
	bcs.b	?end
	move.w	#$f980,scrb_h_offset
	add.w	#$0480,scrb_h_posit
	move.w	#$0300,scrb_v_offset
	addq.b	#word*3,zone_flag
?end:
	rts
?jump:
	tst.b	scrollmode
	beq.b	?end
	move.w	#$0200,d0
	moveq	#0,d1
	move.w	d1,scrb_hz
	move.w	d1,scrb_vz
	bsr.w	zone07sub
	or.w	d0,d1
	bne.b	?end
	move.b	#0,scrollmode
	rts
;--------------------------------------
zone071chk_1:
	cmpi.w	#$1678,scra_h_posit
	bcs.w	?jump3
	cmpi.w	#$1a00,scra_h_posit
	bcs.b	?jump1
	move.b	#0,scrollshake
	bra.b	?jump3
?jump1:
	tst.b	movescrmode
	bne.b	?jump2
	cmpi.w	#$2c0,scrb_v_offset
	beq.b	?timer
	move.w	gametimer,d0
	move.w	d0,d1
	andi.w	#3,d0
	bne.b	?jump3
	addq.w	#1,scrb_v_offset
	andi.w	#63,d1
	bne.b	?jump3
	move.w	#$e1,d0			*ground up down se
	jsr	soundset
	bra.b	?jump3
?jump2:
	cmpi.w	#$000,scrb_v_offset
	beq.b	?timer
	move.w	gametimer,d0
	move.w	d0,d1
	andi.w	#3,d0
	bne.b	?jump3
	subq.w	#1,scrb_v_offset
	andi.w	#63,d1
	bne.b	?jump3
	move.w	#$e1,d0			*ground up down se
	jsr	soundset
	bra.b	?jump3
?timer:
	move.b	#0,scrollshake
	subq.w	#1,movescrtimer
	bpl.b	?jump3
	move.w	#2*60,movescrtimer
	eori.b	#1,movescrmode
	move.b	#1,scrollshake
?jump3:
*	bsr.w	zone07lever

	cmpi.w	#$14c0,scra_h_posit
	bcs.b	?back
	cmpi.w	#$1b00,scra_h_posit
	bcc.b	?next
	move.w	scra_hz,scrb_hz
	move.w	scra_vz,scrb_vz
	move.w	scra_h_posit,d0
	move.w	scra_v_posit,d1
	bra.w	zone07sub
?back:
	move.l	#$04000000,scrb_h_posit
	moveq	#0,d0
	move.l	d0,scrb_v_posit
	move.l	d0,scrb_h_offset	;scrb_h_offset&scrb_v_offset
	move.b	d0,movescrmode
	subq.b	#word,zone_flag
	move.w	#$f8,d0			*se cut
	jsr	soundset
	rts
?next:
	move.l	#$04000000,scrb_h_posit
	moveq	#0,d0
	move.l	d0,scrb_v_posit
	move.l	d0,scrb_h_offset	;scrb_h_offset&scrb_v_offset
	move.b	d0,movescrmode
	addq.b	#word,zone_flag
	move.w	#$f8,d0			*se cut
	jsr	soundset
	rts
;--------------------------------------
zone071chk_2:
	cmpi.w	#$1b00,scra_h_posit
	bcc.b	?jump
	move.b	#1,scrollmode
	move.l	scra_h_posit,scrb_h_posit
	move.l	scra_v_posit,scrb_v_posit
	moveq	#0,d0
	move.w	d0,scrb_hz
	move.w	d0,scrb_vz
	move.w	d0,scrb_h_offset
	move.w	#$02c0,scrb_v_offset
	subi.w	#$100,scrb_v_posit
	move.w	#0,movescrtimer
	subq.b	#word,zone_flag
?end:
	rts
?jump:
	tst.b	scrollmode
	beq.b	?end
	move.w	#$0200,d0
	moveq	#0,d1
	move.w	d1,scrb_hz
	move.w	d1,scrb_vz
	bsr.w	zone07sub
	or.w	d0,d1
	bne.b	?end
	move.b	#0,scrollmode
	rts
;--------------------------------------
zone071chk_3:
	cmpi.w	#$15f0,scra_h_posit
	bcs.w	?jump3
	cmpi.w	#$1ac0,scra_h_posit
	bcc.b	?jump3
	tst.b	movescrmode
	bne.b	?jump2
	cmpi.w	#$300,scrb_v_offset
	beq.b	?timer
	move.w	gametimer,d0
	move.w	d0,d1
	andi.w	#3,d0
	bne.b	?jump3
	addq.w	#1,scrb_v_offset
	andi.w	#63,d1
	bne.b	?jump3
	move.w	#$e1,d0			*ground up down se
	jsr	soundset
	bra.b	?jump3
?jump2:
	cmpi.w	#$000,scrb_v_offset
	beq.b	?timer
	move.w	gametimer,d0
	move.w	d0,d1
	andi.w	#3,d0
	bne.b	?jump3
	subq.w	#1,scrb_v_offset
	andi.w	#63,d1
	bne.b	?jump3
	move.w	#$e1,d0			*ground up down se
	jsr	soundset
	bra.b	?jump3
?timer:
	move.b	#0,scrollshake
	subq.w	#1,movescrtimer
	bpl.b	?jump3
	move.w	#2*60,movescrtimer
	eori.b	#1,movescrmode
	move.b	#1,scrollshake
?jump3:
*	bsr.w	zone07lever

	cmpi.w	#$14c0,scra_h_posit
	bcs.b	?back
	cmpi.w	#$1b00,scra_h_posit
	bcc.b	?next
	move.w	scra_hz,scrb_hz
	move.w	scra_vz,scrb_vz
	move.w	scra_h_posit,d0
	move.w	scra_v_posit,d1
	bra.w	zone07sub
?back:
	move.l	#$04000000,scrb_h_posit
	moveq	#0,d0
	move.l	d0,scrb_v_posit
	move.l	d0,scrb_h_offset	;scrb_h_offset&scrb_v_offset
	move.b	d0,movescrmode
	subq.b	#word*3,zone_flag
	move.w	#$f8,d0			*se cut
	jsr	soundset
	rts
?next:
	move.l	#$04000000,scrb_h_posit
	moveq	#0,d0
	move.l	d0,scrb_v_posit
	move.l	d0,scrb_h_offset	;scrb_h_offset&scrb_v_offset
	move.b	d0,movescrmode
	addq.b	#word,zone_flag
	move.w	#$f8,d0			*se cut
	jsr	soundset
	rts
;--------------------------------------
zone071chk_4:
	cmpi.w	#$1b00,scra_h_posit
	bcc.b	?jump
	move.b	#1,scrollmode
	move.l	scra_h_posit,scrb_h_posit
	move.l	scra_v_posit,scrb_v_posit
	moveq	#0,d0
	move.w	d0,scrb_hz
	move.w	d0,scrb_vz
*	move.w	d0,scrb_h_offset
	move.w	#$f980,scrb_h_offset
	add.w	#$0480,scrb_h_posit
	move.w	#$0300,scrb_v_offset
	subi.w	#$100,scrb_v_posit
	move.w	#0,movescrtimer
	subq.b	#word,zone_flag
?end:
	rts
?jump:
	tst.b	scrollmode
	beq.b	?end
	move.w	#$0200,d0
	moveq	#0,d1
	move.w	d1,scrb_hz
	move.w	d1,scrb_vz
	bsr.w	zone07sub
	or.w	d0,d1
	bne.b	?end
	move.b	#0,scrollmode
	rts
	rts

;------------------------------------------------------
billcheck
	cmpi.w	#$2b00,scra_h_posit		; Bill Mod
	bcs.s	?done
	cmp.b	#word*5,zone_flag
	bge.s	?done
	move.b	#word*5,zone_flag
	move.b	#0,scrollmode
?done						; End Bill Mod
	rts

;------------------------------------------------------
zone071chk_5:
*		cmpi.w	#$2b80,scra_h_posit
		cmpi.w	#$2c50,scra_h_posit		; 9/22 shimada
		bcs.s	?exit
*		move.w	scralim_left,scralim_n_left
		move.w	scra_h_posit,scralim_left	; shimada
		move.w	scra_h_posit,scralim2_left	; shimada Sep 15th

*		move.w	#$4a0,scralim_n_down		; naka
		move.w	#$480,scralim_n_down		; shimada
		move.w	#$480,scralim2_down		; shimada Sep 15th

		addq.b	#word,zone_flag		;
?exit:						;
		rts				;

;------------------------------------------------------
zone071chk_6:
*		cmp.w	#$2e80,scra_h_posit
*		bcs.s	?exit
*		move.w	#$3030,scralim_right
*		move.w	#$2e80,scralim_left	;
*		addq.b	#word,zone_flag
*?exit
*		rts
	; all changed by shimada
		cmpi.w	#$2edf,scra_h_posit
		bcs.s	?return
		move.w	#$2ee0,scralim_left
		move.w	#$2f5e,scralim_right
		move.w	#$2ee0,scralim2_left		; shimada Sep 15th
		move.w	#$2f5e,scralim2_right           ; shimada Sep 15th
		addq.b	#word,zone_flag
						; BGM fade out!
		move.w	#$f9,d0			; fade out code
		jsr	bgmset	;@@@		bsr.w	bgmset			; bgm set
                clr.b	scrchkwork		; fade out count clear
		move.b	#3,bossstart		; ?????????????????
		moveq	#42,d0			; bboss3 = 42
		jmp	divdevset	;@@@		bra.w	divdevset		; unpack boss charactor
	?return:
		rts



;------------------------------------------------------
zone071chk_7:
	; all changed by shimada
		cmpi.w	#$0478,scra_v_posit
		bcs.s	?skip
		move.w	#$478,scralim_up		; shimada
		move.w	#$478,scralim2_up		; shimada Sep 15th
	?skip:
                addq.b	#1,scrchkwork
        	cmpi.b	#90,scrchkwork
		bcs.s	?return
		jsr	actwkchk	;@@@		bsr.w	actwkchk
		bne.b	?worknai		;z=0:ok	z=1:no
		move.b	#bboss3_act,(a1)        ; boss routine set
	?worknai:
		addq.b	#word,zone_flag
		move.w	#$93,d0			; boss bgm
		jsr	bgmset	;@@@		bsr.w	bgmset			; bgmset
	?return:
		rts


;------------------------------------------------------
zone071chk_8:
	tst.b	bossflag
	beq.b	?end
	move.w	scra_h_posit,scralim_left
	move.w	scralim_right,scralim2_right		; shimada Sep 15th
	move.w	scra_h_posit,scralim2_left		; Shimada Sep 15th
;*************** 9/22 shimada *************************
		cmpi.w	#$30e0,scra_h_posit
		bcs.s	?end
		cmpi.w	#$478-16*5,scralim_up		; shimada 9/22
		bcs.s	?skip
		subq.w	#2,scralim_up
	?skip:
		cmpi.w	#$480-16*5,scralim_n_down	; shimada 9/22
		bcs.s	?end
		subq.w	#2,scralim_n_down
;******************************************************
?end:
	rts

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
zone08chk:
	rts
;------------------------------------------------------------------------------
zone09chk:
	rts
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
zone0achk:
	tst.b	stageno+1
	bne.b	zone0a1chk
;------------------------------------------------------------------------------
zone0a0chk:
	rts
;------------------------------------------------------------------------------
zone0a1chk:
	moveq	#0,d0
	move.b	zone_flag,d0
	move.w	zone0a1tbl(pc,d0.w),d0
	jmp	zone0a1tbl(pc,d0.w)
zone0a1tbl:
	dc.w	zone0a1chk_0-zone0a1tbl
	dc.w	zone0a1chk_1-zone0a1tbl
	dc.w	zone0a1chk_2-zone0a1tbl
	dc.w	zone0a1chk_3-zone0a1tbl

zone0a1chk_0:
		cmpi.w	#$2668,scra_h_posit
		bcs.s	?exit
		move.w	scra_h_posit,scralim_left	; shimada
		move.w	scra_h_posit,scralim2_left	; shimada Sep 15th
		move.w	#$2d8,actwk0e+yposi	; naka 8/30 9/23
		move.w	#$1e0,scralim_n_down
		move.w	#$1e0,scralim2_down		; shimada Sep 15th
		addq.b	#word,zone_flag		;
?exit:						;
		rts				;

;------------------------------------------------------
zone0a1chk_1:
		cmp.w	#$2880,scra_h_posit
		bcs.s	?exit
		move.w	#$2880,scralim_left
		move.w	#$28c0,scralim_right
		move.w	#$2880,scralim2_left		; shimada Sep 15th
		move.w	#$28c0,scralim2_right           ; shimada Sep 15th
		addq.b	#word,zone_flag
		move.w	#$f9,d0			; fade out code
		jsr	bgmset	;@@@		bsr.w	bgmset			; bgm set
                clr.b	scrchkwork		; fade out count clear
		move.b	#8,bossstart		; ?????????????????
		moveq	#47,d0			; bboss8 = 47
		jsr	divdevset	;@@@		bsr.w	divdevset
		moveq	#37,d0
		jsr	colorset2	;@@@		bsr.w	colorset2
?exit
		rts

;------------------------------------------------------
zone0a1chk_2:
	; all changed by shimada
		cmpi.w	#$01d8,scra_v_posit
		bcs.s	?skip
            	move.w	#$01d8,scralim_up		; shimada
            	move.w	#$01d8,scralim2_up		; shimada Sep 15th
	?skip:
		addq.b	#1,scrchkwork
        	cmpi.b	#90,scrchkwork
		bcs.s	?return
		jsr	actwkchk	;@@@		bsr.w	actwkchk
		bne.b	?worknai		;z=0:ok	z=1:no
		move.b	#bboss8_act,(a1)        ; boss routine set
	?worknai:
		addq.b	#word,zone_flag
		move.w	#$93,d0			; boss bgm
		jsr	bgmset	;@@@		bsr.w	bgmset			; bgmset
	?return:
		rts



;------------------------------------------------------
zone0a1chk_3:
	tst.b	bossflag
	beq.b	?end
	move.w	scra_h_posit,scralim_left
	move.w	scralim_right,scralim2_right		; shimada Sep 15th
	move.w	scra_h_posit,scralim2_left		; shimada Sep 15th
?end:
		rts
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
zone0bchk:
	tst.b	stageno+1
	bne.b	zone0b1chk
;--------------------------------------
zone0b0chk:
	rts
;--------------------------------------
zone0b1chk:
	moveq	#0,d0
	move.b	zone_flag,d0
	move.w	zone0b1tbl(pc,d0.w),d0
	jmp	zone0b1tbl(pc,d0.w)
zone0b1tbl:
	dc.w	zone0b1chk_0-zone0b1tbl
	dc.w	zone0b1chk_1-zone0b1tbl
	dc.w	zone0b1chk_2-zone0b1tbl
	dc.w	zone0b1chk_3-zone0b1tbl

zone0b1chk_0:
		tst.w	dualmode
		bne.s	?dualmodeout
		cmpi.w	#$2080,scra_h_posit		; shimada   1st. Sep.
		bcs.s	?exit
		move.w	scra_h_posit,scralim_left
		move.w	scra_h_posit,scralim2_left      ; Shimada Sep 15th

**		move.w	#600,scralim_n_down		; naka
		move.w	#$5d0,scralim_n_down		; shimada   1st. Sep.
		move.w	#$5d0,scralim2_down		; shimada  Sep 15th
		addq.b	#word,zone_flag		;
?exit:						;
		rts				;
	;	 Dust Hill gole
	?dualmodeout:
		move.w	#$2100,scralim_right
		move.w	#$2100,scralim2_right
		rts

;------------------------------------------------------
zone0b1chk_1:
		cmp.w	#$20f0,scra_h_posit
		bcs.s	?exit
		move.w	#$20f0,scralim_right
		move.w	#$20f0,scralim_left	;
		move.w	#$20f0,scralim2_right		; shimada Sep 15th
		move.w	#$20f0,scralim2_left		; shimada Sep 15th
		addq.b	#word,zone_flag

		move.w	#$f9,d0			; fade out code
		jsr	bgmset	;@@@		bsr.w	bgmset			; bgm set
                clr.b	scrchkwork		; fade out count clear

		svram	$560*$20		; change to naka's routine???
		lea	vdp_data,a6
		lea	rockcg,a2
		moveq	#8-1,d0
?loop
		move.l	(a2)+,(a6)
		move.l	(a2)+,(a6)
		move.l	(a2)+,(a6)
		move.l	(a2)+,(a6)
		move.l	(a2)+,(a6)
		move.l	(a2)+,(a6)
		move.l	(a2)+,(a6)
		move.l	(a2)+,(a6)
		dbra	d0,?loop

		move.b	#5,bossstart		; ?????????????????
		moveq	#44,d0			; bboss5 = 44
		jsr	divdevset	;@@@		bsr.w	divdevset
		moveq	#25,d0
		jsr	colorset2	;@@@		bsr.w	colorset2
?exit
		rts


;------------------------------------------------------
zone0b1chk_2:
	; all changed by shimada
		cmpi.w	#$05c8,scra_v_posit
		bcs.s	?skip
            	move.w	#$05c8,scralim_up		; shimada
            	move.w	#$05c8,scralim2_up		; shimada Sep 15th
	?skip:
		addq.b	#1,scrchkwork
        	cmpi.b	#90,scrchkwork
		bcs.s	?return
		jsr	actwkchk	;@@@		bsr.w	actwkchk
		bne.b	?worknai		;z=0:ok	z=1:no
		move.b	#bboss5_act,(a1)        ; boss routine set
	?worknai:
		addq.b	#word,zone_flag
		move.w	#$93,d0			; boss bgm
		jsr	bgmset	;@@@		bsr.w	bgmset			; bgmset
	?return:
		rts

;------------------------------------------------------
zone0b1chk_3:
     ;  sound set for scroll sheke
	tst.b	scrollshake
	beq.s	?skip
	move.w	gametimer,d0
	andi.w	#31,d0
	bne.b	?skip
	move.w	#$e1,d0			*ground up down se
	jsr	soundset	;@@@	bsr	soundset
?skip
	move.w	scra_h_posit,scralim_left
	move.w	scralim_right,scralim2_right		; shimada Sep 15th
	move.w	scra_h_posit,scralim2_left	; shimada Sep 15th
	rts

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
zone0cchk:
	jsr	slot
	tst.b	stageno+1
	bne.b	zone0c1chk
zone0c0chk:
	rts
zone0c1chk:
	moveq	#0,d0
	move.b	zone_flag,d0
	move.w	zone0c1tbl(pc,d0.w),d0
	jmp	zone0c1tbl(pc,d0.w)
zone0c1tbl:
	dc.w	zone0c1chk_0-zone0c1tbl
	dc.w	zone0c1chk_1-zone0c1tbl
	dc.w	zone0c1chk_2-zone0c1tbl
	dc.w	zone0c1chk_3-zone0c1tbl


zone0c1chk_0:
                tst.w	dualmode
                bne.s	?dualmodeout
		cmpi.w	#$27c0,scra_h_posit
		bcs.s	?exit
		move.w	scra_h_posit,scralim_left	; shimada
		move.w	scra_h_posit,scralim2_left	; shimada Sep 15th
		move.w	#$062e,scralim_n_down
		move.w	#$062e,scralim2_down		; shimada Sep 15th
		move.b	#$f9,mapwka+$54+$c*256
		addq.b	#word,zone_flag		;
?exit:						;
		rts				;
		;	 CASINO gole
	?dualmodeout:
		move.w	#$26a0,scralim_right
		move.w	#$26a0,scralim2_right
		rts

;------------------------------------------------------
zone0c1chk_1:
		cmp.w	#$2890,scra_h_posit
		bcs.s	?exit
		move.b	#$f9,mapwka+$50+$c*256
		move.w	#$2860,scralim_left
		move.w	#$28e0,scralim_right
		move.w	#$2860,scralim2_left		; shimada Sep 15th
		move.w	#$28e0,scralim2_right           ; shimada Sep 15th
		addq.b	#word,zone_flag
		move.w	#$f9,d0			; fade out code
		jsr	bgmset	;@@@		bsr.w	bgmset			; bgm set
                clr.b	scrchkwork		; fade out count clear
		move.b	#6,bossstart		; ?????????????????
		moveq	#45,d0			; bboss8 = 47
		jsr	divdevset	;@@@		bsr.w	divdevset
		moveq	#26,d0
		jsr	colorset2	;@@@		bsr.w	colorset2
?exit
		rts

;------------------------------------------------------
zone0c1chk_2:
	; all changed by shimada
		cmpi.w	#$04e0,scra_v_posit
		bcs.s	?skip
            	move.w	#$04e0,scralim_up		; shimada
            	move.w	#$04e0,scralim2_up		; shimada Sep 15th
	?skip:
		addq.b	#1,scrchkwork
        	cmpi.b	#90,scrchkwork
		bcs.s	?return
		jsr	actwkchk	;@@@		bsr.w	actwkchk
		bne.b	?worknai		;z=0:ok	z=1:no
		move.b	#bboss6_act,(a1)        ; boss routine set
	?worknai:
		addq.b	#word,zone_flag
		move.w	#$93,d0			; boss bgm
		jsr	bgmset	;@@@		bsr.w	bgmset			; bgmset
	?return:
		rts



;------------------------------------------------------
zone0c1chk_3:
	cmpi.w	#$2a00,scra_h_posit
	bcs.s	?skip
	move.w	#$05d0,scralim_n_down
	move.w	#$05d0,scralim2_down			; shimada Sep 15th
	move.w	scra_h_posit,scralim_left
	move.w	scralim_right,scralim2_right		; shimada Sep 15th
	move.w	scra_h_posit,scralim2_left              ; shimada Sep 15th
?skip
	rts

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
zone0dchk:
	tst.b	stageno+1
	bne.b	zone0d1chk
;------------------------------------------------------------------------------
zone0d0chk:
	rts
;------------------------------------------------------------------------------
zone0d1chk:
	moveq	#0,d0
	move.b	zone_flag,d0
	move.w	zone0d1tbl(pc,d0.w),d0
	jmp	zone0d1tbl(pc,d0.w)
zone0d1tbl:
	dc.w	zone0d1chk_0-zone0d1tbl
	dc.w	zone0d1chk_1-zone0d1tbl
	dc.w	zone0d1chk_2-zone0d1tbl
	dc.w	zone0d1chk_3-zone0d1tbl


zone0d1chk_0:
		cmpi.w	#$2680,scra_h_posit
		bcs.s	?exit
		move.w	scra_h_posit,scralim_left	; shimada
		move.w	scra_h_posit,scralim2_left	; shimada Sep 15th
		move.w	#$450,scralim_n_down
		move.w	#$450,scralim2_down		; shimada Sep 15th
		addq.b	#word,zone_flag		;
?exit:						;
		rts				;

;------------------------------------------------------
zone0d1chk_1:
		cmp.w	#$2a20,scra_h_posit
		bcs.s	?exit
		move.w	#$2a20,scralim_left
		move.w	#$2a20,scralim_right
		move.w	#$2a20,scralim2_left		; shimada Sep 15th
		move.w	#$2a20,scralim2_right           ; shimada Sep 15th
		addq.b	#word,zone_flag
		move.w	#$f9,d0			; fade out code
		jsr	bgmset	;@@@		bsr.w	bgmset			; bgm set
                clr.b	scrchkwork		; fade out count clear
		move.b	#1,bossstart		; ?????????????????
		moveq	#40,d0			; bboss8 = 40
		jmp	divdevset	;@@@		bra.w	divdevset
?exit
		rts

;------------------------------------------------------
zone0d1chk_2:
	; all changed by shimada
		cmpi.w	#$0448,scra_v_posit
		bcs.s	?skip
            	move.w	#$0448,scralim_up		; shimada
            	move.w	#$0448,scralim2_up		; shimada sep 15th
	?skip:
		addq.b	#1,scrchkwork
        	cmpi.b	#90,scrchkwork
		bcs.s	?return
		jsr	actwkchk	;@@@		bsr.w	actwkchk
		bne.b	?worknai		;z=0:ok	z=1:no
		move.b	#bboss1_act,(a1)        ; boss routine set
	?worknai:
		addq.b	#word,zone_flag
		move.w	#$93,d0			; boss bgm
		jsr	bgmset	;@@@		bsr.w	bgmset			; bgmset
	?return:
		rts

;------------------------------------------------------
zone0d1chk_3:
		move.w	scra_h_posit,scralim_left
		move.w	scralim_right,scralim2_right	; shimada Sep 15th
		move.w	scra_h_posit,scralim2_left	; shimada Sep 15th
		rts


;------------------------------------------------------------------------------
*** yama ************************************************************************
zone0echk:
	moveq	#0,d0
	move.b	zone_flag,d0
	move.w	zone0e1tbl(pc,d0.w),d0
	jmp	zone0e1tbl(pc,d0.w)
zone0e1tbl:
	dc.w	zone0e1chk_0-zone0e1tbl
	dc.w	zone0e1chk_1-zone0e1tbl
	dc.w	zone0e1chk_2-zone0e1tbl
	dc.w	zone0e1chk_3-zone0e1tbl
	dc.w	zone0e1chk_4-zone0e1tbl

zone0e1chk_0:
		move.w	#$140,d0
		cmp.w	scra_h_posit,d0
		bhi.s	?exit
*		move.w	d0,scralim_left
*		move.w	d0,scralim_right

		addq.b	#word,zone_flag		;
		jsr	actwkchk	;@@@		bsr.w	actwkchk
		bne.b	?exit			;z=0:ok	z=1:no
		move.b	#y_msonic_act,(a1)
		move.b	#msonic_ia,userflag(a1)
		move.w	#$348,xposi(a1)
		move.w	#$0a0,yposi(a1)
		moveq	#48,d0			; bboss7 = 46
		jmp	divdevset	;@@@		bra.w	divdevset
?exit:						;
		rts				;

zone0e1chk_1:
		rts

zone0e1chk_2:
		move.w	scra_h_posit,scralim_left

		cmpi.w	#$0300,scra_h_posit
		bcs.s	?exit
		addq.b	#word,zone_flag		;
		moveq	#49,d0			; bboss7 = 46
		jmp	divdevset	;@@@		bra.w	divdevset
?exit:						;
		rts				;

zone0e1chk_3:
		move.w	scra_h_posit,scralim_left
		move.w	#$680,d0
		cmp.w	scra_h_posit,d0
		bhi.s	?exit
		addq.b	#word,zone_flag		;
		move.w	d0,scralim_left
		addi.w	#$c0,d0
		move.w	d0,scralim_right
?exit:						;
		rts				;

zone0e1chk_4:
		rts

*********************************************************************************
;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
zone0fchk:
	tst.b	stageno+1
	bne.b	zone0f1chk
;--------------------------------------
zone0f0chk:
	rts
;--------------------------------------
zone0f1chk:
	moveq	#0,d0
	move.b	zone_flag,d0
	move.w	zone0f1tbl(pc,d0.w),d0
	jmp	zone0f1tbl(pc,d0.w)
zone0f1tbl:
	dc.w	zone0f1chk_0-zone0f1tbl
	dc.w	zone0f1chk_1-zone0f1tbl
	dc.w	zone0f1chk_2-zone0f1tbl
	dc.w	zone0f1chk_3-zone0f1tbl

zone0f1chk_0:
		cmpi.w	#$2810,scra_h_posit		; shimada 9/22
		bcs.s	?exit
		move.w	scra_h_posit,scralim_left	; shimada 9/22
		move.w	scra_h_posit,scralim2_left	; shimada 9/22
		move.w	#$400,scralim_n_down
		move.w	#$400,scralim2_down		; shimada Sep 15th
		addq.b	#word,zone_flag		;
		move.b	#4,bossstart		; ?????????????????
		moveq	#43,d0			; bboss4 = 43
		jsr	divdevset	;@@@		bsr.w	divdevset
	?exit:
		rts				;

;------------------------------------------------------
zone0f1chk_1:
		cmp.w	#$2a40,scra_h_posit
		bcs.s	?exit
		move.w	#$2a40,scralim_right
		move.w	#$2a40,scralim_left	;
		move.w	#$2a40,scralim2_right           ; shimada Sep 15th
		move.w	#$2a40,scralim2_left		; shimada Sep 15th

		addq.b	#word,zone_flag
		move.w	#$f9,d0			; fade out code
		jsr	bgmset	;@@@		bsr.w	bgmset			; bgm set
                clr.b	scrchkwork		; fade out count clear
		jsr	actwkchk	;@@@		bsr.w	actwkchk
		bne.b	?worknai		;z=0:ok	z=1:no
		move.b	#bboss4_act,(a1)        ; boss routine set
	?worknai:
	?exit:
		rts

;------------------------------------------------------
zone0f1chk_2:
	; all changed by shimada
		cmpi.w	#$03f8,scra_v_posit
		bcs.s	?skip
            	move.w	#$03f8,scralim_up		; shimada
            	move.w	#$03f8,scralim2_up		; shimada Sep 15th
	?skip:
		addq.b	#1,scrchkwork
        	cmpi.b	#90,scrchkwork
		bcs.s	?return
		addq.b	#word,zone_flag
		move.w	#$93,d0			; boss bgm
		jsr	bgmset	;@@@		bsr.w	bgmset			; bgmset
	?return:
		rts

;------------------------------------------------------------------------------
;------------------------------------------------------
zone0f1chk_3:
	move.w	scra_h_posit,scralim_left
	move.w	scralim_right,scralim2_right		; shimada Sep 15th
	move.w	scra_h_posit,scralim2_left		; shimada Sep 15th
	rts

;------------------------------------------------------------------------------
;------------------------------------------------------------------------------
z10scrspd	equ	$00001
;------------------------------------------------------------------------------
zone10chk:
	tst.b	stageno+1
	bne.w	zone101chk
;--------------------------------------
zone100chk:
	moveq	#0,d0
	move.b	zone_flag,d0
	move.w	zone100tbl(pc,d0.w),d0
	jmp	zone100tbl(pc,d0.w)
zone100tbl:
	dc.w	zone100chk_0-zone100tbl
	dc.w	zone100chk_1-zone100tbl
	dc.w	zone100chk_2-zone100tbl
	dc.w	zone100chk_3-zone100tbl
	dc.w	zone100chk_4-zone100tbl
;--------------------------------------
zone100chk_0:
	move.w	#z10scrspd,scrxspeed
	move.w	#$00000000,scryspeed
	addq.b	#word,zone_flag
	rts
;--------------------------------------
zone100chk_1:
	cmpi.w	#$1180,scra_h_posit
	bcs.b	?jump

	move.w	#-z10scrspd,scrxspeed
	move.w	#z10scrspd,scryspeed
	move.w	#$500,scralim_n_down
	addq.b	#word,zone_flag
?jump:
	rts
;--------------------------------------
zone100chk_2:
	cmpi.w	#$0500,scra_v_posit
	bcs.b	?jump

	move.w	#z10scrspd,scrxspeed
	move.w	#$00000000,scryspeed
	addq.b	#word,zone_flag
?jump:
	rts
;--------------------------------------
zone100chk_3:
	cmpi.w	#$1400,scra_h_posit
	bcs.b	?jump

	move.w	#$00000000,scrxspeed
	move.w	#$00000000,scryspeed
	addq.b	#word,zone_flag
?jump:
;--------------------------------------
zone100chk_4:
	rts
;------------------------------------------------------------------------------
zone101chk:
	rts
;------------------------------------------------------------------------------
*******************************************************************************
*
*		BGM RESTART FOR AFTER THE BOSS MUSIC
*						SHIMADA Sep. 14th
*******************************************************************************
bgmrestart:
	move.w	nowbgm,d0
	jmp	bgmset	;@@@	bra	bgmset

*******************************************************************************
*
*		ANIMAL GRAPHIC SET
*						SHIMADA Sep. 14th
*******************************************************************************
animalcgset:
	moveq	#0,d0
	move.b	stageno,d0
	lea	animaltable,a2
	move.b	(a2,d0.w),d0
	jsr	divdevset	;@@@	bsr	divdevset
	moveq	#65,d0
	jsr	divdevset	;@@@	bsr	divdevset
	rts

;;;	align
;------------------------------------------------------------------------------
