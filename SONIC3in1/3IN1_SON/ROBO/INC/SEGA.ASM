;=================================
;	‚r‚d‚f‚`ƒƒS‚Ì•\¦
;=================================
	
	public	sega_init

;---------------------------------------
;	ƒZƒKƒƒS•\¦‚`‚b‚s‰Šú‰»
;---------------------------------------
sega_init:
	lea	sega,a1
	jsr	make_sact
	bcs.s	?nt
	move.b	#50,chrnum(a1)
;	move.w	#128+14*8,px_h(a1)
	move.w	#128-12*8,px_h(a1)
	move.w	#128+12*8,py_h(a1)
	move.b	#10000000b,chrstatus(a1)
	move.l	#segal_tbl,table_pc(a1)
?nt:
	rts
	
;--------------------------------
;	ƒZƒKƒƒS•\¦‚`‚b‚s
;--------------------------------
sega:
	jsr	pat_set

	movea.l	table_pc(a0),a2		; a2 <- patturn change table address
	cmpi.b	#$fe,(a2)
	beq.s	sega_next1
	moveq	#0,d0
	move.b	typenum(a0),d0
	move.b	segasp_tbl(pc,d0.w),d0
	add.w	d0,px_h(a0)
	rts				; wait

segasp_tbl:
	dc.b	6,5,4,4,4,3,3,3,3,3,3
	dc.b	2,2,2,2,1,1,1,0

sega_next1:
	move.b	#19,typenum(a0)
	move.w	#3,count_1(a0)
	move.w	#60*1,d0
	jsr	act_for
	jsr	act_next
	subi.w	#1,count_1(a0)
	beq.s	?cge
	rts
?cge:
	jsr	wait_credit0
	move.w	#3,count_1(a0)	; next timer
	move.w	count_0(a0),d0
	cmpi.w	#$eee,d0
	beq.s	sega_next2
	addi.w	#$222,d0
	move.w	d0,count_0(a0)
	move.w	d0,palbuf+32*0+2*1 ; normal color
	move.b	#0,d0
	lea	palbuf+32*0,a2
	jmp	restore

sega_next2:
	move.w	#0,count_0(a0)	 ; init count_0
	move.w	#3,count_1(a0)
	move.w	#60*1,d0
	jsr	act_for
	jsr	act_next
	subi.w	#1,count_1(a0)
	beq.s	?cge
	rts
?cge:
	move.w	#3,count_1(a0)	; next timer
	addi.w	#1,count_0(a0)
	move.w	count_0(a0),d0
	cmpi.w	#17,d0
	beq.s	sega_next3
	add.w	d0,d0		; d0 * 2
	lea	sega_tblc,a1
	suba.w	d0,a1
	lea	palbuf+2*2,a2
	moveq	#9-1,d0			; counter
?lp:
	move.w	(a1)+,(a2)+
	dbra	d0,?lp
	move.b	#0,d0
	lea	palbuf+32*0,a2
	jmp	restore

sega_next3:
	move.w	#60*1,d0
	jsr	act_for
	jsr	act_next
	
	clr.b	drvstp
	jmp	kill_act
	
	dc.w	$ec0,$ea0,$e80,$e60,$e40,$e20,$e00,$c00,$a00
	dc.w	$c00,$e00,$e20,$e40,$e60,$e80,$ea0
sega_tblc:
	dc.w	$ec0,$ea0,$e80,$e60,$e40,$e20,$e00,$c00,$a00

segal_tbl:
	dc.w	0+3*$100
	dc.w	1+3*$100
	dc.w	2+3*$100
	dc.w	3+3*$100
	dc.w	4+3*$100
	dc.w	5+3*$100
	dc.w	6+3*$100
	dc.w	7+3*$100
	dc.w	8+3*$100
	dc.w	9+3*$100
	dc.w	10+3*$100
	dc.w	11+3*$100
	dc.w	12+3*$100
	dc.w	13+3*$100
	dc.w	14+3*$100
	dc.w	15+3*$100
	dc.w	16+3*$100
	dc.w	17+3*$100
	dc.w	18+3*$100
	dc.w	$fe00
