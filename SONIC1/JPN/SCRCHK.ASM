	list	off
	include	equ.lib
	include	macro.lib
	list	on

	.extern	bitdev,bitdevr,colorset,colorset2,soundset,bgmset
	.extern	alldevset,divdevset,divdevset2,actwkchk
	.public scrchk

*	globals	on

;-------------------------------------------------------
;	scroll check
;-------------------------------------------------------
scrchk:
	moveq	#0,d0
	move.b	stageno,d0
	add.w	d0,d0
	move.w	scrchktbl(pc,d0.w),d0
	jsr	scrchktbl(pc,d0.w)
*	moveq	#2,d1
*	move.w	scralim_n_up,d0
*	sub.w	scralim_up,d0
*	beq.b	?jump1
*	bcc.b	?jump
*	neg.w	d1
*?jump:
*	add.w	d1,scralim_up
*	move.b	#1,limmoveflag
*?jump1:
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
	dc.w	zone1chk-scrchktbl
	dc.w	zone2chk-scrchktbl
	dc.w	zone3chk-scrchktbl
	dc.w	zone4chk-scrchktbl
	dc.w	zone5chk-scrchktbl
	dc.w	zone6chk-scrchktbl
	dc.w	zone7chk-scrchktbl
*------------------------------------------------------------------------------
*------------------------------------------------------------------------------
zone1chk:
	moveq	#0,d0
	move.b	stageno+1,d0
	add.w	d0,d0
	move.w	zone1tbl(pc,d0.w),d0
	jmp	zone1tbl(pc,d0.w)
zone1tbl:
	dc.w	zone11chk-zone1tbl
	dc.w	zone12chk-zone1tbl
	dc.w	zone13chk-zone1tbl
;------------------------------------------------------
zone11chk:
	move.w	#$300,scralim_n_down
	cmpi.w	#$1780,scra_h_posit
	bcs.b	?end
	move.w	#$400,scralim_n_down
?end:
	rts
;------------------------------------------------------
zone12chk:
	move.w	#$300,scralim_n_down
	cmpi.w	#$0ed0,scra_h_posit
	bcs.b	?end
	move.w	#$200,scralim_n_down
	cmpi.w	#$1600,scra_h_posit
	bcs.b	?end
	move.w	#$400,scralim_n_down
	cmpi.w	#$1d60,scra_h_posit
	bcs.b	?end
	move.w	#$300,scralim_n_down
?end:
	rts
;------------------------------------------------------
zone13chk:
	moveq	#0,d0
	move.b	zone_flag,d0
	move.w	zone13tbl(pc,d0.w),d0
	jmp	zone13tbl(pc,d0.w)
;------------------------------------------------------
zone13tbl:
	dc.w	zone13chk1-zone13tbl
	dc.w	zone13chk2-zone13tbl
	dc.w	zone13chk3-zone13tbl
;------------------------------------------------------
zone13chk1:
	move.w	#$300,scralim_n_down
	cmpi.w	#$0380,scra_h_posit
	bcs.b	?end
	move.w	#$310,scralim_n_down
	cmpi.w	#$0960,scra_h_posit
	bcs.b	?end
	cmpi.w	#$0280,scra_v_posit
	bcs.b	?jump
	move.w	#$400,scralim_n_down
	cmpi.w	#$1380,scra_h_posit
	bcc.b	?jump2
	move.w	#$4c0,scralim_n_down
	move.w	#$4c0,scralim_down
?jump2:
	cmpi.w	#$1700,scra_h_posit
	bcc.b	?jump
?end:
	rts
?jump:
	move.w	#$300,scralim_n_down
	addq.b	#word,zone_flag
	rts
zone13chk2:
	cmpi.w	#$0960,scra_h_posit
	bcc.b	?jump
	subq.b	#word,zone_flag
?jump:
	cmpi.w	#$2960,scra_h_posit
	bcs.b	?end
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#boss1_act,actno(a1)
	move.w	#$2a60,xposi(a1)
	move.w	#$0280,yposi(a1)
