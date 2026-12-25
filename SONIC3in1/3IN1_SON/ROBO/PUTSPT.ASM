;=============================
;	スプライト表示
;=============================
	
pausesw	equ	1		; 0以外 : pause表示しない

	include	macro.inc
	include	symbol.asm
	
	public	putspt,	putspt_init
	extern	tbl_sptchr,	priority_max
	
;--------------------------------------
;	スプライト表示の初期化
;--------------------------------------
putspt_init:
	clr.w	sptflg
	clr.w	sptreq
	rts
	
;-----------------------------
;	スプライト表示
;-----------------------------
putspt:
	tst.w	sptreq
	beq	?nt
	rts
?nt:
	lea	actwk,a0
	move.l	#chr_size,d2
	
	tst.w	sptflg
	beq	?nt0
	
	lea	actwk+chr_size*(chr_number-1),a0
	move.l	#-1*chr_size,d2
?nt0:
	lea	sptbuf+8,a1		; sprite work address
	lea	tbl_sptchr,a2		; sprite charactor table address
	lea	linkbuf+1,a4		; link buffer address
	move.w	#chr_number-1,d0	; counter
	move.w	#1,d1			; 制御spriteを含む総数
	if	pausesw
	move.b	pauseflg0,d4
	rol.b	#1,d4
	andi.b	#00000001b,d4
	eori.b	#00000001b,d4
	
	move.b	pauseflg1,d5
	rol.b	#2,d5
	andi.b	#00000010b,d5
	eori.b	#00000010b,d5
	or.b	d5,d4
	ori.b	#00001100b,d4		; d4.b <- pause bit map
	endif
	
lp_putspt:
	if	pausesw
	move.b	actid(a0),d5
	and.b	d4,d5
	beq	?nt
	endif
	
	btst	#7,chrstatus(a0)
	beq	?nt
	
	push	d2
	bsr	putspt_sub
	pop	d2
?nt:
	adda.l	d2,a0
	dbra	d0,lp_putspt
	
;------------------------------------------------ putspt end ;
	bsr	set_linkdat
	
	lsl.w	#2,d1
	move.w	d1,sptreq
	not.w	sptflg
	rts
	
;-----------------------------------------------------------------
;	プライオリティ順にリンクデータを設定
;	input)	d1.b <- sprite 枚数(1..80 制御spriteも含む)
;	protect)	d1
;-----------------------------------------------------------------
set_linkdat:
	lea	linkbuf+80*0,a0		; a0 <- link buffer#0 top address
	lea	linkbuf+80*1,a1		; a1 <- link buffer#1 top address
	
	;clr.b	(a0)			; 制御 sprite のpriority
	move.w	#priority_max,d0	; priority 最大値(loop counter)
	move.b	#0,d2			; カレント番号
?lp:
	move.w	d1,d3
	subq.w	#1,d3
?lp0:
	cmp.b	(a0,d3.w),d0
	bne	?nt
	bsr	?set
?nt:
	dbra	d3,?lp0
	dbra	d0,?lp
	
;------------------------------------------------ ;
	lea	sptbuf,a0
	move.w	d1,d0
	subq.w	#1,d0
?lp1:
	move.b	(a1)+,3(a0)
	adda.l	#8,a0
	dbra	d0,?lp1
	rts
	
;------------------------------------------------ ;
?set:
	move.b	d2,(a1,d3.w)
	move.b	d3,d2
	rts
	
;----------------------------------------------------------
;	１つのキャラクタを表示
;	input)	a0 <- act work address
;		a1 <- sprite buffer address
;		a2 <- sprite charactor table address
;		a4 <- link buffer address
;		d0.w <- loop counter
;		d1.w <- sprite number counter
;----------------------------------------------------------
putspt_sub:
	clr.w	d2
	move.b	chrnum(a0),d2
	lsl.w	#2,d2
	movea.l	(a2,d2.w),a5
	
	clr.w	d2
	move.b	typenum(a0),d2
	lsl.w	#2,d2
	movea.l	(a5,d2.w),a3		; a3 <- charactor table address
	
	move.w	(a3)+,d2		; d2.w <- loop counter
	subq.w	#1,d2
?lp:
	movem.l	a3,-(sp)
	bsr	?sub
	movem.l	(sp)+,a3
	
	adda.l	#8,a3
	dbra	d2,?lp
	rts
	
;------------------------------------------------------
;	１枚のスプライトを表示
;	input)	a0 <- act work address
;		a1 <- sprite buffer address
;		a3 <- charactor table address
;		a4 <- link buffer address
;		d0.w <- loop counter
;		d1.w <- sprite number counter
;		d2.w <- loop counter
;------------------------------------------------------
?sub:
	cmp.w	#80,d1
	bcs	?nt
	rts				; 既に80枚表示している
?nt:
	addi.w	#1,d1
	
	move.w	(a3)+,d3		; d3.w <- offset y
	add.w	py_h(a0),d3
	sub.w	line_v+0,d3
	move.w	d3,(a1)+
	
	move.b	(a3)+,(a1)+		; size
	adda.l	#$1,a1
	move.b	(a3)+,(a4)+		; sprite priority
	move.w	(a3)+,(a1)+		; priority,color,sprite number etc.
	
	move.w	(a3)+,d3		; d3.w <- offset x
	add.w	px_h(a0),d3
	bne	?nt0
	addq.w	#1,d3
?nt0:
	move.w	d3,(a1)+
	rts
	
;-------------------------------------------------------------------- ;