?worknai:
	move.w	#$8c,d0			; boss bgm set
	bsr.w	bgmset			; bgm set
	move.b	#1,bossstart
	addq.b	#word,zone_flag
	moveq	#17,d0			; zone 1 boss cg set
	bra.w	divdevset
?end:
	rts
zone13chk3:
	move.w	scra_h_posit,scralim_left
	rts

*------------------------------------------------------------------------------
zone2chk:
	moveq	#0,d0
	move.b	stageno+1,d0
	add.w	d0,d0
	move.w	zone2tbl(pc,d0.w),d0
	jmp	zone2tbl(pc,d0.w)
zone2tbl:
	dc.w	zone21chk-zone2tbl
	dc.w	zone22chk-zone2tbl
	dc.w	zone23chk-zone2tbl
	dc.w	zone24chk-zone2tbl
;------------------------------------------------------
zone21chk:
zone22chk:
*	move.w	#$300,scralim_n_down
*	cmpi.w	#$1780,scra_h_posit
*	bcs.b	?end
*	move.w	#$400,scralim_n_down
*?end:
	rts
;------------------------------------------------------
zone23chk:
	tst.b	switchflag+15
	beq.b	?end
	lea	mapwka+02*128+06,a1
	cmpi.b	#$07,(a1)
	beq.b	?end
	move.b	#$07,(a1)
	move.w	#$b7,d0
	bsr.w	soundset
*	move.b	#$4b,mapwka+02*128+06
?end:
		tst.b	zone_flag
		bne.s	zone23chk2

		cmpi.w	#$1ca0,scra_h_posit
		bcs.b	?exit
		cmpi.w	#$0600,scra_v_posit
		bcc.b	?exit
		
		bsr.w	actwkchk
		bne.b	?worknai		;z=0:ok	z=1:no
		move.b	#boss2_act,actno(a1)
;		move.w	#$1e24,xposi(a1)	;boss2.asmでセット。
;		move.w	#$05a0,yposi(a1)
	?worknai:
		move.w	#$8c,d0			; boss bgm set
		bsr.w	bgmset			; bgm set
		move.b	#1,bossstart
		addq.b	#word,zone_flag
		moveq	#17,d0			; zone 1 boss cg set
		bra.w	divdevset
		
	?exit:
		rts
zone23chk2:
*		move.w	scra_h_posit,scralim_left
		rts
;------------------------------------------------------
zone24chk:
	cmpi.w	#$0d00,scra_h_posit
	bcs.b	?end
	cmpi.w	#$18,playerwk+yposi
	bcc.b	?end
	clr.b	plflag
	move.w	#1,gameflag
	move.w	#$502,stageno
	move.b	#1,playerflag
?end:
	rts
;------------------------------------------------------
*------------------------------------------------------------------------------
zone3chk:
	moveq	#0,d0
	move.b	stageno+1,d0
	add.w	d0,d0
	move.w	zone3tbl(pc,d0.w),d0
	jmp	zone3tbl(pc,d0.w)
zone3tbl:
	dc.w	zone31chk-zone3tbl
	dc.w	zone32chk-zone3tbl
	dc.w	zone33chk-zone3tbl
;------------------------------------------------------
zone31chk:
	moveq	#0,d0
	move.b	zone_flag,d0
	move.w	zone31tbl(pc,d0.w),d0
	jmp	zone31tbl(pc,d0.w)
;------------------------------------------------------
zone31tbl:
	dc.w	zone31chk1-zone31tbl
	dc.w	zone31chk2-zone31tbl
	dc.w	zone31chk3-zone31tbl
	dc.w	zone31chk4-zone31tbl
;------------------------------------------------------
zone31chk1:
	move.w	#$1d0,scralim_n_down
	cmpi.w	#$0700,scra_h_posit
	bcs.b	?end
	move.w	#$220,scralim_n_down
	cmpi.w	#$0d00,scra_h_posit
	bcs.b	?end
	move.w	#$340,scralim_n_down
	cmpi.w	#$0340,scra_v_posit
	bcs.b	?end
	addq.b	#word,zone_flag
?end:
	rts
zone31chk2:
	cmpi.w	#$0340,scra_v_posit
	bcc.b	?jump
	subq.b	#word,zone_flag
	rts
?jump:
	move.w	#$000,scralim_up
	cmpi.w	#$0e00,scra_h_posit
	bcc.b	?end
	move.w	#$340,scralim_up
	move.w	#$340,scralim_n_down
	cmpi.w	#$0a90,scra_h_posit		*a90
	bcc.b	?end
	move.w	#$500,scralim_n_down
	cmpi.w	#$0370,scra_v_posit
	bcs.b	?end
	addq.b	#word,zone_flag
?end:
	rts
zone31chk3:
	cmpi.w	#$0370,scra_v_posit
	bcc.b	?jump
	subq.b	#word,zone_flag
	rts
?jump:
	cmpi.w	#$0500,scra_v_posit
	bcs.b	?end
	cmpi.w	#$0b80,scra_h_posit
	bcs.b	?end
	move.w	#$500,scralim_up
	addq.b	#word,zone_flag
?end:
	rts
zone31chk4:
	cmpi.w	#$0b80,scra_h_posit
	bcc.b	?jump
	cmpi.w	#$340,scralim_up
	beq.b	?end
	subq.w	#2,scralim_up
	rts
?jump:
	cmpi.w	#$500,scralim_up
	beq.b	?jump2
	cmpi.w	#$0500,scra_v_posit
	bcs.b	?end
	move.w	#$500,scralim_up
?jump2:
	cmpi.w	#$0e70,scra_h_posit
	bcs.b	?end
	move.w	#$000,scralim_up
	move.w	#$500,scralim_n_down
	cmpi.w	#$1430,scra_h_posit
	bcs.b	?end
	move.w	#$210,scralim_n_down
?end:
	rts
;------------------------------------------------------
zone32chk:
	move.w	#$520,scralim_n_down
	cmpi.w	#$1700,scra_h_posit
	bcs.b	?end
	move.w	#$200,scralim_n_down
?end:
	rts
;------------------------------------------------------
zone33chk:
	moveq	#0,d0
	move.b	zone_flag,d0
	move.w	zone33tbl(pc,d0.w),d0
	jmp	zone33tbl(pc,d0.w)
;------------------------------------------------------
zone33tbl:
	dc.w	zone33chk1-zone33tbl
	dc.w	zone33chk2-zone33tbl
;------------------------------------------------------
zone33chk1:
	move.w	#$720,scralim_n_down
	cmpi.w	#$1560,scra_h_posit
	bcs.b	?end
	move.w	#$210,scralim_n_down
	cmpi.w	#$17f0,scra_h_posit
	bcs.b	?end
	bsr.w	actwkchk
	bne.b	?worknai		;z=0:ok	z=1:no
	move.b	#boss3_act,actno(a1)
	move.w	#$19f0,xposi(a1)
	move.w	#$022c,yposi(a1)
?worknai:
	move.w	#$8c,d0			; boss bgm set
	bsr.w	bgmset			; bgm set
	move.b	#1,bossstart
	addq.b	#word,zone_flag
	moveq	#17,d0			; zone 1 boss cg set
	bra.w	divdevset
?end:
	rts
zone33chk2:
	move.w	scra_h_posit,scralim_left
	rts
;------------------------------------------------------

*------------------------------------------------------------------------------
zone4chk:
	moveq	#0,d0
	move.b	stageno+1,d0
	add.w	d0,d0
	move.w	zone4tbl(pc,d0.w),d0
	jmp	zone4tbl(pc,d0.w)
zone4tbl:
	dc.w	zone41chk-zone4tbl
	dc.w	zone42chk-zone4tbl
	dc.w	zone43chk-zone4tbl
;------------------------------------------------------
zone41chk:
zone42chk:
		rts

zone43chk:
		moveq	#0,d0
		move.b	zone_flag,d0
		move.w	zone43tbl(pc,d0.w),d0
		jmp	zone43tbl(pc,d0.w)
;------------------------------------------------------
	zone43tbl:
		dc.w	zone43chk0-zone43tbl
		dc.w	zone43chk1-zone43tbl
		dc.w	zone43chk2-zone43tbl
;------------------------------------------------------
	zone43chk0:
		cmpi.w	#$1e70,scra_h_posit	;縦スクロールのリミット。
		bcs.b	?exit			;
		move.w	#$0210,scralim_n_down	;
		addq.b	#word,zone_flag		;
	?exit:					;
		rts				;

	zone43chk1:
		cmpi.w	#$2000,scra_h_posit	;ボスを出してもいいか？
		bcs.b	?exit			;
		bsr.w	actwkchk
		bne.b	?worknai		;z=0:ok	z=1:no
		move.b	#boss4_act,(a1)		;actno
	?worknai:
		move.w	#$8c,d0			; boss bgm set
		bsr.w	bgmset			; bgm set
		move.b	#1,bossstart
		addq.b	#word,zone_flag
		moveq	#17,d0			; zone 1 boss cg set
		bra.w	divdevset
	?exit:
		rts
	zone43chk2:
		move.w	scra_h_posit,scralim_left
		rts

*	move.w	#$300,scralim_n_down
*	cmpi.w	#$1780,scra_h_posit
*	bcs.b	?end
*	move.w	#$400,scralim_n_down
*?end:
	rts
;------------------------------------------------------
*------------------------------------------------------------------------------
zone5chk:
	moveq	#0,d0
	move.b	stageno+1,d0
	add.w	d0,d0
	move.w	zone5tbl(pc,d0.w),d0
	jmp	zone5tbl(pc,d0.w)
zone5tbl:
	dc.w	zone51chk-zone5tbl
	dc.w	zone52chk-zone5tbl
	dc.w	zone53chk-zone5tbl
;------------------------------------------------------
zone51chk:
	rts
zone52chk:
	move.w	#$520,scralim_n_down
	cmpi.w	#$25a0,scra_h_posit
	bcs.b	?end
	move.w	#$420,scralim_n_down
	cmpi.w	#$4d0,playerwk+yposi
	bcs.b	?end
	move.w	#$520,scralim_n_down
?end:
	rts

zone53chk:
		moveq	#0,d0
		move.b	zone_flag,d0
		move.w	?jt(pc,d0.w),d0
		jmp	?jt(pc,d0.w)
	?jt:
		dc.w	zone53chk_0-?jt	;set 10 blocks
		dc.w	zone53chk_1-?jt	;set boss4
		dc.w	zone53chk_2-?jt	;set scroll limit
	zone53chk_0:
		cmpi.w	#$2ac0,scra_h_posit
		bcs.b	?exit
		bsr.w	actwkchk
		bne.b	?exit		;z=0:ok	z=1:no
		move.b	#b5blk_act,(a1)		;actno
		addq.b	#word,zone_flag
	?exit:
		rts
	zone53chk_1:
		cmpi.w	#$2c00,scra_h_posit
		bcs.b	?exit
		
		move.w	#$4cc,scralim_n_down
		bsr.w	actwkchk
		bne.b	?worknai		;z=0:ok	z=1:no
		move.b	#boss5_act,(a1)		;actno
		addq.b	#word,zone_flag
	?worknai:
		move.w	#$8c,d0			; boss bgm set
		bsr.w	bgmset			; bgm set
		move.b	#1,bossstart
		moveq	#17,d0			; zone 1 boss cg set
		bra.w	divdevset
	?exit:
		rts
	zone53chk_2:
		move.w	scra_h_posit,scralim_left
		rts
;------------------------------------------------------
zone6chk:
		moveq	#0,d0
		move.b	stageno+1,d0
		add.w	d0,d0
		move.w	?jt(pc,d0.w),d0
		jmp	?jt(pc,d0.w)
	?jt:
		dc.w	zone61chk-?jt
		dc.w	zone62chk-?jt
		dc.w	zone63chk-?jt
;-------------------------------
	zone61chk:
		move.w	#$720,scralim_n_down
		cmpi.w	#$1880,scra_h_posit
		bcs.b	?end
		move.w	#$620,scralim_n_down
		cmpi.w	#$2000,scra_h_posit
		bcs.b	?end
		move.w	#$2a0,scralim_n_down
	?end:
		rts
;-------------------------------
	zone62chk:
		moveq	#0,d0
		move.b	zone_flag,d0
		move.w	?jt(pc,d0.w),d0
		jmp	?jt(pc,d0.w)
	?jt:
		dc.w	zone62chk_0-?jt	;Ｖスクロールを固定。
		dc.w	zone62chk_1-?jt	;崩れる床をセット。
		dc.w	zone62chk_2-?jt	;ボスをセット。
		dc.w	zone62chk_3-?jt	;Ｈスクロールを止める。
;-------------------------------
	zone62chk_0:	;Ｖスクロールを固定。
		move.w	#$800,scralim_n_down
		cmpi.w	#$1800,scra_h_posit
		bcs.b	?exit
		move.w	#$510,scralim_n_down
		cmpi.w	#$1e00,scra_h_posit
		bcs.b	?exit
		addq.b	#word,zone_flag
	?exit:
		rts
;-------------------------------
	zone62chk_1:	;崩れる床をセット。
		cmpi.w	#$1eb0,scra_h_posit	
		bcs.s	?exit			
		bsr.w	actwkchk		
		bne.s	?exit			;z=0:ok	z=1:no
		move.b	#b6blk_act,(a1)		;actno
		addq.b	#word,zone_flag		
		moveq	#30,d0			; zone 1 boss cg set
		bra.w	divdevset
	?exit:
		rts
;-------------------------------
	zone62chk_2:	;ボスをセット。
		cmpi.w	#$1f60,scra_h_posit	
		bcs.s	?exit			
		bsr.w	actwkchk
		bne.s	?worknai		;z=0:ok	z=1:no
		move.b	#boss6_act,(a1)		;actno
		addq.b	#word,zone_flag
	?worknai:
*		move.w	#$8c,d0			; boss bgm set
*		bsr.w	bgmset			; bgm set
		move.b	#1,bossstart
	?exit:
		bra.s	cannot_back		
;-------------------------------
	zone62chk_3:	;スクロールのタガを外す。
		cmpi.w	#$2050,scra_h_posit	
		bcs.s	cannot_back
		rts
;-------------------------------
	cannot_back:
		move.w	scra_h_posit,scralim_left
		rts
;-------------------------------
	zone63chk:
		moveq	#0,d0		
		move.b	zone_flag,d0	
		move.w	?jt(pc,d0.w),d0	
		jmp	?jt(pc,d0.w)	
	?jt:
		dc.w	zone63chk_0-?jt	;CG
		dc.w	zone63chk_1-?jt	;Action
		dc.w	zone63chk_2-?jt	;
		dc.w	zone63chk_3-?jt	;
		dc.w	zone63chk_4-?jt	;
;-------------------------------
	zone63chk_0:		;戻れなくする。
		cmpi.w	#$2148,scra_h_posit
		bcs.s	?exit

		addq.b	#word,zone_flag	
		moveq	#31,d0		
		bsr	divdevset	
	?exit:
		bra.s	cannot_back
;-------------------------------
	zone63chk_1:		;
		cmpi.w	#$2300,scra_h_posit
		bcs.s	?exit
		bsr.w	actwkchk	;
		bne.s	?exit		
		move.b	#boss7_act,(a1)
		addq.b	#word,zone_flag	
		move.b	#1,bossstart
	?exit:
		bra.s	cannot_back
;-------------------------------
	zone63chk_2:
		cmpi.w	#$2450,scra_h_posit
		bcs.s	?exit
		addq.b	#word,zone_flag	
	?exit:
		bra.s	cannot_back
;-------------------------------
	zone63chk_3:
		rts
;		bra.s	cannot_back
;-------------------------------
	zone63chk_4:
		bra.s	cannot_back
;------------------------------------------------------
;------------------------------------------------------
zone7chk:
	rts
;------------------------------------------------------
